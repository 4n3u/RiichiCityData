local CardPoolBase = require "UIView/Draw/CardPoolBase"
local M = class(CardPoolBase)

function M:Init()
    self.isAwaken = false

    self:SetAwaken(self.isAwaken)
end

function M:OnInitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.defaultSwitchBtn, self.OnSwitchBtnClick)
    UITools.AddSelfClickHandle(self, elemsBinder.awakeSwitchBtn, self.OnSwitchBtnClick)
end

function M:OnSwitchBtnClick()
    self:SetAwaken(not self.isAwaken)
    local awaken_switch_animation = self.config.awaken_switch_animation
    if awaken_switch_animation and awaken_switch_animation ~= "" then
        self.elemsBinder.rootAnim:Play(awaken_switch_animation, 0, 0)
    end
end

function M:SetAwaken(isAwaken)
    self.isAwaken = isAwaken
    local elemsBinder = self.elemsBinder
    elemsBinder.defaultRoot:SetActive(not self.isAwaken)
    elemsBinder.awakenRoot:SetActive(self.isAwaken)
end

function M:AimationDone()
    local rootBinder = self.parent.uiElemsBinder
    if rootBinder and rootBinder.drawAnimRoot then
        rootBinder.drawAnimRoot:Play("")
        rootBinder.drawAnimRoot:Play("DrawPanel_vfx_Anima")
    end
end

return M