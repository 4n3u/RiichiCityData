---@class MemoryRainModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.rainMemInfo = "rainMemInfo"
NetEvt.rainMemTaskProgress = "rainMemTaskProgress"
NetEvt.rainMemReceiveTaskAward = "rainMemReceiveTaskAward"
NetEvt.rainMemDoneStory = "rainMemDoneStory"
NetEvt.rainMemSplTaskInfo = "rainMemSplTaskInfo"
NetEvt.rainMemSplTaskBuy = "rainMemSplTaskBuy"

InternalEvt.replay_mainAnimator = "replay_mainAnimator"
InternalEvt.hide_taskRed = "hide_taskRed"

local _instance
--初始化
function M:Init()
    _instance = self
    --self.last_live_id = nil
end

--清理
function M:Release()
    _instance = nil
end


--获取
function M:GetRainMemInfoData()
    return self.rainMemInfoData
end

function M:GetCurRainMemDailyTaskInfo()
    return self.curRainMemDailyTaskInfo
end

function M:GetCurRainMemSplTaskInfoData()
    return self.rainMemSplTaskInfoData
end

--检测联动红点信息
function M:GetStarMemoryRainRed()
    local data = self:GetRainMemInfoData()
    local isHaveRed = false
    if data and (data.redPointGame or data.redPointShop or data.redPointTask) then
        isHaveRed = true
    end
    return isHaveRed
end

function M:PlayClickAudio()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
end

function M:PlayEffAudio()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_hammer", SoundType.UIBg)
end

function M:HideTipsPanel()
    UIHelper.HideView(UIViewDef.RTDirectTips)
    UIHelper.HideView(UIViewDef.ItemTips)
end

--[[function M:Update()
    --GM 自测
    if csharp.Input.GetKey(csharp.KeyCode.Y) then
        csharp.PlayerPrefs.SetInt("newxxxx",0)
    end
end]]

---@class rainMemInfoData
---@field redPointTask boolean 红点-雨声日志
---@field redPointShop boolean 红点-特别任务
---@field redPointGame boolean 红点-小游戏
---@field startStoryShow boolean 开始剧情是否展示
---@field endStoryShow boolean 通关剧情是否展示

---@class rainMemSplTaskInfoData
---@field type number 任务类型 1.八音盒制作 2.教堂修复
---@field bigAwardId number 大奖id，0表示没有大奖
---@field unlock boolean 是否解锁
---@field productList rainMemSplTaskProductData[] 列表

---@class rainMemSplTaskProductData
---@field id number 任务id
---@field leftNum number 剩余可兑换数量
---@field unlock boolean 是否解锁
---@field product Award 商品内容
---@field payment Award 支付物品

--region-----------------------------------------REQ----------------------------

--主页信息
function M:rainMemInfo(activityId,isNotPlayRoleAudio)
    activityId = activityId or 213001
    local data = {activityId = activityId}
    local rspData = {activityId = activityId,isNotPlayRoleAudio = isNotPlayRoleAudio}
    HttpUtil.MjGamePost("activity/rainMemInfo", data, RSP.rainMemInfo, rspData)
end

--每日任务进度
function M:rainMemTaskProgress(category,activityId,isNotPlayRoleAudio)
    activityId = activityId or 213001
    local data = {activityId = activityId,category = category}
    local rspData = {activityId = activityId,category = category,isNotPlayRoleAudio = isNotPlayRoleAudio}
    HttpUtil.MjGamePost("activity/rainMemTaskProgress", data, RSP.rainMemTaskProgress, rspData)
end

function M:rainMemReceiveTaskAward(id,category,rewardData,activityId)
    activityId = activityId or 213001
    local data = {activityId = activityId,id = id,category = category}
    local ret_data = rewardData
    HttpUtil.MjGamePost("activity/rainMemReceiveTaskAward", data, RSP.rainMemReceiveTaskAward, ret_data)
end

function M:rainMemDoneStory(story,activityId)
    activityId = activityId or 213001
    local data = {activityId = activityId,story = story}
    HttpUtil.MjGamePost("activity/rainMemDoneStory", data, RSP.rainMemDoneStory, data)
end

function M:rainMemSplTaskInfo(activityId)
    activityId = activityId or 213001
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/rainMemSplTaskInfo", data, RSP.rainMemSplTaskInfo, data)
end

function M:rainMemSplTaskBuy(id,type,rewardData,activityId,num)
    activityId = activityId or 213001
    num = num or 1
    local ret_data = rewardData
    local data = {activityId = activityId,id = id,num = num,type = type}
    HttpUtil.MjGamePost("activity/rainMemSplTaskBuy", data, RSP.rainMemSplTaskBuy, ret_data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

function RSP.rainMemInfo(data,req_data)
    ---@type MemoryRainModel
    local self = _instance
    ---@type rainMemInfoData
    self.rainMemInfoData = data.data
    Event.Brocast(NetEvt.rainMemInfo, data.data, req_data)
end

function RSP.rainMemTaskProgress(data,req_data)
    ---@type MemoryRainModel
    local self = _instance
    ---@type TaskProgress[]
    self.curRainMemDailyTaskInfo = data.data
    Event.Brocast(NetEvt.rainMemTaskProgress, data.data, req_data)
end

function RSP.rainMemReceiveTaskAward(data,req_data)
    ---@type MemoryRainModel
    local self = _instance
    --领取任务奖励成功  显示奖励
    local reward = req_data
    CommonHelper.ShowReward(reward)
    if self.rainMemInfoData then
        self.rainMemInfoData.startStoryShow = false
    end
    Event.Brocast(NetEvt.rainMemReceiveTaskAward, data.data, req_data)
    self:rainMemInfo(nil,true)
end

function RSP.rainMemDoneStory(data,req_data)
    ---@type MemoryRainModel
    local self = _instance
    ---@type Award[]
    local rewards = data.data
    if req_data.story ~= 2 then 
        CommonHelper.ShowReward(rewards,function()
            UIHelper.ShowView(UIViewDef.MemoryRainMainChange)
        end)
    end
   --[[ CommonHelper.ShowReward({[1] = {itemID = 11002, num = 1}},function()
        UIHelper.ShowView(UIViewDef.MemoryRainMainChange)
    end)]]
    Event.Brocast(NetEvt.rainMemDoneStory, data.data, req_data)
end

function RSP.rainMemSplTaskInfo(data,req_data)
    ---@type MemoryRainModel
    local self = _instance
    ---@type rainMemSplTaskInfoData[]
    self.rainMemSplTaskInfoData = data.data
    Event.Brocast(NetEvt.rainMemSplTaskInfo, data.data, req_data)
end

function RSP.rainMemSplTaskBuy(data,req_data)
    ---@type MemoryRainModel
    local self = _instance
    --领取任务奖励成功  显示奖励
    ---@type Award
    local reward = req_data
    CommonHelper.ShowReward({reward})
    CommonHelper.ShowTips(i18NStr.act_mor_tasks_repair)
    Event.Brocast(NetEvt.rainMemSplTaskBuy, data.data, req_data)
    self:rainMemInfo(nil,true)
end

--endregion--------------------------------------RSP----------------------------
return M