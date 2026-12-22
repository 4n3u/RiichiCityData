--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/21 10:24:49
    Comment: 个人信息弹窗界面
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
--[[local player_tab_colors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(170 / 255, 168 / 255, 1),
}]]

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
    self.uiElemsBinder.signatureText.text = ""
    self.uiElemsBinder.nameTxt.text = ""
    self.uiElemsBinder.id.text = ""
    ---@type PersonalView
    self.personalView = nil
    self.cache_user_base_data = nil
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    local tmpChildViewRootTrans = uiElemsBinder.childViewRootTrans
    
    local prefab = UIViewHelper.LoadView(UISubViewDef.Personal.prefabName)
    if not prefab then
        logError("UIViewBase not load prefab -> %s", UISubViewDef.Personal.prefabNam)
        return
    end
    local personalGo = FunctionUtil.newObject(prefab, uiElemsBinder.personalRoot)
    self.personalView = self:CreateChildView(uiElemsBinder.personalRoot, UISubViewDef.Personal, personalGo)
  
    --self.personalView:InitPlayerTab(uiElemsBinder.player_tab, player_tab_colors)
end

--anonymous_name 匿名名称，不为空则为匿名
function M:OnShow(userID, player_count,anonymous_name,changeUserIds,fromTable,chatState,jumpTabType)
    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewCareerPage)

    local uiElemsBinder = self.uiElemsBinder
    self.changeUserIds = changeUserIds
    self.player_count = (player_count == nil or player_count == 2) and 4 or player_count
    self.isAnonymous = anonymous_name ~= nil
    self.personalView:Show(userID, true, self.player_count,anonymous_name,nil,jumpTabType)
    self.fromTable = fromTable
    self.chatState = chatState
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    if playerModel:GetUserID() == userID then
        local user_base_data = playerModel:GetMyUserBaseData()
        if user_base_data ~= nil then
            self:OnUserBaseData(user_base_data, nil)
        end
    end
    self.cur_user_id = userID
    uiElemsBinder.id.text = string.format("ID: %s", userID)
    --是否开启了主播模式，且不是玩家自己
    local my_user_id = playerModel:GetUserID()
    local live_model_open = self.settingModel:GetLiveModelSettingTakeEffect(EnumDefine.LiveType.PersonalInfo) and self.cur_user_id ~= my_user_id
    uiElemsBinder.iDShow.gameObject:SetActive(anonymous_name == nil and live_model_open == false)

    self:InitChangeRoleBtn()
    local curProceType = GameModules.ProceMgr:GetCurrProceType()
    if curProceType == EProceStateType.ReplayRoom then
        self.uiElemsBinder.enableChatBtn:SetActive(false);
        self.uiElemsBinder.disableChatBtn:SetActive(false);
    else
        if self.fromTable and self.cur_user_id ~= my_user_id then
            self:RefreshChatState();
        else
            self.uiElemsBinder.enableChatBtn:SetActive(false);
            self.uiElemsBinder.disableChatBtn:SetActive(false);
        end
    end

    local isRace = false
    if CommonHelper.IsInGameScene() then
        local enter_room_data = GameModules.ProceMgr:GetCurrProce():GetGame():GetEnterRoomData()
        isRace = enter_room_data and (enter_room_data.options.game_play == EnumDefine.GamePlayType.TaiWanRank or enter_room_data.options.game_play == EnumDefine.GamePlayType.Rank or enter_room_data.options.game_play == EnumDefine.GamePlayType.OneRoundFight or enter_room_data.options.game_play == EnumDefine.GamePlayType.OneRoundFightLobby)
    end
    self.isShowReportBtn = (curProceType == EProceStateType.ReplayRoom or curProceType == EProceStateType.NormalRoom) and isRace and self.cur_user_id ~= my_user_id
    --self.uiElemsBinder.reportBtn:SetActive(isShowReportBtn);
    if self.cur_user_id ~= my_user_id then
        GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.ViewPlayrtInfo);
    end

    if self.isAnonymous or live_model_open then
        self.uiElemsBinder.signatureShow:SetActive(false)
    end
end

function M:RefreshChatState( ... )
     if self.chatState == true then
        self.uiElemsBinder.enableChatBtn:SetActive(false);
        self.uiElemsBinder.disableChatBtn:SetActive(true);
    else
        self.uiElemsBinder.enableChatBtn:SetActive(true);
        self.uiElemsBinder.disableChatBtn:SetActive(false);
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    --个人弹窗点击mask不需要关闭！！
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)
    
    UITools.AddSelfClickHandle(self,uiElemsBinder.addFriendBtn,self.OnClickAddFriend)
    UITools.AddSelfClickHandle(self,uiElemsBinder.enableChatBtn,self.OnClickEnableChat)
    UITools.AddSelfClickHandle(self,uiElemsBinder.disableChatBtn,self.OnClickDisableChat)
    UITools.AddSelfClickHandle(self,uiElemsBinder.reportBtn,self.OnClickReport)
    UITools.AddSelfClickHandle(self, uiElemsBinder.iDBg.gameObject, self.OnClickID)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftBtn, self.OnClickLeftBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightBtn, self.OnClickRightBtn)
    Event.AddSelfListener(self, NetEvt.userBaseData, self.OnUserBaseData)
    Event.AddSelfListener(self, InternalEvt.friendApply, self.OnFriendApply)

    Event.AddSelfListener(self, InternalEvt.ON_CHANGE_PLAYERINFO, self.OnChangePlayerInfo)

    Event.AddSelfListener(self, NetEvt.updateSign, self.OnUpdateSignature)
end

function M:OnClickDisableChat( ... )
    local normal = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    normal:SaveSlienceSet(self.cur_user_id,true)
    self.chatState = false;
    self:RefreshChatState();
    CommonHelper.ShowTips(i18NStr.GAME_MUTE_TOAST1)
    Event.Brocast(InternalEvt.tip_any_where,EnumDefine.TipWhereType.RoomSet)
    self:Close();
end

function M:OnClickEnableChat( ... )
    local normal = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    normal:SaveSlienceSet(self.cur_user_id,false)
    self.chatState = true;
    self:RefreshChatState();
    CommonHelper.ShowTips(i18NStr.GAME_MUTE_TOAST2);
    self:Close();
end

function M:OnClickReport( ... )
    local curProceType = GameModules.ProceMgr:GetCurrProceType()
    local gameModel = GameModules.ModelMgr:GetModel(curProceType==EProceStateType.ReplayRoom and EModelType.Replay or EModelType.NormalGame)
    local roomData = {targetUersId = self.cur_user_id, roomId = gameModel:GetRoomID(), name = self.uiElemsBinder.nameTxt.text}
    local creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
    creditSystemModel:checkReport(roomData)
    self:Close();
end

function M:OnUpdateSignature(_, _, signStr)
    if signStr == nil then
        self.uiElemsBinder.signatureText.text = ""
    else
        self.uiElemsBinder.signatureText.text = signStr
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickAddFriend()

    local friendModel = GameModules.ModelMgr:GetModel(EModelType.Friend) 
    local friendID = self.cur_user_id
    local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.PersonalInfo,self.cache_user_base_data)
    friendModel:friendApply(friendID,nil,show_nick_name)
end

function M:OnUserBaseData(user_base_data, req_data)
    if user_base_data.isBlock then
        --賬號被封不能查看信息
        self:Close()
        CommonHelper.ShowTips(i18NStr.ACCOUNT_BAN_TIPS)
        return
    end
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local my_user_id = playerModel:GetUserID()
    UIHelper.LoadRoleImg(user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.PersonalPopup)
    if user_base_data and user_base_data.isCanApply and user_base_data.userID ~= my_user_id and not self.isAnonymous  then
        self.uiElemsBinder.addFriendBtn:SetActive(true)
    else
        self.uiElemsBinder.addFriendBtn:SetActive(false)
    end

    ---设置个性签名和名字
    if user_base_data.anonymous_name then
        self.uiElemsBinder.nameTxt.text = tostring(user_base_data.anonymous_name)
        UIHelper.SetCommNameTagShow(self.uiElemsBinder.commNameShow,self.uiResLoaderCmptCache,tostring(user_base_data.anonymous_name),user_base_data.userTag)
    else
        self.uiElemsBinder.nameTxt.text = user_base_data.nickname
        UIHelper.SetCommNameTagShow(self.uiElemsBinder.commNameShow,self.uiResLoaderCmptCache,user_base_data.nickname,user_base_data.userTag)
        self.cache_user_base_data = user_base_data
    end
    --信誉系统-队长勋章    
    self.uiElemsBinder.captainFlagObj:SetActive(user_base_data.medal)
    
    --社团信息
    if user_base_data.clubId and user_base_data.clubId > 0 then
        self.uiElemsBinder.clubBox:SetActive(true)
        self.uiElemsBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(user_base_data.clubBadgeId)
        self.uiElemsBinder.clubName.text = user_base_data.clubName
    else
        self.uiElemsBinder.clubBox:SetActive(false)
    end

    if user_base_data.clubMedalId and user_base_data.clubMedalId > 0 then
        self.uiElemsBinder.clubMedal.gameObject:SetActive(true)
        self.uiElemsBinder.clubMedal.sprite = self.uiResLoaderCmptCache:LoadClubMedal(user_base_data.clubMedalId)
        self.uiElemsBinder.clubMedalName.text = CommonHelper.GetClubMedalName(user_base_data.clubMedalId)
    else
        self.uiElemsBinder.clubMedal.gameObject:SetActive(false)
    end

    --举报按钮
    local my_user_base_data = playerModel:GetMyUserBaseData()
    if my_user_base_data.honorOpen and user_base_data.honorOpen then
        self.uiElemsBinder.reportBtn:SetActive(self.isShowReportBtn)     
    else
        self.uiElemsBinder.reportBtn:SetActive(false)
    end
end

function M:OnFriendApply(ret_data,req_data)
    local friend_ID = req_data.friendID
    if self.cur_user_id == friend_ID then
        self.uiElemsBinder.addFriendBtn:SetActive(false)
    end
end

function M:OnChangePlayerInfo(idx)
    if not self.isAnonymous and idx==1 then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local my_user_id = playerModel:GetUserID()
        local live_model_open = self.settingModel:GetLiveModelSettingTakeEffect(EnumDefine.LiveType.PersonalInfo) and self.cur_user_id ~= my_user_id
        self.uiElemsBinder.signatureShow:SetActive(true and (not live_model_open))
    else
        self.uiElemsBinder.signatureShow:SetActive(false)
    end
    self.uiElemsBinder.nameShow:SetActive(idx~=1)
end

function M:OnClickID()
    csharp.NativeBridge.CopyTextToClipboard(self.cur_user_id)
    CommonHelper.ShowTips(i18NStr.TOURNAMENT_BUILD_COPY_SUCCESS_TIPS)
end

function M:OnClickLeftBtn()
    self.cur_user_id = self.changeUserIds[self.curChangeUserIdex - 1]
    self:OnShow(self.cur_user_id,self.player_count,nil,self.changeUserIds)
end

function M:OnClickRightBtn()
    self.cur_user_id = self.changeUserIds[self.curChangeUserIdex + 1]
    self:OnShow(self.cur_user_id,self.player_count,nil,self.changeUserIds)
end

function M:RefershChangeRoleBtn()
    if nil == self.curChangeUserIdex then
        self.uiElemsBinder.leftBtn:SetActive(false)
        self.uiElemsBinder.rightBtn:SetActive(false)
        return
    end
    if self.changeUserIds[self.curChangeUserIdex + 1] then
        self.uiElemsBinder.rightBtn:SetActive(true)
    else
        self.uiElemsBinder.rightBtn:SetActive(false)
    end
    if self.changeUserIds[self.curChangeUserIdex - 1] then
        self.uiElemsBinder.leftBtn:SetActive(true)
    else
        self.uiElemsBinder.leftBtn:SetActive(false)
    end
end

function M:InitChangeRoleBtn()
    if not self.changeUserIds then
        self.uiElemsBinder.leftBtn:SetActive(false)
        self.uiElemsBinder.rightBtn:SetActive(false)
        return
    end
    for index,userID in pairs(self.changeUserIds) do
        if userID == self.cur_user_id then
            self.curChangeUserIdex = index
            break
        end
    end
    self:RefershChangeRoleBtn()
end

function M:UpdateLanguage()
--[[    if self.uiElemsBinder.tab_texts then
        self.uiElemsBinder.tab_texts[1].text = i18NStr.MATCHING_VIEW_PLYAER_4
        self.uiElemsBinder.tab_texts[2].text = i18NStr.MATCHING_VIEW_PLYAER_3
    end]]
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
