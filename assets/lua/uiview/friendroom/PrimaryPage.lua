local PageBase = require "UIView/Tournament/PageBase"
local SetItem = require "UIView/Tournament/SetItem"
local M = class(PageBase)

function M:Init()
    
    self.friendRoomModel = GameModules.ModelMgr:GetModel(EModelType.FriendRoom)
    --模式设置
    self.mode_set = nil
    --房间
    self.room_set = nil
    --人数设置
    self.count_set = nil
    --局数设置
    self.round_set = nil
    --长考时间设置
    self.think_set = nil
    --随机座次
    self.random_seat_set = nil
    --便捷提示设置
    self.tip_set = nil
    --演出效果
    self.display_set = nil
    --麻将牌设置
    self.card_set = nil
    --手
    self.hand_set = nil
    --聊天
    self.chat_set = nil
    --十七步局数设置
    self.seventeen_round_set = nil
    --十七步手牌构筑
    self.seventeen_choose_set = nil
    --宣告不听设置
    self.xuan_gao_ting_set  = nil
    --游戏logo
    self.logo_set = nil
    --游戏标识
    self.tag_set = nil
    --改变规则
    self.is_change_rule = false
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    local lantype = LocalizationUtil.GetLanguage() 
    --模式设置
    self.mode_set = SetItem.new(elemsBinder.modeSet,self)
    self.mode_set:SetName(i18NStr.FRIEND_ROOM_CREATE_MODE)
    self.mode_set:SetTabValDef({EnumDefine.GameModeType.Normal,EnumDefine.GameModeType.DirectiveWar,EnumDefine.GameModeType.QingYiSeTrial,EnumDefine.GameModeType.Seventeen,EnumDefine.GameModeType.TaiWan})
    self.mode_set:SetTabNames({i18NStr.FRIEND_ROOM_CREATE_MODE_REGULAR,i18NStr.PLAY_NAME_6,i18NStr.FRIEND_ROOM_CREATE_CHINITSU,i18NStr.activity_sports_tip_005,i18NStr.TAI_MAHJONG_NAME})
    self.mode_set:BindTabChangeCall(function (idx,elemsBinder)
        local mode = self.mode_set:GetSelectTabVal()
        if mode == EnumDefine.GameModeType.Normal then
            self:SetPlayerCount(4)
            self.parent.advancedPage:SetPlayerCount(4)
            self.parent.advancedPage:RefreshDisplayByPlayerCount(4)
        end
        
        if mode == EnumDefine.GameModeType.DirectiveWar then
            self:SetPlayerCount(4)
            self.parent.advancedPage:SetPlayerCount(4) 
        end

        if mode == EnumDefine.GameModeType.QingYiSeTrial then
            self:SetPlayerCount(2)
            self.parent.advancedPage:SetPlayerCount(2)
            self.parent.advancedPage:RefreshDisplayByPlayerCount(2)
        end

        if mode == EnumDefine.GameModeType.Seventeen then
            self:SetPlayerCount(2)
            self.parent.advancedPage:SetPlayerCount(2)
            self.parent.advancedPage:RefreshDisplayByPlayerCount(2)
        end
        
        if mode == EnumDefine.GameModeType.TaiWan then
            self:SetPlayerCount(4)
            self.parent.advancedPage:SetPlayerCount(4)
            self.parent.advancedPage:RefreshDisplayByPlayerCount(4)
        end

        self:SetMode(mode)
        self.parent.advancedPage:SetMode(mode)
        local rule = self.friendRoomModel:GetCatchRule(self.cur_player_count,mode) 
        if rule.type == 4 and mode == EnumDefine.GameModeType.Normal then
            self.parent.advancedPage:SetDisable(true)
            self.parent.advancedPage:SetPlaySetDisable(false)
        else
            self.parent.advancedPage:SetDisable(false)
        end


        self:SetSettings(rule)
   
        self.parent.advancedPage:SetSettings(rule)
    end)

    -- 韩语隐藏十七步玩法
    -- if lantype == LanguageType.Korean then
    --     self.mode_set:SetTabActive(4,false)
    -- end

    --房间设置
    self.room_set = SetItem.new(elemsBinder.roomSet,self)
    self.room_set:SetName(i18NStr.FRIEND_ROOM_CREATE_24)
    self.room_set:SetTabNames({i18NStr.FRIEND_ROOM_PRIVATE_CREATE,i18NStr.FRIEND_ROOM_PUBLIC_CREATE})
    self.room_set:SetTabValDef({0,1})
    self.room_set:BindTabChangeCall(function (idx,elemsBinder)
        if idx == 1 then
          --私人
          self.chat_set:SetActive(true)
        elseif idx == 2 then
          --公开
          self.chat_set:SetActive(false)
          self.chat_set:SetToggle(false)
        end
    end)

    --人数
    self.count_set = SetItem.new(elemsBinder.countSet,self)
    self.count_set:SetName(i18NStr.FRIEND_ROOM_CREATE_1)
    self.count_set:SetTabValDef({4,3,2})
    self.count_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_4,i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_3,i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_2})
    self.count_set:BindTabChangeCall(function (idx,elemsBinder)
        if idx == 1 then 
            --4人
            self:SetPlayerCount(4)
            self.parent.advancedPage:SetPlayerCount(4)
            self.parent.advancedPage:RefreshDisplayByPlayerCount(4)
        elseif idx == 2 then
           --3人
           self:SetPlayerCount(3)
           self.parent.advancedPage:SetPlayerCount(3)
           self.parent.advancedPage:RefreshDisplayByPlayerCount(3)
        elseif idx == 3 then
            --2人
            self:SetPlayerCount(2)
            self.parent.advancedPage:SetPlayerCount(2)
            self.parent.advancedPage:RefreshDisplayByPlayerCount(2)
        end
        local mode = self.mode_set:GetSelectTabVal()
        self:SetMode(mode)
        self.parent.advancedPage:SetMode(mode)

        --判断当前是不是段位战规则
        local rule = self.friendRoomModel:GetCatchRule(self.cur_player_count,mode)
        self:SetSettings(rule)
        self.parent.advancedPage:SetSettings(rule)

        if rule.type == 5 then
            self.parent.advancedPage:SetDisable(false)
        else
            self.parent.advancedPage:SetDisable(true)
            self.parent.advancedPage:SetPlaySetDisable(false)
        end
    end)

    --麻将牌设置
    self.card_set = SetItem.new(elemsBinder.cardSet,self)
    self.card_set:SetName(i18NStr.FRIEND_ROOM_CREATE_CHINITSU_1)
    self.card_set:SetTabValDef({1,2,3})
    self.card_set:SetTabNames({i18NStr.GUIDE_MJ_WANZI,i18NStr.GUIDE_MJ_SUOZI,i18NStr.GUIDE_MJ_TONGZI})

    --局数
    self.round_set = SetItem.new(elemsBinder.juSet,self)
    self.round_set:SetName(i18NStr.FRIEND_ROOM_CREATE_2)
    self.round_set:SetTabValDef({1,2,3})
    self.round_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_ROUND_2,i18NStr.TOURNAMENT_CREATE_ROUND_1,i18NStr.TOURNAMENT_CREATE_ROUND_3})

    --长考时间设置
    self.think_set = SetItem.new(elemsBinder.thingSet,self)
    self.think_set:SetName(i18NStr.FRIEND_ROOM_CREATE_3)
    self.think_set:SetTabValDef({{operFixedTime = 3,operVarTime = 5},{operFixedTime = 5,operVarTime = 10},{operFixedTime = 5,operVarTime = 20},{operFixedTime = 30,operVarTime = 0},{operFixedTime = 60,operVarTime = 0}})
    self.think_set:SetTabNames({"3+5"..i18NStr.COMMON_NAME_SECOND,"5+10"..i18NStr.COMMON_NAME_SECOND,"5+20"..i18NStr.COMMON_NAME_SECOND,"30+0"..i18NStr.COMMON_NAME_SECOND,"60+0"..i18NStr.COMMON_NAME_SECOND})

    --随机座次
    self.random_seat_set = SetItem.new(elemsBinder.randomSeatSet,self)
    self.random_seat_set:SetName(i18NStr.FRIEND_ROOM_CREATE_23)

    --便捷提示设置
    self.tip_set = SetItem.new(elemsBinder.tipSet,self)
    self.tip_set:SetName(i18NStr.FRIEND_ROOM_CREATE_12)
    self.tip_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_1)
    
    --演出效果
    self.display_set = SetItem.new(elemsBinder.effectSet,self)
    self.display_set:SetName(i18NStr.FRIEND_ROOM_CREATE_13)
    self.display_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_2)

    if lantype == LanguageType.English then
        self.display_set:SetNameFontSize(35)
    end 

    --手设置
    self.hand_set = SetItem.new(elemsBinder.handSet,self)
    self.hand_set:SetName(i18NStr.FRIEND_ROOM_CREATE_14)

    --聊天
    self.chat_set = SetItem.new(elemsBinder.chatSet,self)
    self.chat_set:SetName(i18NStr.FRIEND_ROOM_CREATE_18)
    self.chat_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_7)

    --十七步局数设置
    self.seventeen_round_set = SetItem.new(elemsBinder.seventeenJuSet,self)
    self.seventeen_round_set:SetName(i18NStr.FRIEND_ROOM_CREATE_2)
    self:SetSeventeenRoundTabValDef({2, 4, 8})

    --十七步手牌构筑
    self.seventeen_choose_set = SetItem.new(elemsBinder.seventeenChooseSet,self)
    self.seventeen_choose_set:SetName(i18NStr.Seventeen_Steps_Hand_Select_1)
    self.seventeen_choose_set:SetTabValDef({60,120,180,240,300})
    self.seventeen_choose_set:SetTabNames({"60"..i18NStr.COMMON_NAME_SECOND, "120"..i18NStr.COMMON_NAME_SECOND, "180"..i18NStr.COMMON_NAME_SECOND, "240"..i18NStr.COMMON_NAME_SECOND, "300"..i18NStr.COMMON_NAME_SECOND})

    --宣告不听设置
    self.xuan_gao_ting_set = SetItem.new(elemsBinder.xuanTingSet,self)
    self.xuan_gao_ting_set:SetName(i18NStr.TENPPAI_DECLARE_BUTTON)
    self.xuan_gao_ting_set:SetTip(i18NStr.TENPPAI_DECLARE_TIP)
    local lantype = LocalizationUtil.GetLanguage() 
    if lantype == LanguageType.English then
        self.xuan_gao_ting_set:SetNameFontSize(30)
    end

    --游戏logo
    self.logo_set = SetItem.new(elemsBinder.logoSet,self)
    self.logo_set:SetName(i18NStr.FRIEND_ROOM_CREATE_27)
    self.logo_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_27_TIPS)


    --游戏标识
    self.tag_set = SetItem.new(elemsBinder.tagSet,self)
    self.tag_set:SetName(i18NStr.FRIEND_ROOM_CREATE_28)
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
-- 

function M:SetMode(mode)
    if mode == EnumDefine.GameModeType.Normal then
        self.room_set:SetTabActive(2,true)
        self.card_set:SetActive(false)
        self.count_set:SetSelectTabByVal(self.cur_player_count)
        self.count_set:SetTabActive(3,false)
        self.count_set:SetTabActive(1,true)
        self.count_set:SetTabActive(2,true)
        self.round_set:SetTabActive(2,true)
        self.round_set:SetTabActive(3,true)
        self.round_set:SetActive(true)
        self.round_set:SetTabValDef({1,2,3})
        self.round_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_ROUND_2,i18NStr.TOURNAMENT_CREATE_ROUND_1,i18NStr.TOURNAMENT_CREATE_ROUND_3})
        self.think_set:SetTabValDef({{operFixedTime = 3,operVarTime = 5},{operFixedTime = 5,operVarTime = 10},{operFixedTime = 5,operVarTime = 20},{operFixedTime = 60,operVarTime = 0},{operFixedTime = 300,operVarTime = 0}})
        self.think_set:SetTabNames({"3+5"..i18NStr.COMMON_NAME_SECOND,"5+10"..i18NStr.COMMON_NAME_SECOND,"5+20"..i18NStr.COMMON_NAME_SECOND,"60+0"..i18NStr.COMMON_NAME_SECOND,"300+0"..i18NStr.COMMON_NAME_SECOND})
        self.think_set:SetTabActive(6,false)
        self.tip_set:SetActive(true)
        self.hand_set:SetActive(true)
        self.seventeen_round_set:SetActive(false)
        self.seventeen_choose_set:SetActive(false)
        self.xuan_gao_ting_set:SetActive(true)
        self.tip_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_1)
    elseif mode == EnumDefine.GameModeType.DirectiveWar then
        self.room_set:SetTabActive(2,false)
        self.round_set:SetTabActive(2,false)
        self.round_set:SetTabActive(3,false)
        self.card_set:SetActive(false)
        self.count_set:SetSelectTabByVal(self.cur_player_count)
        self.count_set:SetTabActive(1,true)
        self.count_set:SetTabActive(2,false)
        self.count_set:SetTabActive(3,false)
        self.round_set:SetActive(true)
        self.round_set:SetTabValDef({1,2,3})
        self.round_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_ROUND_2,i18NStr.TOURNAMENT_CREATE_ROUND_1,i18NStr.TOURNAMENT_CREATE_ROUND_3})
        self.think_set:SetTabValDef({{operFixedTime = 5,operVarTime = 20},{operFixedTime = 10,operVarTime = 30},{operFixedTime = 15,operVarTime = 40},{operFixedTime = 20,operVarTime = 50},{operFixedTime = 300,operVarTime = 0}})
        self.think_set:SetTabNames({"5+20"..i18NStr.COMMON_NAME_SECOND,"10+30"..i18NStr.COMMON_NAME_SECOND,"15+40"..i18NStr.COMMON_NAME_SECOND,"20+50"..i18NStr.COMMON_NAME_SECOND,"300+0"..i18NStr.COMMON_NAME_SECOND})
        self.think_set:SetTabActive(6,false)
        self.hand_set:SetActive(false)
        self.tip_set:SetActive(true)
        self.seventeen_round_set:SetActive(false)
        self.seventeen_choose_set:SetActive(false)
        self.xuan_gao_ting_set:SetActive(false)
        self.tip_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_1)
    elseif mode == EnumDefine.GameModeType.QingYiSeTrial then
        self.room_set:SetTabActive(2,true)
        self.card_set:SetActive(true) 
        self.count_set:SetSelectTabByVal(self.cur_player_count)
        self.count_set:SetTabActive(1,false)
        self.count_set:SetTabActive(2,false)
        self.count_set:SetTabActive(3,true)
        self.round_set:SetActive(false)
        self.think_set:SetTabActive(6,false)
        self.think_set:SetTabValDef({{operFixedTime = 3,operVarTime = 5},{operFixedTime = 5,operVarTime = 10},{operFixedTime = 5,operVarTime = 20},{operFixedTime = 60,operVarTime = 0},{operFixedTime = 300,operVarTime = 0}})
        self.think_set:SetTabNames({"3+5"..i18NStr.COMMON_NAME_SECOND,"5+10"..i18NStr.COMMON_NAME_SECOND,"5+20"..i18NStr.COMMON_NAME_SECOND,"60+0"..i18NStr.COMMON_NAME_SECOND,"300+0"..i18NStr.COMMON_NAME_SECOND})
        self.tip_set:SetActive(false)
        self.hand_set:SetActive(true)
        self.seventeen_round_set:SetActive(false)
        self.seventeen_choose_set:SetActive(false)
        self.xuan_gao_ting_set:SetActive(false)
    elseif mode == EnumDefine.GameModeType.Seventeen then
        self.room_set:SetTabActive(2,false)
        self.count_set:SetSelectTabByVal(self.cur_player_count)
        self.count_set:SetTabActive(1,false)
        self.count_set:SetTabActive(2,true)
        self.count_set:SetTabActive(3,true)
        self.round_set:SetActive(false)
        self.think_set:SetTabValDef({{operFixedTime = 3,operVarTime = 5},{operFixedTime = 5,operVarTime = 10},{operFixedTime = 5,operVarTime = 20},{operFixedTime = 60,operVarTime = 0},{operFixedTime = 300,operVarTime = 0}})
        self.think_set:SetTabNames({"3+5"..i18NStr.COMMON_NAME_SECOND,"5+10"..i18NStr.COMMON_NAME_SECOND,"5+20"..i18NStr.COMMON_NAME_SECOND,"60+0"..i18NStr.COMMON_NAME_SECOND,"300+0"..i18NStr.COMMON_NAME_SECOND})
        self.think_set:SetTabActive(6,false)
        self.tip_set:SetActive(false)
        self.hand_set:SetActive(true)
        self.seventeen_round_set:SetActive(true)
        self.seventeen_choose_set:SetActive(true)
        self.xuan_gao_ting_set:SetActive(false)
        local isTwoPlayer = self.cur_player_count == 2
        if isTwoPlayer then
            self:SetSeventeenRoundTabValDef({2, 4, 8})
        else
            self:SetSeventeenRoundTabValDef({3, 6, 9})
        end
    elseif mode == EnumDefine.GameModeType.TaiWan then
        self.think_set:SetTabValDef({{operFixedTime = 5,operVarTime = 0},{operFixedTime = 10,operVarTime = 0},{operFixedTime = 20,operVarTime = 0},{operFixedTime = 30,operVarTime = 0},{operFixedTime = 60,operVarTime = 0},{operFixedTime = 300,operVarTime = 0}})
        self.think_set:SetTabNames({"5"..i18NStr.COMMON_NAME_SECOND,"10"..i18NStr.COMMON_NAME_SECOND,"20"..i18NStr.COMMON_NAME_SECOND,"30"..i18NStr.COMMON_NAME_SECOND,"60"..i18NStr.COMMON_NAME_SECOND,"300"..i18NStr.COMMON_NAME_SECOND})
        self.think_set:SetTabActive(6,true)
        self.round_set:SetActive(true)
        self.round_set:SetTabActive(1,true)
        self.round_set:SetTabActive(2,true)
        self.round_set:SetTabActive(3,false)
        self.round_set:SetTabValDef({3,1})
        self.round_set:SetTabNames({i18NStr.TAI_MAHJONG_CREATE_ROUND_1,i18NStr.TAI_MAHJONG_CREATE_ROUND_2})
        self.seventeen_round_set:SetActive(false)
        self.seventeen_choose_set:SetActive(false)
        self.tip_set:SetActive(true)
        self.tip_set:SetTip(i18NStr.TAI_MAHJONG_CREATE_TIPS_1)
        self.count_set:SetSelectTabByVal(self.cur_player_count)
        self.count_set:SetTabActive(1,true)
        self.count_set:SetTabActive(2,false)
        self.count_set:SetTabActive(3,false)
        self.room_set:SetTabActive(2,false)
        self.xuan_gao_ting_set:SetActive(false)

    end

    --记录当前的模式
    self:SetModeDef(mode)
end

function M:SetSeventeenRoundTabValDef(def)
    self.seventeen_round_set:SetTabValDef(def)
    local names = {}
    for i, v in ipairs(def) do
        table.insert(names, string.format(i18NStr.FRIEND_ROOM_CREATE_SEVENTEEN_STEPS_1, v))
    end
    self.seventeen_round_set:SetTabNames(names)
end

function M:GetSettings(data)

    local mode_set = self.mode_set:GetSelectTabVal()
    local room_set = self.room_set:GetSelectTabVal()
    local count_set = self.count_set:GetSelectTabVal()
    local card_set = self.card_set:GetSelectTabVal()
    local round_set = self.round_set:GetSelectTabVal()
    local think_set = self.think_set:GetSelectTabVal()
    local random_seat_set = self.random_seat_set:GetToggleOn()
    local tip_set = self.tip_set:GetToggleOn()
    local display_set = self.display_set:GetToggleOn()
    local hand_set = self.hand_set:GetToggleOn()
    local chat_set = self.chat_set:GetToggleOn()
    local seventeen_round_set = self.seventeen_round_set:GetSelectTabVal()
    local seventeen_choose_set = self.seventeen_choose_set:GetSelectTabVal()
    local xuan_gao_bu_ting_set  = self.xuan_gao_ting_set:GetToggleOn()
    local logo_set = self.logo_set:GetToggleOn()
    local tag_set = self.tag_set:GetToggleOn()

    data.GameMode = mode_set
    data.playerCount = count_set
    data.operFixedTime = think_set.operFixedTime
    data.operVarTime = think_set.operVarTime
    data.RoomType = room_set
    data.IsRandSeat = random_seat_set
    data.CardType = card_set
    data.IsNotShowHand = not hand_set
    data.round = round_set
    data.IsNotEffect = not display_set
    data.IsOpenVoice = chat_set
    data.IsGameLogo = logo_set
    data.IsGameIcon = tag_set
   --宣告不听牌设置
    data.IsDeclareNotTing = xuan_gao_bu_ting_set
    
    local cur_model = self.parent.primaryPage:GetCurMode()
    --清一色试炼
    if cur_model == EnumDefine.GameModeType.QingYiSeTrial then
        data.IsConvenientTips = nil
    else
        data.IsConvenientTips = tip_set
    end

    --指令战一定打开手
    if mode_set == EnumDefine.GameModeType.DirectiveWar then
        data.IsNotShowHand = false
    end

    --十七步
    if mode_set == EnumDefine.GameModeType.Seventeen then
        data.GameCount = seventeen_round_set
        data.ChooseFixedtime = seventeen_choose_set
    end

    --16张
    if mode_set == EnumDefine.GameModeType.TaiWan then
        data.CardType = nil
    end

    return true
end

function M:SetSettings(data)
    
    self.mode_set:SetSelectTabByVal(data.GameMode)
    self:SetPlayerCount(data.playerCount)
    self.parent.advancedPage:SetPlayerCount(data.playerCount)
    self.parent.advancedPage:RefreshDisplayByPlayerCount(data.playerCount)
    self.count_set:SetSelectTabByVal(data.playerCount)
    self.room_set:SetSelectTabByVal(data.RoomType,true)
    self.round_set:SetSelectTabByVal(data.round)
    --长考时间
    local tab_vals = self.think_set:GetTabVal()
    for idx ,v in pairs(tab_vals or {}) do
        if v.operFixedTime == data.operFixedTime and v.operVarTime == data.operVarTime then
            self.think_set:SelectTab(idx)
            break
        end
    end
    self.random_seat_set:SetToggle(data.IsRandSeat,true)
    self.tip_set:SetToggle(data.IsConvenientTips)
    self.display_set:SetToggle(not data.IsNotEffect)
    self.hand_set:SetToggle(not data.IsNotShowHand)
    self.chat_set:SetToggle(data.IsOpenVoice)
    self.card_set:SetSelectTabByVal(data.CardType)
    self.xuan_gao_ting_set:SetToggle(data.IsDeclareNotTing,true)
    self.logo_set:SetToggle(data.IsGameLogo)
    self.tag_set:SetToggle(data.IsGameIcon)

    if data.playerCount == 2 and data.GameMode ~= EnumDefine.GameModeType.Seventeen then
        self.card_set:SetActive(true)
    else
        self.card_set:SetActive(false)
    end

    if data.GameMode == EnumDefine.GameModeType.Seventeen then
        self.seventeen_round_set:SetSelectTabByVal(data.GameCount)
        self.seventeen_choose_set:SetSelectTabByVal(data.ChooseFixedtime)
    end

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
    --聊天
    self.chat_set:SetDisable(flag)
    --便捷提示设置
    self.tip_set:SetDisable(flag)
    --演出效果
    self.display_set:SetDisable(flag)
    --手
    self.hand_set:SetDisable(flag)
    --随机座次
    self.random_seat_set:SetDisable(flag)
    --十七步局数设置
    self.seventeen_round_set:SetDisable(flag)
    --十七步手牌构筑
    self.seventeen_choose_set:SetDisable(flag)
    --宣告不听
    self.xuan_gao_ting_set:SetDisable(flag)
    --游戏logo
    self.logo_set:SetDisable(flag)
    --游戏标识
    self.tag_set:SetDisable(flag)
end

function M:SetChangeRule(change_rule,mode)
    self.is_change_rule = change_rule
    if change_rule then
        self.count_set:SetActive(false)
        self.room_set:SetActive(false)

        if mode == EnumDefine.GameModeType.DirectiveWar then
            self.mode_set:SetTabActive(1,false)
            self.mode_set:SetTabActive(3,false)
            self.mode_set:SetTabActive(4,false)
            self.mode_set:SetTabActive(5,false)
        end

        if mode == EnumDefine.GameModeType.QingYiSeTrial then
            self.mode_set:SetTabActive(1,false)
            self.mode_set:SetTabActive(2,false)
            self.mode_set:SetTabActive(4,false)
            self.mode_set:SetTabActive(5,false)
        end

        if mode == EnumDefine.GameModeType.Normal then
            self.mode_set:SetTabActive(2,false)
            self.mode_set:SetTabActive(3,false)
            self.mode_set:SetTabActive(4,false)
            self.mode_set:SetTabActive(5,false)
        end

        if mode == EnumDefine.GameModeType.Seventeen then
            self.mode_set:SetTabActive(1,false)
            self.mode_set:SetTabActive(2,false)
            self.mode_set:SetTabActive(3,false)
            self.mode_set:SetTabActive(5,false)
        end

        if mode == EnumDefine.GameModeType.TaiWan then
            self.mode_set:SetTabActive(1,false)
            self.mode_set:SetTabActive(2,false)
            self.mode_set:SetTabActive(3,false)
            self.mode_set:SetTabActive(4,false)
        end

    end
end

function M:GetChangeRule()
    return self.is_change_rul
end

return M


