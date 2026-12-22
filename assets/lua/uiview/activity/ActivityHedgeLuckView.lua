--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/4/19 10:46:23
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)
local function get_time_str(timer)

    local hours = math.floor((timer / 60 / 60 % 24))
    local minutes = math.floor((timer  / 60 % 60))
    local seconds = math.floor((timer  % 60))

    return string.format("%.2d:%.2d:%.2d",hours,minutes,seconds)
end

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)  
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.activity_data = self.ParentView:GetActivityData()
    local draw_data = self.activityModel:GetDrawProgressData()
    self.draw_progress_data = draw_data
    self.countDownTimer = nil
    self.leftTime = 0
    self:OnUserDrawProgress()
    self:RefreshDrawStatus()
    self.activityModel:userDrawProgress(self.activity_data.activityId)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder 
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipsBtn,self.OnClickLuckTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.drawLotBtn,self.OnClickDrawLot)
    for idx = 1,2 do
        local go = uiElemsBinder.itemBigs[idx]
        local ele = CommonHelper.GetUIElemBinder(go)
        -- UITools.AddSelfClickHandle(self,ele.goodsItem,self.OnClickItemBigInfo,idx)
        UITools.AddSelfClickHandle(self,ele.itemBuy,self.OnClickItemBigBuy,idx)
    end

    for idx =1,4 do
        local go = uiElemsBinder.itemSmalls[idx]
        local ele = CommonHelper.GetUIElemBinder(go)
        -- UITools.AddSelfClickHandle(self,ele.goodsItem,self.OnClickItemSmallInfo,idx)
        UITools.AddSelfClickHandle(self,ele.itemBuy,self.OnClickItemSmallBuy,idx)
    end
    
    Event.AddSelfListener(self, NetEvt.refreshDraw, self.OnRefreshDraw)
    Event.AddSelfListener(self, NetEvt.userDrawProgress, self.OnUserDrawProgress)
    Event.AddSelfListener(self, NetEvt.buyDrawItem, self.OnBuyDrawItem)
    Event.AddSelfListener(self, InternalEvt.activity_refresh_reward, self.ActivityRefreshReward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.countDownTimer ~= nil then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
end

--界面销毁
function M:OnDestroy()

 
end

function M:OnClickLuckTip()
    UIHelper.ShowView(UIViewDef.ActivityHedgeTip,self.activity_data)
end

function M:OnClickDrawLot()
    CommonHelper.GameFlowLog("activity_SecretTravel_luckyget_start")
    if self.draw_progress_data.canDraw then
        self.activityModel:refreshDraw(self.activity_data.activityId)
    end
end

function M:RefreshDrawStatus()
    local uiElemsBinder = self.uiElemsBinder 

    if self.draw_progress_data == nil then
        return 
    end

    if self.draw_progress_data.canDraw then
        uiElemsBinder.luckDone:SetActive(false)
        uiElemsBinder.drawLotBtn:SetActive(true)
    else
        uiElemsBinder.luckDone:SetActive(true)
        uiElemsBinder.drawLotBtn:SetActive(false)
     
        if LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified or LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
            uiElemsBinder.killNum.text = string.format(i18NStr.DISCOUNT_TEMP,  math.floor(self.draw_progress_data.discount/10)) 
        else
            uiElemsBinder.killNum.text = string.format(i18NStr.DISCOUNT_TEMP,  tostring(100 - self.draw_progress_data.discount).."%" )
        end

        if self.countDownTimer ~= nil then
            self.countDownTimer:Stop()
            self.countDownTimer = nil
        end
        uiElemsBinder.refreshTime.text = get_time_str(self.draw_progress_data.leftTime)
        self.leftTime = self.draw_progress_data.leftTime
        self.countDownTimer = self.timerTable:Append(function()
            if self.leftTime <= 0 then
                self.countDownTimer:Stop()
                self.activityModel:userDrawProgress(self.activity_data.activityId)
            end
            self.leftTime = self.leftTime - 1
            uiElemsBinder.refreshTime.text = get_time_str(self.leftTime)
        end,1,-1)
    end
end

function M:RefreshItemBig()
    local uiElemsBinder = self.uiElemsBinder 
    local draw_data = self.draw_progress_data
    if draw_data == nil or  #draw_data.limitExchange  <= 0 then
        --还未抽奖
        for idx = 1,2 do
            local go = uiElemsBinder.itemBigs[idx]
            local ele = CommonHelper.GetUIElemBinder(go)
            ele.notEmpty:SetActive(false)
            ele.empty:SetActive(true)
        end
        return 
    end

    for idx,item in ipairs(draw_data.limitExchange) do

        local go = uiElemsBinder.itemBigs[idx]
        local ele = CommonHelper.GetUIElemBinder(go)
        if ele then
            ele.notEmpty:SetActive(true)
            ele.empty:SetActive(false)
            local item_cfg = Configuration.item_config[item.exchangeItemId]
            local goods = CommonHelper.GetUIElemBinder(ele.goodsItem)
            goods.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
            goods.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            goods.lockRoot.gameObject:SetActive(false)
            goods.numTxt.text = item.exchangeItemNum
            goods.icon:SetNativeSize()
        end

        if item.maxDailyTimes <= item.dailyTimes then
            --售完了
            ele.mask:SetActive(true)
        else
            ele.mask:SetActive(false)
        end
        ele.title.text = i18NStr.ACTIVITY_LIMIT..string.format("%s/%s",tostring(item.maxDailyTimes - item.dailyTimes),tostring(item.maxDailyTimes))  
        ele.oldCost.text = item.originItemNum
        ele.newCost.text = math.floor(item.originItemNum * (draw_data.discount / 100))
    end
end

function M:RefreshItemSmall()
    local uiElemsBinder = self.uiElemsBinder 
    local draw_data = self.draw_progress_data
    if draw_data == nil or #draw_data.dailyExchange <= 0 then
        --还未抽奖
        for idx = 1, 4 do
            local go = uiElemsBinder.itemSmalls[idx]
            local ele = CommonHelper.GetUIElemBinder(go)
            ele.notEmpty:SetActive(false)
            ele.empty:SetActive(true)
        end
        return 
    end
    
    for idx , item in ipairs(draw_data.dailyExchange) do
        local go = uiElemsBinder.itemSmalls[idx]
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.notEmpty:SetActive(true)
        ele.empty:SetActive(false)
        if ele then
            local item_cfg = Configuration.item_config[item.exchangeItemId]
            local goods = CommonHelper.GetUIElemBinder(ele.goodsItem)
            goods.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
            goods.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            goods.lockRoot.gameObject:SetActive(false)
            goods.numTxt.text = item.exchangeItemNum
            goods.icon:SetNativeSize()
        end

        if item.maxDailyTimes <= item.dailyTimes then
            ele.mask:SetActive(true)
            --售完了
        else
            ele.mask:SetActive(false)
        end
        ele.title.text = i18NStr.ACTIVITY_DAILY_LIMIT..string.format("%s/%s",tostring(item.maxDailyTimes - item.dailyTimes),tostring(item.maxDailyTimes))  
        ele.oldCost.text = item.originItemNum
        ele.newCost.text = math.floor(item.originItemNum * (draw_data.discount / 100))
    end
end

function M:OnClickItemBigInfo(go,idx)
    local draw_data = self.draw_progress_data
    local data = draw_data.limitExchange[idx]
    local id =  data.exchangeItemId
    local num = 1
    local expiredAt = data.exchangeItemExpiredAt
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num,expiredAt = expiredAt}, go.transform.position)
end

function M:OnClickItemBigBuy(go,idx)

    local draw_data = self.draw_progress_data
    if draw_data == nil then
        return
    end
    local data = draw_data.limitExchange[idx]      
    if data == nil then
        return 
    end
    CommonHelper.GameFlowLog("activity_SecretTravel_luckybuy_start",data.drawItemId)
    if data.maxDailyTimes <= data.dailyTimes then
        CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        return 
    end
    UIHelper.ShowView(UIViewDef.ActivityExchange,data,draw_data,2,function(count)
        self.activityModel:buyDrawItem(self.activity_data.activityId,data.drawItemId,count)
    end)
end

function M:OnClickItemSmallInfo(go,idx)
    local num = 1
    local draw_data = self.draw_progress_data

    if draw_data == nil then
        return
    end
    local data = draw_data.dailyExchange[idx]
    if data== nil then
        return 
    end
    local id = data.exchangeItemId
    local expiredAt = data.exchangeItemExpiredAt
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num, expiredAt = expiredAt}, go.transform.position)
end

function M:OnClickItemSmallBuy(go,idx)

    local draw_data =self.draw_progress_data
    if draw_data == nil then
        return
    end
    local data = draw_data.dailyExchange[idx]      
    if data == nil then
        return 
    end
    CommonHelper.GameFlowLog("activity_SecretTravel_luckybuy_start",data.drawItemId)
    if data.maxDailyTimes <= data.dailyTimes then
        CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        return 
    end
    UIHelper.ShowView(UIViewDef.ActivityExchange,data,draw_data,2,function(count)
        self.activityModel:buyDrawItem(self.activity_data.activityId,data.drawItemId,count)
    end)
end

function M:OnUserDrawProgress(data,req_data)

    self.draw_progress_data = self.activityModel:GetDrawProgressData()
    self:RefreshItemBig()
    self:RefreshItemSmall()
    self:RefreshDrawStatus()
end

function M:OnBuyDrawItem(data,req_data)
    local drawItemId = req_data.drawItemId
    local count = req_data.count
    local awards = {}
    local draw_data = self.draw_progress_data
    for k,v in pairs(draw_data.dailyExchange) do
        if v and v.drawItemId == drawItemId then
             local item = {itemID = v.exchangeItemId, num = v.exchangeItemNum * count}
            table.insert(awards,item)
        end
    end

    for k,v in pairs(draw_data.limitExchange) do
        if v and v.drawItemId == drawItemId then
             local item = {itemID = v.exchangeItemId, num = v.exchangeItemNum * count}
            table.insert(awards,item)
        end
    end
    CommonHelper.ShowReward(awards)
    --刷新物品
    self.bagpackModel:userItemList()
    self.activityModel:userDrawProgress(self.activity_data.activityId)
    self.activityModel:gameActivityExchangeInfo(self.activity_data.activityId)
end

function M:OnRefreshDraw(data,req_data)

    self.draw_progress_data = self.activityModel:GetDrawProgressData()
    UIHelper.ShowView(UIViewDef.ActivityLuckResult,self.draw_progress_data)
    self.activityModel:gameActivityInfo(self.activity_data.activityId)
end

function M:ActivityRefreshReward()

    self:RefreshItemBig()
    self:RefreshItemSmall()
    self:RefreshDrawStatus()
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder 
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.descTxt.text = i18NStr.ACTIVITY_LUCK_TIP
    uiElemsBinder.refreshTxt.text = i18NStr.ACTIVITY_REFRESH_TIME
end

return M
