--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/10/18 14:28:23
    Comment: 
]]
local M = class()
--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.halloweenInfo = "halloweenInfo"
InternalEvt.halloweenReceiveAward = "halloweenReceiveAward"
InternalEvt.halloweenShopInfo = "halloweenShopInfo"
InternalEvt.halloweenShopBuy = "halloweenShopBuy"
InternalEvt.halloweenSendInfo = "halloweenSendInfo"
InternalEvt.halloweenSendCandy = "halloweenSendCandy"
local _instance
local chapter_cfgs = {
    [10002] = {"story_800151","story_800152","story_800153","story_800154","story_800155","story_800156"},
    [10007] = {"story_800131","story_800132","story_800133","story_800134","story_800135","story_800136"},
    [10009] = {"story_800121","story_800122","story_800123","story_800124","story_800125","story_800126"},
    [10021] = {"story_800111","story_800112","story_800113","story_800114","story_800115","story_800116"},
    [10022] = {"story_800141","story_800142","story_800143","story_800144","story_800145","story_800146"},
    [0] = {"story_800101"}
}
--初始化
function M:Init()
    _instance = self
    self.main_page_data = nil
    self.task_list_data = nil
    self.shop_data = nil
    self.send_gift_data = nil
    self.cache_reward = nil
    self.chapter_data = {}
end

function M:GetFirstEnterAct()
    local i = csharp.PlayerPrefs.GetInt(PrefsKey.halloween_first_enter, 0)
    return i == 0
end

function M:SetFirstEnterActDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.halloween_first_enter, 1)
end

function M:GetMainPageData()
    return self.main_page_data
end

function M:GetTaskListData()
    return self.task_list_data
end

function M:GetShopData()
    return self.shop_data
end

function M:GetSendGiftData()
    return self.send_gift_data
end

function M:GetCacheReward()
    return self.cache_reward
end

function M:ClearCacheReward()
    self.cache_reward = nil
end

function M:GetSendTimes(role_id)
    if role_id == 0 then
        return 1
    end
    for k,v in pairs(self.send_gift_data or {}) do
        if v.roleId == role_id then
            return v.times
        end
    end
    return 0
end

function M:UpdateItemNums(pumpkin_num,candy_num)
    if self.main_page_data == nil then
        return 
    end
    self.main_page_data.pumpkinNum = pumpkin_num
    self.main_page_data.candyNum = candy_num
end

--获取章节和标题数据
function M:GetStoryChapterData(role_id)
    if self.chapter_data[role_id] then
        return self.chapter_data[role_id] 
    else
        local chapter_list = {}
        for idx,v in pairs(chapter_cfgs[role_id] or {}) do
            local config = Configuration[v]
            local title = config.title
            local item = {
                chapter = idx,
                title = title,
                role = role_id,
            }
            table.insert(chapter_list,item)
        end
        self.chapter_data[role_id] = chapter_list 
        return chapter_list
    end
end

function M:GetStoryConfig(role_id,chapter_idx)
    local config_name = chapter_cfgs[role_id][chapter_idx]
    return Configuration[config_name]
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

--region-----------------------------------------REQ----------------------------
function M:halloweenInfo(activityId,ignore)
    local data = {activityId = activityId}
    local data2 = {activityId = activityId,ignore = ignore} 
    HttpUtil.MjGamePost("activity/halloweenInfo", data, RSP.halloweenInfo, data2)
end

function M:halloweenReceiveAward(activityId,taskId,category)
    local data = {activityId = activityId,id = taskId,category = category}
    HttpUtil.MjGamePost("activity/halloweenReceiveAward", data, RSP.halloweenReceiveAward, data)
end

function M:halloweenShopInfo(activityId,ignore)
    local data = {activityId = activityId}
    local data2 = {activityId = activityId,ignore = ignore} 
    HttpUtil.MjGamePost("activity/halloweenShopInfo", data, RSP.halloweenShopInfo, data2)
end

function M:halloweenShopBuy(activityId,id,num)
    local data = {activityId = activityId,id = id,num = num}
    HttpUtil.MjGamePost("activity/halloweenShopBuy", data, RSP.halloweenShopBuy, data)
end

function M:halloweenSendInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/halloweenSendInfo", data, RSP.halloweenSendInfo, data)
end

function M:halloweenSendCandy(activityId,roleId)
    local data = {activityId = activityId,roleId = roleId}
    HttpUtil.MjGamePost("activity/halloweenSendCandy", data, RSP.halloweenSendCandy, data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.halloweenInfo(ret_data,req_data)
    if ret_data.data then
        _instance.main_page_data = ret_data.data
        _instance.task_list_data = ret_data.data.dailyProgress
    end
    Event.Brocast(InternalEvt.halloweenInfo,ret_data.data,req_data)
end

function RSP.halloweenReceiveAward(ret_data,req_data)

    local has_other_finish = false
    for k,v in pairs(_instance.task_list_data or {}) do
        if v.id == req_data.id then
            v.status = EnumDefine.TaskStatus.Received
        else
            if v.status == EnumDefine.TaskStatus.Finish then
                has_other_finish = true
            end
        end
    end
    --没有任何可以领取的了
    if not has_other_finish then
        _instance.main_page_data.dailyTaskRed = false
    end
    Event.Brocast(InternalEvt.halloweenReceiveAward,ret_data,req_data)
end

function RSP.halloweenShopInfo(ret_data,req_data)
    if ret_data.data then
        _instance.shop_data = ret_data.data
    end
    Event.Brocast(InternalEvt.halloweenShopInfo,ret_data.data,req_data)
end

function RSP.halloweenShopBuy(ret_data,req_data)
    Event.Brocast(InternalEvt.halloweenShopBuy,ret_data,req_data)
end

function RSP.halloweenSendInfo(ret_data,req_data)
    if ret_data.data then
        _instance.send_gift_data = ret_data.data
    end
    Event.Brocast(InternalEvt.halloweenSendInfo,ret_data.data,req_data)
end

function RSP.halloweenSendCandy(ret_data,req_data)
    if ret_data.data then
        _instance.cache_reward = ret_data.data
    end
    --赠送数量+ 1
    if _instance.send_gift_data then
        for k,v in pairs(_instance.send_gift_data or {}) do
            if v.roleId == req_data.roleId then
                v.times = v.times + 1
                break
            end
        end
    end
    Event.Brocast(InternalEvt.halloweenSendCandy,ret_data.data,req_data)
end

--endregion--------------------------------------RSP----------------------------

return M
