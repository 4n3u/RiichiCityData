--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/1/20 20:22:33
    Comment: 玩牌活動
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView.Common.SimpleListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local tab_clolors = {
    [1] = Color.New(1 ,1,1),
    [2] = Color.New(1,1,1),
    
}

local Tab_Types= {

    Daily = 1,       --每日任务
    Cumulation = 2,  --累积任务
    Exchange = 3     --兑换
}


local cache_vec3 = Vector3.New(0, 0, 0)

local function get_time_str(timestamp)
    return os.date("%m/%d", timestamp)
end

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.day_list_view = SimpleListView.new(uiElemsBinder.day_task_content, uiElemsBinder.dayTaskItem, self.OnInitDayItem, self.OnUpdateDayItem, self)
    self.acc_list_view = SimpleListView.new(uiElemsBinder.acc_task_content, uiElemsBinder.accTaskItem, self.OnInitAccItem, self.OnUpdateAccItem, self)
    self.exchange_list_view = SimpleListView.new(uiElemsBinder.exchange_content, uiElemsBinder.exchangeItem, self.OnInitExchangeItem, self.OnUpdateExchangeItem, self)
    self.tab_list = MultiToggleComp.new(uiElemsBinder.tab_list, 1, tab_clolors, self.OnSelectTab, self)
end

function M:OnShow(activity_data)
    --self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activityModel = activityModel
    activityModel:userGameProgress(activity_data.activityId)

    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.bagpackModel = bagpackModel
    bagpackModel:userItemList()
    self:UpdateData()
    self:UpdateItemNum()
    self:OnSelectTab(1)
    --Collect between : 12/24~  Reddem between : 12/24~1/10

    local str = string.format(i18NStr.ACTIITY_TOLL_COLLECTION, get_time_str(activity_data.startTime), get_time_str(activity_data.endTime)).."\n"..string.format(i18NStr.ACTIITY_TOLL_EXCHANGE, get_time_str(activity_data.receiveStartTime), get_time_str(activity_data.receiveEndTime))
    self.uiElemsBinder.timeTxt.text = str
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.oneKeyBtn, self.OnClickOneKey)

    Event.AddSelfListener(self, NetEvt.userGameProgress, self.OnUserGameProgress)
    Event.AddSelfListener(self, NetEvt.userItemList, self.OnUserItemList)

    Event.AddSelfListener(self, NetEvt.collectGameAward, self.OnCollectGameAward)
    Event.AddSelfListener(self, NetEvt.receiveGameAward, self.OnRecieveGameAward)
    Event.AddSelfListener(self, NetEvt.exchangeAward, self.OnExchangeAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:UpdateOnKeyBtn()
    local uiElemsBinder = self.uiElemsBinder
    local game_progress_data = self.activityModel:GetGameProgressData()
    if game_progress_data == nil then
        return
    end
    local has_recieved = false
    local gameActivity = self.activity_data.gameActivity
    local dailyProgress = game_progress_data.dailyProgress
    local cumulativeProgress = game_progress_data.cumulativeProgress


    for _, daily_data in ipairs(dailyProgress) do
        if daily_data.status == EnumDefine.TaskStatus.Finish then
            has_recieved = true
            break
        end
    end

    if not has_recieved then
        for _, cumulative_data in ipairs(cumulativeProgress) do
            if cumulative_data.status == EnumDefine.TaskStatus.Finish then
                has_recieved = true
                break
            end
        end     
    end
  
    local state = has_recieved and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray
    uiElemsBinder.oneKeyTxt.gameObject:SetActive(has_recieved)
    uiElemsBinder.oneKeyTxt2.gameObject:SetActive(not has_recieved)
    uiElemsBinder.oneKeyBtn:SetState(state)
end

function M:OnClickOneKey()
    --判断当前是否可以领取
    local game_progress_data = self.activityModel:GetGameProgressData()
    if game_progress_data == nil then
        return
    end

    local has_recieved = false
    local dailyProgress = game_progress_data.dailyProgress
    for _, daily_data in ipairs(dailyProgress) do
        if daily_data.status == EnumDefine.TaskStatus.Finish then
            has_recieved = true
            break
        end
    end

    if not has_recieved then
        local cumulativeProgress = game_progress_data.cumulativeProgress
        for _, cumulative_data in ipairs(cumulativeProgress) do
            if cumulative_data.status == EnumDefine.TaskStatus.Finish then
                has_recieved = true
                break
            end
        end
    end
       
    if has_recieved then
        --一键领取
        self.activityModel:collectGameAward(self.activity_data.activityId)
    end
end

function M:OnSelectTab(idx, pre_select_idx)
    if pre_select_idx ~= nil then
        self.uiElemsBinder.panels[pre_select_idx]:SetActive(false)
    end
    self.uiElemsBinder.oneKeyBtn.gameObject:SetActive(idx ~= Tab_Types.Exchange)
    --兑换不显示一键领取
    self.uiElemsBinder.panels[idx]:SetActive(true)
end

function M:OnClickDayReceive(go, item_info)
    self.activityModel:receiveGameAward(self.activity_data.activityId, item_info.data_idx, EnumDefine.AwardType.Daily)
end

function M:OnClickAccReceive(go, item_info)
    self.activityModel:receiveGameAward(self.activity_data.activityId, item_info.data_idx, EnumDefine.AwardType.Accumulate)
end

function M:OnClickExchangeRecieve(go, item_info)
    self.activityModel:exchangeAward(self.activity_data.activityId, item_info.data_idx, 1)
end

function M:OnClickAward(go, item_info)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = item_info.data.exchangeItemId}, go.transform.position)
end

function M:OnInitDayItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfButtonClick(self, elemsBinder.receiveBtn, self.OnClickDayReceive, item_info)
end

function M:OnUpdateDayItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    --任务和进度是索引都是对应的
    local dailyProgress = self.game_progress_data.dailyProgress
    local progress_data = dailyProgress[data_idx]
    elemsBinder.receiveTxt.text = i18NStr.ACTIVITY_GAME_BTN_RECIEVE
    elemsBinder.receiveTxt2.text = i18NStr.ACTIVITY_GAME_BTN_RECIEVE
    elemsBinder.taskTxt.text = i18NStr["ACTIVITY_ACTION_" .. data.action]
    elemsBinder.progressTxt.text = string.format("%s/%s", progress_data.times, data.times)
    elemsBinder.numTxt.text = data.award[1].count
    
    if progress_data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        elemsBinder.receivedImg:SetActive(true)
    else
        elemsBinder.receivedImg:SetActive(false)
        elemsBinder.receiveBtn.gameObject:SetActive(true)
        if progress_data.status == EnumDefine.TaskStatus.Finish then
            elemsBinder.receiveTxt.gameObject:SetActive(true)
            elemsBinder.receiveTxt2.gameObject:SetActive(false)
            elemsBinder.receiveBtn:SetState(EnumDefine.ButtonState.Normal)
        else
            elemsBinder.receiveBtn:SetState(EnumDefine.ButtonState.Gray)
            elemsBinder.receiveTxt.gameObject:SetActive(false)
            elemsBinder.receiveTxt2.gameObject:SetActive(true)
        end
    end
end

function M:OnInitAccItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfButtonClick(self, elemsBinder.receiveBtn, self.OnClickAccReceive, item_info)
end

function M:OnUpdateAccItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local cumulativeProgress = self.game_progress_data.cumulativeProgress
    local progress_data = cumulativeProgress[data_idx]
    elemsBinder.receiveTxt.text = i18NStr.ACTIVITY_GAME_BTN_RECIEVE
    elemsBinder.receiveTxt2.text = i18NStr.ACTIVITY_GAME_BTN_RECIEVE
    elemsBinder.taskTxt.text = i18NStr["ACTIVITY_ACTION_" .. data.action]
    elemsBinder.progressTxt.text = string.format("%s/%s", progress_data.times, data.times)
    elemsBinder.numTxt.text = data.award[1].count
    if progress_data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        elemsBinder.receivedImg:SetActive(true)
    else
        elemsBinder.receivedImg:SetActive(false)
        elemsBinder.receiveBtn.gameObject:SetActive(true)
        if progress_data.status == EnumDefine.TaskStatus.Finish then
            elemsBinder.receiveBtn:SetState(EnumDefine.ButtonState.Normal)
            elemsBinder.receiveTxt.gameObject:SetActive(true)
            elemsBinder.receiveTxt2.gameObject:SetActive(false)
        else
            elemsBinder.receiveBtn:SetState(EnumDefine.ButtonState.Gray)
            elemsBinder.receiveTxt.gameObject:SetActive(false)
            elemsBinder.receiveTxt2.gameObject:SetActive(true)
        end
    end
end

function M:OnInitExchangeItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfButtonClick(self, elemsBinder.receiveBtn, self.OnClickExchangeRecieve, item_info)
    UITools.AddSelfButtonClick(self, elemsBinder.awardBg, self.OnClickAward, item_info)
end

function M:OnUpdateExchangeItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local exchangeList = self.game_progress_data.exchangeList
    local exchange_data = exchangeList[data_idx]
    item_info.record_data = exchange_data
    elemsBinder.receiveTxt.text = i18NStr.ACTIVITY_GAME_BTN_EXCHANGE
    elemsBinder.receiveTxt2.text = i18NStr.ACTIVITY_GAME_BTN_EXCHANGE
    elemsBinder.taskTxt.text = string.format(i18NStr.ACTIVIRTY_EXCHANGE_LIMIT, exchange_data.dailyTimes, exchange_data.maxDailyTimes)
    elemsBinder.numTxt.text = data.originItemNum
    elemsBinder.awardNumTxt.text = data.exchangeItemNum

    local origin_cfg_item = Configuration.item_config[data.originItemId]
    if origin_cfg_item == nil then
        logError("OnUpdateExchangeItem cfg_item not exist %s", data.originItemId)
        return
    end
    local exchange_cfg_item = Configuration.item_config[data.exchangeItemId]
    if exchange_cfg_item == nil then
        logError("OnUpdateExchangeItem exchange_cfg_item not exist %s", data.exchangeItemId)
        return
    end
    elemsBinder.lockRoot:SetActive(exchange_cfg_item.is_lock == 1)
    elemsBinder.srcImg.sprite = self.uiResLoaderCmptCache:LoadItem(origin_cfg_item.icon)
    elemsBinder.awardImg.sprite = self.uiResLoaderCmptCache:LoadItem(exchange_cfg_item.icon)
    elemsBinder.srcImg:SetNativeSize()
    elemsBinder.awardImg:SetNativeSize()
    local exchange_item_type = exchange_cfg_item.type
    if exchange_item_type == EnumDefine.ItemType.Tablecloth then
        elemsBinder.awardImg.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
    elseif exchange_item_type == EnumDefine.ItemType.SpecialEffect or exchange_item_type == EnumDefine.ItemType.LiZhiEffect then
        elemsBinder.awardImg.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
    elseif exchange_item_type == EnumDefine.ItemType.SceneEffect or exchange_item_type == EnumDefine.ItemType.HallBg then
        elemsBinder.awardImg.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
    else
        elemsBinder.awardImg.transform.localScale = cache_vec3:Set(0.5, 0.5, 0.5)
    end
    if exchange_data.maxTimes ~= 0 and (exchange_data.dailyTimes >= exchange_data.maxDailyTimes or exchange_data.times >= exchange_data.maxTimes) then
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        elemsBinder.receivedImg:SetActive(true)
    else
        local has_num = self.bagpackModel:GetItemNum(data.originItemId)
        elemsBinder.receivedImg:SetActive(false)
        elemsBinder.receiveBtn.gameObject:SetActive(true)
        if has_num >= data.originItemNum then
            elemsBinder.receiveBtn:SetState(EnumDefine.ButtonState.Normal)
            elemsBinder.receiveTxt.gameObject:SetActive(true)
            elemsBinder.receiveTxt2.gameObject:SetActive(false)
        else
            elemsBinder.receiveBtn:SetState(EnumDefine.ButtonState.Gray)
            elemsBinder.receiveTxt.gameObject:SetActive(false)
            elemsBinder.receiveTxt2.gameObject:SetActive(true)
        end
    end
end

function M:UpdateData()
    local game_progress_data = self.activityModel:GetGameProgressData()
    if game_progress_data == nil then
        return
    end

    local gameActivity = self.activity_data.gameActivity
    self.game_progress_data = game_progress_data
    self.day_list_view:UpdateListData(gameActivity.dailyTask)
    self.acc_list_view:UpdateListData(gameActivity.cumulativeTask)
    self.exchange_list_view:UpdateListData(gameActivity.exchangeList)
    self:UpdateOnKeyBtn()
end

function M:UpdateItemNum()
    local yinghua_num = self.bagpackModel:GetItemNum(EnumDefine.ItemID.YingHua)
    self.uiElemsBinder.numTxt.text = string.format(": %s", yinghua_num)
end

function M:OnUserGameProgress(data, req_data)

    self:RefreshRedPoint()
    self:UpdateData()
end

function M:OnUserItemList(data, req_data)

    self.exchange_list_view:ReloadDatas()
    self:UpdateItemNum()
    self:RefreshRedPoint()
end

function M:OnCollectGameAward(data, req_data)
    --一键领取成功
    CommonHelper.ShowTips(i18NStr.ACTIVITY_SIGN_RECEIVE_SUCCESS)
    self.activityModel:userGameProgress(self.activity_data.activityId)
    self.bagpackModel:userItemList()
end

function M:OnRecieveGameAward(data, req_data)
    local game_activity_data = self.activity_data.gameActivity
    if req_data.awardType == EnumDefine.AwardType.Daily then
        local award = game_activity_data.dailyTask[req_data.stage].award
        local awards = {}
        for _, award_data in ipairs(award) do
            awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
        end
        CommonHelper.ShowReward(awards)
    else
        local award = game_activity_data.cumulativeTask[req_data.stage].award
        local awards = {}
        for _, award_data in ipairs(award) do
            awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
        end
        CommonHelper.ShowReward(awards)
    end

    self.activityModel:userGameProgress(self.activity_data.activityId)
    self.bagpackModel:userItemList()
end

function M:OnExchangeAward(data, req_data)
    local game_activity_data = self.activity_data.gameActivity
    local exchangeList = self.game_progress_data.exchangeList
    for _, exchange_record in ipairs(exchangeList) do
        if exchange_record.exchangeItem == req_data.exchangeItem then
            local exchange_data = game_activity_data.exchangeList[_]
            CommonHelper.ShowReward({[1] = {itemID = exchange_data.exchangeItemId, num = exchange_data.exchangeItemNum}})
            break
        end
    end
    
    self.activityModel:userGameProgress(self.activity_data.activityId)
    self.bagpackModel:userItemList()
    self:RefreshRedPoint()
end


--刷新红点
function M:RefreshRedPoint()

    local show_state = {}
    local progress_data = self.activityModel:GetGameProgressData()
    local tab_list = self.uiElemsBinder.tab_list
    if progress_data ~= nil then

        local dailyProgress = progress_data.dailyProgress
        local cumulativeProgress = progress_data.cumulativeProgress
        local exchangeList = progress_data.exchangeList
        local gameActivity = self.activity_data.gameActivity

        for k,daily_item in pairs(dailyProgress or {}) do
            if daily_item and daily_item.status == EnumDefine.TaskStatus.Finish then
                show_state[Tab_Types.Daily] = true
                break
            end
        end

        for k,cumulative_item in pairs(cumulativeProgress or {}) do
            if cumulative_item and cumulative_item.status == EnumDefine.TaskStatus.Finish then
                show_state[Tab_Types.Cumulation] = true
                break
            end
        end

        for k,exchange_item in pairs(gameActivity.exchangeList or {}) do
            if exchange_item then
                local exchange_data = exchangeList[k]
                local has_num = self.bagpackModel:GetItemNum(exchange_item.originItemId)
                if exchange_data and not (exchange_data.maxTimes ~= 0 and (exchange_data.dailyTimes >= exchange_data.maxDailyTimes or exchange_data.times >= exchange_data.maxTimes)) and has_num >= exchange_item.originItemNum  then
                    show_state[Tab_Types.Exchange] = true
                    break
                end
            end
        end
    end

    for k, v in pairs(Tab_Types) do
        local ele = CommonHelper.GetUIElemBinder(tab_list[v])
        if ele and ele.redPoint then
            ele.redPoint:SetActive( show_state[v] == true)
        end
    end    
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.oneKeyTxt.text = i18NStr.ACTIVITY_ONE_KEY
    uiElemsBinder.oneKeyTxt2.text = i18NStr.ACTIVITY_ONE_KEY
    self.tab_list:UpdateName({i18NStr.ACTIVITY_GAME_TAB_1, i18NStr.ACTIVITY_GAME_TAB_2, i18NStr.ACTIVITY_GAME_TAB_3})
    
    for k ,v in pairs(Tab_Types or {}) do
        local tab = uiElemsBinder.tab_list[v]
        local ele = CommonHelper.GetUIElemBinder(tab)
        ele.name_txt2.text = i18NStr["ACTIVITY_GAME_TAB_"..tostring(v)]
    end
end

return M

