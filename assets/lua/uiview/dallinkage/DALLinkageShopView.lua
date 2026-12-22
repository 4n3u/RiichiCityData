--[[
    %@des
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)

local role_id_radom_map = {
    [1] = 10059,
    [2] = 10060,
    [3] = 10061,
    [4] = 10062,
}

local role_click_map = {
    [10059] = {
        contentKey = "sound_content_10059_8005",
        soundId = 8005,
    },
    [10060] = {
        contentKey = "sound_content_10060_8004",
        soundId = 8004,
    },
    [10061] = {
        contentKey = "sound_content_10061_8001",
        soundId = 8001,
    },
    [10062] = {
        contentKey = "sound_content_10062_8001",
        soundId = 8001,
    },
}

local role_enter_map = {
    [10059] = {
        contentKey = "sound_content_10059_8005",
        soundId = 8005,
    },
    [10060] = {
        contentKey = "sound_content_10060_8007",
        soundId = 8007,
    },
    [10061] = {
        contentKey = "sound_content_10061_8005",
        soundId = 8005,
    },
    [10062] = {
        contentKey = "sound_content_10062_5010",
        soundId = 5010,
    },
}

local role_getReward_map = {
    [10059] = {
        contentKey = "sound_content_10059_8006",
        soundId = 8006,
    },
    [10060] = {
        contentKey = "sound_content_10060_5008",
        soundId = 5008,
    },
    [10061] = {
        contentKey = "sound_content_10061_8002",
        soundId = 8002,
    },
    [10062] = {
        contentKey = "sound_content_10062_5009",
        soundId = 5009,
    },
}

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DALLinkageShopViewBinder
---@field homeBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field shopItem UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field currencyNum UnityEngine.UI.Text
---@field msgContent UnityEngine.UI.Text
---@field currencyViewIcon UnityEngine.UI.Image
---@field content UnityEngine.RectTransform
---@field refershText UnityEngine.Component
---@field content UnityEngine.Component

function M:OnBindVariable()
    ---@type DALLinkageShopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type DALLycorisModel
    self.DALLycorisModel = GameModules.ModelMgr:GetModel(EModelType.DALLycorisModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.shopList = SimpleListView.new(self.uiElemsBinder.content, self.uiElemsBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.DALLycorisModel:dalExchangeInfo()
    self:RefreshCurrency()
    local radomRoleIndex = math.random(1,4)
    self.showRoleId = role_id_radom_map[radomRoleIndex]
    self:PlayEnterMsg(radomRoleIndex)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHomeBtn)
    --UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    --UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAddBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.dalExchange, self.OnWorkplaceStoreExchange)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, NetEvt.dalExchangeInfo, self.OnWorkplaceStore)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:SortShopList(shopList)
    ---@param a activityStoreExchangeInfo
    ---@param b activityStoreExchangeInfo
    table.sort(shopList,function(a, b)
        local remainA = a.leftNum
        local remainB = b.leftNum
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

function M:OnWorkplaceStoreExchange()
    self.DALLycorisModel:dalExchangeInfo()
end

function M:OnWorkplaceStore()
    ---@type activityStoreExchangeInfo[]
    self.storeItemInfos = self.DALLycorisModel:GetStoreData()
    local sortShopList = self:SortShopList(self.storeItemInfos or {})
    self.shopList:UpdateListData(sortShopList)
    self:PlayRewardGetMsg()

    local mainInfo = self.DALLycorisModel:GetMainInfo()
    if mainInfo.redPointExchange then
        self.DALLycorisModel:dalActivityInfo()
        self.activityModel:activityList()
    end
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
                self.DALLycorisModel:dalExchange(data.id,num,data.product)
                UIHelper.HideView(UIViewDef.ActivityShopBuy)
            end)
        end
        CommonHelper.GameFlowLog("activity_dal_shop_btn_item_buy_click",data.id)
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
    local item_cfg = nil
    local isTitle = data.product.category == EnumDefine.Category.Title

    if isTitle then
        item_cfg = Configuration.title_config[itemId]
    else
        item_cfg = Configuration.item_config[itemId]
    end

    if not isTitle then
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
        elemsBinder.shopIcon.transform.localScale = cache_vec3:Set(1.125, 1.125, 1.125)
        elemsBinder.shopIcon.sprite = self.uiResLoaderCmptCache:LoadTitle(itemId)
        elemsBinder.shopIcon:SetNativeSize()
        elemsBinder.shopName.text = i18NStr["title_name_"..itemId]
    end
    local remainValue = data.leftNum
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
        elemsBinder.priceText.text = i18NStr.SOLD_OUT
        elemsBinder.soldImg.sprite = LocalizationUtil.GetLanSprite("center_piyolist_item2_image_soldout", "DALLinkageShop", self.uiResLoaderCmptCache)
    else
        elemsBinder.soldOutGo:SetActive(false)
        elemsBinder.prizeBtn:SetActive(true)
    end
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.DALLycorisCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:PlayRewardGetMsg()
    local roleEnterData = role_getReward_map[self.showRoleId]
    self:ShowMsgConent(roleEnterData.soundId,roleEnterData.contentKey)
end

function M:PlayEnterMsg(radomRoleIndex)
    for i=1,4 do
        local roleGo = self.uiElemsBinder.roleGos[i]
        roleGo:SetActive(radomRoleIndex == i)
    end
    local roleEnterData = role_enter_map[self.showRoleId]
    self:ShowMsgConent(roleEnterData.soundId,roleEnterData.contentKey)
end

function M:ShowMsgConent(aimVoiceId,aimConentStrs)
    SoundManager.StopAudioByType(SoundType.Voice)
    local roleId = self.showRoleId
    local voiceId,strConent
    if aimVoiceId and aimConentStrs then
        voiceId = aimVoiceId
        strConent = aimConentStrs
    else
        local roleEnterData = role_click_map[self.showRoleId]
        voiceId = roleEnterData.soundId
        strConent = roleEnterData.contentKey
    end
    local len =  SoundManager.PlayWithRole(roleId,0,0, voiceId, SoundType.Voice)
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
    CommonHelper.GameFlowLog("activity_dal_shop_role_click")
    self:ShowMsgConent()
end

function M:OnClickAddBtn()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.fangCouponRecharge)
end

function M:OnClickHomeBtn()
    CommonHelper.GameFlowLog("activity_dal_shop_btn_home_click")
    self.DALLycorisModel:CloseAllGHPanel()
end

function M:OnClickCurrencyBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.DALLycorisCoin], pos)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.DALLinkageRule)
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_dal_shop_btn_back_click")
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