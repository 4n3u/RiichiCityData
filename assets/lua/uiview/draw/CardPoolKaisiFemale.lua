local CardPoolBase = require "UIView/Draw/CardPoolBase"
local TimerTable = require "Common/TimerTable"
local M = class(CardPoolBase)

function M:Init()
    self.cur_role_display = 1
    self.roleAudioTable = TimerTable.new()
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
end

function M:SetActive(flag)

    if not flag then
        local elemsBinder = self.elemsBinder
        if elemsBinder.rootAnim then
            elemsBinder.rootAnim:Update(7)
        end
    end

    if flag then
        self.go:SetActive(true)
        self:RefreshRoleDisplay()
        GameHelper.PlayPoolDefaultBGM()
    else
        SoundManager.StopAudioByType(SoundType.RoleAuto)
        self.go:SetActive(false)
    end
end

function M:RefreshRoleDisplay()
    local poolBinder = self.elemsBinder
    if poolBinder == nil then
        return
    end
    poolBinder.awakeGo:SetActive(self.cur_role_display == 2)
    poolBinder.specialGo:SetActive(self.cur_role_display == 3)
    for i=1,3 do
        poolBinder["roleState"..i]:SetActive(i == self.cur_role_display)
        poolBinder["stateBtn"..i]:SetActive(i == self.cur_role_display)
    end
    if poolBinder.rootAnim then
        poolBinder.rootAnim:Play("KJFemaleRoot_RoleState"..self.cur_role_display,0,0)
    end
end

function M:InitEvent()
    self.super.InitEvent(self)
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.stateBtn1,function()
        self:OnClickStateBtn(1)
    end)
    UITools.AddSelfClickHandle(self,elemsBinder.stateBtn2,function()
        self:OnClickStateBtn(2)
    end)
    UITools.AddSelfClickHandle(self,elemsBinder.stateBtn3,function()
        self:OnClickStateBtn(3)
    end)
end

function M:OnClickStateBtn(state)
    if state == 1 then
        self.cur_role_display = 2
    elseif state == 2 then
        self.cur_role_display = 3
    elseif state == 3 then
        self.cur_role_display = 1
    end
    self:RefreshRoleDisplay()
    self:PlayRoleRadio()
end


function M:PlayRoleRadio()
    if self.roleAudioTable then
        self.roleAudioTable:Clear()
    end

    local skinId,model,audioName,roleId,audioClipDelayTime
    audioClipDelayTime = 0.8
    roleId = 20014
    if self.cur_role_display == 1 then
        skinId = 0
        audioName = 5003
    elseif self.cur_role_display == 2 then
        skinId = 2001401
        audioName = 5003
    elseif self.cur_role_display == 3 then
        skinId = 2001402
        audioName = 5001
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

function M:AimationDone()
    local rootBinder = self.parent.uiElemsBinder
    if rootBinder and rootBinder.drawAnimRoot then
        rootBinder.drawAnimRoot:Play("")
        rootBinder.drawAnimRoot:Play("KJFemaleRoot_Special")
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
end

return M
