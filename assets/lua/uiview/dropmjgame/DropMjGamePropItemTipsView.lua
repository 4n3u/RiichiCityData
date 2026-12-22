local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local XOffset = 200

local OffsetType = {
    None = 0,
    Right = 1,
    Left = 2,
}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DropMjGamePropItemTipsBinder
---@field itemDesEn UnityEngine.UI.Text
---@field itemDes UnityEngine.UI.Text
---@field itemName UnityEngine.UI.Text
---@field itemIcon UnityEngine.UI.Image
---@field itemTips UnityEngine.RectTransform
---@field closeMask UnityEngine.GameObject
---@field bg UnityEngine.GameObject
---@field bg2 UnityEngine.GameObject
---@field bg3 UnityEngine.GameObject
---@field center UnityEngine.RectTransform
function M:OnBindVariable()
    ---@type DropMjGamePropItemTipsBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    local tipsWidth = self.uiElemsBinder.center.rect.width
    local cutoutWidth = 0

    if DeviceConfig.IS_WINDOW_CUTOUT then
        cutoutWidth = DeviceConfig.DISPLAY_CUTOUT_VALUE.x
    end
    self.maxX = (self.uiElemsBinder.closeMask.transform.rect.width - tipsWidth - cutoutWidth) * 0.5
end

function M:OnShow(go, data, yOffset)
    self.uiElemsBinder.animRoot:Update(0)

    self:UpdatePos(go, yOffset)
    self:UpdateView(data)
end

function M:UpdatePos(go, yOffset)
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.itemTips.position = go.transform.position
    local pos = uiElemsBinder.itemTips.anchoredPosition

    local offsetType
    if pos.x > self.maxX then
        pos.x = pos.x - XOffset
        offsetType = OffsetType.Right
    elseif pos.x < -self.maxX then
        pos.x = pos.x + XOffset
        offsetType = OffsetType.Left
    else
        offsetType = OffsetType.None
    end

    uiElemsBinder.bg:SetActive(offsetType == OffsetType.None)
    uiElemsBinder.bg2:SetActive(offsetType == OffsetType.Right)
    uiElemsBinder.bg3:SetActive(offsetType == OffsetType.Left)

    pos.y = pos.y + go.transform.rect.height * 0.5

    if yOffset then
        pos.y = pos.y + yOffset
    end

    uiElemsBinder.itemTips.anchoredPosition = pos
end

function M:UpdateView(data)
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DropMjGame", data.icon)
    uiElemsBinder.itemIcon:SetNativeSize()

    local isEngLan = LocalizationUtil.GetLanguage() == LanguageType.English
    local itemDes = isEngLan and uiElemsBinder.itemDesEn or uiElemsBinder.itemDes
    local clearDes = isEngLan and uiElemsBinder.itemDes or uiElemsBinder.itemDesEn

    uiElemsBinder.itemName.text = data.name
    itemDes.text = data.des
    clearDes.text = ""
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeMask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M