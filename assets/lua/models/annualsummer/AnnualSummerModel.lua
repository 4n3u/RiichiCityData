---@class AnnualSummerModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.anniversary25Exchange = "anniversary25Exchange"
NetEvt.anniversary25ExchangeInfo = "anniversary25ExchangeInfo"
NetEvt.anniversary25TaskInfo = "anniversary25TaskInfo"
NetEvt.anniversary25ActivityInfo = "anniversary25ActivityInfo"
NetEvt.anniversary25ReceiveTask = "anniversary25ReceiveTask"

local _instance
--初始化
function M:Init()
    _instance = self
    self.cloth_info_data = nil
    self.activityId = 248001
end

--清理
function M:Release()
    _instance = nil
end


function M:CheckIsActivityEnd(type,isShowTips,isRefesh)
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activityData =  activityModel:GetActivityData(EnumDefine.ActivityType.AnnualSummer)
    local endTime
    local serverTime = CommonHelper.GetCurrSrvTime()
    if activityData then
        if type == 1 then
            endTime = activityData.endTime
        elseif type == 2 then
            endTime = activityData.receiveEndTime
        end
        if serverTime > endTime then
            if isShowTips then
                CommonHelper.ShowTips(i18NStr.error_code_702)
            end
            if isRefesh then
                --self:CloseAllFLHSPanel()
                local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
                activityModel:activityList()
            end
            return true
        else
            return false
        end
    else
        if isShowTips then
            CommonHelper.ShowTips(i18NStr.error_code_702)
        end
        if isRefesh then
            --self:CloseAllFLHSPanel()
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
            activityModel:activityList()
        end
        return true
    end
end

function M:HideTipsPanel()
    UIHelper.HideView(UIViewDef.RTDirectTips)
    UIHelper.HideView(UIViewDef.ItemTips)
end


function M:ComeHome()
    local view_cfg = {
        UIViewDef.AnnualSummerRule,
        UIViewDef.AnnualSummerMain,
        UIViewDef.AnnualSummerShop,
        UIViewDef.AnnualSummerTask,
    }
    for _,v in pairs(view_cfg or {}) do
        if UIHelper.IsViewShow(v) then
            UIHelper.HideView(v)
        end
    end
end


--获得最新商店信息
---@return
function M:GetSummerShopDatas()
    return self.annualSummerShopDatas
end

--获得任务信息
---@return
function M:GetCurAnnualSummeTaskInfoData()
    return self.annualSummerTaskInfoData
end

--获得主界面信息
---@return
function M:GetCurAnnualSummeMainInfoData()
    return self.annualSummerInfoData
end


function M:OnActivityEnd()
    --CommonHelper.ShowTips(i18NStr.error_code_702)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:CloseAllPanel()
end

function M:CloseAllPanel()
    if UIHelper.IsViewShow(UIViewDef.DropMjGame) then
        GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, nil, nil, nil, function()
            CommonHelper.ShowTips(i18NStr.activity_2_5anniv_tip_001)
            GameHelper.PlayDefaultBGM()
        end)
    else
        UIHelper.HideView(UIViewDef.AnnualSummerMain)
        UIHelper.HideView(UIViewDef.AnnualSummerRule)
        UIHelper.HideView(UIViewDef.AnnualSummerShop)
        UIHelper.HideView(UIViewDef.AnnualSummerTask)
        UIHelper.HideView(UIViewDef.DropMjGameActivity)
        UIHelper.HideView(UIViewDef.DropMjGameHelp)
        UIHelper.HideView(UIViewDef.DropMjGameRank)
    end
end

--endregion--------------------------------------REQ---------------------------
--购买商品
---@param id number 商品id
---@param num number 商品数量
function M:anniversary25Exchange(id,count,reward)
    --[[local isActEnd = self:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end]]
    local data = {activityId = self.activityId ,id = id,count = count}
    local reqData = {}
    reqData.activityId = self.activityId
    reqData.reward = reward
    HttpUtil.MjGamePost("activity/anniversary25Exchange", data, RSP.anniversary25Exchange, reqData)
end

--商品页面
function M:anniversary25ExchangeInfo()
    --[[local isActEnd = self:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end]]
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/anniversary25ExchangeInfo", data, RSP.anniversary25ExchangeInfo,data)
end

function M:anniversary25TaskInfo(activityId)
    local data = {activityId = self.activityId}
    HttpUtil.MjGamePost("activity/anniversary25TaskInfo", data, RSP.anniversary25TaskInfo, data)
end

--主页信息
function M:anniversary25ActivityInfo(activityId,isNotPlayRoleAudio)
    activityId = activityId or self.activityId
    local data = {activityId = activityId}
    local rspData = {activityId = activityId,isNotPlayRoleAudio = isNotPlayRoleAudio}
    HttpUtil.MjGamePost("activity/anniversary25ActivityInfo", data, RSP.anniversary25ActivityInfo, rspData)
end

function M:anniversary25ReceiveTask(rewardData)
    local data = {activityId = self.activityId}
    local ret_data = rewardData
    rewardData.activityId = self.activityId
    HttpUtil.MjGamePost("activity/anniversary25ReceiveTask", data, RSP.anniversary25ReceiveTask, ret_data)
end


--region-----------------------------------------RSP----------------------------

function RSP.anniversary25Exchange(data,reqData)
    if not GameModules.CheckHttpCode(data, true) then
        return
    end
    CommonHelper.ShowReward(reqData.reward)
    Event.Brocast(NetEvt.anniversary25Exchange)
end

function RSP.anniversary25ExchangeInfo(data,req_data)
    local self = _instance
    ---@type ExTeamProductData[]
    self.annualSummerShopDatas = data.data
    Event.Brocast(NetEvt.anniversary25ExchangeInfo, req_data)
end

function RSP.anniversary25TaskInfo(data,req_data)
    ---@type AnnualSummerModel
    local self = _instance
    ---@type rainMemSplTaskInfoData[]
    self.annualSummerTaskInfoData = data.data
    Event.Brocast(NetEvt.anniversary25TaskInfo, data.data, req_data)
end

function RSP.anniversary25ActivityInfo(data,req_data)
    ---@type AnnualSummerModel
    local self = _instance
    ---@type
    self.annualSummerInfoData = data.data
    Event.Brocast(NetEvt.anniversary25ActivityInfo, data.data, req_data)
end


function RSP.anniversary25ReceiveTask(data,req_data)
    ---@type AnnualSummerModel
    local self = _instance
    --领取任务奖励成功  显示奖励
    local reward = data.data
    CommonHelper.ShowReward(reward)
    Event.Brocast(NetEvt.anniversary25ReceiveTask, data.data, req_data)
    self:anniversary25ActivityInfo(nil,true)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end


--endregion--------------------------------------RSP----------------------------
return M


