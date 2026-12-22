--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/12/04
    Comment     : 刮奖涂层，使用动态透明纹理和UGUI Mask同时擦除底图与文字。
]]
local M = class()
local White = Color.New(1,1,1,1)
local Clear = Color.New(1,1,1,0)
local Forward_Fields = {"scrollRect","scrollView","listViewInput","listViewSwipe"}

function M:ctor(go,text,owner,callback,options)
    options = options or {}
    self.go,self.text,self.owner,self.callback = go,text,owner,callback
    self.rtf = go:GetComponent("RectTransform")
    self.cover = go:GetComponent("Image")
    self.cover_enabled = self.cover.enabled
    self.threshold = options.threshold or 0.6
    self.brush_ratio = options.brushRatio or 0.18
    self.texture_width = options.textureWidth or 256
    self.erased,self.erased_count = {},0
    self.enabled,self.completed = false,false
end

function M:CreateLayer(name,parent)
    local go = csharp.GameObject.New(name,typeof(UnityEngine.RectTransform))
    go.layer = self.go.layer
    local rtf = go:GetComponent("RectTransform")
    rtf:SetParent(parent,false)
    rtf.anchorMin = Vector2.New(0,0)
    rtf.anchorMax = Vector2.New(1,1)
    rtf.sizeDelta = Vector2.New(0,0)
    rtf.anchoredPosition = Vector2.New(0,0)
    return go
end

function M:CreateMask()
    if self.texture then
        return
    end
    local rect = self.rtf.rect
    self.texture_height = math.max(1,math.ceil(self.texture_width * rect.height / rect.width))
    self.texture = UnityEngine.Texture2D.New(self.texture_width,self.texture_height)
    --TextureWrapMode没有直接导出枚举，沿用项目反射桥取得Clamp，避免边缘纹理重复。
    require "tolua.reflection"
    tolua.loadassembly("UnityEngine.CoreModule")
    local enum_type = typeof("UnityEngine.TextureWrapMode")
    local field = tolua.getfield(enum_type,"Clamp")
    self.texture.wrapMode = field:Get(tolua.createinstance(enum_type))
    field:Destroy()
    self.full_pixels = {}
    for idx = 1,self.texture_width * self.texture_height do
        self.full_pixels[idx] = White
    end
    self.texture:SetPixels(self.full_pixels)
    self.texture:Apply(false,false)
    self.sprite = UnityEngine.Sprite.Create(self.texture,
        UnityEngine.Rect.New(0,0,self.texture_width,self.texture_height),Vector2.New(0.5,0.5))
    self.mask_go = self:CreateLayer("ScratchMask",self.rtf)
    local mask_image = self.mask_go:AddComponent(typeof(UnityEngine.UI.Image))
    mask_image.sprite = self.sprite
    --由Mask承接命中，刮掉的透明区域仍可继续拖动，不让手势漏到翻页容器。
    mask_image.raycastTarget = true
    local mask = self.mask_go:AddComponent(typeof(UnityEngine.UI.Mask))
    mask.showMaskGraphic = false
    local coat_go = self:CreateLayer("ScratchCoating",self.mask_go.transform)
    local coating = coat_go:AddComponent(typeof(UnityEngine.UI.Image))
    coating.sprite,coating.color = self.cover.sprite,self.cover.color
    coating.material,coating.type = self.cover.material,self.cover.type
    coating.preserveAspect = self.cover.preserveAspect
    coating.raycastTarget = false
    self.text_parent = self.text.rectTransform.parent
    self.text_sibling = self.text.rectTransform:GetSiblingIndex()
    self.text.rectTransform:SetParent(self.mask_go.transform,false)
    self.cover.enabled = false
end

function M:BindEvents()
    self.event_cmp = csharp.EventHandlerComp.GetOrAdd(self.go)
    self.forward_targets = {}
    for _,key in ipairs(Forward_Fields) do
        self.forward_targets[key] = self.event_cmp[key]
    end
    UITools.AddSelfOnDrag(self,self.go,self.OnDrag,self.OnDrag,self.OnPointerUp)
    self.event_cmp.onPointerDown = function(cmp,event_data)
        self:OnPointerDown(event_data)
    end
    self.event_cmp.onPointerUp = function(cmp,event_data)
        self:OnPointerUp(event_data)
    end
    --页面Init可能先设置启用状态，事件绑定后再应用到遮罩与拖动转发。
    self:SetEnabled(self.enabled)
end

function M:SetEnabled(flag)
    flag = flag and not self.completed
    if self.enabled ~= flag then
        self.pointer_id,self.last_x,self.last_y = nil,nil,nil
    end
    self.enabled = flag
    if not self.event_cmp then
        return
    end
    if flag then
        self.forward_targets.scrollRect = self.forward_targets.scrollRect or
            self.go:GetComponentInParent(typeof(UnityEngine.UI.ScrollRect))
        self:CreateMask()
    end
    --页面激活时原生Awake也会补上转发目标，显示刷新时需重新应用。
    for _,key in ipairs(Forward_Fields) do
        if flag then
            self.event_cmp[key] = nil
        else
            self.event_cmp[key] = self.forward_targets[key]
        end
    end
end

function M:Reset()
    self:SetEnabled(false)
    self.erased,self.erased_count,self.completed = {},0,false
    if self.texture then
        self.texture:SetPixels(self.full_pixels)
        self.texture:Apply(false,false)
    end
end

function M:GetProgress()
    return self.texture and self.erased_count / (self.texture_width * self.texture_height) or 0
end

function M:OnPointerDown(event_data)
    if not self.enabled or event_data.pointerId < -1 or self.pointer_id ~= nil then
        return
    end
    self.pointer_id = event_data.pointerId
    self:OnDrag(event_data)
end

function M:OnPointerUp(event_data)
    if event_data.pointerId == self.pointer_id then
        self:OnDrag(event_data)
        self.pointer_id,self.last_x,self.last_y = nil,nil,nil
    end
end

function M:OnDrag(event_data)
    if not self.enabled or self.pointer_id ~= event_data.pointerId then
        return
    end
    local hit,point = UnityEngine.RectTransformUtility.ScreenPointToLocalPointInRectangle(
        self.rtf,event_data.position,event_data.pressEventCamera,nil)
    if not hit then
        return
    end
    local rect = self.rtf.rect
    local x = (point.x / rect.width + self.rtf.pivot.x) * self.texture_width
    local y = (point.y / rect.height + self.rtf.pivot.y) * self.texture_height
    self:ScratchSegment(self.last_x or x,self.last_y or y,x,y)
    self.last_x,self.last_y = x,y
end

--计算整段笔划与像素的距离，快速拖动时也连续；只上传一次纹理，不按每个采样点Apply。
function M:ScratchSegment(x1,y1,x2,y2)
    if not self.enabled then
        return
    end
    local radius = self.texture_height * self.brush_ratio
    local min_x = math.max(0,math.floor(math.min(x1,x2) - radius))
    local max_x = math.min(self.texture_width - 1,math.ceil(math.max(x1,x2) + radius))
    local min_y = math.max(0,math.floor(math.min(y1,y2) - radius))
    local max_y = math.min(self.texture_height - 1,math.ceil(math.max(y1,y2) + radius))
    local dx,dy = x2 - x1,y2 - y1
    local length = dx * dx + dy * dy
    local changed = false
    for y = min_y,max_y do
        for x = min_x,max_x do
            local idx = y * self.texture_width + x + 1
            if not self.erased[idx] then
                local progress = length > 0 and math.max(0,math.min(1,((x + 0.5 - x1) * dx + (y + 0.5 - y1) * dy) / length)) or 0
                local ox,oy = x + 0.5 - x1 - progress * dx,y + 0.5 - y1 - progress * dy
                if ox * ox + oy * oy <= radius * radius then
                    self.texture:SetPixel(x,y,Clear)
                    self.erased[idx] = true
                    self.erased_count = self.erased_count + 1
                    changed = true
                end
            end
        end
    end
    if changed then
        self.texture:Apply(false,false)
    end
    if self:GetProgress() >= self.threshold then
        self.completed = true
        self:SetEnabled(false)
        self.callback(self.owner)
    end
end

function M:UnBindEvents()
    self:SetEnabled(false)
    local cmp = self.event_cmp
    if not FunctionUtil.IsNil(cmp) then
        cmp.onDrag,cmp.onBeginDrag,cmp.onEndDrag = nil,nil,nil
        cmp.onPointerDown,cmp.onPointerUp = nil,nil
    end
    self.event_cmp,self.forward_targets = nil,nil
end

function M:Destroy()
    self:UnBindEvents()
    if not FunctionUtil.IsNil(self.text.rectTransform) and not FunctionUtil.IsNil(self.text_parent) then
        self.text.rectTransform:SetParent(self.text_parent,false)
        self.text.rectTransform:SetSiblingIndex(self.text_sibling)
    end
    if not FunctionUtil.IsNil(self.cover) then
        self.cover.enabled = self.cover_enabled
    end
    FunctionUtil.destroy(self.mask_go)
    FunctionUtil.destroy(self.sprite)
    FunctionUtil.destroy(self.texture)
    self.mask_go,self.sprite,self.texture,self.full_pixels,self.erased = nil,nil,nil,nil,nil
    self.owner,self.callback = nil,nil
end

return M
