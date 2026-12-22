--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/06/24 10:43:08
    Comment:    3.5周年天使的盛夏活动
]]
local M = class()

--网络消息
local RSP = {}

local Ann35StoryStatus = {

    Invisible = 0, --不可见
    Lock      = 1, --未解锁
    Todo      = 2, --未完成
    Finish    = 3, --已完成
    Receive   = 4, --已领取
}


--此模块使用到的事件定义
NetEvt.anniversary35Info             = "anniversary35Info"
NetEvt.anniversary35TaskProgress     = "anniversary35TaskProgress"
NetEvt.anniversary35ReceiveTaskAward = "anniversary35ReceiveTaskAward"
NetEvt.anniversary35ShopInfo         = "anniversary35ShopInfo"
NetEvt.anniversary35ShopBuy          = "anniversary35ShopBuy"
NetEvt.anniversary35LevelInfo        = "anniversary35LevelInfo"
NetEvt.anniversary35DoneLevel        = "anniversary35DoneLevel"
NetEvt.anniversary35ReceiveLevelDone = "anniversary35ReceiveLevelDone"
NetEvt.anniversary35GameInfo         = "anniversary35GameInfo"
InternalEvt.anniversary35ChangeBg    = "anniversary35ChangeBg"

local _instance
--初始化

local chapter_2_story = {

    [1] = {

        story = "story_801301",
        small_icon = "center_icon_xiao_1",
        big_icon  = "center_icon_da_1",
        story_desc = "activity_3_5anniv_sug_001"
    },
    [2] = {

        story = "story_801302",
        small_icon = "center_icon_xiao_2",
        big_icon  = "center_icon_da_2",
        story_desc = "activity_3_5anniv_sug_002"
    },
    [3] = {

        story = "story_801303",
        small_icon = "center_icon_xiao_3",
        big_icon  = "center_icon_da_3",
        story_desc = "activity_3_5anniv_sug_003"
    },
    [4] = {

        story = "story_801304",
        small_icon = "center_icon_xiao_4",
        big_icon  = "center_icon_da_4",
        story_desc = "activity_3_5anniv_sug_004"
    },
    [5] = {

        story = "story_801305",
        small_icon = "center_icon_xiao_5",
        big_icon  = "center_icon_da_5",
        story_desc = "activity_3_5anniv_sug_005"
    },
    [6] = {

        story = "story_801306",
        small_icon = "center_icon_xiao_6",
        big_icon  = "center_icon_da_6",
        story_desc = "activity_3_5anniv_sug_006"
    },
    [7] = {

        story = "story_801307",
        small_icon = "center_icon_xiao_7",
        big_icon  = "center_icon_da_7",
        story_desc = "activity_3_5anniv_sug_007"
    },
    [8] = {

        story = "story_801308",
        small_icon = "center_icon_xiao_8",
        big_icon  = "center_icon_da_8",
        story_desc = "activity_3_5anniv_sug_008"
    },
    [9] = {

        story = "story_801309",
        small_icon = "center_icon_xiao_9",
        big_icon  = "center_icon_da_9",
        story_desc = "activity_3_5anniv_sug_009"
    },
}

function M:Init()
    _instance           = self
    self.main_page_data = nil
    self.task_data      = nil
    self.shop_data      = nil
    self.level_data     = nil
    self.game_data      = nil
    self.story_sp_done  = false
    self.done_rewards   = nil
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:IsFirstEnterGame()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.ann35_game_enter,0)
    return state == 0
end

function M:GetDoneRewards(val)
    self.done_rewards = val
end

function M:GetDoneRewards()
    return self.done_rewards
end

function M:FirstEnterGameDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.ann35_game_enter,1)
end

function M:IsFirstEnterStory()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.ann35_story_enter,0)
    return state == 0
end

function M:FirstEnterStoryDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.ann35_story_enter,1)
end

function M:GetMainPageData() 
    return self.main_page_data
end

function M:GetTaskData()
    return self.task_data
end

function M:GetShopData()
    return self.shop_data
end

function M:GetGameData()
    return self.game_data
end

function M:GetLevelData()
    return self.level_data
end

function M:GetStorySpDone()
    return self.story_sp_done
end

function M:ComeHome()
    UIHelper.HideView(UIViewDef.Anniversary35rdMain)
    UIHelper.HideView(UIViewDef.Anniversary35rdGame)
    UIHelper.HideView(UIViewDef.Anniversary35rdRule)
    UIHelper.HideView(UIViewDef.Anniversary35rdShop)
    UIHelper.HideView(UIViewDef.Anniversary35rdTask)
    UIHelper.HideView(UIViewDef.Anniversary35rdStory)
    UIHelper.HideView(UIViewDef.Anniversary35rdGuide)
    UIHelper.HideView(UIViewDef.Anniversary35rdAct)
    UIHelper.HideView(UIViewDef.Anniversary35rdSurprise)
end

--endregion--------------------------------------REQ---------------------------
function M:anniversary35Info(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversary35Info", data, RSP.anniversary35Info, data)
end

function M:anniversary35TaskProgress(activityId,category)
    local data = {activityId = activityId,category = category}
    HttpUtil.MjGamePost("activity/anniversary35TaskProgress", data, RSP.anniversary35TaskProgress, data)
end

function M:anniversary35ReceiveTaskAward(activityId,id,category)
    local data = {activityId = activityId,category = category,id = id}
    HttpUtil.MjGamePost("activity/anniversary35ReceiveTaskAward", data, RSP.anniversary35ReceiveTaskAward, data)
end

function M:anniversary35ShopInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversary35ShopInfo", data, RSP.anniversary35ShopInfo, data)
end

function M:anniversary35ShopBuy(activityId,id,num)
    local data = {activityId = activityId,id = id,num = num}
    HttpUtil.MjGamePost("activity/anniversary35ShopBuy", data, RSP.anniversary35ShopBuy, data)
end

function M:anniversary35LevelInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversary35LevelInfo", data, RSP.anniversary35LevelInfo, data)
end

function M:anniversary35DoneLevel(activityId,levelId,storyDoneType)
    local data = {activityId = activityId,levelId = levelId,storyDoneType = storyDoneType}
    HttpUtil.MjGamePost("activity/anniversary35DoneLevel", data, RSP.anniversary35DoneLevel, data)
end

function M:anniversary35ReceiveLevelDone(activityId,levelId)
    local data = {activityId = activityId,levelId = levelId}
    HttpUtil.MjGamePost("activity/anniversary35ReceiveLevelDone", data, RSP.anniversary35ReceiveLevelDone, data)
end

function M:anniversary35GameInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversary35GameInfo", data, RSP.anniversary35GameInfo, data)
end

--region-----------------------------------------RSP----------------------------

function RSP.anniversary35Info(ret_data,req_data)
    local data = ret_data.data
    _instance.main_page_data = data
    _instance.story_sp_done = data.IsBonusReceive
    Event.Brocast(NetEvt.anniversary35Info,data,req_data)
end

function RSP.anniversary35TaskProgress(ret_data,req_data)
    local data = ret_data.data
    _instance.task_data = data
    Event.Brocast(NetEvt.anniversary35TaskProgress,data,req_data)
end

function RSP.anniversary35ReceiveTaskAward(ret_data,req_data)
    local rewards = nil
    if req_data.category == 0 then
        --每日任务
        rewards = {}
        for k,item in pairs(ret_data.data or {} ) do
            local item = { itemId = item.itemId,num = item.count,category = item.category }
            table.insert(rewards,item)
        end
        Event.Brocast(NetEvt.anniversary35ReceiveTaskAward,ret_data.data,req_data,rewards)
    elseif req_data.category == 2 then
        _instance.story_sp_done = true
        rewards = {}
        for k,item in pairs(ret_data.data or {} ) do
            local item = { itemId = item.itemId,num = item.count,category = item.category }
            table.insert(rewards,item)
        end
        Event.Brocast(NetEvt.anniversary35ReceiveTaskAward,ret_data.data,req_data,rewards)
    else
        for k,v in pairs(_instance.game_data.progressList or {}) do
            if v.id == req_data.id then
                v.status = EnumDefine.TaskStatus.Received
                rewards = {}
                for _,item in pairs(v.awardList or {}) do
                    local pop = {itemId = item.itemId,num = item.count,category = item.category}
                    table.insert(rewards,pop)
                end
                break
            end
        end
    end
    Event.Brocast(NetEvt.anniversary35ReceiveTaskAward,ret_data.data,req_data,rewards)
end

function RSP.anniversary35ShopInfo(ret_data,req_data)
    local data = ret_data.data
    _instance.shop_data = data
    Event.Brocast(NetEvt.anniversary35ShopInfo,data,req_data)
end

function RSP.anniversary35ShopBuy(ret_data,req_data)
    local data = ret_data.data
    Event.Brocast(NetEvt.anniversary35ShopBuy,data,req_data)
end

function RSP.anniversary35LevelInfo(ret_data,req_data)
    local data = ret_data.data
    --数据comblie
    for k,v in pairs(data.levelList or {}) do
        local cfg = chapter_2_story[v.id]
        v.story = cfg.story        
        v.big_icon = cfg.big_icon
        v.story_desc = cfg.story_desc
        v.small_icon = cfg.small_icon
    end 
    _instance.level_data = data
    Event.Brocast(NetEvt.anniversary35LevelInfo,data,req_data)
end

function RSP.anniversary35DoneLevel(ret_data,req_data)
    Event.Brocast(NetEvt.anniversary35DoneLevel,ret_data.data,req_data)
end

function RSP.anniversary35ReceiveLevelDone(ret_data,req_data)
    local data = ret_data.data
    local show_rewards = nil
    if _instance.level_data then
        for k, v in pairs(_instance.level_data.levelList or {}) do
            if v.id == req_data.levelId then              
                show_rewards = {}
                for _,award in pairs(v.awardList or {}) do
                    local item = {itemID = award.itemId, num = award.count, category = award.category}
                    table.insert(show_rewards,item)
                end
                break
            end
        end
    end
    Event.Brocast(NetEvt.anniversary35ReceiveLevelDone,data,req_data,show_rewards)
end

function RSP.anniversary35GameInfo(ret_data,req_data)
    local data = ret_data.data
    _instance.game_data = data
    Event.Brocast(NetEvt.anniversary35GameInfo,data,req_data)
end



--endregion--------------------------------------RSP----------------------------
return M


