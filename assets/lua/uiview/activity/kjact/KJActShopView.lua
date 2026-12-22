--KJ 麻雀破戒录-商店
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable   = require "Common/TimerTable"
local M          = class(UIViewBase)

local bubble_role_id = 20014
local enterBubbleCfg = {key = "sound_content_20014_7001",sound = "7001"}

local clickBubbleCfg_List = {
    [1] = {key = "sound_content_20014_8002",sound = "8002"},
    [2] = {key = "sound_content_20014_4002",sound = "4002"},
}

local get_goods_short_name = function(origin_name, split_char)
    if origin_name == nil then
        return
    end
    local names = string.split(origin_name, split_char)
    if #names > 1 then
        local res = names[2]
        for i = 3, #names do
            res = res .. split_char .. names[i]
        end
        return FormatUtil.Trim(res)
    end
    return names[1]
end

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.kjModel = GameModules.ModelMgr:GetModel(EModelType.KJModel)

    self.shop_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitShopItem, self.OnUpdateShopItem, self)
end

function M:OnShow(activity_id)
    self.activity_id = activity_id
    self.timerTable = TimerTable.new()
    self:OnCurrencyChange()
    self.kjModel:Request_KJExchangeInfo(activity_id)
    self:ShowChatBubble(enterBubbleCfg)
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBtn,self.OnClickCurrency)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn, self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.role_btn, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
    Event.AddSelfListener(self, NetEvt.kjExchangeInfo, self.OnExchangeInfoReply)
    Event.AddSelfListener(self, NetEvt.kjExchange, self.OnExchangeReply)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.kjModel:Request_KJActivityInfo(self.activity_id)
    self:ClearTimerTable()
    self:StopBubbleTimer()
end

function M:OnDestroy()
    self:ClearTimerTable()
    self:StopBubbleTimer()
end

function M:ClearTimerTable()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:StopBubbleTimer()
    if self.bubbleTimer then
        self.bubbleTimer:Stop()
        self.bubbleTimer = nil
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    self.uiElemsBinder.text_tips.text = i18NStr.act_kj_event_shop_text_addition
end

function M:OnCurrencyChange()
    local uiElemsBinder = self.uiElemsBinder
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.KJActCoin)
    uiElemsBinder.text_number.text = FormatUtil.FormatThreeNum(cnt)
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.KJActCoin], pos)
end

function M:OnExchangeInfoReply(data, req_data)
    local shop_data = data
    if shop_data == nil then
        return
    end
    local normal_list = {}
    local out_list = {}
    for k,v in pairs(shop_data.products or {}) do
        if v.leftNum == 0 then
            table.insert(out_list,v)
        else
            table.insert(normal_list,v)
        end
    end
    for k,v in pairs(out_list or {}) do
        table.insert(normal_list,v)
    end
    self.shop_list_view:UpdateListData(normal_list)
end

function M:OnExchangeReply(data, req_data)
    UIHelper.HideView(UIViewDef.ActivityShopBuy)
    local shop_data = self.kjModel:GetShopData()
    if shop_data == nil then
        return
    end
    for i, v in ipairs(shop_data.products) do
        if v.id == req_data.id and v.product.category ~= EnumDefine.Category.Title then
            local item = {
                itemID = v.product.itemId,
                count = req_data.num
            }
            CommonHelper.ShowReward({item})
            break
        end
    end
    self.kjModel:Request_KJExchangeInfo(self.activity_id)
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_kj_shop_btn_back_click")
    self:Close()
end

function M:OnClickHome()
    CommonHelper.GameFlowLog("activity_kj_shop_btn_home_click")
    self:Close()
    local view = UIHelper.FindView(UIViewDef.KJActMain)
    if view then
        view:Close()
    end
end

function M:OnClickRole()
    CommonHelper.GameFlowLog("activity_kj_shop_role_click")
    local index = math.random(1, #clickBubbleCfg_List)
    self:ShowChatBubble(clickBubbleCfg_List[index])
end

function M:ShowChatBubble(BubbleCfg)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.chat:SetActive(true)

    local show_msg = BubbleCfg.key
    local sound_name = BubbleCfg.sound

    uiElemsBinder.text_chat.text = i18NStr[show_msg]
    self:StopBubbleTimer()
    SoundManager.StopAudioByType(SoundType.Voice)
    local len = SoundManager.PlayWithRole(bubble_role_id, 0, 0, sound_name, SoundType.Voice)
    self.bubbleTimer = self.timerTable:Append(function ()
        uiElemsBinder.chat:SetActive(false)
    end, len or 5, 1)
end

---------------商店列表------------------

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.zoomBtn, self.OnClickZoom, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.buyBtn, self.OnBuyClick, item_info)
end

function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    --价格数量
    elemsBinder.text_price.text = data.payment.count
    elemsBinder.text_num.text = i18NStr.THE_REMAINDER .. data.leftNum
    --售罄
    local isSoldOut = data.leftNum <= 0
    elemsBinder.image_soldout:SetActive(isSoldOut)

    local itemId = data.product.itemId
    local itemConfig = nil
    local isTitle = data.product.category == EnumDefine.Category.Title
    if isTitle then
        itemConfig = Configuration.title_config[itemId]
    else
        itemConfig = Configuration.item_config[itemId]
    end

    if itemConfig then
        local scale = 1
        local sprite = nil
        local iconComp = elemsBinder.icon
        if isTitle then
            sprite = self.uiResLoaderCmptCache:LoadTitle(itemId)
            scale = 0.85
        else
            sprite = self.uiResLoaderCmptCache:LoadItem(itemConfig.icon)
            scale = itemConfig.type == EnumDefine.ItemType.AvatarFrame and 0.85 or 1
        end
        iconComp.transform.localScale = Vector3.one * scale * 0.8
        iconComp.sprite = sprite
        iconComp:SetNativeSize()

        local short_name = itemConfig.name
        local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"

        if isTitle then
            short_name = get_goods_short_name(short_name, "-")
            short_name = get_goods_short_name(short_name, "·")
            short_name = get_goods_short_name(short_name, "・")
        else
            if CommonHelper.IsEquip(itemConfig.type) then
                short_name = get_goods_short_name(itemConfig.name, split_char)
            end
        end
        elemsBinder.text_name.text = short_name
        local previewType = CommonHelper.CheckPreviewType(itemConfig.type)
        elemsBinder.zoomBtn:SetActive(previewType == 2 or isTitle)
    end
end

function M:OnClickZoom(go,item_info)
    local data = item_info.data
    local itemId = data.product.itemId
    if data.product.category == EnumDefine.Category.Title then
        CommonHelper.ShowEquiPreview(30000, nil, nil, itemId)
    else
        CommonHelper.ShowEquiPreview(itemId, data)
    end
end

function M:OnBuyClick(go, itemInfo)
    local data = itemInfo.data
    CommonHelper.GameFlowLog("activity_kj_shop_btn_item_buy_click", data.id)
    if data.leftNum <= 0 then
        CommonHelper.ShowTips(i18NStr.SOLD_OUT)
    else
        UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
            self.kjModel:Request_KJExchange(self.activity_id, data.id, num)
        end)
    end
end

-------------商店列表 end----------------

return M