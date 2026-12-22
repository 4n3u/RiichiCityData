--[[
    %@des
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)

local role_sound_map = {
    [1] = "sound_content_10050_8005",
    [2] = "sound_content_10050_8006",
    [3] = "sound_content_10050_8007",
}

local role_sound_id_map = {
    [1] = 8005,
    [2] = 8006,
    [3] = 8007,
}
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class BartendingShopViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field shopItem UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field currencyNum UnityEngine.UI.Text
---@field msgContent UnityEngine.UI.Text
---@field currencyViewIcon UnityEngine.UI.Image
---@field content UnityEngine.RectTransform
---@field logo_chs UnityEngine.UI.Image
---@field descText UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type BartendingShopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BartendingModel
    self.BartendingModel = GameModules.ModelMgr:GetModel(EModelType.BartendingModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.shopList = SimpleListView.new(self.uiElemsBinder.content, self.uiElemsBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
end

function M:OnShow(isReRefersh)
    self.isReRefersh = isReRefersh
    self.timerTable = TimerTable.new()
    self.BartendingModel:bunnyGirlStore()
    self:RefreshCurrency()
    self.showRoleId = 10050
    self.curConentIndex = math.random(1,3)
    self:CheckPlayMsg()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTipBtn)
    --UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAddBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.bunnyGirlExchange, self.OnBunnyGirlExchange)
    Event.AddSelfListener(self, NetEvt.bunnyGirlStore, self.OnBunnyGirlStore)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:SortShopList(shopList)
    ---@param a activityStoreExchangeInfo
    ---@param b activityStoreExchangeInfo
    table.sort(shopList,function(a, b)
        local remainA = a.times
        local remainB = b.times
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

function M:OnBunnyGirlExchange()
    self.BartendingModel:bunnyGirlStore()
end

function M:OnBunnyGirlStore()
    if self.isReRefersh then
        self.isReRefersh = false
        self.BartendingModel:bunnyGirlActivity()
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        activityModel:activityList()
    end
    ---@type ActivityStoreExchangeData[]
    self.storeItemInfos = self.BartendingModel:GetShopData()
    local sortShopList = self:SortShopList(self.storeItemInfos or {})
    self.shopList:UpdateListData(sortShopList)
end

function M:OnClickShopItem(go,item_info)
    --弹出购买弹窗
    ---@type activityStoreExchangeInfo
    local data = item_info.data
    if data then
        local leftNum = data.leftNum
        data.leftNum = leftNum
        if leftNum == 0 then
            CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        else
            UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
                self.BartendingModel:bunnyGirlExchange(data.id,num,data.product)
                UIHelper.HideView(UIViewDef.ActivityShopBuy)
            end)
        end
    end
end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.prizeBtn, self.OnClickShopItem, item_info)
end

---@param data activityStoreExchangeInfo
function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local itemId = data.product.itemId
    local item_cfg = Configuration.item_config[itemId]
    if item_cfg then
        elemsBinder.shopIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        elemsBinder.shopIcon:SetNativeSize()
        elemsBinder.shopName.text = item_cfg.name
        local item_type = item_cfg.type
        if item_type == EnumDefine.ItemType.AvatarFrame then
            elemsBinder.shopIcon.transform.localScale = cache_vec3:Set(0.8, 0.8, 0.8)
        else
            elemsBinder.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        end
    else
        local title_cfg = Configuration.title_config[itemId]
        if title_cfg then
            elemsBinder.shopIcon.sprite = self.uiResLoaderCmptCache:LoadTitle(itemId)
            elemsBinder.shopIcon:SetNativeSize()
            elemsBinder.shopName.text = i18NStr["title_name_"..itemId]
        end
    end
    local remainValue = data.times
    local remainStr = remainValue
    if data.monthRefresh then
        elemsBinder.remainText.text = i18NStr.EXCHANGE_LEFT_MONTH_NUM..remainStr
    else
        elemsBinder.remainText.text = i18NStr.THE_REMAINDER..remainStr
    end
    elemsBinder.priceText.text = data.payment.count
    --是否已经兑换完了
    if remainValue <= 0 then
        --兑换完了
        elemsBinder.soldOutGo:SetActive(true)
        elemsBinder.prizeBtn:SetActive(false)
        elemsBinder.lockTxt.text = i18NStr.SOLD_OUT
    else
        elemsBinder.soldOutGo:SetActive(false)
        elemsBinder.prizeBtn:SetActive(true)
    end
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.BartendCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end


function M:CheckPlayMsg()
    self:ShowMsgConent(7001,"sound_content_10050_7001")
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
    CommonHelper.GameFlowLog("activity_bunny_Choi Hyorin_click")
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    self.curConentIndex = self.curConentIndex + 1
    local conentStr = role_sound_map[self.curConentIndex]
    if not conentStr then
        self.curConentIndex = 1
    end
    self:ShowMsgConent()
end

function M:OnClickAddBtn()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.fangCouponRecharge)
end

function M:OnClickCurrencyBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.BartendCoin], pos)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.BartendingRule)
end

function M:OnClickTipBtn()
    CommonHelper.GameFlowLog("activity_bunny_info_display")
    UIHelper.ShowView(UIViewDef.BartendingGuide)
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

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M