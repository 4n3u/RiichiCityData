--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/09/25 10:43:08
    Comment:    技能麻将
]]
local M = class()
--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.on_show_tidy_item_tip            = "on_show_tidy_item_tip"
InternalEvt.on_skillmahjong_result_close     = "on_skillmahjong_result_close"
InternalEvt.on_skillmahjong_settlement_close = "on_skillmahjong_settlement_close"
InternalEvt.on_handcard_build_complate       = "on_handcard_build_complate"
InternalEvt.on_skillmahjong_pick_item        = "on_skillmahjong_pick_item"
InternalEvt.on_skillmahjong_use_item         = "on_skillmahjong_use_item"
InternalEvt.on_skillmahjong_shop_item        = "on_skillmahjong_shop_item"
InternalEvt.on_skillmahjong_baoupdate        = "on_skillmahjong_baoupdate"
InternalEvt.on_skillmahjong_item_trigger     = "on_skillmahjong_item_trigger"
InternalEvt.on_skillmahjong_item_ready       = "on_skillmahjong_item_ready"
InternalEvt.on_skillmahjong_skill_build_done = "on_skillmahjong_skill_build_done"
InternalEvt.on_skillmahjong_oper             = "on_skillmahjong_oper"
InternalEvt.on_skillmahjong_animtion         = "on_skillmahjong_animtion"
InternalEvt.on_skillmahjong_tinglist         = "on_skillmahjong_tinglist"
InternalEvt.on_skillmahjong_item_sort        = "on_skillmahjong_item_sort"
InternalEvt.on_skill_table_item_trigger      = "on_skill_table_item_trigger"
InternalEvt.on_select_hand_build_item        = "on_select_hand_build_item"
InternalEvt.on_hold_card_info_trigger        = "on_hold_card_info_trigger"

InternalEvt.skill_mahjong_select_skillcmp    = "skill_mahjong_select_skillcmp"
InternalEvt.skill_mahjong_shop_select        = "skill_mahjong_shop_select"
InternalEvt.skill_mahjong_iteminfo_close     = "skill_mahjong_iteminfo_close"
InternalEvt.skill_mahjong_enter_next_level   = "skill_mahjong_enter_next_level"
InternalEvt.skill_mahjong_effect_close       = "skill_mahjong_effect_close"
InternalEvt.skill_mahjong_game_ctrl          = "skill_mahjong_game_ctrl"
InternalEvt.skill_mahjong_move_fail          = "skill_mahjong_move_fail"
InternalEvt.skill_mahjong_set_speed          = "skill_mahjong_set_speed"
InternalEvt.skill_mahjong_click_item         = "skill_mahjong_click_item"
InternalEvt.skill_mahjong_war_back_trigger   = "skill_mahjong_war_back_trigger"
InternalEvt.skill_item_ctrl_in_pop_page      = "skill_item_ctrl_in_pop_page"
InternalEvt.skill_mahjong_auto_hu            = "skill_mahjong_auto_hu"
InternalEvt.on_skill_mahjong_exit_login      = "on_skill_mahjong_exit_login"
InternalEvt.skill_mahjong_task_trigger       = "skill_mahjong_task_trigger"
InternalEvt.skill_mahjong_gate_preview_done  = "skill_mahjong_gate_preview_done"
InternalEvt.skill_mahjong_win_panel_close    = "skill_mahjong_win_panel_close"
InternalEvt.skill_mahjong_req_time_out       = "skill_mahjong_req_time_out"
InternalEvt.skill_mahjong_effect_get         = "skill_mahjong_effect_get"
InternalEvt.skill_mahjong_net_error          = "skill_mahjong_net_error"

NetEvt.balatroTestCreateRoom     = "balatroTestCreateRoom"
NetEvt.balatroGetRoomInfo        = "balatroGetRoomInfo"
NetEvt.balatroRefreshBuild       = "balatroRefreshBuild"
NetEvt.balatroBuildCards         = "balatroBuildCards"
NetEvt.balatroRoomNext           = "balatroRoomNext"
NetEvt.balatroRoomDoAction       = "balatroRoomDoAction"
NetEvt.balatroGetBuildTingInfo   = "balatroGetBuildTingInfo"
NetEvt.balatroGameSell           = "balatroGameSell"
NetEvt.balatroGameGiftDone       = "balatroGameGiftDone"
NetEvt.balatroGameHandleGiftItem = "balatroGameHandleGiftItem"
NetEvt.balatroGameStartRoom      = "balatroGameStartRoom"
NetEvt.balatroGetGame            = "balatroGetGame"
NetEvt.balatroCreateGame         = "balatroCreateGame"
NetEvt.balatroUsePropItem        = "balatroUsePropItem"
NetEvt.balatroRoomSortSkill      = "balatroRoomSortSkill"
NetEvt.balatroRoomSell           = "balatroRoomSell"

NetEvt.balatroDelGame             = "balatroDelGame"
NetEvt.balatroGameMoveOn          = "balatroGameMoveOn"
NetEvt.balatroGameEventChoice     = "balatroGameEventChoice"
NetEvt.balatroGameHandleEventItem = "balatroGameHandleEventItem"
NetEvt.balatroGameShopBuy         = "balatroGameShopBuy"
NetEvt.balatroGameShopRefresh     = "balatroGameShopRefresh"
NetEvt.balatroGameHandleRoomAward = "balatroGameHandleRoomAward"
NetEvt.balatroGameHandBook        = "balatroGameHandBook"
NetEvt.balatroGameSortSkill       = "balatroGameSortSkill"
NetEvt.balatroGameUsePropItem     = "balatroGameUsePropItem"
NetEvt.balatroGameBackpackInfo    = "balatroGameBackpackInfo"
NetEvt.balatroGameLeaveShop       = "balatroGameLeaveShop"

NetEvt.anniversary4GameInfo       = "anniversary4GameInfo"
NetEvt.anniversary4Rank           = "anniversary4Rank"
NetEvt.anniversary4RankAll        = "anniversary4RankAll"



local SkillItemCategory = {
    Skill		= 0, -- 技能
    PropItem 	= 1, -- 道具
    Gift 		= 2, -- 宝箱
    RoomAward   = 3, -- 对局奖励
    Coins       = 4, --金币
}


local _instance
--初始化
function M:Init()
    _instance                = self
    self.room_id             = nil
    self.save_id             = nil
    self.mahjong_table       = nil
    self.game_start_data     = nil
    self.origin_bao_list     = {}
    self.origin_baos         = {}
    self.select_cards        = nil
    self.ui_hand_cards       = nil
    self.next_action_data    = nil
    self.current_action_data = nil
    self.book_data           = nil
    self.shop_list           = nil
    self.root_data           = nil
    self.skill_list          = {}
    self.prop_list           = {}
    self.skill_limit         = 0
    self.prop_limit          = 0
    self.coin_count          = 0
    self.hp                  = 0
    self.gameTime            = 0
    self.game_award          = nil
    self.move_done_event     = nil
    self.shop_refresh_cost   = 0
    self.rank_data           = nil
    self.game_enter_data     = nil
    self.all_rank_data       = nil
    self.skill_count_list    = {}
    self.prop_count_list     = {}
    self.pack_data           = nil
    self.pass_ids            = {}    --经过的id k v值
    self.map_id              = nil
    self.speed               = nil
    self.map_level           = 0
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun
function M:SetGameTable(mahjong_table)
    self.mahjong_table = mahjong_table
end

function M:GetGameTable()
    return self.mahjong_table
end

function M:GetRoomId()
    return self.room_id
end

function M:GetSaveId()
    return self.save_id
end

function M:GetGameStartData()
    return self.game_start_data
end

function M:GetBaoList()
    return self.bao_list
end

function M:GetOriginBaoList()
    return self.origin_bao_list
end

function M:SetSelectCards(cards)
    self.select_cards = cards
end

function M:GetSelectCards()
    return self.select_cards
end

function M:GetUIHandCards()
    return self.ui_hand_cards
end

function M:SetUIHandCards(cards)
    self.ui_hand_cards = cards
end

function M:GetCurrentActionData()
    return self.current_action_data
end

function M:GetNextActionData()
    return self.next_action_data
end

function M:GetSkillItem(skill_type,skill_id)
    local find_item = nil

    if skill_type == 0 then
        for k,v in pairs(self.skill_list or {}) do
            if v.skillId == skill_id then
                find_item = v
                break
            end
        end
    else
        for k,v in pairs(self.prop_list or {}) do
            if v.itemId == skill_id then
                find_item = v
                break
            end
        end
    end

    return find_item
end

function M:GetCacheSpeed()
    if self.speed == nil then
        self.speed = csharp.PlayerPrefs.GetInt(PrefsKey.skill_mahjong_game_speed,1)
    end
    return self.speed
end

function M:SetCacheSpeed(speed)
    csharp.PlayerPrefs.SetInt(PrefsKey.skill_mahjong_game_speed,speed)
    self.speed = speed
end

function M:GetBookData()
    return self.book_data
end

function M:GetShopList()
    return self.shop_list
end

function M:GetRootData()
    return self.root_data
end

function M:GetSkillList()
    return self.skill_list
end

function M:GetPropList()
    return self.prop_list
end

function M:GetSkillLimit()
    return self.skill_limit
end

function M:GetPropLimit()
    return self.prop_limit
end


function M:GetCoinCount()
    return self.coin_count
end

function M:GetHp()
    return self.hp
end

function M:GetGameTime()
    return self.gameTime
end

function M:GetGameAward()
    return self.game_award
end

function M:GetIsFull(type)
    if type == 0 then
        return #self.skill_list >= self.skill_limit
    else
        return #self.prop_list >= self.prop_limit
    end
end

function M:GetSkillIsFullInAdd(num)
    return (#self.skill_list + num) > self.skill_limit
end

function M:GetPropIsFullInAdd(num)
    return (#self.prop_list + num) > self.prop_limit
end


function M:GetSuchSkill(id)
    for k,v in pairs(self.shop_list or {}) do
        if v.skillId == id then
            return true
        end
    end
    return false
end

function M:GetMoveDoneEvent()
    return self.move_done_event
end

function M:GetShopRefreshCost()

    return self.shop_refresh_cost
end

function M:GetGameEnterData()
    return self.game_enter_data 
end

function M:GetRankData()
    return self.rank_data
end

function M:GetAllRankData()
    return self.all_rank_data
end

function M:GetSkillTotalCount(rarity)
    local total_count = self.skill_count_list[rarity] 
    if total_count then
        return total_count
    end
    local cfgs = Configuration.skill_mahjong_config 
    local count = 0
    for k,v in pairs(cfgs or {}) do
        if v.rarity == rarity and v.id < 5000 then
            count = count + 1
        end
    end
    self.skill_count_list[rarity] = count
    return count
end

function M:GetPropTotalCount(rarity)
    local total_count = self.prop_count_list[rarity] 
    if total_count then
        return total_count
    end
    local cfgs = Configuration.skill_mahjong_config 
    local count = 0
    for k,v in pairs(cfgs or {}) do
        if v.rarity == rarity and v.id > 5000 then
            count = count + 1
        end
    end
    self.prop_count_list[rarity] = count
    return count
end

function M:GetPackData()
    return self.pack_data
end

function M:GetPassIds()
    return self.pass_ids
end

function M:PushPassId(id)
    self.pass_ids[id] = id
end

function M:GetMapId()
    return self.map_id
end

function M:GetSkillDes(id,dValue)
    if dValue == nil then
        dValue = ""
    end
    local origin_str = i18NStr["act_4anniv_game_skill_description"..id] or ""
    local back_str, _ = string.gsub(origin_str, "%%s",dValue, 1)
    return back_str
end

function M:PlayAudioEffect(game_sound)
    SoundManager.PlayWithPath("skillmahjong", game_sound, SoundType.UIBg)
end

function M:SetIgnoreBuildTip(isSelect,mapLevel)
    local id = isSelect and 1 or 0
    local val = string.format("%s_%s",id,mapLevel)
    csharp.PlayerPrefs.SetString("skill_mahjong_build_set_1",val)
end

function M:GetIsIgnoreBuildTip()
    local str =  csharp.PlayerPrefs.GetString("skill_mahjong_build_set_1","0_0")
    local strs = string.split(str,"_")
    local arg1 = strs[1] and  tonumber(strs[1]) or 0
    local arg2 = strs[2] and  tonumber(strs[2]) or 0
    return arg1,arg2
end

function M:GetMapLevel()
    return self.map_level
end

--endregion--------------------------------------REQ---------------------------

function M:balatroTestCreateRoom(imageId)
    local data = {imageId = imageId}
    HttpUtil.MjGamePost("lobbys/balatroTestCreateRoom", data, RSP.balatroTestCreateRoom, data)
end

function M:balatroGetRoomInfo(roomId)
    local data = {roomId = roomId}
    HttpUtil.MjGamePost("lobbys/balatroGetRoomInfo", data, RSP.balatroGetRoomInfo, data,true,false,true)
end

function M:balatroRefreshBuild(roomId)
    local data = {roomId = roomId}
    HttpUtil.MjGamePost("lobbys/balatroRefreshBuild", data, RSP.balatroRefreshBuild, data)
end

function M:balatroBuildCards(roomId,cardIds,isConfirm)
    local data = {roomId = roomId,cardIds = cardIds,isConfirm = isConfirm}
    HttpUtil.MjGamePost("lobbys/balatroBuildCards", data, RSP.balatroBuildCards, data)
end

function M:balatroRoomNext(roomId)
    local data = {roomId = roomId}
    HttpUtil.MjGamePost("lobbys/balatroRoomNext", data, RSP.balatroRoomNext, data,true,false,true)
end

function M:balatroRoomDoAction(roomId,action,card,isLiZhi)
    local data = {roomId = roomId,action = action,card = card,isLiZhi = isLiZhi}
    HttpUtil.MjGamePost("lobbys/balatroRoomDoAction", data, RSP.balatroRoomDoAction, data)
end

function M:balatroGetBuildTingInfo(roomId,cards)
    local data = {roomId = roomId,cards = cards}
    HttpUtil.MjGamePost("lobbys/balatroGetBuildTingInfo", data, RSP.balatroGetBuildTingInfo, data)
end

function M:balatroGameSell(saveId,id,category)
    local data = {saveId = saveId,id = id,category = category}
    HttpUtil.MjGamePost("lobbys/balatroGameSell", data, RSP.balatroGameSell, data)
end

function M:balatroGameGiftDone(saveId)
    local data = {saveId = saveId}
    HttpUtil.MjGamePost("lobbys/balatroGameGiftDone", data, RSP.balatroGameGiftDone, data)
end

function M:balatroGameHandleGiftItem(saveId,itemId,handleType)
    local data = {saveId = saveId,itemId = itemId,handleType = handleType}
    HttpUtil.MjGamePost("lobbys/balatroGameHandleGiftItem", data, RSP.balatroGameHandleGiftItem, data)
end

function M:balatroGameStartRoom(saveId)
    local data = {saveId = saveId}
    HttpUtil.MjGamePost("lobbys/balatroGameStartRoom", data, RSP.balatroGameStartRoom, data)
end

function M:balatroGetGame()
    local data = nil
    HttpUtil.MjGamePost("lobbys/balatroGetGame", data, RSP.balatroGetGame, data,true,false,true)
end

function M:balatroCreateGame()
    local data = nil
    HttpUtil.MjGamePost("lobbys/balatroCreateGame", data, RSP.balatroCreateGame, data)
end

function M:balatroUsePropItem(roomId,id,cardId)
    local data = {roomId = roomId,id = id,cardId = cardId}
    HttpUtil.MjGamePost("lobbys/balatroUsePropItem", data, RSP.balatroUsePropItem, data)
end

function M:balatroRoomSortSkill(roomId,idList)
    local data = {roomId = roomId,idList = idList}
    HttpUtil.MjGamePost("lobbys/balatroRoomSortSkill", data, RSP.balatroRoomSortSkill, data)
end

function M:balatroRoomSell(roomId,id,category)
    
    local data = {roomId = roomId,id = id,category = category}
    HttpUtil.MjGamePost("lobbys/balatroRoomSell", data, RSP.balatroRoomSell, data)
end

function M:balatroDelGame(saveId)
    local data = {saveId = saveId}
    HttpUtil.MjGamePost("lobbys/balatroDelGame", data, RSP.balatroDelGame, data,true,false,true)
end

function M:balatroGameMoveOn(saveId,nodeIds)
    local data = {saveId = saveId,nodeIds = nodeIds}
    HttpUtil.MjGamePost("lobbys/balatroGameMoveOn", data, RSP.balatroGameMoveOn, data,true,false,true)
end

function M:balatroGameEventChoice(saveId,choice)
    local data = {saveId = saveId,choice = choice}
    HttpUtil.MjGamePost("lobbys/balatroGameEventChoice", data, RSP.balatroGameEventChoice, data,true,true,true)
end

function M:balatroGameHandleEventItem(saveId,id,handleType,category)
    local data = {saveId = saveId,id = id,handleType = handleType,category = category}
    HttpUtil.MjGamePost("lobbys/balatroGameHandleEventItem", data, RSP.balatroGameHandleEventItem, data,true,true,true)
end

function M:balatroGameShopBuy(saveId,id)
    local data = {saveId = saveId,id = id}
    HttpUtil.MjGamePost("lobbys/balatroGameShopBuy", data, RSP.balatroGameShopBuy, data)
end

function M:balatroGameShopRefresh(saveId)
    local data = {saveId = saveId}
    HttpUtil.MjGamePost("lobbys/balatroGameShopRefresh", data, RSP.balatroGameShopRefresh, data)
end

function M:balatroGameHandleRoomAward(saveId,id,handleType,category)
    local data = {saveId = saveId,id = id,handleType = handleType,category = category}
    HttpUtil.MjGamePost("lobbys/balatroGameHandleRoomAward", data, RSP.balatroGameHandleRoomAward, data,true,true,true)
end

function M:balatroGameHandBook()
    local data = nil
    HttpUtil.MjGamePost("lobbys/balatroGameHandBook", data, RSP.balatroGameHandBook, data) 
end

function M:balatroGameSortSkill(saveId,idList)
    local data = {saveId = saveId,idList = idList}
    HttpUtil.MjGamePost("lobbys/balatroGameSortSkill", data, RSP.balatroGameSortSkill, data) 
end

function M:balatroGameUsePropItem(saveId,id,nodeId)
    local data = {saveId = saveId,id = id,nodeId = nodeId}
    HttpUtil.MjGamePost("lobbys/balatroGameUsePropItem", data, RSP.balatroGameUsePropItem, data) 
end

function M:balatroGameBackpackInfo(saveId)
    local data = {saveId = saveId}
    HttpUtil.MjGamePost("lobbys/balatroGameBackpackInfo", data, RSP.balatroGameBackpackInfo, data) 
end

function M:balatroGameLeaveShop(saveId)
    local data = {saveId = saveId}
    HttpUtil.MjGamePost("lobbys/balatroGameLeaveShop", data, RSP.balatroGameLeaveShop, data,true,false,true) 
end

function M:anniversary4GameInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversary4GameInfo", data, RSP.anniversary4GameInfo, data) 
end

function M:anniversary4Rank(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversary4Rank", data, RSP.anniversary4Rank, data) 
end

function M:anniversary4RankAll(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversary4RankAll", data, RSP.anniversary4RankAll, data) 
end


--region-----------------------------------------RSP----------------------------
function RSP.balatroTestCreateRoom(ret_data,req_data)

    Event.Brocast(NetEvt.balatroTestCreateRoom,ret_data.data,req_data)
end

function RSP.balatroGetRoomInfo(ret_data,req_data,is_time_out)

    if is_time_out then
        --重试
        Event.Brocast(InternalEvt.skill_mahjong_req_time_out,"getRoom",req_data)
        return
    end

    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end

    _instance.room_id = ret_data.data.roomId
    _instance.game_start_data = ret_data.data
    local list = {}
    _instance.origin_bao_list = {}
    for k,flag in pairs(ret_data.data.baoCardList or {}) do
        local _flag = GameHelper.IndicateToBaoPai(flag & 0xFF, 4,EnumDefine.GameModeType.Normal)
        table.insert(list,_flag)
        table.insert(_instance.origin_bao_list,flag)
    end
    _instance.bao_list = list
   Event.Brocast(NetEvt.balatroGetRoomInfo,ret_data.data,req_data)
end

function RSP.balatroRefreshBuild(ret_data,req_data)
    Event.Brocast(NetEvt.balatroRefreshBuild,ret_data.data,req_data)
end

function RSP.balatroBuildCards(ret_data,req_data)
    _instance.game_start_data = ret_data.data
    _instance.current_action_data = ret_data.data.currentAction
    Event.Brocast(NetEvt.balatroBuildCards,ret_data.data,req_data)
end

function RSP.balatroRoomNext(ret_data,req_data,is_time_out)
    if is_time_out then
        --重试
        Event.Brocast(InternalEvt.skill_mahjong_req_time_out,"roomNext",req_data)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end

    local data = ret_data.data
    _instance.next_action_data = data
    local eventList = data.eventList
    for k,v in pairs(eventList or {}) do
        if v.eventType == 2 then
            --杠宝牌
            local card_data = v.card
            local _flag = GameHelper.IndicateToBaoPai(card_data.card & 0xFF, 4,EnumDefine.GameModeType.Normal)
            table.insert(_instance.bao_list,_flag)
            table.insert(_instance.origin_bao_list,card_data.card)
        end
    end
    Event.Brocast(NetEvt.balatroRoomNext,ret_data.data,req_data)
end

function RSP.balatroRoomDoAction(ret_data,req_data,is_time_out)

    local data = ret_data.data
    _instance.next_action_data = data
    local eventList = data.eventList
    for k,v in pairs(eventList or {}) do
        if v.eventType == 2 then
            --杠宝牌
            local card_data = v.card
            local _flag = GameHelper.IndicateToBaoPai(card_data.card & 0xFF, 4,EnumDefine.GameModeType.Normal)
            table.insert(_instance.bao_list,_flag)
            table.insert(_instance.origin_bao_list,card_data.card)
        end
    end
    Event.Brocast(NetEvt.balatroRoomDoAction,ret_data.data,req_data) 
end

function RSP.balatroGetBuildTingInfo(ret_data,req_data)
    Event.Brocast(NetEvt.balatroGetBuildTingInfo,ret_data.data,req_data) 
end

function RSP.balatroGameSell(ret_data,req_data)

    local data = ret_data.data
    _instance.skill_list = data.skillList
    _instance.prop_list = data.propItemList
    _instance.skill_limit = data.skillLimit
    _instance.prop_limit = data.propItemLimit
    _instance.coin_count = data.coins
    Event.Brocast(NetEvt.balatroGameSell,ret_data.data,req_data) 
end

function RSP.balatroGameGiftDone(ret_data,req_data)
    Event.Brocast(NetEvt.balatroGameGiftDone,ret_data.data,req_data) 
end

function RSP.balatroGameHandleGiftItem(ret_data,req_data)
    
    Event.Brocast(NetEvt.balatroGameHandleGiftItem,ret_data.data,req_data) 
end

function RSP.balatroGameStartRoom(ret_data,req_data)
    _instance.room_id = ret_data.data.roomId
    _instance.game_start_data = ret_data.data
    local list = {}
    _instance.origin_bao_list = {}
    for k,flag in ipairs(ret_data.data.baoCardList or {}) do
        local _flag = GameHelper.IndicateToBaoPai(flag & 0xFF, 4,EnumDefine.GameModeType.Normal)
        table.insert(list,_flag)
        table.insert(_instance.origin_bao_list,flag)
    end
    _instance.bao_list = list
    Event.Brocast(NetEvt.balatroGameStartRoom,ret_data.data,req_data) 
end

function RSP.balatroGetGame(ret_data,req_data,is_time_out)

    if is_time_out then
        Event.Brocast(InternalEvt.skill_mahjong_req_time_out,"getGame",req_data)
        return
    end

    if ret_data.code == 370 then 
        return
    end

    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    _instance.pass_ids = {}
    for k,id in pairs(ret_data.data.passedNodeIds or {} ) do
        _instance.pass_ids[id] = id
    end
    _instance.map_id            = ret_data.data.mapId
    _instance.save_id           = ret_data.data.saveId
    _instance.root_data         = ret_data.data
    _instance.skill_list        = ret_data.data.skillList
    _instance.skill_limit       = ret_data.data.skillLimit
    _instance.prop_list         = ret_data.data.propItems
    _instance.prop_limit        = ret_data.data.propItemLimit
    _instance.coin_count        = ret_data.data.coins
    _instance.hp                = ret_data.data.hp
    _instance.gameTime          = ret_data.data.gameTime
    _instance.shop_list         = ret_data.data.shopItems
    _instance.shop_refresh_cost = ret_data.data.shopRefreshCost
    _instance.map_level         = ret_data.data.mapLevel
    Event.Brocast(NetEvt.balatroGetGame,ret_data.data,req_data) 
end

function RSP.balatroCreateGame(ret_data,req_data)

    _instance.pass_ids = {}
    for k,id in pairs(ret_data.data.passedNodeIds or {} ) do
        _instance.pass_ids[id] = id
    end
    _instance.map_id            = ret_data.data.mapId
    _instance.save_id           = ret_data.data.saveId
    _instance.root_data         = ret_data.data
    _instance.skill_list        = ret_data.data.skillList
    _instance.skill_limit       = ret_data.data.skillLimit
    _instance.prop_list         = ret_data.data.propItems
    _instance.prop_limit        = ret_data.data.propItemLimit
    _instance.coin_count        = ret_data.data.coins
    _instance.hp                = ret_data.data.hp
    _instance.gameTime          = ret_data.data.gameTime
    _instance.shop_list         = ret_data.data.shopItems
    _instance.shop_refresh_cost = ret_data.data.shopRefreshCost
    _instance.map_level         = ret_data.data.mapLevel
    Event.Brocast(NetEvt.balatroCreateGame,ret_data.data,req_data) 
end

function RSP.balatroUsePropItem(ret_data,req_data)
    local list = {}
    for k,flag in pairs(ret_data.data.baoCardList or {}) do
        local _flag = GameHelper.IndicateToBaoPai(flag & 0xFF, 4,EnumDefine.GameModeType.Normal)
        table.insert(list,_flag)
    end
    _instance.bao_list = list
    _instance.origin_bao_list = ret_data.data.baoCardList  
    Event.Brocast(NetEvt.balatroUsePropItem,ret_data.data,req_data) 
end

function RSP.balatroRoomSortSkill(ret_data,req_data)
    
    Event.Brocast(NetEvt.balatroRoomSortSkill,ret_data.data,req_data) 
end

function RSP.balatroRoomSell(ret_data,req_data)

    Event.Brocast(NetEvt.balatroRoomSell,ret_data.data,req_data) 
end

function RSP.balatroDelGame(ret_data,req_data,is_time_out)

    if is_time_out then
        Event.Brocast(InternalEvt.skill_mahjong_req_time_out,"delGame",req_data)
        return
    end

    if ret_data.code == 370 then 
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    _instance:SetCacheSpeed(1)
    _instance:SetIgnoreBuildTip(false,0)
    Event.Brocast(NetEvt.balatroDelGame,ret_data.data,req_data) 
end

function RSP.balatroGameMoveOn(ret_data,req_data,is_time_out)

    if is_time_out then
        --重试
        Event.Brocast(InternalEvt.skill_mahjong_move_fail,true)
        return
    end

    if not GameModules.CheckHttpCode(ret_data, true) then
        Event.Brocast(InternalEvt.skill_mahjong_move_fail,false,true)
        return
    end
    local data = ret_data.data
    _instance.gameTime = data.gameTime
    _instance.move_done_event = data.currentEvent
    Event.Brocast(NetEvt.balatroGameMoveOn,ret_data.data,req_data) 
end

function RSP.balatroGameEventChoice(ret_data,req_data,is_time_out) 

    if is_time_out then
        --重试
        Event.Brocast(InternalEvt.skill_mahjong_req_time_out,"choice",req_data)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        local code = ret_data.code
        if code == 12 or code == 1 or code == 2 then
            Event.Brocast(InternalEvt.skill_mahjong_net_error,"choice")
        end
        return
    end

    local data = ret_data.data
    _instance.shop_list = data.shopItems
    _instance.shop_refresh_cost = data.shopRefreshCost
    _instance.hp = data.hp
    _instance.skill_list = data.skillList
    _instance.skill_limit = data.skillLimit
    _instance.prop_list = data.propItems
    _instance.prop_limit = data.propItemLimit
    _instance.coin_count = data.coins
    _instance.gameTime = data.gameTime
    Event.Brocast(NetEvt.balatroGameEventChoice,ret_data.data,req_data) 
end

function RSP.balatroGameHandleEventItem(ret_data,req_data,is_time_out)

    if is_time_out then
        --重试
        Event.Brocast(InternalEvt.skill_mahjong_req_time_out,"handleEventItem",req_data)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        local code = ret_data.code
        if code == 12 or code == 1 or code == 2 then
            Event.Brocast(InternalEvt.skill_mahjong_net_error,"handleEventItem")
        end
        return
    end

    local data = ret_data.data
    _instance.gameTime = data.gameTime
    _instance.hp = data.hp  
    _instance.skill_list = data.skillList
    _instance.skill_limit = data.skillLimit
    _instance.prop_list = data.propItems
    _instance.prop_limit = data.propItemLimit
    _instance.coin_count = data.coins
    _instance.shop_list = data.shopItems
    Event.Brocast(NetEvt.balatroGameHandleEventItem,data,req_data) 
end

function RSP.balatroGameShopBuy(ret_data,req_data)
    local data = ret_data.data
    _instance.shop_list = data.shopItems
    _instance.skill_list = data.skillList
    _instance.prop_list = data.propItemList
    _instance.coin_count = data.coins
    _instance.skill_limit = data.skillLimit
    _instance.prop_limit = data.propItemLimit

    Event.Brocast(NetEvt.balatroGameShopBuy,ret_data.data,req_data) 
end

function RSP.balatroGameShopRefresh(ret_data,req_data)
    local data                  = ret_data.data
    _instance.shop_list         = data.shopItems
    _instance.skill_list        = data.skillList
    _instance.prop_list         = data.propItemList
    _instance.coin_count        = data.coins
    _instance.shop_refresh_cost = data.shopRefreshCost

    Event.Brocast(NetEvt.balatroGameShopRefresh,ret_data.data,req_data) 
end

function RSP.balatroGameHandleRoomAward(ret_data,req_data,is_time_out)

    if is_time_out then
        --重试
        Event.Brocast(InternalEvt.skill_mahjong_req_time_out,"handleRoomAward",req_data)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        local code = ret_data.code
        if code == 12 or code == 1 or code == 2 then
            Event.Brocast(InternalEvt.skill_mahjong_net_error,"handleRoomAward")
        end
        return
    end

    local data = ret_data.data
    _instance.skill_list  = data.skillList
    _instance.prop_list   = data.propItemList
    _instance.coin_count  = data.coins
    _instance.game_award  = data.roomAward
    _instance.skill_limit = data.skillLimit
    _instance.prop_limit  = data.propItemLimit

    if req_data.category ~= SkillItemCategory.Coins then
        UIHelper.HideView(UIViewDef.SkillMahjongGetReward)
    end
    if req_data.category == SkillItemCategory.RoomAward then
        Event.Brocast(InternalEvt.skill_mahjong_war_back_trigger)
    end
    Event.Brocast(NetEvt.balatroGameHandleRoomAward,ret_data.data,req_data) 
end

function RSP.balatroGameHandBook(ret_data,req_data)
    _instance.book_data = ret_data.data
    Event.Brocast(NetEvt.balatroGameHandBook,ret_data.data,req_data) 
end

function RSP.balatroGameSortSkill(ret_data,req_data)
    Event.Brocast(NetEvt.balatroGameSortSkill,ret_data.data,req_data) 
end

function RSP.balatroGameUsePropItem(ret_data,req_data)
    _instance.map_id  = ret_data.data.mapId
    _instance.save_id = ret_data.data.saveId
    _instance.root_data = ret_data.data
    _instance.skill_list = ret_data.data.skillList
    _instance.skill_limit = ret_data.data.skillLimit
    _instance.prop_list = ret_data.data.propItems
    _instance.prop_limit = ret_data.data.propItemLimit
    _instance.coin_count = ret_data.data.coins
    _instance.hp = ret_data.data.hp
    _instance.gameTime = ret_data.data.gameTime
    Event.Brocast(NetEvt.balatroGameUsePropItem,ret_data.data,req_data) 
end

function RSP.balatroGameBackpackInfo(ret_data,req_data)
    _instance.pack_data = ret_data.data
    Event.Brocast(NetEvt.balatroGameBackpackInfo,ret_data.data,req_data) 
end

function RSP.balatroGameLeaveShop(ret_data,req_data,is_time_out)

    if is_time_out then
        --重试
        Event.Brocast(InternalEvt.skill_mahjong_req_time_out,"outshop",req_data)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end

    Event.Brocast(NetEvt.balatroGameLeaveShop,ret_data.data,req_data) 
end

function RSP.anniversary4GameInfo(ret_data,req_data)
    _instance.game_enter_data = ret_data.data
    Event.Brocast(NetEvt.anniversary4GameInfo,ret_data.data,req_data)  
end

function RSP.anniversary4Rank(ret_data,req_data)
    _instance.rank_data = ret_data.data
    Event.Brocast(NetEvt.anniversary4Rank,ret_data.data,req_data)  
end

function RSP.anniversary4RankAll(ret_data,req_data)
    _instance.all_rank_data = ret_data.data
    Event.Brocast(NetEvt.anniversary4RankAll,ret_data.data,req_data)  
end

--endregion--------------------------------------RSP----------------------------


return M


