local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local DOTween = csharp.DOTween

--instane:物件
local lightColor = Color.New(1, 1, 1, 1)   
local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1) 

function M:ctor(go,cfg)
    self.go = go
    --基本信息
    self.cfg = cfg
    self.highlight = true
    self.pos       = nil --坐标信息
    self.cur_color = nil
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.isShow = true
    self.rawImg = nil
    self.camera = nil
    self.obj_rt = nil
    self.animator = nil
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder 
    self.rawImg = elemsBinder.rawImage
    self.camera = elemsBinder.camera
    self.animator = elemsBinder.animator
    if self.rawImg then 
        local rtf = self.rawImg:GetComponent("RectTransform")
        --创建rt
        if rtf then
            local rect = rtf.rect
            local width = rect.width
            local height = rect.height
            self.obj_rt = UnityEngine.RenderTexture.New(width, height, 24)
            self.camera.targetTexture = self.obj_rt
            self.rawImg.texture =  self.obj_rt
        end
    end

    if elemsBinder.body then
        local origon = elemsBinder.body.localPosition
        -- elemsBinder.body.localPosition = cache_vec3:Set(origon.x + self.offset.x,origon.y +self.offset.y,0)
    end 
end

function M:IsShow()
    return self.isShow
end

--设置高亮
function M:SetHighLight(highlight)
    self.highlight = highlight
    if self.rawImg then
        if highlight then
            self.rawImg.color = lightColor
        else
            self.rawImg.color = greyColor
        end
    end
end

--移动
function M:MoveTo(pos,time)
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOKill()
    local sacle = go.transform.localScale
    go.transform:DOMove(pos,time):OnComplete(function()
        --移动完成要做什么
    end)
end

--跳到
function M:JumpTo(pos,time)
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOKill()
    go.transform:DOJump(pos,0.5,1,time)
end

--跃到
function M:RushTo(pos,time)
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOKill()
    local orign = go.transform.position
    local offset_pos = cache_vec3:Set(pos.x - orign.x,pos.y - orign.y,pos.z - orign.z)
    local mid_pos = orign + offset_pos * (2/3)
    local act1 = go.transform:DOJump(mid_pos,0.5,1,time*( 2 / 3))
    local act2 = go.transform:DOJump(pos,0.2,1,time*( 1 / 3))
    local seq = DOTween.Sequence()
    seq:SetAutoKill(true)
    seq:Append(act1)
    seq:Append(act2)
end

function M:RunTo(pos,time)
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOKill()
    go.transform:DOMove(pos,time):SetEase(csharp.Ease.OutExpo)
end

--翻转
function M:FlipX(direction)
    local elemsBinder = self.elemsBinder
    if elemsBinder.roleNode == nil then
        return
    end
    local go = elemsBinder.roleNode
    if go == nil then
        return
    end
    local scale = go.transform.localScale
    go.transform.localScale = cache_vec3:Set( direction * scale.x,scale.y,scale.z)
end

--渐入
function M:FadeIn(pos,time)
    local go = self.go
    if go == nil then
        return
    end
    local canvas = self.elemsBinder.canvas
    if canvas == nil then
        return
    end
    if pos then
        go.transform.position = pos
    end
    csharp.Util.DOTweenFloatTo(function(x)
        FunctionUtil.SetCanvasGroupAlpha(canvas,x)
    end,0,1,time)
    self.isShow = true
end

--渐出
function M:FadeOut(time)
    local go = self.go
    if go == nil then
        return
    end
    local canvas = self.elemsBinder.canvas
    if canvas == nil then
        return
    end
    csharp.Util.DOTweenFloatTo(function(x)
        FunctionUtil.SetCanvasGroupAlpha(canvas,x)
    end,1,0,time)
    self.isShow = false
end

--抖动
function M:Shake(count,time)
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOShakePosition(time,10,count,0)
end

function M:Jump(count,time)
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOKill()
    local orign = self.go.transform.position
    go.transform:DOJump(orign,0.25,count,time)
end

function M:PlayAnim(anim_name)
    if self.animator then
        self.animator:Play(anim_name)
        self.animator:Update(0)
    end
end

function M:SetActive(node_name,flag)
    local node = self.elemsBinder[node_name]
    if node then
        node.gameObject:SetActive(flag)
    end
end

function M:Destroy()
    if self.camera then
        self.camera.targetTexture = nil
    end
    if self.rawImg then
        self.rawImg.texture = nil
    end  
    if self.obj_rt then   
        csharp.GameObject.DestroyImmediate(self.obj_rt)
        self.obj_rt = nil
    end
end

return M