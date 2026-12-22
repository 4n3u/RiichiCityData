--[[
    GuideHighlightMask的lua实现
]]
local GuideHighlightMaskComp = class()

local function WordToCanvasPos(canvas, world)
    local b, position =
        UnityEngine.RectTransformUtility.ScreenPointToLocalPointInRectangle(
        canvas.transform,
        world,
        canvas:GetComponent("Camera"),
        nil
    )
    return position
end

function GuideHighlightMaskComp:ctor()
    self.wSpead = 0.15
    self.hSpead = 0.15

    self.centerV2 = Vector2.zero
    self.yVelocity = 0
end

function GuideHighlightMaskComp:SquareExecute(mask, area, canv)
    self.mask = mask
    local maskRect = mask:GetComponent("RectTransform")
    local wMask = maskRect.rect.width
    local hMask = maskRect.rect.height
    local areaRect = area:GetComponent("RectTransform")
    local wArea = areaRect.rect.width
    local hArea = areaRect.rect.height

    if (((wMask - wArea) / wMask) > ((hMask - hArea) / hMask)) then
        self.wSpead = self.wSpead * ((wMask - wArea) / (hMask - hArea))
    else
        self.hSpead = self.hSpead * ((hMask - hArea) / (wMask - wArea))
    end
    self.target = area:GetComponent("Image")
    self.canvas = canv:GetComponent("Canvas")
    if self.canvas == nil then
        logError("GuideHighlightMaskComp self.canvas is nil ")
    end
    self.widthValue = wArea
    self.heightValue = hArea
    self:ShowSquareGuide()
end

function GuideHighlightMaskComp:ShowSquareGuide()
    if (FunctionUtil.IsNil(self.canvas)) then
        self.canvas = csharp.GameObject.Find("Canvas"):GetComponent("Canvas")
    end

    local corners = self.target.rectTransform:GetWorldCorners()
    if self.widthValue == 0 then
        self.widthValue = 1500
    end
    if self.heightValue == 0 then
        self.heightValue = 200
    end

    local x = corners[0].x + ((corners[3].x - corners[0].x) / 2)
    local y = corners[0].y + ((corners[1].y - corners[0].y) / 2)

    local v2 = Vector2(self.centerV2.x + x, self.centerV2.y + y)
    local b, position =
        UnityEngine.RectTransformUtility.ScreenPointToLocalPointInRectangle(
        self.canvas.transform,
        v2,
        self.canvas:GetComponent("Camera"),
        nil
    )
    local center = Vector4(position.x, position.y, 0, 0)
    self.material = self.mask.transform:GetComponent("Image").material
    self.material:SetVector("_Center", center)

    corners = self.canvas.transform:GetWorldCorners()
    self.curWidth = 0
    self.curHeight = 0
    for i = 0, corners.Length - 1 do
        self.curWidth = math.max(Vector2.Distance(WordToCanvasPos(self.canvas, corners[i]), center), self.curWidth)
        self.curHeight = math.max(Vector2.Distance(WordToCanvasPos(self.canvas, corners[i]), center), self.curHeight)
    end
    self.material:SetFloat("_Width", self.curWidth)
    self.material:SetFloat("_Height", self.curHeight)
    --gameObject.SetActive(true);
    UpdateBeat:Add(self.Update, self)
end

function GuideHighlightMaskComp:Update()
    local widValue = Mathf.SmoothDamp(self.curWidth, self.widthValue, self.yVelocity, 0.1)
    local heiValue = Mathf.SmoothDamp(self.curHeight, self.heightValue, self.yVelocity, 0.1)
    if (not Mathf.Approximately(widValue, self.curWidth)) then
        self.curWidth = widValue
        self.material:SetFloat("_Width", self.curWidth)
    end
    if (not Mathf.Approximately(heiValue, self.curHeight)) then
        self.curHeight = heiValue
        self.material:SetFloat("_Height", self.curHeight)
    end
end

function GuideHighlightMaskComp:Destroy()
    UpdateBeat:Remove(self.Update, self)
end

return GuideHighlightMaskComp
