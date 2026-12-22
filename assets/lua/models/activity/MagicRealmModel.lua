--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2023/11/18 10:43:08
    Comment:    圣诞节活动
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.xmasV2Info             = "xmasV2Info"
InternalEvt.xmasV2DailyTaskInfo    = "xmasV2DailyTaskInfo"
InternalEvt.xmasV2ReceiveTaskAward = "xmasV2ReceiveTaskAward"
InternalEvt.xmasV2PocketInfo       = "xmasV2PocketInfo"
InternalEvt.xmasV2Draw             = "xmasV2Draw"
local _instance
--初始化
function M:Init()
    _instance = self
    self.main_page_data = nil  --主界面数据
    self.task_list_data = nil  --任务数据
    self.pocket_data    = nil  
    self.game_data      = nil
    self.rank_data      = nil
    self.luck_data      = nil  --抽獎結果
    self.is_ex_time     = false
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:GetStoryConfig()
    local cfg = Configuration.magic_realm_story
    return cfg
end

function M:GetFirstEnterAct()
    local i = csharp.PlayerPrefs.GetInt(PrefsKey.magic_realm_first_enter, 0)
    return i == 0
end

function M:SetFirstEnterActDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.magic_realm_first_enter, 1)
end

function M:SetIsExTime(flag)
    self.is_ex_time = flag
end

function M:GetIsExTime()
    return self.is_ex_time
end

function M:GetMainPageData()
    return self.main_page_data
end

function M:GetTaskListData()
    return self.task_list_data
end

function M:GetPocketData()
    return self.pocket_data
end

function M:GetGameData()
    return self.game_data
end

function M:GetRankData()
    return self.rank_data
end

function M:GetLuckData()
    return self.luck_data
end

function M:GetMagicCouponCount()
    if self.main_page_data == nil then
        return 0
    end
    local num = self.main_page_data.magicCoupon
    return num
end
--获取池子，没有抽的个数
function M:GetPocketLessCount()
    if self.pocket_data == nil then
        return 0
    end
    local count = 0
    for _,data in pairs(self.pocket_data.drawAwardList or {}) do
        if data.leftNum > 0 then
            count = count + data.leftNum
        end
    end
    return count
end

function M:ComeHome()
    local view_cfg = {
        UIViewDef.ActivityMagicRealmMain,
        UIViewDef.ActivityMagicRealmPocket,
        UIViewDef.ActivityMagicRealmRank,
        UIViewDef.ActivityMagicRealmTask,
        UIViewDef.ActivityMagicRealmTip,
        --游戏内容
        UIViewDef.MiniGameSimulatedEnter,
        UIViewDef.MiniGameSimulatedStart,
        UIViewDef.MiniGameSimulatedChoose,
        UIViewDef.MiniGameSimulatedBusiness,
        UIViewDef.MiniGameSimulatedSettlement,
        UIViewDef.MiniGameSimulatedEnd,
        UIViewDef.MiniGameSimulatedStory,
        UIViewDef.MiniGameSimulatedAchievement,
    }
    for _,v in pairs(view_cfg or {}) do
        if UIHelper.IsViewShow(v) then
            UIHelper.HideView(v)
        end
    end
end

--region-----------------------------------------REQ----------------------------
function M:xmasV2Info(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasV2Info", data, RSP.xmasV2Info, data)
end

function M:xmasV2DailyTaskInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/xmasV2DailyTaskInfo", data, RSP.xmasV2DailyTaskInfo, data)
end

function M:xmasV2ReceiveTaskAward(activityId,id,category)
    local data = {activityId = activityId,id = id,category = category}
    HttpUtil.MjGamePost("activity/xmasV2ReceiveTaskAward", data, RSP.xmasV2ReceiveTaskAward, data)
end

function M:xmasV2PocketInfo(activityId,isUpdate)
    local data = {activityId = activityId,isUpdate = isUpdate}
    HttpUtil.MjGamePost("activity/xmasV2PocketInfo", data, RSP.xmasV2PocketInfo, data)
end

function M:xmasV2Draw(activityId,num)
    local data = {activityId = activityId,num = num}
    HttpUtil.MjGamePost("activity/xmasV2Draw", data, RSP.xmasV2Draw, data)
end

--endregion--------------------------------------REQ---------------------------


--region-----------------------------------------RSP----------------------------

function RSP.xmasV2Info(ret_data,req_data)
    _instance.main_page_data = ret_data.data
    Event.Brocast(InternalEvt.xmasV2Info,ret_data.data,req_data)
end

function RSP.xmasV2DailyTaskInfo(ret_data,req_data)
    _instance.task_list_data = ret_data.data
    Event.Brocast(InternalEvt.xmasV2DailyTaskInfo,ret_data.data,req_data)
end

function RSP.xmasV2ReceiveTaskAward(ret_data,req_data)
    local rewards = nil
    local task_id = req_data.id
    local aim_task = nil
    for _,v in pairs(_instance.task_list_data or {}) do
        if v and v.id == task_id then
            aim_task = v
            v.status = EnumDefine.TaskStatus.Received
            break
        end
    end

    if aim_task then
        local awards = {}
        for _, award_data in ipairs(aim_task.award) do
            awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
        end
        rewards = awards
    end    
    Event.Brocast(InternalEvt.xmasV2ReceiveTaskAward,ret_data,req_data,rewards)
end

function RSP.xmasV2PocketInfo(ret_data,req_data)
    _instance.pocket_data = ret_data.data
    _instance.pocket_data.curTime = CommonHelper.GetCurrSrvTime()
    Event.Brocast(InternalEvt.xmasV2PocketInfo,ret_data,req_data)
end

function RSP.xmasV2Draw(ret_data,req_data)
    local data = ret_data.data
    local rewards = nil
    local has_big = false
    local to_next = false
    local idxs = {}
    if data then
        if _instance.pocket_data == nil then
            return
        end
        --更新商品数量&获取奖励列表
        local big_id = _instance.pocket_data.bigAwardId
        _instance.pocket_data.canUpdate = data.canUpdate
        rewards = {}
       
        for _,id in pairs(data.ids or {}) do
            for _,data in pairs(_instance.pocket_data.drawAwardList or {}) do
                if data.id == id then
                    if not has_big then
                        has_big = data.id == big_id
                    end 
                    local award = data.award
                    local item = {itemID = award.itemId, num = award.count, category = award.category}
                    table.insert(rewards,item)
                    idxs[_] = _
                    data.leftNum = data.leftNum - 1
                end
            end
        end
        --这里判断是否自动进去下一轮
        if _instance.pocket_data.curRound < _instance.pocket_data.totalRound then
            to_next = true
            local less_count = _instance:GetPocketLessCount()
            if less_count > 0 then
                to_next = false
            end
        end
    end
    Event.Brocast(InternalEvt.xmasV2Draw,ret_data,req_data,rewards,has_big,to_next,idxs)
end
--endregion--------------------------------------RSP----------------------------
return M
