--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/21 10:25:14
    Comment: 个人信息中心
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
    
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type PersonalView
    self.personalView = nil
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    
    local prefab = UIViewHelper.LoadView(UISubViewDef.Personal.prefabName)
    if not prefab then
        logError("UIViewBase not load prefab -> %s", UISubViewDef.Personal.prefabNam)
        return
    end

    local personalGo = FunctionUtil.newObject(prefab, uiElemsBinder.personalRoot)
    self.personalView = self:CreateChildView(uiElemsBinder.personalRoot, UISubViewDef.Personal, personalGo)
    --self.personalView:InitPlayerTab(uiElemsBinder.player_tab)
end

function M:OnShow(player_count,change_name,subView,change_sign,jumpTabType)
    --self.timerTable = TimerTable.new()
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.playerModel = playerModel
    local my_user_id = playerModel:GetUserID()

    self.personalView:Show(my_user_id, false, player_count,nil,subView,jumpTabType)

    local uiElemsBinder = self.uiElemsBinder
    --uiElemsBinder.roleImg.sprite = UIHelper.LoadRoleImg(playerModel:GetCurRoleID(), playerModel:GetUseSkinID(), self.uiResLoaderCmptCache)
    --uiElemsBinder.roleImg:SetNativeSize()
    --与角色界面一致
    local guideModel =  GameModules.ModelMgr:GetModel(EModelType.Guide)
    if guideModel:GetIsGuide() and guideModel:GetHideRole() then
        uiElemsBinder.roleImg.gameObject:SetActive(false)
    else
        uiElemsBinder.roleImg.gameObject:SetActive(true)
    end
    UIHelper.LoadRoleImg(playerModel:GetHallRoleID(),  playerModel:GetHallSkinID(),playerModel:GetHallModel(), self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.PersonalCenterNormal)
    local my_user_base_data = playerModel:GetMyUserBaseData()
    if my_user_base_data then
        self.my_user_id = my_user_base_data.userID
        --self.uiElemsBinder.uIdTxt.text = string.format("ID: %s",self.my_user_id)
        self.uiElemsBinder.iDTxt.text = string.format("ID: %s", self.my_user_id)
        self.uiElemsBinder.captainFlagObj:SetActive(my_user_base_data.medal)

        self:RefreshClubInfo(my_user_base_data)
        ---设置名字
        if my_user_base_data.anonymous_name then
            --self.uiElemsBinder.nameTxt.text = tostring(my_user_base_data.anonymous_name)
            UIHelper.SetCommNameTagShow(self.uiElemsBinder.commNameShow,self.uiResLoaderCmptCache,tostring(my_user_base_data.anonymous_name),my_user_base_data.userTag,2)
        else
            --self.uiElemsBinder.nameTxt.text = my_user_base_data.nickname
            UIHelper.SetCommNameTagShow(self.uiElemsBinder.commNameShow,self.uiResLoaderCmptCache,my_user_base_data.nickname,my_user_base_data.userTag,2)
        end
        if change_sign then
            UIHelper.ShowView(UIViewDef.NewCaptainSignature,2,self.my_user_id,playerModel:GetHallRoleID(),playerModel:GetHallSkinID(),playerModel:GetHallModel());
        end
    end
    if change_name then
        UIHelper.ShowView(UIViewDef.ChangeName)
    end
    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewCareerPage2023)
    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewCareerPage)
    uiElemsBinder.characterBtn.gameObject:SetActive(false)
    --uiElemsBinder.tuJianBtn.gameObject:SetActive(false)
    CommonHelper.GameFlowLog("aciton_profile_display")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
--[[    UITools.AddSelfClickHandle(self, uiElemsBinder.characterBtn, self.OnClickCharacter)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tuJianBtn, self.OnClickTuJian)]]
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)

    --UITools.AddSelfClickHandle(self,uiElemsBinder.uidBtn,self.OnClickUid)
    UITools.AddSelfClickHandle(self, uiElemsBinder.iDBg.gameObject, self.OnClickUid)
    Event.AddSelfListener(self, NetEvt.updateRoleInfo, self.OnUpdateRoleInfo)
    UITools.AddSelfButtonClick(self, uiElemsBinder.signatureBtn, self.OnClickSignatureBtn)

    Event.AddSelfListener(self, InternalEvt.on_guide_click_event,self.OnGuideCickEvent)
    Event.AddSelfListener(self, InternalEvt.ON_CHANGE_PLAYERINFO, self.OnChangePlayerInfo)

    Event.AddSelfListener(self, NetEvt.updateSign, self.OnUpdateSignature)
    Event.AddSelfListener(self, NetEvt.userBaseData, self.OnUserBaseData)
end

function M:OnUpdateSignature(success, data, signStr)
    if signStr == nil or signStr == "" then
        self.uiElemsBinder.signatureInputText.text = i18NStr.PERSONAL_RENEWAL_GREETING_CONTENT
    else
        self.uiElemsBinder.signatureInputText.text = signStr
    end
end

function M:OnUserBaseData(data, req_data)
    local my_user_base_data = self.playerModel:GetMyUserBaseData()
    if my_user_base_data then
        self.uiElemsBinder.captainFlagObj:SetActive(my_user_base_data.medal)        
    end
    self:RefreshClubInfo(my_user_base_data)
end

function M:RefreshClubInfo(my_user_base_data)

    local uiElemsBinder = self.uiElemsBinder
    if my_user_base_data == nil then
        return
    end
    if my_user_base_data.clubId and my_user_base_data.clubId > 0 then
        uiElemsBinder.clubBox:SetActive(true)
        uiElemsBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(my_user_base_data.clubBadgeId)
        uiElemsBinder.clubName.text = my_user_base_data.clubName
    else
        uiElemsBinder.clubBox:SetActive(false)
    end

    if my_user_base_data.clubMedalId and my_user_base_data.clubMedalId > 0 then
        uiElemsBinder.clubMedal.gameObject:SetActive(true)
        uiElemsBinder.clubMedal.sprite = self.uiResLoaderCmptCache:LoadClubMedal(my_user_base_data.clubMedalId)
        uiElemsBinder.clubMedalName.text = CommonHelper.GetClubMedalName(my_user_base_data.clubMedalId)
    else
        uiElemsBinder.clubMedal.gameObject:SetActive(false)
    end
    
end


function M:OnClickSignatureBtn()
    UIHelper.ShowView(UIViewDef.ChangeSignature,self.uiElemsBinder.signatureInputText.text)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    --Event.Brocast(InternalEvt.on_guide_notice_event,EnumDefine.NoticeGuideEvent.RoleCenterClose)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

--[[function M:OnClickCharacter()
    UIHelper.ShowView(UIViewDef.Role)
end

function M:OnClickTuJian()
    CommonHelper.ShowTips(i18NStr.PERSONAL_ACHIEVEMENT_TIPS)
end]]

function M:OnClickUid()

    csharp.NativeBridge.CopyTextToClipboard(self.my_user_id)
    CommonHelper.ShowTips(i18NStr.TOURNAMENT_BUILD_COPY_SUCCESS_TIPS)
end

function M:OnChangePlayerInfo(idx)
    self.uiElemsBinder.signatureShow:SetActive(idx==1)
    self.uiElemsBinder.nameShow:SetActive(idx~=1)
end

function M:OnUpdateRoleInfo(data, req_data)
    local uiElemsBinder = self.uiElemsBinder
    local playerModel = self.playerModel
    --uiElemsBinder.roleImg.sprite = UIHelper.LoadRoleImg(playerModel:GetCurRoleID(), playerModel:GetUseSkinID(), self.uiResLoaderCmptCache)
    --uiElemsBinder.roleImg:SetNativeSize()
    UIHelper.LoadRoleImg(playerModel:GetHallRoleID(),  playerModel:GetHallSkinID(),playerModel:GetHallModel(), self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.PersonalCenterNormal)
end

function M:OnGuideCickEvent(event_type)

    if event_type == EnumDefine.GuideEvent.ShowRole then
        self.uiElemsBinder.roleImg.gameObject:SetActive(true)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

--[[    if self.uiElemsBinder.tab_texts then
        self.uiElemsBinder.tab_texts[1].text = i18NStr.MATCHING_VIEW_PLYAER_4
        self.uiElemsBinder.tab_texts[2].text = i18NStr.MATCHING_VIEW_PLYAER_3
    end]]

end

return M
