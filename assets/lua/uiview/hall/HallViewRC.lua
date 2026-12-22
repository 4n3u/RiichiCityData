--[[
    大厅右中部分UI
]]
local UIViewBase    = require "Modules/UIView/UIViewBase"
local StarChatEnter = require "UIView/StarChat/StarChatEnter"
local TimerTable    = require "Common/TimerTable"
local M             = class(UIViewBase)

local button_config = {
    rankBtn = {
        click = "OnClickRankBtn",
        name = "HALL_BTN_GACHA",
    },
    friendBtn = {
        click = "OnClickFriendRoom",
        name = "HALL_BTN_WATCH",
    },
    tournamentBtn = {
        click = "OnClickTourNameBtn",
        name = "HALL_BTN_LOG",
    },
    oneRoundFightBtn = {
        click = "OnClickOneRoundFightBtn",
        name = "HALL_BTN_LOG",
    },
    leisureBtn = {
        click = "OnClickLeisureBtn",
    },
    selfBuildBtn = {
        click = "OnClickSelfBuildBtn",
    },
    starChatBtn = {
        click = "OnClickStarChatBtn"
    } 
}

function M:OnInit(go)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.starChatModel = GameModules.ModelMgr:GetModel(EModelType.StarChatModel)
    self.sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    self.guideMode = GameModules.ModelMgr:GetModel(EModelType.Guide)
    local button_binders = {}
    self.startChatEnter = StarChatEnter.new(uiElemsBinder.starChatBtn,self.uiResLoaderCmptCache,self)
    self.button_binders = button_binders
    for key, cfg_item in pairs(button_config) do
        button_binders[key] = CommonHelper.GetUIElemBinder(uiElemsBinder[key])
    end
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    self:RegisterRed(RedEnumDefine.RedName.StarChatEnter,uiElemsBinder.starChatRedPoint)
    self:RegisterRed(RedEnumDefine.RedName.HallLeisureEnter,self.uiElemsBinder.leisureEnterRedPoint)
    self.timerTable = nil
    self.show_idx = 1
end

function M:OnInitChildView()
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    for key, cfg_item in pairs(button_config) do
        if cfg_item.click ~= nil then
            local go = uiElemsBinder[key]
            if go == nil then
                logError("add click button is nil %s", key)
            else
                UITools.AddSelfClickHandle(self, uiElemsBinder[key], self[cfg_item.click])
            end
        end
    end
    Event.AddSelfListener(self,InternalEvt.star_chat_enter_notice,self.OnStarChatEnterNotice)
    Event.AddSelfListener(self, NetEvt.chatRoomEntrance, self.OnChatRoomEntrance)
end

function M:OnShow()

    local uiElemsBinder = self.uiElemsBinder
    self.timerTable = TimerTable.new()
    local login_data = self.sdkModel:GetLoginData()
    if login_data.gameFavorTag == 1 or self.guideMode:GetSelectTw() then
        --台麻     
        uiElemsBinder.name_Anim.enabled = true
        uiElemsBinder.name_Anim:Play("Name_Anim")
        uiElemsBinder.name_AnimTrigger.luaFunc = function(event_idx)
            self.show_idx = event_idx
        end
    else
        uiElemsBinder.name_Anim.enabled = false
        uiElemsBinder.name_Anim:Play("")
    end

end

function M:UpdateStarChatEnter(is_login)
    local b_list = self.starChatModel:GetBirthRoleList()
    local n_list = self.starChatModel:GetNoticeRoleList()
    if #b_list <= 0 and #n_list <= 0 then
        self.starChatModel:chatRoomEntrance()
    else
        self.startChatEnter:Update(is_login)
    end
end

function M:OnClose()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.startChatEnter:Destroy()
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnDestroy()
    self.startChatEnter:Destroy()
end

function M:OnStarChatEnterNotice()
    self.startChatEnter:Update()
end

function M:OnChatRoomEntrance(data)
    self.startChatEnter:Update()
end

function M:OnClickRankBtn()
    CommonHelper.GameFlowLog("homepage3_core_game_ranking_click");
    GameModules.ModelMgr:GetModel(EModelType.Lobby):readStageClassifies()
    --打开匹配界面
    --UIHelper.ShowView(UIViewDef.Matching)
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.HallStage)
end

function M:OnClickFriendRoom()
    CommonHelper.GameFlowLog("homepage2_core_game_friendly_click");
    -- 跳转友人房间
    UIHelper.ShowView(UIViewDef.FriendRoomMain)
end

function M:OnClickOneRoundFightBtn( ... )
    UIHelper.ShowView(UIViewDef.ActivityOneRoundFight)
end

function M:OnClickLeisureBtn()
    self.redTreeModel:TryUpdateTypeRed(RedEnumDefine.RedName.HallLeisureEnter)
    self.redTreeModel:TryClearRedByName(RedEnumDefine.RedName.HallLeisureEnterCheck)
  
    UIHelper.ShowView(UIViewDef.LeisureGames)
    if self.show_idx == 2 then
        CommonHelper.GameFlowLog("homepage2_core_game_casual_click_1")
    else
        CommonHelper.GameFlowLog("homepage2_core_game_casual_click")
    end
end

function M:OnClickSelfBuildBtn()
    CommonHelper.GameFlowLog("homepage3_core_game_custom_click")
    UIHelper.ShowView(UIViewDef.SelfBuildMain)
end

function M:OnClickStarChatBtn()
    CommonHelper.GameFlowLog("homepage3_bottom_starLink_click")
    UIHelper.ShowView(UIViewDef.StarChatMain)
end

function M:OnClickTourNameBtn()
    --tagType, id, skip, limit
    --GameModules.ModelMgr:GetModel(EModelType.Match):readSelfList(EnumDefine.MatchTagType.SelfBuild, nil, 0, 0)
    --UIHelper.ShowView(UIViewDef.Tournament)
    UIHelper.ShowView(UIViewDef.TournamentOffice)
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.HallTournament)
    CommonHelper.GameFlowLog("homepage2_core_game_tournament_click");
    --csharp.FirebaseAnalytics.LogEvent("click", "tournament", 1);
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    local button_binders = self.button_binders
    for key, cfg_item in pairs(button_config) do
        if cfg_item.name ~= nil then
            --button_binders[key].nameTxt.text = i18NStr[cfg_item.name ]
        end
    end

    if self.startChatEnter then
        self.startChatEnter:UpdateLanguage()
    end

end

function M:GetGuideTarget(name)
    return self.uiElemsBinder[name]
end

return M
