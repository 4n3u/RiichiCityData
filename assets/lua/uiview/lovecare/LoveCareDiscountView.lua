--[[
    Auto generated activity discount view template.
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local activityId = 488001
local activity_currency_item_id = EnumDefine.ItemID.FangCoupon
local activity_role_id = 10068
local activity_first_voice_id = 7001
local activity_first_voice_i18n = "sound_content_10068_7001"

local role_sound_map = {
    [1] = "sound_content_10068_7005",
    [2] = "sound_content_10068_7017",
    [3] = "sound_content_10068_7015",
}

local role_sound_id_map = {
    [1] = 7005,
    [2] = 7017,
    [3] = 7015,
}

local function get_time_str(timer)
    local hours = math.floor((timer / 60 / 60 % 24))
    local minutes = math.floor((timer / 60 % 60))
    local seconds = math.floor((timer % 60))
    return (i18NStr.activity_exotic_tip_006 or "") .. string.format("%.2d:%.2d:%.2d", hours, minutes, seconds)
end

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class LoveCareDiscountViewBinder
---@field closeBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field drawLotBtn UnityEngine.GameObject
---@field luckDone UnityEngine.GameObject
---@field greyBtn UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field currencyNum UnityEngine.UI.Text
---@field msgContent UnityEngine.UI.Text
---@field refreshTime UnityEngine.UI.Text
---@field shopTipText UnityEngine.UI.Text
---@field activityRefershText UnityEngine.UI.Text
---@field offsetText UnityEngine.UI.Text
---@field itemBigs table
---@field itemSmalls table

function M:OnBindVariable()
    ---@type LoveCareDiscountViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type LoveCareModel
    self.loveCareModel = GameModules.ModelMgr:GetModel(EModelType.LoveCareModel)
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
    self.showRoleId = activity_role_id
    self.curConentIndex = math.random(1, 3)
    self:CheckPlayMsg()
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)
    UITools.AddSelfClickHandle(self, uiElemsBinder.drawLotBtn, self.OnClickDrawLot)

    if uiElemsBinder.itemBigs then
        for idx = 1, 3 do
            local go = uiElemsBinder.itemBigs[idx]
            local ele = go and CommonHelper.GetUIElemBinder(go)
            if ele then
                UITools.AddSelfClickHandle(self, ele.itemBuy, self.OnClickItemBigBuy, idx)
                UITools.AddSelfClickHandle(self, ele.goodsItem, self.OnClickItemBigInfo, idx)
            end
        end
    end

    if uiElemsBinder.itemSmalls then
        for idx = 1, 4 do
            local go = uiElemsBinder.itemSmalls[idx]
            local ele = go and CommonHelper.GetUIElemBinder(go)
            if ele then
                UITools.AddSelfClickHandle(self, ele.itemBuy, self.OnClickItemSmallBuy, idx)
                UITools.AddSelfClickHandle(self, ele.goodsItem, self.OnClickItemSmallInfo, idx)
            end
        end
    end

    Event.AddSelfListener(self, NetEvt.refreshDraw, self.OnRefreshDraw)
    Event.AddSelfListener(self, NetEvt.userDrawProgress, self.OnUserDrawProgress)
    Event.AddSelfListener(self, NetEvt.buyDrawItem, self.OnBuyDrawItem)
    Event.AddSelfListener(self, InternalEvt.activity_refresh_reward, self.ActivityRefreshReward)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnUserDrawProgress(data, req_data)
    self.draw_progress_data = self.activityModel:GetDrawProgressData()
    self:RefreshItemBig()
    self:RefreshItemSmall()
    self:RefreshDrawStatus()
end

function M:RefreshItemBig()
    local uiElemsBinder = self.uiElemsBinder
    local draw_data = self.draw_progress_data
    if draw_data == nil or draw_data.limitExchange == nil or #draw_data.limitExchange <= 0 then
        if uiElemsBinder.itemBigs then
            for idx = 1, 3 do
                local ele = CommonHelper.GetUIElemBinder(uiElemsBinder.itemBigs[idx])
                if ele then
                    ele.notEmpty:SetActive(false)
                    ele.empty:SetActive(true)
                end
            end
        end
        return
    end

    for idx, item in ipairs(draw_data.limitExchange) do
        local go = uiElemsBinder.itemBigs and uiElemsBinder.itemBigs[idx]
        local ele = go and CommonHelper.GetUIElemBinder(go)
        if ele then
            self:RefreshDrawExchangeItem(ele, item, draw_data, true)
        end
    end
end

function M:RefreshItemSmall()
    local uiElemsBinder = self.uiElemsBinder
    local draw_data = self.draw_progress_data
    if draw_data == nil or draw_data.dailyExchange == nil or #draw_data.dailyExchange <= 0 then
        if uiElemsBinder.itemSmalls then
            for idx = 1, 4 do
                local ele = CommonHelper.GetUIElemBinder(uiElemsBinder.itemSmalls[idx])
                if ele then
                    ele.notEmpty:SetActive(false)
                    ele.empty:SetActive(true)
                end
            end
        end
        return
    end

    for idx, item in ipairs(draw_data.dailyExchange) do
        local go = uiElemsBinder.itemSmalls and uiElemsBinder.itemSmalls[idx]
        local ele = go and CommonHelper.GetUIElemBinder(go)
        if ele then
            self:RefreshDrawExchangeItem(ele, item, draw_data, false)
        end
    end
end

function M:RefreshDrawExchangeItem(ele, item, draw_data, isBig)
    ele.notEmpty:SetActive(true)
    ele.empty:SetActive(false)
    local item_cfg = Configuration.item_config[item.exchangeItemId]
    local goods = CommonHelper.GetUIElemBinder(ele.goodsItem)
    if item.category == EnumDefine.Category.Title then
        local title_cfg = item.exchangeItemId and Configuration.title_config[item.exchangeItemId] or nil
        if title_cfg then
            goods.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(item.exchangeItemId)
            goods.icon:SetNativeSize()
        end
    else
        if item_cfg and goods then
            goods.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            goods.lockRoot.gameObject:SetActive(false)
            goods.numTxt.text = item.exchangeItemNum
            goods.icon:SetNativeSize()
            ele.iconNum.text = item.exchangeItemNum
        end
    end

    local isSoldOut = item.maxDailyTimes <= item.dailyTimes
    ele.mask:SetActive(isSoldOut)
    if isSoldOut and ele.soldoutText then
        ele.soldoutText.text = i18NStr.activity_prison_title_002 or i18NStr.SOLD_OUT
    end

    local leftCount = tostring(item.maxDailyTimes - item.dailyTimes)
    local maxCount = tostring(item.maxDailyTimes)
    local titlePrefix = isBig and (i18NStr.activity_exotic_btn_008 or "") or (i18NStr.activity_exotic_btn_009 or "")
    ele.title.text = titlePrefix .. string.format("%s/%s", leftCount, maxCount)
    ele.oldCost.text = item.originItemNum
    ele.newCost.text = math.floor(item.originItemNum * (draw_data.discount / 100))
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
        local offsetStr
        if LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified or LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
            offsetStr = string.format(i18NStr.DISCOUNT_TEMP, math.floor(self.draw_progress_data.discount / 10))
        else
            offsetStr = tostring(100 - self.draw_progress_data.discount) .. "%"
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
        end, 1, -1)
    end
end

function M:OnClickItemBigInfo(go, idx)
    self:ShowDrawItemTips(go, self.draw_progress_data and self.draw_progress_data.limitExchange, idx)
end

function M:OnClickItemSmallInfo(go, idx)
    self:ShowDrawItemTips(go, self.draw_progress_data and self.draw_progress_data.dailyExchange, idx)
end

function M:ShowDrawItemTips(go, itemList, idx)
    if itemList == nil or itemList[idx] == nil then
        return
    end
    local data = itemList[idx]
    UIHelper.ShowView(UIViewDef.ItemTips, { itemID = data.exchangeItemId, num = 1, expiredAt = data.exchangeItemExpiredAt }, go.transform.position)
end

function M:OnClickItemBigBuy(go, idx)
    self:BuyDrawItem(self.draw_progress_data and self.draw_progress_data.limitExchange, idx, "activity_Nurse_luckybuy_start")
end

function M:OnClickItemSmallBuy(go, idx)
    self:BuyDrawItem(self.draw_progress_data and self.draw_progress_data.dailyExchange, idx, "activity_Nurse_luckybuy_start")
end

function M:BuyDrawItem(itemList, idx, logKey)
    local draw_data = self.draw_progress_data
    if draw_data == nil or itemList == nil or itemList[idx] == nil then
        return
    end
    local data = itemList[idx]
    CommonHelper.GameFlowLog(logKey, data.drawItemId)
    if data.maxDailyTimes <= data.dailyTimes then
        CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        return
    end
    UIHelper.ShowView(UIViewDef.ActivityExchange, data, draw_data, 2, function(count)
        self.activityModel:buyDrawItem(activityId, data.drawItemId, count)
    end)
end

function M:OnBuyDrawItem(data, req_data)
    local drawItemId = req_data.drawItemId
    local count = req_data.count
    local awards = {}
    local draw_data = self.draw_progress_data
    if draw_data then
        for _, v in pairs(draw_data.dailyExchange or {}) do
            if v and v.drawItemId == drawItemId and v.category ~= EnumDefine.Category.Title then
                table.insert(awards, { itemID = v.exchangeItemId, num = v.exchangeItemNum * count, category = v.category})
            end
        end
        for _, v in pairs(draw_data.limitExchange or {}) do
            if v and v.drawItemId == drawItemId and v.category ~= EnumDefine.Category.Title then
                table.insert(awards, { itemID = v.exchangeItemId, num = v.exchangeItemNum * count, category = v.category})
            end
        end
    end
    CommonHelper.ShowReward(awards)
    self.bagpackModel:userItemList()
    self.activityModel:userDrawProgress(activityId)
end

function M:OnRefreshDraw(data, req_data)
    self.activityModel:activityList()
    self.loveCareModel:nurseMonthActivityInfo()
    self.draw_progress_data = self.activityModel:GetDrawProgressData()
    UIHelper.ShowView(UIViewDef.LoveCareResult, self.draw_progress_data)
end

function M:ActivityRefreshReward()
    self:RefreshItemBig()
    self:RefreshItemSmall()
    self:RefreshDrawStatus()
end

function M:OnClickDrawLot()
    CommonHelper.GameFlowLog("activity_Nurse_luckyget_start")
    if self.draw_progress_data and self.draw_progress_data.canDraw then
        self.activityModel:refreshDraw(activityId)
    end
end

function M:RefreshCurrency()
    if not activity_currency_item_id then
        return
    end
    local currNum = self.bagpackModel:GetItemNum(activity_currency_item_id)
    self.uiElemsBinder.currencyNum.text = FormatUtil.FormatAmout7(currNum)
end

function M:CheckPlayMsg()
    self:ShowMsgConent(activity_first_voice_id, activity_first_voice_i18n)
end

function M:ShowMsgConent(voiceId, conentStrs)
    if not self.showRoleId then
        return
    end
    local roleId = self.showRoleId
    local voiceId = voiceId or role_sound_id_map[self.curConentIndex]
    SoundManager.StopAudioByType(SoundType.Voice)
    local len = 0
    if voiceId then
        len = SoundManager.PlayWithRole(roleId, 0, 0, voiceId, SoundType.Voice)
    end

    local strConent = conentStrs or role_sound_map[self.curConentIndex]
    local conentStr = strConent and i18NStr[strConent] or nil
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    if self.timerTable and len > 0 then
        self.hide_msg_timer = self.timerTable:Append(function()
            self.uiElemsBinder.msgBg:SetActive(false)
        end, len, -1)
    end
    if conentStr ~= nil then
        self.uiElemsBinder.msgBg:SetActive(true)
        self.uiElemsBinder.msgContent.text = conentStr
    else
        self.uiElemsBinder.msgContent.text = ""
    end
end

function M:OnClickRole()
    CommonHelper.GameFlowLog("activity_Nurse_Usui Suzune_click")
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    self.curConentIndex = self.curConentIndex + 1
    local conentStr = role_sound_map[self.curConentIndex]
    if not conentStr then
        self.curConentIndex = 1
    end
    self:ShowMsgConent()
end

function M:OnClickAddBtn()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
end

function M:OnClickCurrencyBtn(go)
    if not activity_currency_item_id then
        return
    end
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_" .. activity_currency_item_id], pos)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.LoveCareRule)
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

function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.activityRefershText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_nurse_time)
end

return M
