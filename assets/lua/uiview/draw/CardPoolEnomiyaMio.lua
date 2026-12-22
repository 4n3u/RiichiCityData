local CardPoolBase = require "UIView/Draw/CardPoolBase"
local TimerTable = require "Common/TimerTable"
local M = class(CardPoolBase)

function M:Init()
    self.cur_enomiya_display = 1
    self.roleAudioTable = TimerTable.new()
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
        self:RefreshEmoDisplay()
        GameHelper.PlayPoolDefaultBGM()
    else
        SoundManager.StopAudioByType(SoundType.RoleAuto)
        self.go:SetActive(false)
    end
end


function M:RefreshEmoDisplay()
    local enomiyaBinder = self.elemsBinder
    if enomiyaBinder == nil then
        return
    end

    if self.cur_enomiya_display == 0 then
        enomiyaBinder.rootAnim:Play("EnomiyaMioRoot_Normal_Duck_Into",0,0)
        enomiyaBinder.duckNode:SetActive(true)
        enomiyaBinder.nightNode:SetActive(false)
        enomiyaBinder.night:SetActive(false)
        enomiyaBinder.dusk:SetActive(true)
        enomiyaBinder.wakeTxt.text = i18NStr.DRAW_NEW_ENOMIYA_AWAKENED_DUSK
    else
        enomiyaBinder.rootAnim:Play("EnomiyaMioRoot_Normal_Night_Into",0,0)
        enomiyaBinder.duckNode:SetActive(false)
        enomiyaBinder.nightNode:SetActive(true)
        enomiyaBinder.night:SetActive(true)
        enomiyaBinder.dusk:SetActive(false)
        enomiyaBinder.wakeTxt.text = i18NStr.DRAW_NEW_ENOMIYA_AWAKENED_NIGHT
    end
end

function M:InitEvent()
    self.super.InitEvent(self)
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.switchBtn,self.OnClickEnomiyaSwitch)
end

function M:OnClickEnomiyaSwitch()
    self.cur_enomiya_display = self.cur_enomiya_display == 0 and 1 or 0
    self:UpdateText()
    self:RefreshEmoDisplay()
    self:PlayRoleRadio()
end

function M:PlayRoleRadio()
    if self.roleAudioTable then
        self.roleAudioTable:Clear()
    end

    local skinId,model,audioName,roleId,audioClipDelayTime
    audioClipDelayTime = 0.8
    roleId = 10016
    if self.cur_enomiya_display == EnumDefine.RoleModel.Normal then
        skinId = 1001601
        audioName = 5002
    elseif self.cur_enomiya_display == EnumDefine.RoleModel.Black then
        skinId = 1001602
        audioName = 3003
    end
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    local isNotPlayRoleVideo = self.shopModel:GetIsNotPlayRoleVideo()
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
        rootBinder.drawAnimRoot:Play("EnomiyaMioRoot_Special_Into")
    end
end

function M:Destroy()
    self.super.Destroy(self)
    if self.roleAudioTable ~= nil then
        self.roleAudioTable:Clear()
        self.roleAudioTable = nil
    end
end

function M:UpdateText()
    local elemsBinder = self.elemsBinder
    elemsBinder.duskTxt.text = i18NStr.DRAW_NEW_ENOMIYA_DUSK
    elemsBinder.nightTxt.text = i18NStr.DRAW_NEW_ENOMIYA_NIGHT
    if self.cur_enomiya_display == 0 then
        elemsBinder.wakeTxt.text = i18NStr.DRAW_NEW_ENOMIYA_AWAKENED_DUSK
    else
        elemsBinder.wakeTxt.text = i18NStr.DRAW_NEW_ENOMIYA_AWAKENED_NIGHT
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    self:UpdateText()
end

return M