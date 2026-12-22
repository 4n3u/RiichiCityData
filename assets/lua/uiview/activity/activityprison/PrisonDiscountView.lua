--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local activityId = 433001
local function get_time_str(timer)

    local hours = math.floor((timer / 60 / 60 % 24))
    local minutes = math.floor((timer  / 60 % 60))
    local seconds = math.floor((timer  % 60))

    return i18NStr.activity_exotic_tip_006 .. string.format("%.2d:%.2d:%.2d",hours,minutes,seconds)
end

local role_sound_map = {
    [1] = "sound_content_10064_8001",
    [2] = "sound_content_10064_8005",
    [3] = "sound_content_10064_8006",
}

local role_sound_id_map = {
    [1] = 8001,
    [2] = 8005,
    [3] = 8006,
}

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class PrisonDiscountViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field prayBtn UnityEngine.GameObject
---@field currencyNum UnityEngine.UI.Text
---@field currencyViewIcon UnityEngine.UI.Image
---@field refershText UnityEngine.UI.Text
---@field refershTimeText UnityEngine.UI.Text
---@field shopTipText UnityEngine.UI.Text
---@field refershText UnityEngine.UI.Text
---@field logo UnityEngine.UI.Image
---@field offsetImg UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type PrisonDiscountViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type PrisonModel
    self.prisonModel = GameModules.ModelMgr:GetModel(EModelType.PrisonModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.countDownTimer = nil
    self.leftTime = 0
    self:OnUserDrawProgress()
    self.activityModel:userDrawProgress(activityId)
    self:RefreshCurrency()
    self.showRoleId = 10064
    self.curConentIndex = math.random(1,3)
    self:CheckPlayMsg()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    --UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAddBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)

    UITools.AddSelfClickHandle(self,uiElemsBinder.drawLotBtn,self.OnClickDrawLot)
    for idx = 1,2 do
        local go = uiElemsBinder.itemBigs[idx]
        local ele = CommonHelper.GetUIElemBinder(go)
        UITools.AddSelfClickHandle(self,ele.itemBuy,self.OnClickItemBigBuy,idx)
    end

    for idx =1,4 do
        local go = uiElemsBinder.itemSmalls[idx]
        local ele = CommonHelper.GetUIElemBinder(go)
        UITools.AddSelfClickHandle(self,ele.itemBuy,self.OnClickItemSmallBuy,idx)
    end

    Event.AddSelfListener(self, NetEvt.refreshDraw, self.OnRefreshDraw)
    Event.AddSelfListener(self, NetEvt.userDrawProgress, self.OnUserDrawProgress)
    Event.AddSelfListener(self, NetEvt.buyDrawItem, self.OnBuyDrawItem)
    Event.AddSelfListener(self, InternalEvt.activity_refresh_reward, self.ActivityRefreshReward)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnUserDrawProgress(data,req_data)
    self.draw_progress_data = self.activityModel:GetDrawProgressData()
    self:RefreshItemBig()
    self:RefreshItemSmall()
    self:RefreshDrawStatus()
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
            --goods.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
            goods.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            goods.lockRoot.gameObject:SetActive(false)
            goods.numTxt.text = item.exchangeItemNum
            goods.icon:SetNativeSize()
            ele.iconNum.text = item.exchangeItemNum
        end

        if item.maxDailyTimes <= item.dailyTimes then
            --售完了
            ele.mask:SetActive(true)
            ele.soldoutText.text = i18NStr.activity_prison_title_002
            --ele.soldOutImg.sprite = LocalizationUtil.GetLanSprite("right_item3_sale", "PrisonDiscount", self.uiResLoaderCmptCache)
        else
            ele.mask:SetActive(false)
        end
        ele.title.text = (i18NStr.activity_exotic_btn_008 or "")..string.format("%s/%s",tostring(item.maxDailyTimes - item.dailyTimes),tostring(item.maxDailyTimes))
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
            --goods.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
            goods.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            goods.lockRoot.gameObject:SetActive(false)
            goods.numTxt.text = item.exchangeItemNum
            goods.icon:SetNativeSize()
            ele.iconNum.text = item.exchangeItemNum
        end

        if item.maxDailyTimes <= item.dailyTimes then
            ele.mask:SetActive(true)
            ele.soldoutText.text = i18NStr.activity_prison_title_002
            --ele.soldOutImg.sprite = LocalizationUtil.GetLanSprite("right_item3_sale", "PrisonDiscount", self.uiResLoaderCmptCache)
            --售完了
        else
            ele.mask:SetActive(false)
        end
        ele.title.text = i18NStr.activity_exotic_btn_009..string.format("%s/%s",tostring(item.maxDailyTimes - item.dailyTimes),tostring(item.maxDailyTimes))
        ele.oldCost.text = item.originItemNum
        ele.newCost.text = math.floor(item.originItemNum * (draw_data.discount / 100))
    end
end


function M:RefreshDrawStatus()
    local uiElemsBinder = self.uiElemsBinder

    if self.draw_progress_data == nil then
        return
    end

    if self.draw_progress_data.canDraw then
        --uiElemsBinder.greyBtn:SetActive(false)
        uiElemsBinder.luckDone:SetActive(false)
        uiElemsBinder.drawLotBtn:SetActive(true)
    else
        --uiElemsBinder.greyBtn:SetActive(true)
        uiElemsBinder.luckDone:SetActive(true)
        uiElemsBinder.drawLotBtn:SetActive(false)
        local offsetStr
        if LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified or LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
            offsetStr = string.format(i18NStr.DISCOUNT_TEMP,  math.floor(self.draw_progress_data.discount/10))
        else
            offsetStr = tostring(100 - self.draw_progress_data.discount).."%"
        end
        uiElemsBinder.offsetText.text = offsetStr
        if self.countDownTimer ~= nil then
            self.countDownTimer:Stop()
            self.countDownTimer = nil
        end
        uiElemsBinder.refreshTime.text = get_time_str(self.draw_progress_data.leftTime)
        self.leftTime = self.draw_progress_data.leftTime
        self.countDownTimer = self.timerTable:Append(function()
            if self.leftTime <= 0 then
                self.countDownTimer:Stop()
                self.activityModel:userDrawProgress(activityId)
            end
            self.leftTime = self.leftTime - 1
            uiElemsBinder.refreshTime.text = get_time_str(self.leftTime)
        end,1,-1)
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
    CommonHelper.GameFlowLog("activity_exotic_luckybuy_start",data.drawItemId)
    if data.maxDailyTimes <= data.dailyTimes then
        CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        return
    end
    UIHelper.ShowView(UIViewDef.ActivityExchange,data,draw_data,2,function(count)
        self.activityModel:buyDrawItem(activityId,data.drawItemId,count)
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
    CommonHelper.GameFlowLog("activity_ol_luckybuy_start",data.drawItemId)
    if data.maxDailyTimes <= data.dailyTimes then
        CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        return
    end
    UIHelper.ShowView(UIViewDef.ActivityExchange,data,draw_data,2,function(count)
        self.activityModel:buyDrawItem(activityId,data.drawItemId,count)
    end)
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
    self.activityModel:userDrawProgress(activityId)
    --self.activityModel:gameActivityExchangeInfo(activityId)
end

function M:OnRefreshDraw(data,req_data)
    self.activityModel:activityList()
    self.prisonModel:prisonNightActivityInfo()

    self.draw_progress_data = self.activityModel:GetDrawProgressData()
    UIHelper.ShowView(UIViewDef.PrisonResult,self.draw_progress_data)
    --self.activityModel:gameActivityInfo(activityId)
end

function M:ActivityRefreshReward()
    self:RefreshItemBig()
    self:RefreshItemSmall()
    self:RefreshDrawStatus()
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.FangCoupon)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end


function M:CheckPlayMsg()
    self:ShowMsgConent(7001,"sound_content_10064_7001")
end

function M:ShowMsgConent(voiceId,conentStrs)
    local roleId = self.showRoleId
    local voiceId = voiceId or role_sound_id_map[self.curConentIndex]
    SoundManager.StopAudioByType(SoundType.Voice)
    local len =  SoundManager.PlayWithRole(roleId,0,0, voiceId, SoundType.Voice)

    local strConent = conentStrs or role_sound_map[self.curConentIndex]
    local conentStr = i18NStr[strConent]
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    self.hide_msg_timer = self.timerTable:Append(function()
        self.uiElemsBinder.msgBg:SetActive(false)
    end, len, -1)
    local msg_content = conentStr
    if msg_content ~= nil then
        self.uiElemsBinder.msgBg:SetActive(true)
        self.uiElemsBinder.msgContent.text = msg_content
    else
        self.uiElemsBinder.msgContent.text = ""
    end
end


function M:OnClickRole()
    CommonHelper.GameFlowLog("activity_exotic_Ella_click_2")
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    self.curConentIndex = self.curConentIndex + 1
    local conentStr = role_sound_map[self.curConentIndex]
    if not conentStr then
        self.curConentIndex = 1
    end
    self:ShowMsgConent()
end

function M:OnClickAddBtn()
    --UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.fangCouponRecharge)
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge,nil,"bgm_event_arabic")
end

function M:OnClickDrawLot()
    CommonHelper.GameFlowLog("activity_exotic_luckyget_start")
    if self.draw_progress_data.canDraw then
        self.activityModel:refreshDraw(activityId)
    end
end

function M:OnClickCurrencyBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.FangCoupon], pos)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.PrisonRule)
end

function M:OnClickClose()
    self:Close()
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
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    --self.uiElemsBinder.activityRefershText2.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_ol_tip_009)
    self.uiElemsBinder.activityRefershText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_prison_time)
end

return M
