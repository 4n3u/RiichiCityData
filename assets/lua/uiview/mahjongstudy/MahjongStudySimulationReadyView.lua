--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/01 17:27:18
    Comment:    智雀学院创建
]]
local UIViewBase   = require "Modules/UIView/UIViewBase"
local SetItem      = require "UIView/Tournament/SetItem"
local M            = class(UIViewBase)

local UserType = {
    Player = 0, --真实玩家
    CPU    = 1, --机器人
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.room_data            = nil
    self.cur_player           = 4
    self.level                = 1
    self.players              = nil
    self.round                = 0
    self.playersEle           = {}
end

function M:OnShow(room_data)
    self.room_data = room_data
    if room_data == nil then
        self:Close()
        return
    end
    self.round      = room_data.round
    self.level       = room_data.level
    self.cur_player = room_data.playerCount
    self.players = room_data.players
    self:RefreshPlayers()
    self:RefreshRuleDesc()
    self:OnUpdateMatchRole()
    self:OnCMDRefreshCurrency()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    for k,v in ipairs(uiElemsBinder.players) do
        local ele = CommonHelper.GetUIElemBinder(v)
        self.playersEle[k] = ele
        UITools.AddSelfClickHandle(self,ele.changeRoleBtn,self.OnClickChangeRole,k)
        UITools.AddSelfClickHandle(self,ele.rectMaskBtn,self.OnClickUserInfo,k)
        UITools.AddSelfDoubleClickHandle(self, ele.empty, self.OnClickPlayerEmpty,k)
    end
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.settingBtn, self.OnClickSetting)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roomRuleBtn, self.OnClickChangeRule)
    UITools.AddSelfClickHandle(self,uiElemsBinder.roleBtn,self.OnClickRole)
    UITools.AddSelfClickHandle(self,uiElemsBinder.designBtn, self.OnClickDesignBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAdd)
    UITools.AddSelfClickHandle(self, uiElemsBinder.frame, self.OnClickFrame)
    Event.AddSelfListener(self, InternalEvt.ON_TCP_CONNECT_GAME, self.OnTCPConnectGame)
    Event.AddSelfListener(self, NetEvt.practiceCpuUpdate, self.OnPracticeCpuUpdate)
    Event.AddSelfListener(self, NetEvt.practiceRoomAction, self.OnPracticeRoomAction)
    Event.AddSelfListener(self, NetEvt.updateRoleInfo, self.OnUpdateRoleInfo)
    Event.AddSelfListener(self, NetEvt.userHomePage, self.OnUpdateMatchRole)
    Event.AddSelfListener(self, InternalEvt.updateLiveModelSetting,self.OnUpdateLiveModelSetting)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self, NetEvt.cmd_practice_room_change_skin,self.OnCmdPracticeRoomChangeSkin)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnClickClose()
    self.mahjongStudyModel:practiceRoomAction(2)
    self:Close()
end

function M:OnClickSetting()
    UIHelper.ShowView(UIViewDef.GameSet)
end

function M:OnClickChangeRule()
    local arg_data = {
        id = 0,
        count = self.cur_player,
        round = self.round,
        level = self.level,
        
    }
    UIHelper.ShowView(UIViewDef.MahjongStudyCreate,arg_data,true,true,self.room_data.rule)
end

function M:OnClickRole()
    UIHelper.ShowView(UIViewDef.Role)
end

function M:OnClickDesignBtn()
    UIHelper.ShowView(UIViewDef.DecoratDesign,2)
end

function M:OnClickChangeRole(go,k)

    if self.players == nil then
        return
    end
    local player = nil
    for idx,v in pairs(self.players) do
        if v and idx == k then
            player = v
            break
        end
    end
    if player == nil or player.identity ~= UserType.CPU then
        return
    end
    UIHelper.ShowView(UIViewDef.FriendRoomChangeRobot, 0, player,true,player.userID)
end

function M:OnClickUserInfo(go,k)

    if self.players == nil then
        return 
    end
    local player = nil
    for idx,v in pairs(self.players) do
        if v and v.location == k then
            player = v
            break
        end
    end

    if player == nil then
        return 
    end
    if player.identity == UserType.CPU then
        return
    end
    UIHelper.ShowView(UIViewDef.PersonalPopup, player.userID)
end


function M:OnClickPlayerEmpty(go,k)

end

function M:OnTCPConnectGame(state)
    if state == EnumDefine.ServerConnectState.START then
        self:Close()
    end
end

function M:OnPracticeCpuUpdate(data,req_data)
    self.players = data.players
    self.room_data = data
    self:RefreshPlayers()
end

function M:RefreshRuleDesc()
    local uiElemsBinder = self.uiElemsBinder
    local count_set = {
        [4] = i18NStr.MATCHING_VIEW_PLYAER_4,
        [3] = i18NStr.MATCHING_VIEW_PLYAER_3
    }
    local player_count_str = count_set[self.cur_player]
    local diff_level = {
        [1] = i18NStr.ai_study_academy_training_easy,
        [2] = i18NStr.ai_study_academy_training_normal,
        [3] = i18NStr.ai_study_academy_training_hard
    }
    local level_name = diff_level[self.level]
    local roundset = {
        [1] = i18NStr.TOURNAMENT_CREATE_ROUND_2,
        [2] = i18NStr.TOURNAMENT_CREATE_ROUND_1,
        [3] = i18NStr.TOURNAMENT_CREATE_ROUND_3,
    }
    local round_name = roundset[self.round]
    local desc = string.format("%s%s - %s - %s",player_count_str,i18NStr.ai_study_academy_training,level_name,round_name)
    uiElemsBinder.ruleLessTxt.text = desc

    if self.room_data.joinItemNum >= 1 then
        uiElemsBinder.bottomFrame:SetActive(true)
        uiElemsBinder.reduce.text = string.format("-%s",self.room_data.joinItemNum)
    else
        uiElemsBinder.bottomFrame:SetActive(false)
    end
end

function M:OnPracticeRoomAction(data,req_data)
   
    self.room_data = data
end

function M:OnUpdateRoleInfo(data,req_data)
    if not req_data.inGame then
        local mine = self:GetPlayer(self.my_user_id)
        if mine then
            mine.roleId = req_data.roleID
            mine.skinId = req_data.skinID
            mine.model = req_data.model
        end
    end
    self:RefreshPlayers()
    self:OnUpdateMatchRole()  
end

function M:OnUpdateMatchRole()
    local uiElemsBinder = self.uiElemsBinder
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    local isRoleRandom = hallDiyDesignModel:GetMatchRoleIsRandom()
    local curModel = self.playerModel:GetUseModel()
    local curRoleID = self.playerModel:GetCurRoleID()
    local curSkinID = self.playerModel:GetUseSkinID()
    uiElemsBinder.matchHeadImg.sprite = UIHelper.LoadHeadSimple(curRoleID, curSkinID, curModel, self.uiResLoaderCmptCache)
    uiElemsBinder.randomFlag:SetActive(isRoleRandom)
end

function M:OnUpdateLiveModelSetting()
    self:RefreshPlayers()
end

function M:OnCMDRefreshCurrency()
    local uiElemsBinder = self.uiElemsBinder
    local ticketNum = self.bagpackModel:GetItemNum(10501)
    uiElemsBinder.coinText.text = FormatUtil.FormatAmout7(ticketNum)
end

function M:OnCmdPracticeRoomChangeSkin(data)

    if data == nil then
        return
    end
    local player = self:GetPlayer(data.userID)
    if player then
        player.roleId = data.roleId
        player.skinId = data.skinId
        player.model = data.model
    end
    self:RefreshPlayers()
    self:OnUpdateMatchRole()  
end

function M:OnClickOk()
    local cur_count =  self.bagpackModel:GetItemNum(10501)
    local is_enought = cur_count >= self.room_data.joinItemNum 
    if is_enought then
        self.mahjongStudyModel:practiceRoomAction(1)
    else
        UIHelper.ShowView(UIViewDef.AILogPop)
    end
end

function M:OnClickTip()
    self.mahjongStudyModel:PopStudyHelp()
end

function M:OnClickAdd()
    UIHelper.ShowView(UIViewDef.AILogPop)
end

function M:OnClickFrame(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips,  i18NStr["item_des_10501"], pos)
end

function M:RefreshPlayers()

    local uiElemsBinder = self.uiElemsBinder
    local players = self.players
    if players == nil then
        return
    end
    local mine = self:GetPlayer(self.my_user_id)
    
    --2人or3人or4人
    uiElemsBinder.players[1]:SetActive(true)
    uiElemsBinder.players[2]:SetActive(true)
    uiElemsBinder.players[4]:SetActive(self.cur_player >= 4)
    uiElemsBinder.players[3]:SetActive(self.cur_player >= 3)
    uiElemsBinder.space1:SetActive(self.cur_player == 3 or self.cur_player == 2)
    uiElemsBinder.space2:SetActive(self.cur_player == 3)

    for idx = 1,self.cur_player do
        local data = players[idx]
        if data then
            local player = self.playersEle[idx]
            player.nameTxt.text = self:GetPlayerNickName(data)
            UIHelper.SetCommNameTagShow(player.commNameShow,self.uiResLoaderCmptCache,self:GetPlayerNickName(data),data.userTag,EnumDefine.NameTagLayoutType.Mid)
            player.readyTag:SetActive(true)
            player.notReadyTag:SetActive(false)
            player.outBtn.gameObject:SetActive(false)
            player.changeRoleBtn.gameObject:SetActive(data.identity == UserType.CPU)
            player.master:SetActive(data.identity == UserType.Player)
            player.empty:SetActive(false)
            player.notEmpty:SetActive(true)
            player.title.gameObject:SetActive(false)
            player.rankBg.gameObject:SetActive(false)

            if data.titleID ~= nil then
                player.title.gameObject:SetActive(true)
                CommonHelper.LoadTitle(player.title, data.titleID, self.uiResLoaderCmptCache)
            else
                player.title.gameObject:SetActive(false)
            end

            --二麻没有段位信息
            if data.stageLevel ~= nil and self.gameMode ~= EnumDefine.GameModeType.QingYiSeTrial then
                local playerCnt = self.cur_player == 2 and 4 or self.cur_player
                local cur_lv = data.stageLevel[tostring(playerCnt)]
                if cur_lv ~= nil and cur_lv ~= 0 then
                    player.rankBg.gameObject:SetActive(true)
                    UIHelper.LoadRankedIcon(player.rank,cur_lv, playerCnt,self.uiResLoaderCmptCache)
                else
                    player.rankBg.gameObject:SetActive(false)
                end
            else
                player.rankBg.gameObject:SetActive(false)
            end
            if data.identity == UserType.CPU then
                player.title.gameObject:SetActive(false)
                player.rankBg.gameObject:SetActive(false)
            end
            UIHelper.LoadRoleImg(data.roleId, data.skinId,data.model, self.uiResLoaderCmptCache, player.rolePoster,EnumDefine.ShowRolePanel.FriendRoomReady) 
        end
    end
end

function M:GetPlayer(user_id)
    local mine = nil
    for k,v in pairs(self.players or {}) do
        if v and v.userID == user_id then
            mine = v
            break
        end
    end
    return mine
end

function M:GetPlayerNickName(player)
    if player.identity == UserType.CPU then
        --CPU
        return CommonHelper.GetCPUName(player.roleId)
    else
        local name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,player)
        return name
    end
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.ok_Txt.text      = i18NStr.FRIEND_ROOM_START
    uiElemsBinder.title.text       = i18NStr.ai_study_academy_training
    uiElemsBinder.roomRuleTxt.text = i18NStr.FRIEND_ROOM_BTN_CHANGE_RULE
    uiElemsBinder.roleTxt.text     = i18NStr.In_Match_Character
    uiElemsBinder.designTxt.text   = i18NStr.DECORATION_PLAN_BTN

    for k,v in pairs(uiElemsBinder.players) do
        local ele = CommonHelper.GetUIElemBinder(v)
        LocalizationUtil.UpdateUILanguage(ele,self.uiResLoaderCmptCache)
        ele.emptyTxt.text = i18NStr.FRIEND_ROOM_EMPTY
        ele.maskTxt.text = i18NStr.FRIEND_ROOM_SIGN_OWNER
    end
    if self.room_data then
        self:RefreshRuleDesc()
    end
end


return M
