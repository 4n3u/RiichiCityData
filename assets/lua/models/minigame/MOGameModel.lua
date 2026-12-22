--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/01/10 10:43:08
    Comment:    雨之回忆
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.rainMemRewardProgress     = "rainMemRewardProgress"
InternalEvt.rainMemReceiveRewardAward = "rainMemReceiveRewardAward"
InternalEvt.rainMemGameInfo           = "rainMemGameInfo"
InternalEvt.rainMemGameSwitchRole     = "rainMemGameSwitchRole"
InternalEvt.rainMemGameRollDice       = "rainMemGameRollDice"
InternalEvt.rainMemGameShopBuy        = "rainMemGameShopBuy"
InternalEvt.rainMemGameEventSelect    = "rainMemGameEventSelect"
InternalEvt.rainMemGameDoneGrid       = "rainMemGameDoneGrid"
InternalEvt.rainMemGameGoto           = "rainMemGameGoto"
InternalEvt.rainMemGetOne             = "rainMemGetOne"
InternalEvt.refreshMemRedPoint        = "refreshMemRedPoint"
InternalEvt.refreshDiceRedPoint       = "refreshDiceRedPoint"
InternalEvt.collectionMemDone         = "collectionMemDone"

local _instance
--初始化
function M:Init()
    _instance = self
    self.game_data = nil
    self.result_data = nil
    self.reward_data = nil
    self.add_memory_list = {}
    self.is_done_shop = true
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun
function M:GetGameData()
    return self.game_data
end

function M:GetUseRoleId()
    local game_data = self.game_data
    if game_data == nil then
        return
    end
    return game_data.roleId
end

function M:GetResultData()
    return self.result_data
end

function M:CleanResultData()
    self.result_data = nil
end

function M:GetRoleMemoryNum(role_id)
    local game_data = self.game_data
    if game_data == nil then
        return 0
    end
    for k,v in pairs(game_data.roleMementoList or {}) do
        if v.roleId == role_id then
            return v.count
        end
    end
    return 0
end


function M:GetIsPass()
    local game_data = self.game_data
    if game_data == nil then
        return false
    end
    local is_pass = true
    for k,v in pairs(game_data.roleMementoList or {}) do
        if v.count < 5 then
            is_pass = false
            break
        end
    end
    return is_pass
end

function M:GetRewardData()

    return self.reward_data
end

function M:PushMemoryCollect(role_id)
    if self.game_data == nil then
        return
    end
    local cur_num = self:GetRoleMemoryNum(role_id)
    if cur_num >= self.game_data.roleMementoMaxCount then
        return
    end
    local aim_role = nil
    for k,v in pairs(self.game_data.roleMementoList or {}) do
        if v.roleId == role_id then
            aim_role = v
            break
        end
    end
    if aim_role then
        local origin_me = aim_role.count
        aim_role.count = cur_num + 1
        --记录这个是未读的
        if self.add_memory_list[role_id] == nil then
            self.add_memory_list[role_id] = {}
        end
        self.add_memory_list[role_id][cur_num + 1] = false
        Event.Brocast(InternalEvt.rainMemGetOne,role_id,aim_role.count)
    end
    --总收集的数量
    local count = self:GetAllCollectNum()
    if count >= 20 then
        Event.Brocast(InternalEvt.collectionMemDone)
    end
end

function M:GetAllCollectNum()
    if self.game_data == nil then
        return 0
    end
    local count = 0
    for k,v in pairs(self.game_data.roleMementoList or {}) do
        count = count + v.count
    end
    return count
end

function M:CleanCollectNum()
    self.add_memory_list = {}
end

function M:GetUnReadStoryNum(role_id)
    if self.add_memory_list[role_id] == nil then
        return 0
    end
    local num = 0
    for k,v in pairs(self.add_memory_list[role_id]) do
        if v == false then
            num = num + 1
        end
    end
    return num
end

function M:GetRoleStoryNameFromCollect(role_id,idx)
    --需要倒过来
    local total = self:GetRoleMemoryNum(role_id)
    local aim_idx = total - idx + 1
    --标记这个已读
    if self.add_memory_list[role_id] then
        self.add_memory_list[role_id][aim_idx] = true
    end
    local cfg = self:GetRoleCfgByRoleId(role_id)
    if cfg and cfg.story then
        return cfg.story[aim_idx]
    end
    return nil
end

function M:CleanCollectStory()
    self.collect_memory = {}
end

function M:SetFouceTipPopDone()
   csharp.PlayerPrefs.SetInt(PrefsKey.mo_fouse_change_role, 1) 
end

function M:GetFouceTipPop()
   local i = csharp.PlayerPrefs.GetInt(PrefsKey.mo_fouse_change_role, 0) 
   return i == 0
end

function M:GetNeedPopSwitchTip()
    local i = csharp.PlayerPrefs.GetInt(PrefsKey.mo_change_role_tip, 0)
    return i == 0
end

function M:SetNeedPopSwitchDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.mo_change_role_tip, 1)
end

function M:GetFirstEnterSpace()
    local i = csharp.PlayerPrefs.GetInt(PrefsKey.mo_first_enter_space_part, 0)
    return i == 0
end

function M:SetFirstEnterSpaceDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.mo_first_enter_space_part, 1)
end

function M:GetRoleCfgByRoleId(role_id)
    local role_cfg = Configuration.mo_game_config.RoleCfg
    for idx,v in pairs(role_cfg) do
        if v.roleId == role_id then
            return v,idx
        end
    end
end

function M:GetRoleCfgByIdx(idx)
    local role_cfg = Configuration.mo_game_config.RoleCfg
    return role_cfg[idx]
end

function M:GetRoleCfg()
    local role_cfg = Configuration.mo_game_config.RoleCfg
    return role_cfg
end

function M:GetHasRewardRedPoint()
    local has_red = false
    for k,v in pairs(self.reward_data or {}) do
        if v.status == EnumDefine.TaskStatus.Finish then
            has_red = true
            break
        end
    end
    return has_red
end

function M:ComeHome()
    local view_list = {
        UIViewDef.MemoriesOfRainGame,
        UIViewDef.MemoryRainTask,
        UIViewDef.MemoryRainMain,
        UIViewDef.MemoryRainDiary,
        UIViewDef.MemoriesOfRainStory
    }
    for _,v in pairs(view_list or {}) do
        if UIHelper.IsViewShow(v) then
            UIHelper.HideView(v)
        end
    end
end

function M:GetDoneShop()
    return self.is_done_shop
end

function M:SetShopState(flag)
    self.is_done_shop = flag
end

--endregion--------------------------------------REQ---------------------------

function M:rainMemRewardProgress(activityId,category)
    local data = {activityId = activityId,category = category}
    HttpUtil.MjGamePost("activity/rainMemTaskProgress", data, RSP.rainMemRewardProgress, data)
end

function M:rainMemReceiveRewardAward(activityId,id,category)    
    local data = {activityId = activityId,id = id,category = category}
    HttpUtil.MjGamePost("activity/rainMemReceiveTaskAward", data, RSP.rainMemReceiveRewardAward, data)
end

function M:rainMemGameInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/rainMemGameInfo", data, RSP.rainMemGameInfo, data)
end

function M:rainMemGameSwitchRole(activityId,roleId,fouse)
    local data = {activityId = activityId,roleId = roleId,fouse = fouse}
    HttpUtil.MjGamePost("activity/rainMemGameSwitchRole", data, RSP.rainMemGameSwitchRole, data)
end

function M:rainMemGameRollDice(activityId,use)
    local data = {activityId = activityId,use = use}
    HttpUtil.MjGamePost("activity/rainMemGameRollDice", data, RSP.rainMemGameRollDice, data)
end

function M:rainMemGameGoto(activityId,gridId)
    local data = {activityId = activityId,gridId = gridId}
    HttpUtil.MjGamePost("activity/rainMemGameGoto", data, RSP.rainMemGameGoto, data)
end

function M:rainMemGameShopBuy(activityId,id,num)
    local data = {activityId = activityId,id = id,num = num}
    HttpUtil.MjGamePost("activity/rainMemGameShopBuy", data, RSP.rainMemGameShopBuy, data)
end

function M:rainMemGameEventSelect(activityId,eventId)
    local data = {activityId = activityId,eventId = eventId}
    HttpUtil.MjGamePost("activity/rainMemGameEventSelect", data, RSP.rainMemGameEventSelect, data)
end

function M:rainMemGameDoneGrid(activityId,done_shop,to_dice,dice_type)
    local data = {activityId = activityId,done_shop = done_shop,to_dice = to_dice,dice_type = dice_type}
    HttpUtil.MjGamePost("activity/rainMemGameDoneGrid", data, RSP.rainMemGameDoneGrid, data)
end

--region-----------------------------------------RSP----------------------------

function RSP.rainMemRewardProgress(ret_data,req_data)
    _instance.reward_data = ret_data.data
    Event.Brocast(InternalEvt.rainMemRewardProgress,ret_data,req_data)
    Event.Brocast(InternalEvt.refreshMemRedPoint)
end

function RSP.rainMemReceiveRewardAward(ret_data,req_data)
    local rewards = {}
    if _instance.reward_data then
        local aim_task = nil
        if req_data.id then
            for k,v in pairs(_instance.reward_data or {}) do
                if v.id == req_data.id then
                    v.status = EnumDefine.TaskStatus.Received
                    aim_task = v
                    break
                end
            end
        end

        if aim_task then
            local awards = {}
            for _, award_data in ipairs(aim_task.award) do
                awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
            end
            rewards = awards
        end
    end
    Event.Brocast(InternalEvt.rainMemReceiveRewardAward,ret_data,req_data,rewards)
    Event.Brocast(InternalEvt.refreshMemRedPoint)
end

function RSP.rainMemGameInfo(ret_data,req_data)
    _instance.game_data = ret_data.data
    Event.Brocast(InternalEvt.rainMemGameInfo,ret_data,req_data)
end

function RSP.rainMemGameSwitchRole(ret_data,req_data)
   if _instance.game_data then
        if req_data.roleId then
            _instance.game_data.roleId = req_data.roleId
        end
   end 
   Event.Brocast(InternalEvt.rainMemGameSwitchRole,ret_data.data,req_data)
end

function RSP.rainMemGameRollDice(ret_data,req_data)
   
    local back_data = ret_data.data

    if back_data then
        --这里处理下，
        if _instance.game_data then
            --这时候还没跳（相当于跳出当前地图）
            if _instance.game_data.mapId ~= back_data.mapId then
                back_data.gridId = 18
            end
        end
    end

    _instance.result_data = back_data
    if _instance.game_data then
        if back_data then
             --晴天娃娃
            local origin_count = _instance.game_data.sunnyDollCount 
            _instance.game_data.sunnyDollCount = origin_count + back_data.sunnyDollAdd
            --重新计算消耗
            if req_data.use == 2 then
                --物品变少，不需要同步
            elseif req_data.use == 1 then
                local origin_strenght = _instance.game_data.strength
                origin_strenght = origin_strenght -_instance.game_data.rollDiceCostStrength
                _instance.game_data.strength = origin_strenght
            elseif req_data.use == 3 then
                --使用免费
                local free_time = _instance.game_data.rollDiceFreeTimes
                free_time = free_time - 1
                _instance.game_data.rollDiceFreeTimes = math.min(free_time,0)
            end
        end
    end
    Event.Brocast(InternalEvt.rainMemGameRollDice,back_data,req_data)
    Event.Brocast(InternalEvt.refreshDiceRedPoint)
end

function RSP.rainMemGameGoto(ret_data,req_data)
    if ret_data.data then
        if _instance.game_data then
            if _instance.game_data.mapId ~= ret_data.data.mapId then
                ret_data.data.gridId = 18
            end
            local origin_count = _instance.game_data.sunnyDollCount or 0 
            _instance.game_data.sunnyDollCount = origin_count + ret_data.data.sunnyDollAdd
        end
    end
    _instance.result_data = ret_data.data
    Event.Brocast(InternalEvt.rainMemGameGoto,ret_data.data,req_data)
end

function RSP.rainMemGameShopBuy(ret_data,req_data)
    --view界面同步数据了
    Event.Brocast(InternalEvt.rainMemGameShopBuy,ret_data,req_data)
end

function RSP.rainMemGameEventSelect(ret_data,req_data)
    --这里需要同步effect_Id
    if _instance.game_data then
        local back_data = ret_data.data
        if back_data then
            for k,v in pairs(back_data.awardList or {}) do
                if v.effectId == 100 then
                    local origin_count = _instance.game_data.rollDiceFreeTimes
                    _instance.game_data.rollDiceFreeTimes = origin_count + 1
                    break
                end

                if v.effectId == 101 then

                end
            end
        end
    end
    Event.Brocast(InternalEvt.rainMemGameEventSelect,ret_data.data,req_data)
    Event.Brocast(InternalEvt.refreshDiceRedPoint)
end

function RSP.rainMemGameDoneGrid(ret_data,req_data)
    Event.Brocast(InternalEvt.rainMemGameDoneGrid,ret_data,req_data)
end

--endregion--------------------------------------RSP----------------------------
return M


