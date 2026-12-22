local CardPoolBase = require "UIView/Draw/CardPoolBase"
local TimerTable = require "Common/TimerTable"
local M = class(CardPoolBase)

function M:Init()
    self.roleAudioTable = TimerTable.new()
    self.cur_show_type = 1
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
end

function M:SetActive(flag)

    if not flag then
        local elemsBinder = self.elemsBinder
        if elemsBinder.rootAnim then
            elemsBinder.rootAnim:Update(9)
        end
    end

    if flag then
        self.go:SetActive(true)
        self:RefreshDisplay()
        GameHelper.PlayPoolDefaultBGM()
    else
        self.go:SetActive(false)
        SoundManager.StopAudioByType(SoundType.RoleAuto)
    end
end

function M:InitEvent()
    self.super.InitEvent(self)
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.switchBtn1, self.OnClickDRSwitch)
    UITools.AddSelfClickHandle(self, elemsBinder.switchBtn2, self.OnClickDRSwitch)
    UITools.AddSelfClickHandle(self, elemsBinder.switchBtn3, self.OnClickDRSwitch)
end

function M:OnClickDRSwitch()
    self.cur_show_type = self.cur_show_type + 1
    if self.cur_show_type > 3 then
        self.cur_show_type = 1
    end
    self:RefreshDisplay()
    self:PlayRoleRadio()
end

function M:RefreshDisplay()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    self:ShowConentByType()
    elemsBinder.rootAnim:Play("")
    if self.cur_show_type == 1 then
        elemsBinder.rootAnim:Play("ShuangZiRoot_base1")
    elseif self.cur_show_type == 2 then
        elemsBinder.rootAnim:Play("ShuangZiRoot_base2")
    elseif self.cur_show_type == 3 then
        elemsBinder.rootAnim:Play("ShuangZiRoot_base3")
    end
end

function M:PlayRoleRadio()
    if self.roleAudioTable then
        self.roleAudioTable:Clear()
    end

    local skinId,model,audioName,roleId,audioClipDelayTime
    audioClipDelayTime = 0.8
    roleId = 10041
    if self.cur_show_type == 1 then
        skinId = 0
        audioName = 5002
    elseif self.cur_show_type == 2 then
        skinId = 1004101
        audioName = 5003
    elseif self.cur_show_type == 3 then
        skinId = 1004102
        audioName = 5003
    end
    local isNotPlayRoleVideo = self.shopModel:GetIsNotPlayRoleVideo()
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    if not isNotPlayRoleVideo then
        self.roleAudioTable:Append(function()
            SoundManager.StopAudioByType(SoundType.RoleAuto)
            SoundManager.PlayWithRole(roleId,skinId or 0,model or 0, audioName, SoundType.RoleAuto)
        end,audioClipDelayTime,1)
    else
        self.shopModel:SetIsNotPlayRoleVideo(false)
    end
end

function M:ShowConentByType()
    local elemsBinder = self.elemsBinder
    elemsBinder.canvasGroup1:SetActive(self.cur_show_type == 1)
    elemsBinder.canvasGroup2:SetActive(self.cur_show_type == 2)
    elemsBinder.canvasGroup3:SetActive(self.cur_show_type == 3)
end

function M:AimationDone()
    local rootBinder = self.parent.uiElemsBinder
    if rootBinder and rootBinder.drawAnimRoot then
        rootBinder.drawAnimRoot:Play("")
        rootBinder.drawAnimRoot:Play("ShuangZiRoot_Special")
    end
end

function M:Destroy()
    self.super.Destroy(self)
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    if self.roleAudioTable ~= nil then
        self.roleAudioTable:Clear()
        self.roleAudioTable = nil
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local elemsBinder = self.elemsBinder

end

return M