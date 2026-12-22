local SimpleListView = require "UIView/Common/SimpleListView"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)

local role_sound_map = {
    [1] = "sound_content_10036_8005",
    [2] = "sound_content_10036_8006",
    [3] = "sound_content_10036_8007",
}

local role_sound_id_map = {
    [1] = 8005,
    [2] = 8006,
    [3] = 8007,
}

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class Anniversary4ShopViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field shopItem UnityEngine.GameObject
---@field currencyTipsBtn UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field currencyNum UnityEngine.UI.Text
---@field msgContent UnityEngine.UI.Text
---@field currencyViewIcon UnityEngine.UI.Image
---@field descText UnityEngine.UI.Text
---@field content UnityEngine.RectTransform
---@field logo_chs UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type Anniversary4ShopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type Anniversary4Model
    self.Anniversary4Model = GameModules.ModelMgr:GetModel(EModelType.Anniversary4Model)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.shopList = SimpleListView.new(self.uiElemsBinder.content, self.uiElemsBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.Anniversary4Model:anniversary4Store()
    self:RefreshCurrency()
    self.showRoleId = 10036
    self.curConentIndex = math.random(1,3)
    self:CheckPlayMsg()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    --UITools.AddSelfClickHandle(self, uiElemsBinder.currencyTipsBtn, self.OnClickCurrencyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.anniversary4Exchange, self.OnStoreExchange)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, NetEvt.anniversary4Store, self.OnStoreInfo)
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

function M:OnStoreExchange()
    self.Anniversary4Model:anniversary4Store()
end

function M:OnStoreInfo()
    ---@type activityStoreExchangeInfo[]
    self.storeItemInfos = self.Anniversary4Model:GetStoreData()
    local sortShopList = self:SortShopList(self.storeItemInfos or {})
    self.shopList:UpdateListData(sortShopList)
end

function M:OnClickShopItem(go,item_info)
    --弹出购买弹窗
    ---@type activityStoreExchangeInfo
    local data = item_info.data
    if data then
        local leftNum = data.times
        data.leftNum = leftNum
        if leftNum == 0 then
            CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        else
            UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
                self.Anniversary4Model:anniversary4Exchange(data.id,num,data.product)
                UIHelper.HideView(UIViewDef.ActivityShopBuy)
            end)
        end
    end
end


function M:OnPreviewButtonClick(go, itemInfo)
    local data = itemInfo.data
    local itemId = data.product.itemId
    if data.product.category == EnumDefine.Category.Title then
        CommonHelper.ShowEquiPreview(30000, nil, nil, itemId)
    else
        CommonHelper.ShowEquiPreview(itemId, data)
    end
end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.prizeBtn, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.previewBtn, self.OnPreviewButtonClick, item_info)
end

---@param data activityStoreExchangeInfo
function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local itemId = data.product.itemId
    local item_cfg = Configuration.item_config[itemId]
    if data.product.category == EnumDefine.Category.Item then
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
    elemsBinder.lockTxt.text = i18NStr.SOLD_OUT
    local pay_item_cfg = Configuration.item_config[data.payment.itemId]
    elemsBinder.paymentImg.sprite = self.uiResLoaderCmptCache:LoadItem(pay_item_cfg.icon)
    elemsBinder.priceText.text = data.payment.count
    --是否已经兑换完了
    if remainValue <= 0 then
        --兑换完了
        elemsBinder.soldOutGo:SetActive(true)
        elemsBinder.prizeBtn:SetActive(false)
        elemsBinder.priceText.text = i18NStr.SOLD_OUT
    else
        elemsBinder.soldOutGo:SetActive(false)
        elemsBinder.prizeBtn:SetActive(true)
    end
    local isTitle = data.product.category == EnumDefine.Category.Title
    local previewType = CommonHelper.CheckPreviewType(item_cfg.type)
    elemsBinder.previewBtn:SetActive(previewType == 2 or isTitle)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.Anniversary4Coin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end


function M:CheckPlayMsg()
    self:ShowMsgConent(7001,"sound_content_10036_7001")
end

function M:ShowMsgConent(voiceId,conentStrs)
    local roleId = self.showRoleId
    local voiceId = voiceId or role_sound_id_map[self.curConentIndex]
    SoundManager.StopAudioByType(SoundType.Voice)
    SoundManager.PlayWithRole(roleId,0,0, voiceId, SoundType.Voice)

    local strConent = conentStrs or role_sound_map[self.curConentIndex]
    local conentStr = i18NStr[strConent]
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    self.hide_msg_timer = self.timerTable:Append(function()
        self.uiElemsBinder.msgBg:SetActive(false)
    end, 5, -1)
    local msg_content = conentStr
    if msg_content ~= nil then
        self.uiElemsBinder.msgBg:SetActive(true)
        self.uiElemsBinder.msgContent.text = msg_content
    else
        self.uiElemsBinder.msgContent.text = ""
    end
end


function M:OnClickRole()
    CommonHelper.GameFlowLog("activity_ol_Kazama_Shizuku_click")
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
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.Anniversary4Coin], pos)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.Anniversary4Rule)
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
    self.Anniversary4Model:anniversary4Activity()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M