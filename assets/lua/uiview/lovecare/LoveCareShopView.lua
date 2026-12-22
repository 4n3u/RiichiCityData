--[[
    Auto generated activity shop view template.
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local cache_vec3 = Vector3.New(0, 0, 0)

local M = class(UIViewBase)

local activity_currency_item_id = EnumDefine.ItemID.LoveCareCoin
local activity_role_id = 10050
local activity_first_voice_id = 7001
local activity_first_voice_i18n = "sound_content_10050_7001"

local role_sound_map = {
    [1] = "sound_content_10050_8005",
    [2] = "sound_content_10050_7026",
    [3] = "sound_content_10050_8007",
}

local role_sound_id_map = {
    [1] = 8005,
    [2] = 7026,
    [3] = 8007,
}

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class LoveCareShopViewBinder
---@field closeBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field item UnityEngine.GameObject
---@field shopItem UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field currencyBtn UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field currencyNum UnityEngine.UI.Text
---@field msgContent UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type LoveCareShopViewBinder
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
    local uiElemsBinder = self.uiElemsBinder
    local itemGo = uiElemsBinder.shopItem or uiElemsBinder.item
    self.shopList = SimpleListView.new(uiElemsBinder.content, itemGo, self.OnInitShopItem, self.OnUpdateShopItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.loveCareModel:nurseMonthExchangeInfo()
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
    Event.AddSelfListener(self, NetEvt.nurseMonthExchange, self.OnExchange)
    Event.AddSelfListener(self, NetEvt.nurseMonthExchangeInfo, self.OnExchangeInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnExchange()
    self.loveCareModel:nurseMonthExchangeInfo()
end

function M:OnExchangeInfo()
    local shopList = self:SortShopList(self.loveCareModel:GetStoreInfo() or {})
    self.shopList:UpdateListData(shopList)

    local mainInfo = self.loveCareModel:GetMainInfo()
    if mainInfo.redPointExchange then
        self.loveCareModel:nurseMonthActivityInfo()
        self.activityModel:activityList()
    end
end

function M:SortShopList(shopList)
    table.sort(shopList, function(a, b)
        local remainA = a.leftNum or 0
        local remainB = b.leftNum or 0
        if remainA <= 0 and remainB <= 0 then
            return a.id < b.id
        elseif remainA <= 0 then
            return false
        elseif remainB <= 0 then
            return true
        end
        return a.id < b.id
    end)
    return shopList
end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.prizeBtn, self.OnClickShopItem, item_info)
end

---@param data activityStoreExchangeInfo
function M:OnUpdateShopItem(item_info, data, data_idx)
    item_info.data = data
    local product = data.product
    local elemsBinder = item_info.elemsBinder
    local itemId = product and product.itemId
    local item_cfg = itemId and Configuration.item_config[itemId] or nil
    if product.category == EnumDefine.Category.Item then
        elemsBinder.shopIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        elemsBinder.shopIcon:SetNativeSize()
        elemsBinder.shopName.text = item_cfg.name
        if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
            elemsBinder.shopIcon.transform.localScale = cache_vec3:Set(0.9, 0.9, 0.9)
        else
            elemsBinder.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        end
    elseif product.category == EnumDefine.Category.Title then
        local title_cfg = itemId and Configuration.title_config[itemId] or nil
        if title_cfg then
            elemsBinder.shopIcon.sprite = self.uiResLoaderCmptCache:LoadTitle(itemId)
            elemsBinder.shopIcon:SetNativeSize()
            elemsBinder.shopName.text = i18NStr["title_name_" .. itemId]
        end
    end

    local remainValue = data.leftNum or 0
    if elemsBinder.remainText then
        if data.monthRefresh then
            elemsBinder.remainText.text = i18NStr.EXCHANGE_LEFT_MONTH_NUM .. remainValue
        else
            elemsBinder.remainText.text = i18NStr.THE_REMAINDER .. remainValue
        end
    end
    if elemsBinder.priceText and data.payment then
        elemsBinder.priceText.text = data.payment.count
    end
    if elemsBinder.soldOutGo then
        elemsBinder.soldOutGo:SetActive(remainValue <= 0)
    end
    if elemsBinder.prizeBtn then
        elemsBinder.prizeBtn:SetActive(remainValue > 0)
    end
    if remainValue <= 0 and elemsBinder.priceText then
        elemsBinder.priceText.text = i18NStr.SOLD_OUT
    end
    if elemsBinder.lockTxt then
        elemsBinder.lockTxt.text = i18NStr.SOLD_OUT
    end
end

function M:OnClickShopItem(go, item_info)
    local data = item_info.data
    if data then
        UIHelper.ShowView(UIViewDef.ActivityShopBuy, data, function(num)
            self.loveCareModel:nurseMonthExchange(data.id, num, data.product)
            UIHelper.HideView(UIViewDef.ActivityShopBuy)
        end)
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
    CommonHelper.GameFlowLog("activity_Nurse_Choi Hyorin_click")
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    self.curConentIndex = self.curConentIndex + 1
    local conentStr = role_sound_map[self.curConentIndex]
    if not conentStr then
        self.curConentIndex = 1
    end
    self:ShowMsgConent()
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
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
end

function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
