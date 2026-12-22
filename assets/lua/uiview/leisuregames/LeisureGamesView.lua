--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local CommLeisureRankShow      = require "UIView/Common/CommLeisureRankShow"
local M = class(UIViewBase)

local game_type_configs =
{
    [EnumDefine.LeisureGameModeType.Bleed] =
    {
        leisureGameModeType = EnumDefine.LeisureGameModeType.Bleed,
        module = UIViewDef.LeisureBleed,
        bg="center_entrance_btn_entrance_8",
        name="activity_3_5anniv_tip_004",
        subName="Casual_Game_Fury_Waves_Subtitle",
        event="",
        lan_sort = {
            [LanguageType.ChineseTraditional] = 2,
        }
    },
    [EnumDefine.LeisureGameModeType.OneRoundFight] =
    {
        leisureGameModeType = EnumDefine.LeisureGameModeType.OneRoundFight,
        module = UIViewDef.ActivityOneRoundFight,
        bg="play_oneFight",
        name="MATCHING_VIEW_ROUND_3",
        subName="Casual_Game_1_Round_Subtitle",
        event="homepage2_core_game_1Round_click",
        lan_sort = {
            [LanguageType.ChineseTraditional] = 4,
        }
    },
    [EnumDefine.LeisureGameModeType.Seventeen] =
    {
        leisureGameModeType = EnumDefine.LeisureGameModeType.Seventeen,
        module = UIViewDef.LeisureSeventeen,
        bg="center_entrance_btn_entrance_7",
        name="Casual_Game_Seventeen_Steps",
        subName="Casual_Game_Seventeen_Steps_Subtitle",
        event=nil,
        lan_sort = {
            [LanguageType.ChineseTraditional] = 3,
        }
    },
    [EnumDefine.LeisureGameModeType.TaiWan] =
    {
        leisureGameModeType = EnumDefine.LeisureGameModeType.TaiWan,
        module = UIViewDef.TaiwanMahjongEnter,
        bg="center_entrance_btn_entrance_6",
        name="TAI_MAHJONG_ENTRANCE_NAME_1",
        subName="TAI_MAHJONG_ENTRANCE_NAME_2",
        event="homepage2_core_game_1Round_click",
        lan_sort = {
            [LanguageType.ChineseTraditional] = 1,
        }
    },
    [EnumDefine.LeisureGameModeType.SelfBuild] =
    {
        leisureGameModeType = EnumDefine.LeisureGameModeType.SelfBuild,
        module = UIViewDef.TournamentOffice,
        bg="play_Tournament",
        name="LOG_VIEW_TAB_NAME_3",
        subName="Casual_Game_Tournament_Subtitle",
        event="homepage2_core_game_tournament_click",
        lan_sort = {
            [LanguageType.ChineseTraditional] = 5,
        }
    },
    [EnumDefine.LeisureGameModeType.LeisureQingYiSeTrial] =
    {
        leisureGameModeType = EnumDefine.LeisureGameModeType.LeisureQingYiSeTrial,
        module = UIViewDef.LeisureQingYiSeTrial,
        bg="center_entrance_btn_entrance_5",
        name="Casual_Game_Chinitsu_Title",
        subName="Casual_Game_Chinitsu_Subtitle",
        event="",
        lan_sort = {
            [LanguageType.ChineseTraditional] = 7,
        },
    },
    --[[[EnumDefine.LeisureGameModeType.DirectiveWar] =
    {
        leisureGameModeType = EnumDefine.LeisureGameModeType.DirectiveWar,
        module = UIViewDef.LeisureDirectiveWar,
        bg="center_entrance_btn_entrance_4",
        name="Casual_Game_Command_Title",
        subName="Casual_Game_Command_Subtitle",
        event="",
        lan_sort = {
            [LanguageType.ChineseTraditional] = 8,
        },
    },]]
    [EnumDefine.LeisureGameModeType.DropMjGame] =
    {
        leisureGameModeType = EnumDefine.LeisureGameModeType.DropMjGame,
        module = UIViewDef.DropMjGameMain,
        bg="play_DropMj",
        name="activity_2_5anniv_title_002",
        subName="Casual_Game_Meldscape_Subtitle",
        event="",
        event="",
        lan_sort = {
            [LanguageType.ChineseTraditional] = 7,
        },
    },
}

local SpecialLanguageType = {
    Other = 1,
    ChineseTraditional = 2,
}

local game_configs = {
    [SpecialLanguageType.Other] = {
        [EnumDefine.LeisureGameType.Collect] = { --收藏玩法的index代表排序
            [1] = EnumDefine.LeisureGameModeType.Bleed,
            [2] = EnumDefine.LeisureGameModeType.OneRoundFight,
            [3] = EnumDefine.LeisureGameModeType.Seventeen,
            [4] = EnumDefine.LeisureGameModeType.TaiWan,
            [5] = EnumDefine.LeisureGameModeType.SelfBuild,
            [6] = EnumDefine.LeisureGameModeType.LeisureQingYiSeTrial,
            [7] = EnumDefine.LeisureGameModeType.DropMjGame,
            --[8] = EnumDefine.LeisureGameModeType.DirectiveWar,
        },
        [EnumDefine.LeisureGameType.Recommend] = {
            [1] = EnumDefine.LeisureGameModeType.Bleed,
            [2] = EnumDefine.LeisureGameModeType.OneRoundFight,
            [3] = EnumDefine.LeisureGameModeType.SelfBuild,
        },
        [EnumDefine.LeisureGameType.Hot] = {
            [1] = EnumDefine.LeisureGameModeType.Bleed,
            [2] = EnumDefine.LeisureGameModeType.OneRoundFight,
            [3] = EnumDefine.LeisureGameModeType.Seventeen,
            [4] = EnumDefine.LeisureGameModeType.TaiWan,
            [5] = EnumDefine.LeisureGameModeType.SelfBuild,
            [6] = EnumDefine.LeisureGameModeType.LeisureQingYiSeTrial,
            --[7] = EnumDefine.LeisureGameModeType.DirectiveWar,
        },
        [EnumDefine.LeisureGameType.Casual] = {
            [1] = EnumDefine.LeisureGameModeType.DropMjGame,
        },
    },
    [SpecialLanguageType.ChineseTraditional] = {
        [EnumDefine.LeisureGameType.Collect] = { --收藏玩法的index代表排序
            [1] = EnumDefine.LeisureGameModeType.TaiWan,
            [2] = EnumDefine.LeisureGameModeType.Bleed,
            [3] = EnumDefine.LeisureGameModeType.OneRoundFight,
            [4] = EnumDefine.LeisureGameModeType.Seventeen,
            [5] = EnumDefine.LeisureGameModeType.SelfBuild,
            [6] = EnumDefine.LeisureGameModeType.LeisureQingYiSeTrial,
            [7] = EnumDefine.LeisureGameModeType.DropMjGame,
            --[8] = EnumDefine.LeisureGameModeType.DirectiveWar,
        },
        [EnumDefine.LeisureGameType.Recommend] = {
            [1] = EnumDefine.LeisureGameModeType.TaiWan,
            [2] = EnumDefine.LeisureGameModeType.Bleed,
            [3] = EnumDefine.LeisureGameModeType.OneRoundFight,
        },
        [EnumDefine.LeisureGameType.Hot] = {
            [1] = EnumDefine.LeisureGameModeType.TaiWan,
            [2] = EnumDefine.LeisureGameModeType.Bleed,
            [3] = EnumDefine.LeisureGameModeType.OneRoundFight,
            [4] = EnumDefine.LeisureGameModeType.Seventeen,
            [5] = EnumDefine.LeisureGameModeType.SelfBuild,
            [6] = EnumDefine.LeisureGameModeType.LeisureQingYiSeTrial,
            --[7] = EnumDefine.LeisureGameModeType.DirectiveWar,
        },
        [EnumDefine.LeisureGameType.Casual] = {
            [1] = EnumDefine.LeisureGameModeType.DropMjGame,
        },
    },
}
function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class LeisureGamesViewBinder
---@field btn_lobby_Obj UnityEngine.GameObject
---@field closeObj UnityEngine.GameObject
---@field skinListView UnityEngine.UI.ListView
function M:OnBindVariable()
    ---@type LeisureGamesViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    self.guideMode = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.game_list_view = SimpleListView.new(self.uiElemsBinder.skinListView, self.uiElemsBinder.entrance, self.OnInitItem, self.OnUpdateItem, self)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.commLeisureRankShow  = CommLeisureRankShow.new(self.uiElemsBinder.commLeisureRankShow,EnumDefine.LeisureModelType.CasualTotal,self,self.uiResLoaderCmptCache)

    self.btnElemsBinders = {}
    for i, v in ipairs(self.uiElemsBinder.gameTypeBtns) do
        self.btnElemsBinders[i] = CommonHelper.GetUIElemBinder(v)
    end
end

function M:OnShow(gameType,isForce)
    self.timerTable = TimerTable.new()
    self.openGameType = gameType
    if isForce then
        self.openGameType = nil;
    end
    self.gameType = gameType or EnumDefine.LeisureGameType.Collect
    CommonHelper.GameFlowLog("aciton_casualgame_display")
    local first_poen_leisure = csharp.CryptoPrefs.GetInt("first_poen_leisure",0)
    if first_poen_leisure == 0 then
        csharp.CryptoPrefs.SetInt("first_poen_leisure",1)
        UIHelper.ShowView(UIViewDef.LeisureGamesGuide)
    end
    self.playAnimator = true
    self.playerModel:userCasualInfo()

    self:RegisterRed(RedEnumDefine.RedName.HallLeisureEnter,self.uiElemsBinder.rewardRedPoint)

    --打开的时候刷新段位数据
    local curBaseData = self.playerModel:GetMyUserBaseData()
    local playerCount = curBaseData.playerCount
    local playerId = self.playerModel:GetUserID()
    self.playerModel:userBaseData(playerId, EnumDefine.GamePlayType.Rank, playerCount)
end

function M:GetCurLanRankCfg()
    local curLanguageType
    local lang_type =  LocalizationUtil.GetLanguage()
    if lang_type == LanguageType.ChineseTraditional then
        curLanguageType = SpecialLanguageType.ChineseTraditional
    else
        curLanguageType = SpecialLanguageType.Other
    end
    local cfgs = game_configs[curLanguageType]
    return cfgs
end

function M:ChangeGameType(gameType)
    for i, v in ipairs(self.btnElemsBinders) do
        v.selected:SetActive(i == gameType)
    end
    local lanCfgs = self:GetCurLanRankCfg()
    local show_list = {}
    local cfgs = lanCfgs[gameType]

    local leisureCollectList = self.playerModel:GetLeisureCollectList()
    local collectSortMap = {}
    for sortIndex,itemGameType in pairs(cfgs) do
        collectSortMap[itemGameType] = sortIndex
    end
    self.collectItemMap = {}
    for index,gameType in pairs(leisureCollectList) do
        self.collectItemMap[gameType] = index
    end

    if gameType == EnumDefine.LeisureGameType.Collect then  --收藏的话拿到后端数据后再根据配置排序后展示
        table.sort(leisureCollectList,function(a, b)
            local a_idx = collectSortMap[a] or 0
            local b_idx = collectSortMap[b] or 0
            return a_idx < b_idx
        end)
        for i,itemGameType in pairs(leisureCollectList) do
            if game_type_configs[itemGameType] then
                table.insert(show_list,game_type_configs[itemGameType])
            end
        end
    else
        --非收藏玩法，配置表里已经排好序和控制好显示，直接显示
        for sortIndex,itemGameType in pairs(cfgs) do
            if game_type_configs[itemGameType] then
                table.insert(show_list,game_type_configs[itemGameType])
            end
        end
    end

    --此处补充，玩法字段台麻，强制加入台麻到第一个
    if gameType == EnumDefine.LeisureGameType.Recommend  then
        local login_data = self.sdkModel:GetLoginData()
        local is_tw_player = login_data.gameFavorTag == 1 or self.guideMode:GetSelectTw()
        if is_tw_player then
            local insert_tw = true
            for k,v in pairs(show_list or {}) do
                if v.leisureGameModeType == EnumDefine.LeisureGameModeType.TaiWan then
                    insert_tw = false
                    break
                end
            end
            if insert_tw then
                table.insert(show_list,1,game_type_configs[EnumDefine.LeisureGameModeType.TaiWan])
            end
        end
    end
    
    self.game_list_view:UpdateListData(show_list)
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickGame, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.collect_btn, self.OnClickCollectBtn, item_info)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.nameTxt.text = i18NStr[data.name]
    elemsBinder.episodeTxt.text = i18NStr[data.subName]
    elemsBinder.btn_entranceImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LeisureGames", data.bg)
    elemsBinder.btn_entranceImg:SetNativeSize()
    if data.leisureGameModeType and data.leisureGameModeType ~= EnumDefine.LeisureGameModeType.LeisureQingYiSeTrial
    and data.leisureGameModeType ~= EnumDefine.LeisureGameModeType.DropMjGame then
        elemsBinder.rankBg:SetActive(true)
        elemsBinder.rankLayout:SetActive(true)
        elemsBinder.ptValue.gameObject:SetActive(true)
        elemsBinder.episodeTxt.gameObject:SetActive(false)
        local leisureLevel = self.playerModel:GetLeisureRankType(data.leisureGameModeType)
        UIHelper.LoadLeisureRankedIcon(elemsBinder.rankIcon,data.leisureGameModeType,leisureLevel,self.uiResLoaderCmptCache)
        local curValue = self.playerModel:GetLeisureRankValue(data.leisureGameModeType)
        elemsBinder.ptValue.text = curValue..i18NStr.SATGE_RANK_PT
    else
        elemsBinder.rankBg:SetActive(false)
        elemsBinder.rankLayout:SetActive(false)
        elemsBinder.ptValue.gameObject:SetActive(false)
        elemsBinder.episodeTxt.gameObject:SetActive(true)
    end

    if self.collectItemMap[data.leisureGameModeType] then
        elemsBinder.collect_select:SetActive(true)
    else
        elemsBinder.collect_select:SetActive(false)
    end
    if self.isIgnore then
        return
    end
    if self.isHide then
        elemsBinder.layout:SetActive(false)
    else
        self.timerTable:Append(function ( ... )
            elemsBinder.layout:SetActive(true)
            elemsBinder.animator:Play("GrandPrixList",0,0)
        end, 0.08*data_idx, 1)
    end
end

function M:OnClickGame(go,item_info)
    local event = item_info.data.event
    if event ~= nil and event ~= "" then
        CommonHelper.GameFlowLog(event)
    end
    UIHelper.ShowView(item_info.data.module)
end

function M:OnClickCollectBtn(go,item_info)
    if self.lockClollect then
        return
    end
    self.lockClollect = true
    local data = item_info.data
    local leisureGameModeType = data.leisureGameModeType
    local isCollect = self.collectItemMap[leisureGameModeType] ~= nil
    self.playerModel:userCasualCollect(leisureGameModeType,not isCollect)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.btn_lobby_Obj, self.OnClickLobby)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.rewardBtn, self.OnClickRewardBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.tipsBtn, self.OnClickTipsBtn)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    Event.AddSelfListener(self, NetEvt.userCasualInfo, self.OnUserCasualInfo)
    Event.AddSelfListener(self, NetEvt.userCasualCollect, self.OnUserCasualCollect)
    Event.AddSelfListener(self, NetEvt.userBaseData, self.OnLeisureRankChange)
    for i, v in ipairs(self.uiElemsBinder.gameTypeBtns) do
        UITools.AddSelfClickHandle(self, v, self.OnGameTypeBtnClick, i)
    end
end

function M:OnLeisureRankChange()
    self.game_list_view:ReloadDatas()
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.LeisureRankRule)
end

function M:OnClickTipsBtn()
    UIHelper.ShowView(UIViewDef.LeisureGamesGuide)
end

function M:OnUserCasualInfo()
    if self.openGameType then
        self.gameType = nil
        --先找收藏列表
        self.leisureCollectList = self.playerModel:GetLeisureCollectList()
        for i,gameType in pairs(self.leisureCollectList or {}) do
            if self.openGameType == gameType then
                self.gameType = EnumDefine.LeisureGameType.Collect
                break
            end
        end
        --收藏列表找不到找配置
        if not self.gameType then
            local lanCfgs = self:GetCurLanRankCfg()
            for tabGameType,cfgs in pairs(lanCfgs) do
                for _,gameType in pairs(cfgs) do
                    if tabGameType ~=  EnumDefine.LeisureGameType.Collect and self.openGameType == gameType then
                        self.gameType = tabGameType
                        break
                    end
                end
                if self.gameType then
                    break
                end
            end
        end
        --还是没找到默认收藏
        self.openGameType = nil
        if self.gameType == nil then
            self.gameType = EnumDefine.LeisureGameType.Collect
        end
        --收藏也没有顺延推荐
        if self.gameType == EnumDefine.LeisureGameType.Collect then
            if self.leisureCollectList == nil or #self.leisureCollectList <= 0 then
                self.gameType = EnumDefine.LeisureGameType.Recommend
            end
        end
    else
        self.leisureCollectList = self.playerModel:GetLeisureCollectList()
        if self.gameType == EnumDefine.LeisureGameType.Collect then
            if self.leisureCollectList == nil or #self.leisureCollectList <= 0 then
                self.gameType = EnumDefine.LeisureGameType.Recommend
            end
        end
    end
    self:ChangeGameType(self.gameType)
end

function M:OnUserCasualCollect(ret_data,req_data)
    if req_data.isCollect then
        CommonHelper.ShowTips(i18NStr.Casual_Game_Add_Success)
    else
        CommonHelper.ShowTips(i18NStr.Casual_Game_Removed_Success)
    end

    self.collectItemMap= {}
    for index,gameplay in pairs(ret_data.collectList or {}) do
        self.collectItemMap[gameplay] = index
    end
    self.lockClollect = false
    self.isIgnore = true
    self.timerTable:Append(function()
        self.isIgnore = nil
    end,0.32,1)
    if self.gameType == EnumDefine.LeisureGameType.Collect then
        self:ChangeGameType(self.gameType)
    else
        self.game_list_view:ReloadDatas()
    end
end

function M:OnClickRewardBtn()
    UIHelper.ShowView(UIViewDef.LeisureTask)
end

function M:OnClickLobby()
    self:Close();
end

function M:OnClickClose()
    self:Close();
end

function M:OnGameTypeBtnClick(go, gameType)
    self.leisureCollectList = self.playerModel:GetLeisureCollectList()
    if gameType == EnumDefine.LeisureGameType.Collect then
        if self.leisureCollectList == nil or #self.leisureCollectList <= 0 then
            CommonHelper.ShowTips(i18NStr.Casual_Game_Error_1)
            return
        end
    end
    self.isHide = true
    self.game_list_view:ReloadDatas()
    self.gameType = gameType
    self.timerTable:Clear()
    self.timerTable:Append(function()
        self.playAnimator = true
        self.isHide = false
        self:ChangeGameType(gameType)
    end,0.02,1)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.lockClollect = false
    if self.commLeisureRankShow then
        self.commLeisureRankShow:Destroy()
        self.commLeisureRankShow = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.playAnimator = nil
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    if self.IsShow and self.game_list_view and self.gameType then
        self:ChangeGameType(self.gameType)
    end
end

return M
