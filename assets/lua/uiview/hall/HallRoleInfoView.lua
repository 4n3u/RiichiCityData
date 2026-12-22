--[[
    Copyright(c) LanwuGame
    Creator     : liaoguobiao
    Date        : 11/7/2020
    Comment:  角色信息部分
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local HeadInfoView = require "UIView/Common/HeadInfoView"
local M = class(HeadInfoView)


function M:OnInit(viewGo)
    self.position = EnumDefine.HeadPosition.Hall
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    self.user_id = my_user_id
    self.super.OnInit(self, viewGo, true)
    self.isOwnPlayer = true
    self.cur_switch_idx = 0
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.playerModel = playerModel

    local tmpUIElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, tmpUIElemsBinder.switchBtn, self.OnClickSwitchBtn)
    UITools.AddSelfClickHandle(self, tmpUIElemsBinder.commRankIconStar.gameObject, self.OnClickTitle)
    Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.OnHeadRedUpdate)
    local cur_select_player_count = playerModel:GetSelectPlayerCount()
    local is_select_tw = playerModel:GetIsSelectTaiWan()
    if cur_select_player_count == 4 then
        self.cur_switch_idx = 1
    elseif cur_select_player_count == 3 then
        self.cur_switch_idx = 2
    end

    if is_select_tw then
        self.cur_switch_idx = 3
        self.is_select_tw = true
    end
end

function M:OnInitEvent()
    self.super.OnInitEvent(self)
    Event.AddSelfListener(self, InternalEvt.taiwan_rank_setting_update, self.OnTaiwanRankSettingUpdate)
    
end

function M:OnShow()

    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local player_count = playerModel:GetSelectPlayerCount()
    self.player_count = player_count
    local user_data = playerModel:GetHomeUserBaseData(player_count,self.is_select_tw)
    self.super.OnShow(self, user_data, player_count)
    --注册头像红点信息
    self:RegisterRed(RedEnumDefine.RedName.HallHeadEnter,self.uiElemsBinder.headReddot)
end

function M:OnHeadRedUpdate()
    --local isHaveHeadRed = self:IsHaveHeadRed()
    --self.uiElemsBinder.headReddot:SetActive(isHaveHeadRed)
end

--目前头像红点仅限于称号和头像框红点，后续可能拓展
function M:IsHaveHeadRed()
    local isHaveCustomAvatarRed = self.playerModel:IsHaveCustomAvatarRed()
    local isHaveTitleRed = self.playerModel:IsHaveTitleRed()
    local isHaveHeadFrameRed = self.playerModel:IsHaveHeadFrameRed()
    local isHaveNewCaptainRed = self.playerModel:IsHaveNewCaptainRed()
    local checkRed = GameModules.ModelMgr:GetModel(EModelType.RedDotModel):GetRedDotState(EnumDefine.RedPointEnum.PersonalCarte)
    return isHaveTitleRed or isHaveHeadFrameRed or isHaveCustomAvatarRed or isHaveNewCaptainRed or checkRed
end

function M:OnClickRoleInfoBtn(go)
    CommonHelper.GameFlowLog("homepage3_topbar_profile_click");
    UIHelper.ShowView(UIViewDef.PersonalCenter, self.player_count)
end

function M:OnClickSignInBtn()
    CommonHelper.CaptureScreenshot()
end

function M:OnClickSwitchBtn()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.cur_switch_idx = self.cur_switch_idx + 1

    if GameParam.IsOpenTaiWanMatch then
        if self.cur_switch_idx > 3 then
            self.cur_switch_idx = 1
        end
    else
        if self.cur_switch_idx > 2 then
            self.cur_switch_idx = 1
        end
    end

    local cur_player_count = 4
    local is_select_tw = false
    if self.cur_switch_idx == 1 then
        CommonHelper.ShowTips(i18NStr.RANK_SWITCH_3P_TIPS)
    end

    if self.cur_switch_idx == 2 then
        cur_player_count = 3
        CommonHelper.ShowTips(i18NStr.RANK_SWITCH_4P_TIPS)
    end
    if self.cur_switch_idx == 3 then
        is_select_tw = true
        CommonHelper.ShowTips(i18NStr.TAI_MAHJONG_RANK_SWITCH)
    end
    playerModel:SetSelectTaiWan(is_select_tw)
    playerModel:SetSelectPlayerCount(cur_player_count)
    self.player_count = cur_player_count
    self.is_select_tw = is_select_tw
    local user_base_data = playerModel:GetHomeUserBaseData(self.player_count,is_select_tw)
    self:UpdatePlayerCount(cur_player_count, user_base_data,is_select_tw)
    Event.Brocast(InternalEvt.ON_CHANGE_PLAYER_COUNT, cur_player_count,is_select_tw)
    CommonHelper.GameFlowLog("homepage3_topbar_profile_switch_click");
end

function M:OnClickTitle()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local stageLevel = playerModel:GetHomeUserBaseData(self.player_count,self.is_select_tw).stageLevel
    UIHelper.ShowView(UIViewDef.GameStageDesc, 1, stageLevel, self.player_count,self.is_select_tw)
end

function M:OnTaiwanRankSettingUpdate()
    if not GameParam.IsOpenTaiWanMatch then
        if self.cur_switch_idx == 3 then
            self:OnClickSwitchBtn()
        end
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
   
end


return M