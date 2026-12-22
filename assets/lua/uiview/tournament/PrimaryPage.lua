local PageBase = require "UIView/Tournament/PageBase"
local SetItem = require "UIView/Tournament/SetItem"
local M = class(PageBase)

--默认值
local primary_set_4 = {
    GameMode         = EnumDefine.GameModeType.Normal,
    playerCount      = 4,
    round            = 2,
    operFixedTime    = 5,
    operVarTime      = 20,
    RankType         = 1,
    ContinuousX      = 1,
    limitRoomSize    = 0,
    isTimeLimit      = false,
    limitTime        = 60,
    timeLimitType    = 1,
    isOpenFace       = true,
    isConvenientTips = true,
    isHandFondle     = true,
    type             = 4,
    fromClient       = true,
    IsNotEffect      = false,
    IsDeclareNotTing = false,
    IsGameLogo       = false,
    IsGameIcon       = false,
}

local primary_set_3 = {
    GameMode         = EnumDefine.GameModeType.Normal,
    playerCount      = 3,
    round            = 2,
    operFixedTime    = 5,
    operVarTime      = 20,
    RankType         = 1,
    ContinuousX      = 1,
    limitRoomSize    = 0,
    isTimeLimit      = false,
    limitTime        = 60,
    timeLimitType    = 1,
    isOpenFace       = true,
    isConvenientTips = true,
    isHandFondle     = true,
    type             = 4,
    fromClient       = true,
    IsNotEffect      = false,
    IsDeclareNotTing = false,
    BottomScore      = 1000,
    TaiScore         = 500,
    IsGameLogo       = false,
    IsGameIcon       = false,
}


local primary_set_2 = {

    GameMode         = EnumDefine.GameModeType.QingYiSeTrial,
    playerCount      = 2,
    round            = 2,
    operFixedTime    = 300,
    operVarTime      = 0,
    RankType         = 1,
    ContinuousX      = 1,
    limitRoomSize    = 0,
    isTimeLimit      = false,
    limitTime        = 60,
    timeLimitType    = 1,
    isOpenFace       = true,
    isConvenientTips = true,
    isHandFondle     = true,
    type             = 5,
    CardType         = 1,
    fromClient       = true,
    initialPoints    = 150000,
    IsAutoLi         = true,
    IsNotEffect      = false,
    IsNotKeepDealer  = false,
    IsDeclareNotTing = false,
    ThreeZiMoType    = 1,
    BottomScore      = 1000,
    TaiScore         = 500,
    IsGameLogo       = false,
    IsGameIcon       = false,
}


local primary_set_tw = {

    GameMode         = EnumDefine.GameModeType.TaiWan,
    playerCount      = 4,
    round            = 1,
    operFixedTime    = 10,
    operVarTime      = 0,
    RankType         = 1,
    ContinuousX      = 1,
    limitRoomSize    = 0,
    isTimeLimit      = false,
    limitTime        = 60,
    timeLimitType    = 1,
    isOpenFace       = true,
    isConvenientTips = true,
    isHandFondle     = true,
    type             = 4,
    fromClient       = true,
    IsNotEffect      = false,
    IsDeclareNotTing = false,
    initialPoints    = 0,
    BottomScore      = 1000,
    TaiScore         = 500,
    IsGameLogo       = false,
    IsGameIcon       = false,
}


local think_2  = {{operFixedTime = 3,operVarTime = 5},{operFixedTime = 5,operVarTime = 10},{operFixedTime = 5,operVarTime = 20},{operFixedTime = 60,operVarTime = 0},{operFixedTime = 300,operVarTime = 0}}
local think_4  = {{operFixedTime = 3,operVarTime = 5},{operFixedTime = 5,operVarTime = 10},{operFixedTime = 5,operVarTime = 20},{operFixedTime = 30,operVarTime = 0},{operFixedTime = 60,operVarTime = 0}}
local think_tw = {{operFixedTime = 5,operVarTime = 0},{operFixedTime = 10,operVarTime = 0},{operFixedTime = 20,operVarTime = 0},{operFixedTime = 30,operVarTime = 0},{operFixedTime = 60,operVarTime = 0},{operFixedTime = 60,operVarTime = 0}}


function M:Init()
    --模式设置
    self.mode_set = nil
    --人数设置
    self.count_set = nil
    --局数设置
    self.round_set = nil
    --长考时间设置
    self.think_set = nil
    --排名统计设置
    self.rank_set = nil
    --对局场数设置
    self.game_num_set = nil
    --对局时间设置
    self.game_time_set = nil
    --宣告听牌设置
    self.xuan_ting_set = nil
    --表情设置
    self.chat_set = nil
    --便捷提示设置
    self.tip_set = nil
    --手模切设置
    self.moqie_set = nil
    --麻将牌设置
    self.card_set = nil
    --演出效果
    self.display_set = nil
    --游戏logo
    self.logo_set = nil
    --游戏标识
    self.tag_set = nil

    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    --模式设置
    self.mode_set = SetItem.new(elemsBinder.modeSet,self)
    self.mode_set:SetName(i18NStr.FRIEND_ROOM_CREATE_MODE)
    self.mode_set:SetTabValDef({EnumDefine.GameModeType.Normal,EnumDefine.GameModeType.QingYiSeTrial,EnumDefine.GameModeType.TaiWan})
    self.mode_set:SetTabNames({i18NStr.FRIEND_ROOM_CREATE_MODE_REGULAR,i18NStr.FRIEND_ROOM_CREATE_CHINITSU,i18NStr.PLAY_NAME_7})
    self.mode_set:BindTabChangeCall(function (idx,elemsBinder)
        if idx == 2 then
            self:SetModeDef(EnumDefine.GameModeType.QingYiSeTrial)
            self:SetPlayerCount(2)
            self.round_set:SetActive(false)
            self.card_set:SetActive(true)
            self.count_set:SetTabActive(1,false)
            self.count_set:SetTabActive(2,false)
            self.count_set:SetTabActive(3,true)
            self.think_set:SetTabValDef(think_2)
            self.think_set:SetTabActive(6,false)
            self.think_set:SetTabNames({"3+5"..i18NStr.COMMON_NAME_SECOND,"5+10"..i18NStr.COMMON_NAME_SECOND,"5+20"..i18NStr.COMMON_NAME_SECOND,"60+0"..i18NStr.COMMON_NAME_SECOND,"300+0"..i18NStr.COMMON_NAME_SECOND})
            self.parent.advancedPage:RefreshDisplayByPlayerCount(2)
            self.rank_set:SetTabActive(3,false)
            self.rank_set:SetTabActive(4,false)
        
            self.count_set:SetSelectTabByVal(2,true)
            self.xuan_ting_set:SetActive(false)
            self.tip_set:SetActive(false)
     
        elseif idx == 3 then
            --16张
            self:SetModeDef(EnumDefine.GameModeType.TaiWan)
            self:SetPlayerCount(4)
            self.count_set:SetTabActive(1,true)
            self.count_set:SetTabActive(2,false)
            self.count_set:SetTabActive(3,false)
            self.think_set:SetTabValDef(think_tw)
            self.think_set:SetTabActive(6,true)
            self.think_set:SetTabNames({"5"..i18NStr.COMMON_NAME_SECOND,"10"..i18NStr.COMMON_NAME_SECOND,"20"..i18NStr.COMMON_NAME_SECOND,"30"..i18NStr.COMMON_NAME_SECOND,"60"..i18NStr.COMMON_NAME_SECOND,"300"..i18NStr.COMMON_NAME_SECOND})
            self.round_set:SetTabActive(1,true)
            self.round_set:SetTabActive(2,false)
            self.round_set:SetTabActive(3,true)
            self.round_set:SetTabNames({""})
            self.round_set:SetTabNames({i18NStr.TAI_MAHJONG_CREATE_ROUND_2,i18NStr.TAI_MAHJONG_CREATE_ROUND_2,i18NStr.TAI_MAHJONG_CREATE_ROUND_1})
            self.xuan_ting_set:SetActive(false)
            self.count_set:SetSelectTabByVal(4,true)
            self.rank_set:SetTabActive(3,true)
            self.rank_set:SetTabActive(4,false)
            self.parent.advancedPage:RefreshDisplayByPlayerCount(4)
        else
            self:SetModeDef(EnumDefine.GameModeType.Normal)
            self.tip_set:SetActive(true)
            self.round_set:SetActive(true)
            self.round_set:SetTabActive(1,true)
            self.round_set:SetTabActive(2,true)
            self.round_set:SetTabActive(3,true)
            self.round_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_ROUND_2,i18NStr.TOURNAMENT_CREATE_ROUND_1,i18NStr.TOURNAMENT_CREATE_ROUND_3})

            self.card_set:SetActive(false)
            self.xuan_ting_set:SetActive(true)
            self.count_set:SetTabActive(1,true)
            self.count_set:SetTabActive(2,true)
            self.count_set:SetTabActive(3,false)
            self.count_set:SetSelectTabByVal(4,true)
            self.think_set:SetTabValDef(think_4)
            self.think_set:SetTabActive(6,false)
            self.think_set:SetTabNames({"3+5"..i18NStr.COMMON_NAME_SECOND,"5+10"..i18NStr.COMMON_NAME_SECOND,"5+20"..i18NStr.COMMON_NAME_SECOND,"30+0"..i18NStr.COMMON_NAME_SECOND,"60+0"..i18NStr.COMMON_NAME_SECOND})
            local is_open_zhuyi = self.parent.advancedPage:GetOpenZhuYi()
            if is_open_zhuyi then
                self.rank_set:SetTabActive(4,true)
            else
                self.rank_set:SetTabActive(4,false)
            end
            self.rank_set:SetTabActive(3,true)
            self:SetPlayerCount(4)
            self.parent.advancedPage:RefreshDisplayByPlayerCount(4)
        end
    end)

    --人数设置
    self.count_set = SetItem.new(elemsBinder.countSet,self)
    self.count_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME11)
    self.count_set:SetTabValDef({4,3,2})
    self.count_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_4,i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_3,i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_2})
    self.count_set:BindTabChangeCall(function (idx,elemsBinder)

        local val = self.count_set:GetSelectTabVal()
        self.parent.advancedPage:RefreshDisplayByPlayerCount(val)
        if val == 2 then
            self.card_set:SetActive(true)
        else
            self.card_set:SetActive(false)
        end

        local rule = self.parent.enter_rules
        if rule == nil or rule.playerCount ~= val then
            rule = self.matchModel:GetCatchRule(val,self.cur_mode)
            if rule == nil then
                rule = self:GetDefault(val,self.cur_mode)
                self:SetSettings(rule)
                if val == 2 then
                    self.parent.advancedPage:SetSettings(rule)
                elseif self.cur_mode == EnumDefine.GameModeType.TaiWan then
                    self.parent.advancedPage:SetSettings(rule) 
                else
                    self.parent.advancedPage:SetSelectPlay(rule)
                end
                --模
            else
                --具体规则
                self:SetSettings(rule)
                self.parent.advancedPage:SetSettings(rule)
            end
        else
            if rule.playerCount ~= val or rule.GameMode ~= self.cur_mode then
                rule = self.matchModel:GetCatchRule(val,self.cur_mode)
                if rule == nil then
                    rule = self:GetDefault(val,self.cur_mode)
                end
                log("the  rule is %s",TableUtil.ToString(rule))
            end

            if rule.playerCount == 2 then
                rule.GameMode = 1
            end  
            self:SetSettings(rule)
            self.parent.advancedPage:SetSettings(rule)
        end
    end)

    --局数设置
    self.round_set = SetItem.new(elemsBinder.juSet,self)
    self.round_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME12)
    self.round_set:SetTabValDef({1,2,3})
    self.round_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_ROUND_2,i18NStr.TOURNAMENT_CREATE_ROUND_1,i18NStr.TOURNAMENT_CREATE_ROUND_3})
    --长考时间设置
    self.think_set = SetItem.new(elemsBinder.thingSet,self)
    self.think_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME13)
    self.think_set:SetTabValDef({{operFixedTime = 3,operVarTime = 5},{operFixedTime = 5,operVarTime = 10},{operFixedTime = 5,operVarTime = 20},{operFixedTime = 30,operVarTime = 0},{operFixedTime = 60,operVarTime = 0}})
    self.think_set:SetTabNames({"3+5"..i18NStr.COMMON_NAME_SECOND,"5+10"..i18NStr.COMMON_NAME_SECOND,"5+20"..i18NStr.COMMON_NAME_SECOND,"30+0"..i18NStr.COMMON_NAME_SECOND,"60+0"..i18NStr.COMMON_NAME_SECOND})

    --麻将牌设置
    self.card_set = SetItem.new(elemsBinder.cardSet,self)
    self.card_set:SetName(i18NStr.FRIEND_ROOM_CREATE_CHINITSU_1)
    self.card_set:SetTabValDef({1,2,3})
    self.card_set:SetTabNames({i18NStr.GUIDE_MJ_WANZI,i18NStr.GUIDE_MJ_SUOZI,i18NStr.GUIDE_MJ_TONGZI})

    --排名统计设置
    self.rank_set = SetItem.new(elemsBinder.rankSet,self)
    self.rank_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME20)
    self.rank_set:SetTabValDef({1,2,3,4})
    self.rank_set:SetTabNames({i18NStr.TOURNAMENT_RANK_EDIT_1,i18NStr.TOURNAMENT_RANK_EDIT_2,i18NStr.TOURNAMENT_RANK_EDIT_3,i18NStr.TOURNAMENT_RANK_EDIT_4})
    self.rank_set:SetInputTip("1-10")
    self.rank_set:BindTabChangeCall(function(idx,elemsBinder)

        if idx == 3 then
            elemsBinder.node:SetActive(true)
        else
            elemsBinder.node:SetActive(false)
        end
        self:RefreshLayout()
    end)

    self.rank_set:BindCustomInputChangeCall(function(val)
        if val < 1 then
            self.rank_set:SetCustomNum(1)
        end
        if val > 10 then
            self.rank_set:SetCustomNum(10)
        end
    end)

    --对局场数设置
    self.game_num_set = SetItem.new(elemsBinder.changNumSet,self)
    self.game_num_set:SetName(i18NStr.TOURNAMENT_CREATE_ROOMZIE_NAME)
    self.game_num_set:SetInputTip(i18NStr.TOURNAMENT_CREATE_ROOMSIZE_TIPS)
    self.game_num_set:BindToggleChangeCall(function (is_select,elemsBinder)
        if is_select then
            elemsBinder.input.gameObject:SetActive(true)
        else
            elemsBinder.input.gameObject:SetActive(false)
        end
        self:RefreshLayout()
    end)
    self.game_num_set:BindUnFouceChangeCall(function (val)
        if val <= 1 then
            self.game_num_set:SetInputVal(1)
        end
        if val > 1000 then 
            self.game_num_set:SetInputVal(1000)
        end
    end)

    --宣告不听设置
    self.xuan_ting_set = SetItem.new(elemsBinder.xuanTingSet,self)
    self.xuan_ting_set:SetName(i18NStr.TENPPAI_DECLARE_BUTTON)
    self.xuan_ting_set:SetTip(i18NStr.TENPPAI_DECLARE_TIP)
    local lantype = LocalizationUtil.GetLanguage() 
    if lantype == LanguageType.English then
        self.xuan_ting_set:SetNameFontSize(30)
    end

    --对局时间设置
    self.game_time_set = SetItem.new(elemsBinder.changTimeSet,self)
    self.game_time_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME16)
    self.game_time_set:SetTabValDef({1,2})
    self.game_time_set:SetTabNames({i18NStr.TOURNAMENT_TIME_LIMIT_END_TYPE_1,i18NStr.TOURNAMENT_TIME_LIMIT_END_TYPE_2})
    self.game_time_set:SetInputTip(i18NStr.TOURNAMENT_TIME_LIMIT_TIPS)
    self.game_time_set:BindToggleChangeCall(function (is_select,elemsBinder)
        if is_select then
            elemsBinder.node:SetActive(true)
            elemsBinder.tabNode:SetActive(true)
        else
            elemsBinder.node:SetActive(false)
            elemsBinder.tabNode:SetActive(false)
        end
        self:RefreshLayout()
    end)
    self.game_time_set:BindCustomInputChangeCall(function (val)
        if val < 5 then
            self.game_time_set:SetCustomNum(5)
        end
        if val > 100 then
            self.game_time_set:SetCustomNum(100)
        end
    end)

    --表情设置
    self.chat_set = SetItem.new(elemsBinder.chatSet,self)
    self.chat_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME8)

    --便捷提示设置
    self.tip_set = SetItem.new(elemsBinder.tipSet,self)
    self.tip_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME14)
    
    --手模切设置
    self.moqie_set = SetItem.new(elemsBinder.moQieSet,self)
    self.moqie_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME17)

    --演出效果
    self.display_set = SetItem.new(elemsBinder.displaySet,self)
    self.display_set:SetName(i18NStr.FRIEND_ROOM_CREATE_13)

    --游戏logo
    self.logo_set = SetItem.new(elemsBinder.logoSet,self)
    self.logo_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME21)
    self.logo_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_27_TIPS)

    --游戏标识
    self.tag_set = SetItem.new(elemsBinder.tagSet,self)
    self.tag_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME22)
    self.tag_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_28_TIPS)

    if lantype == LanguageType.English then
        self.logo_set:SetNameFontSize(26)
        self.tag_set:SetNameFontSize(19)
    end

    
    if lantype == LanguageType.Japanese then
        self.logo_set:SetNameFontSize(30)
        self.tag_set:SetNameFontSize(28)
    end
end

function M:GetSettings(data)

    local mode = self.mode_set:GetSelectTabVal()
    local count = self.count_set:GetSelectTabVal()
    local round = self.round_set:GetSelectTabVal()
    local think = self.think_set:GetSelectTabVal()

    local tip = self.tip_set:GetToggleOn()
    local chat = self.chat_set:GetToggleOn()
    local moqie = self.moqie_set:GetToggleOn()
    local card_set = self.card_set:GetSelectTabVal()
    local game_num_toggle = self.game_num_set:GetToggleOn()
    local game_num = self.game_num_set:GetInputNumVal()
    local limit_time_toggle = self.game_time_set:GetToggleOn()
    local limit_time = self.game_time_set:GetCustomNum()
    local limit_time_type = self.game_time_set:GetSelectTabVal()
    local rank_set = self.rank_set:GetSelectTabVal()
    local continuousX = self.rank_set:GetCustomNum()
    local display_set = self.display_set:GetToggleOn()
    local xuan_bu_gao_ting_set = self.xuan_ting_set:GetToggleOn()
    local logo_set = self.logo_set:GetToggleOn()
    local tag_set = self.tag_set:GetToggleOn()

    --模式
    data.GameMode = mode
    --人数
    data.playerCount = count
    --局数
    data.round = round
    --长考时间
    data.operFixedTime = think.operFixedTime
    data.operVarTime = think.operVarTime

    --对局场数限制
    if game_num_toggle then
        data.limitRoomSize = game_num
    else
        data.limitRoomSize = 0
    end

    --时间限制
    data.isTimeLimit = limit_time_toggle
    data.limitTime = limit_time
    data.timeLimitType = limit_time_type

    --宣告不听牌设置
    data.IsDeclareNotTing = xuan_bu_gao_ting_set

    --排行设置
    data.RankType = rank_set
    data.ContinuousX = continuousX

    --快捷语
    data.isOpenFace = chat

    --便捷提示
    data.isConvenientTips = tip

    --手模切提示
    data.isHandFondle = moqie

    if self.cur_player_count == 2 then
        --麻将牌设置
        data.CardType = card_set 
        data.isConvenientTips = nil
    end

    --演出设置
    data.IsNotEffect = not display_set

    --游戏logo
    data.IsGameLogo = logo_set

    --游戏标识
    data.IsGameIcon = tag_set

    return true
end

function M:SetPlayerCountRule(data)
    --执行设置
    self.count_set:SetSelectTabByVal(data.playerCount,true)
    self:SetPlayerCount(data.playerCount)
    self.parent.advancedPage:SetPlayerCount(data.playerCount)
end

function M:SetModeRule(data)
    self.mode_set:SetSelectTabByVal(data.GameMode,true)
end

function M:SetSettings(data)

    self.mode_set:SetSelectTabByVal(data.GameMode,false)
    self.count_set:SetSelectTabByVal(data.playerCount,false)
    self.round_set:SetSelectTabByVal(data.round,true)
    self.chat_set:SetToggle(data.isOpenFace,true)
    self.tip_set:SetToggle(data.isConvenientTips,true)
    self.moqie_set:SetToggle(data.isHandFondle)
    self.game_time_set:SetSelectTabByVal(data.timeLimitType,true)
    self.game_time_set:SetToggle(data.isTimeLimit,true)
    self.game_time_set:SetCustomNum(data.limitTime)

    if data.playerCount == 2 then
        self.think_set:SetTabValDef(think_2)
        self.card_set:SetSelectTabByVal(data.CardType)
    elseif data.GameMode == EnumDefine.GameModeType.TaiWan then
        self.think_set:SetTabValDef(think_tw)
    else
        self.think_set:SetTabValDef(think_4)
    end

    --长考时间设置
    local tab_vals = self.think_set:GetTabVal()
    for idx ,v in pairs(tab_vals or {}) do
        if v.operFixedTime == data.operFixedTime and v.operVarTime == data.operVarTime then
            self.think_set:SelectTab(idx)
            break
        end
    end

    --宣告不听设置
    self.xuan_ting_set:SetToggle(data.IsDeclareNotTing,true)

    --排行设置
    self.rank_set:SetSelectTabByVal(data.RankType,true)

    if data.ContinuousX <= 0 then
        self.rank_set:SetCustomNum(1)
    else
        self.rank_set:SetCustomNum(data.ContinuousX)
    end

    if data.limitRoomSize > 0 then
        self.game_num_set:SetToggle(true,true)
        self.game_num_set:SetInputVal(data.limitRoomSize)
    else
        self.game_num_set:SetToggle(false,true)
        self.game_num_set:SetInputVal(data.limitRoomSize)
    end

    if data.IsNotEffect == nil then
        data.IsNotEffect = false
    end
    self.display_set:SetToggle(not data.IsNotEffect,true)
    self.logo_set:SetToggle(data.IsGameLogo)
    self.tag_set:SetToggle(data.IsGameIcon)

end

function M:SetDisable(flag)
    --模式设置
    self.mode_set:SetDisable(flag)
    --人数设置
    self.count_set:SetDisable(flag)
    --局数设置
    self.round_set:SetDisable(flag)
    --长考时间设置
    self.think_set:SetDisable(flag)
    --排名统计设置
    self.rank_set:SetDisable(flag)
    --对局场数设置
    self.game_num_set:SetDisable(flag)
    --对局时间设置
    self.game_time_set:SetDisable(flag)
    --表情设置
    self.chat_set:SetDisable(flag)
    --便捷提示设置
    self.tip_set:SetDisable(flag)
    --手模切设置
    self.moqie_set:SetDisable(flag)
    --麻将牌设置
    self.card_set:SetDisable(flag)
    --宣告听牌设置
    self.xuan_ting_set:SetDisable(flag)
    --游戏logo
    self.logo_set:SetDisable(flag)
    --游戏标识
    self.tag_set:SetDisable(flag)
end

function M:RefreshRankDisplay(is_open_zhuyi)
    if is_open_zhuyi then
        self.rank_set:SetTabActive(4,true)
    else
        self.rank_set:SetTabActive(4,false)
        --如果依据选中了祝仪，选第一个
        local idx = self.rank_set:GetSelectIdx()
        if idx == 4 then
            self.rank_set:SelectTab(1,true)
        end
    end
    
end

function M:GetDefault(count,mode)

    if mode == EnumDefine.GameModeType.TaiWan then
        return primary_set_tw
    end

    if count == 4 then
        return primary_set_4
    end

    if count == 3 then
        return primary_set_3
    end

    if count == 2 then
        return primary_set_2
    end
end

return M


