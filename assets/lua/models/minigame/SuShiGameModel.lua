--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/08/14 10:43:08
    Comment:    寿司小游戏
]]
local M = class()
--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.gameCanteenInfo             = "gameCanteenInfo"
NetEvt.gameCanteenRank             = "gameCanteenRank"
NetEvt.gameCanteenRankAll          = "gameCanteenRankAll"
NetEvt.gameCanteenReceiveTaskAward = "gameCanteenReceiveTaskAward"
NetEvt.gameCanteenResult           = "gameCanteenResult"
NetEvt.gameCanteenUserItemInfo     = "gameCanteenUserItemInfo"
NetEvt.gameCanteenUpgradeItem      = "gameCanteenUpgradeItem"


InternalEvt.on_sushi_component_select = "on_sushi_component_select"
InternalEvt.on_drink_select           = "on_drink_select"
InternalEvt.on_customer_select        = "on_customer_select"
InternalEvt.on_sushi_select           = "on_sushi_select"
InternalEvt.on_sushi_clean            = "on_sushi_clean"
InternalEvt.on_sushi_game_ctrl        = "on_sushi_game_ctrl"
InternalEvt.on_plate_select           = "on_plate_select"
InternalEvt.on_update_fever           = "on_update_fever"
InternalEvt.on_clean_plate_done       = "on_clean_plate_done"
InternalEvt.on_customer_pay           = "on_customer_pay"
InternalEvt.on_customer_leave         = "on_customer_leave"
InternalEvt.on_sushi_apply_done       = "on_sushi_apply_done"
InternalEvt.on_sushi_obj_select       = "on_sushi_obj_select"
local _instance
--初始化
function M:Init()
    _instance = self
    self.game_info_data = nil
    self.rank_data = nil
    self.rank_all_data = nil
    self.shop_data = nil
    self.sushi_const_config = nil
    self.sushi_rate_config = nil
    self.sushi_item_config = nil
    self.item_dic = nil
end
--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:InitCfg(outside_cfg)
    if outside_cfg then

        local paths = {

            {
                id = 1,
                path = "D:/GameCfg/sushi_const_config.lua",
            },
            {
                id = 2,
                path = "D:/GameCfg/sushi_item_config.lua",
            },
            {
                id = 3,
                path = "D:/GameCfg/sushi_rate_config.lua",
            }
        }

        for k,item in pairs(paths or {}) do
            local  file = io.open(item.path, "r")
            io.input(file)
            local str_tb = io.read("*a")
            local stringToTable = function(str)
               local _result = loadstring(str)
               return _result()
            end
            local newtb = stringToTable(str_tb)

            if item.id == 1 then
                local cfgs = {}
                for k,v in pairs(newtb or {}) do
                    cfgs[v.name] = v
                end
                self.sushi_const_config = cfgs
            end

            if item.id == 2 then
                local cfgs = {}
                for k,v in pairs(newtb or {}) do
                    cfgs[v.id] = v
                end
                self.sushi_item_config = cfgs
            end

            if item.id == 3 then
                local levels = {[0] = {},[1] = {},[2] = {}}
                for k,v in pairs(newtb or {}) do
                
                    if v.level == 0 then
                        table.insert(levels[0],v)
                    end
                    if v.level == 1 then
                        table.insert(levels[1],v)
                    end
                    if v.level == 2 then
                        table.insert(levels[2],v)
                    end
                end
                table.sort(levels[0],function (a,b)
                    return a.rate < b.rate
                end)
                table.sort(levels[1],function (a,b)
                    return a.rate < b.rate
                end)
                table.sort(levels[2],function (a,b)
                    return a.rate < b.rate
                end)
                self.sushi_rate_config = levels
            end
        end
    else
        self.sushi_const_config = Configuration.sushi_const_config
        self.sushi_item_config  = Configuration.sushi_item_config
        self.sushi_rate_config  = Configuration.sushi_rate_config
    end
end

function M:GetConstFloatByName(name)
    local cfg = self.sushi_const_config[name]
    return cfg.value1
end

function M:GetConstTableByName(name)
    local cfg = self.sushi_const_config[name]
    return cfg.value2 
end

function M:GetOderRate(star)    
    local cfg = self.sushi_rate_config[star]
    return cfg
end

function M:GetItemPrice(id,shop_star)
    local item_cfg = self.sushi_item_config[id]
    if shop_star == 0 then
        return item_cfg.price_0
    end
    if shop_star == 1 then
        return item_cfg.price_1
    end
    if shop_star == 2 then
        return item_cfg.price_2 
    end    
    return 0
end

function M:GetGameInfoData()
    return self.game_info_data
end

function M:GetRankData()
    return self.rank_data
end

function M:GetRankAllData()
    return self.rank_all_data
end

function M:GetShopData()
    return self.shop_data
end

--获取物品是否解锁
function M:GetItemUnLocked(id)
    if self.item_dic == nil then
        return false
    end
    local data = self.item_dic[id]
    return data.unlock
end

--获取物品等级
function M:GetItemLevel(id)
    if self.item_dic == nil then
        return 0
    end
    local data = self.item_dic[id]
    return data.level
end

function M:GetResultData()
    return self.result_data
end

--endregion--------------------------------------REQ---------------------------
function M:gameCanteenInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/gameCanteenInfo", data, RSP.gameCanteenInfo, data)
end

function M:gameCanteenRank(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/gameCanteenRank", data, RSP.gameCanteenRank, data)  
end

function M:gameCanteenRankAll(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/gameCanteenRankAll", data, RSP.gameCanteenRankAll, data)  
end

function M:gameCanteenReceiveTaskAward(activityId,id,category,rewards)
    local data = {activityId = activityId,id = id,category = category}
    local data2 =  {activityId = activityId,id = id,category = category,rewards = rewards}
    HttpUtil.MjGamePost("activity/gameCanteenReceiveTaskAward", data, RSP.gameCanteenReceiveTaskAward, data2)  
end

function M:gameCanteenResult(userId,activityId,score,time,orderNum,comboNum)
    score = math.floor(score)
    time = math.floor(time)
    local verify = string.format("%s_%s_%s_%s_%s_OADISNHY@2GY@RHZ",userId,activityId,score,orderNum,comboNum)
    verify = csharp.Util.md5(verify)
    local data = {activityId = activityId,score = score,time = time,verify = verify,orderNum = orderNum,comboNum = comboNum}
    HttpUtil.MjGamePost("activity/gameCanteenResult", data, RSP.gameCanteenResult, data)  
end

function M:gameCanteenUserItemInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/gameCanteenUserItemInfo", data, RSP.gameCanteenUserItemInfo, data)  
end

function M:gameCanteenUpgradeItem(activityId,itemId)
    local data = {activityId = activityId,itemId = itemId}
    HttpUtil.MjGamePost("activity/gameCanteenUpgradeItem", data, RSP.gameCanteenUpgradeItem, data)  
end

--region-----------------------------------------RSP----------------------------

function RSP.gameCanteenInfo(ret_data,req_data)
    _instance.game_info_data = ret_data.data
    Event.Brocast(NetEvt.gameCanteenInfo,ret_data.data,req_data)
end

function RSP.gameCanteenRank(ret_data,req_data)
    _instance.rank_data = ret_data.data
    Event.Brocast(NetEvt.gameCanteenRank,ret_data.data,req_data)
end

function RSP.gameCanteenRankAll(ret_data,req_data)
    _instance.rank_all_data = ret_data.data
    Event.Brocast(NetEvt.gameCanteenRankAll,ret_data.data,req_data)
end

function RSP.gameCanteenReceiveTaskAward(ret_data,req_data)

    local rewards = req_data.rewards
    if rewards then
        CommonHelper.ShowReward(rewards) 
    end
    Event.Brocast(NetEvt.gameCanteenReceiveTaskAward,ret_data.data,req_data)
end

function RSP.gameCanteenResult(ret_data,req_data)
   
    _instance.result_data = ret_data.data
    Event.Brocast(NetEvt.gameCanteenResult,ret_data.data,req_data)
end

function RSP.gameCanteenUserItemInfo(ret_data,req_data)
    _instance.shop_data = ret_data.data
    if ret_data.data then
        _instance.item_dic = {}
        for k,v in pairs(ret_data.data.itemList or {}) do
            _instance.item_dic[v.itemId] = v
        end
    end

    Event.Brocast(NetEvt.gameCanteenUserItemInfo,ret_data.data,req_data)
end

function RSP.gameCanteenUpgradeItem(ret_data,req_data)
    Event.Brocast(NetEvt.gameCanteenUpgradeItem,ret_data.data,req_data)
end

--endregion--------------------------------------RSP----------------------------

return M


