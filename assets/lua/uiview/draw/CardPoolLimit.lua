local CardPoolBase = require "UIView/Draw/CardPoolBase"
local TimerTable = require "Common/TimerTable"
local M = class(CardPoolBase)

function M:Init()
    self.cur_setting_model = 1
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
        self:RefreshAuroraDisplay()
        GameHelper.PlayPoolDefaultBGM()
    else
        SoundManager.StopAudioByType(SoundType.RoleAuto)
        self.go:SetActive(false)
    end
end

function M:RefreshAuroraDisplay()
    local limitBinder = self.elemsBinder
    if limitBinder == nil then
        return
    end
    --根据时间刷新形态
    self.cur_setting_model = self:GetAnniversaryRoleModel()
   --[[ for i=1,3 do
        limitBinder["stateBtn"..i]:SetActive(i == self.cur_setting_model)
        limitBinder.roles[i]:SetActive(i == self.cur_setting_model)
    end
    limitBinder.rootAnim:Play("YuzhuRoot_base"..self.cur_setting_model,0,0)]]
    self:RefreshMultModelPoster(true)
end

function M:InitEvent()
    self.super.InitEvent(self)
    local limitBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,limitBinder.switchModelBtn,self.OnClickSwitchModel)
end

function M:OnClickSwitchModel()
    self.cur_setting_model = self.cur_setting_model == 0 and EnumDefine.RoleModel.Black or 0
    self:RefreshMultModelPoster()
    self:PlayRoleRadio()
end

function M:PlayRoleRadio(isPlayDisplay)
    if self.roleAudioTable then
        self.roleAudioTable:Clear()
    end
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    local skinId,model,audioName,roleId,audioClipDelayTime
    audioClipDelayTime = isPlayDisplay and 0.8 or 0.8 --特殊动画延迟  普通动画延迟
    roleId = 10012
    if self.cur_setting_model == EnumDefine.RoleModel.Normal then
        model = 0
        audioName = 5002
    elseif self.cur_setting_model == EnumDefine.RoleModel.Black then
        model = 1
        audioName = 5003
    end
    local isNotPlayRoleVideo = self.shopModel:GetIsNotPlayRoleVideo()
    if not isNotPlayRoleVideo then
        self.roleAudioTable:Append(function()
            SoundManager.PlayWithRole(roleId,skinId or 0,model or 0, audioName, SoundType.RoleAuto)
        end,audioClipDelayTime,1)
    else
        self.shopModel:SetIsNotPlayRoleVideo(false)
    end
end

function M:RefreshMultModelPoster()
    local limitBinder = self.elemsBinder
    if limitBinder == nil then
        return
    end
    if self.cur_setting_model == EnumDefine.RoleModel.Normal then
        limitBinder.whiteNode:SetActive(true)
        limitBinder.blackNode:SetActive(false)
        limitBinder.black:SetActive(false)
        limitBinder.white:SetActive(true)
        limitBinder.adBlack:SetActive(false)
        limitBinder.adWhite:SetActive(true)
    elseif self.cur_setting_model ==  EnumDefine.RoleModel.Black then
        limitBinder.whiteNode:SetActive(false)
        limitBinder.blackNode:SetActive(true)
        limitBinder.black:SetActive(true)
        limitBinder.white:SetActive(false)
        limitBinder.adBlack:SetActive(true)
        limitBinder.adWhite:SetActive(false)
    end
end

function M:AimationDone()
    local rootBinder = self.parent.uiElemsBinder
    if rootBinder and rootBinder.drawAnimRoot then
        rootBinder.drawAnimRoot:Play("")
        rootBinder.drawAnimRoot:Play("DP_LimitRoot")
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


function M:GetAnniversaryRoleModel()
    local cur_time = os.time()
    local h = tonumber(os.date("%H", cur_time))
    if h >= 6 and h <= 18 then
        return 0
    else
        return 1
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    --local elemsBinder = self.elemsBinder
    --elemsBinder.switchTxt.text = self.cur_yuzhu_display == 1 and i18NStr.DRAW_AWAKENED_PREVIEW or i18NStr.DRAW_DEFAULT_PREVIEW
    --elemsBinder.tipTxt.text = i18NStr.DRAW_LIMIT_ROLE_TIP
end

return M