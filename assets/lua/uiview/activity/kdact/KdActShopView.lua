local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase     = require "Modules/UIView/UIViewBase"
local PrefabLoader   = require "Modules/Resource/PrefabLoader"
local TimerTable     = require "Common/TimerTable"
local M              = class(UIViewBase)

local BubbleCfgList = {
    [1] = {

        enter = {key = "sound_content_10071_7001",sound = "7001"},
        click = {
           {key = "sound_content_10071_8004",sound = "8004"},
           {key = "sound_content_10071_8006",sound = "8006"},
           {key = "sound_content_10071_8007",sound = "8007"},
        },
        showTime  = 5,
        role_id   = 10071,
        skin_id   = 0,
        model     = 0
    },
    [2] = {

        enter = {key = "sound_content_10072_7001",sound = "7001"},
        click = {
           {key = "sound_content_10072_6001",sound = "6001"},
           {key = "sound_content_10072_3005",sound = "3005"},
           {key = "sound_content_10072_8012",sound = "8012"},
        },
        showTime  = 5,
        role_id   = 10072,
        skin_id   = 0,
        model     = 0
    }, 
}

local BubbleCfg = nil

local TriggerType = {
    Enter = 0,
    Click = 1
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
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader         = PrefabLoader.new()
    self.kdModel              = GameModules.ModelMgr:GetModel(EModelType.KDModel)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.acitivty_id          = nil
    self.timerTable           = nil
    self.bubbleTimer          = nil
    self.roleGo               = nil
    self.is_exchange          = false
    self.role_idx             = 0
    self.shop_list_view       = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.shopItem, self.OnInitItem,self.OnUpdateItem, self)
    local idx = math.random(1,100)
    if idx <= 50 then
        BubbleCfg = BubbleCfgList[1]
        self.role_idx = 1
    else
        self.role_idx = 2
        BubbleCfg = BubbleCfgList[2]
    end
end

function M:OnShow(acitivty_id)
    self.timerTable = TimerTable.new()
    self.acitivty_id = acitivty_id
    self:OnCurrencyChange()
    self:OnKdzyExchangeInfo()
    self.kdModel:kdzyExchangeInfo(self.acitivty_id)
    self:ShowBubble()
    self:ShowSpine()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)
    -- UITools.AddSelfClickHandle(self, uiElemsBinder.currencyTipBtn, self.OnClickCurrencyTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBtn,self.OnClickCurrency)
    uiElemsBinder.infoMaskEv.onPointEvent = function()
        uiElemsBinder.infoMask:SetActive(false)
    end
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
    Event.AddSelfListener(self, NetEvt.kdzyExchangeInfo, self.OnKdzyExchangeInfo)
    Event.AddSelfListener(self, NetEvt.kdzyExchange, self.OnKdzyExchange)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopBubbleTimer()
    self.kdModel:kdzyActivityInfo(self.acitivty_id)
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickRule()
    
end


function M:OnClickClose()
    self:Close()
end

function M:OnClickRole()
    self:ShowBubble(TriggerType.Click)
end

function M:OnClickCurrencyTip()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.infoMask:SetActive(true)
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.KDActCoin], pos)
end

function M:StopBubbleTimer()
    if self.bubbleTimer then
        self.bubbleTimer:Stop()
        self.bubbleTimer = nil
    end
end

function M:OnClickTip()

    UIHelper.ShowView(UIViewDef.MemoryMahjongRule)
end

function M:OnInitItem(itemInfo)
    UITools.AddSelfClickHandle(self, itemInfo.itemGo, self.OnItemClick, itemInfo)
    UITools.AddSelfClickHandle(self, itemInfo.elemsBinder.previewBtn, self.OnPreviewButtonClick, itemInfo)
end

function M:OnItemClick(go, itemInfo)
    local data = itemInfo.data
    if data.leftNum <= 0 then
        CommonHelper.ShowTips(i18NStr.SOLD_OUT)
    else
        UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
            self.kdModel:kdzyExchange(self.acitivty_id,data.id,num)
        end)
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

function M:OnUpdateItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.priceText.text = data.payment.count
    elemsBinder.remainText.text = i18NStr.THE_REMAINDER .. data.leftNum
    local isSoldOut = data.leftNum <= 0
    elemsBinder.soldOutGo:SetActive(isSoldOut)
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
        iconComp.transform.localScale = Vector3.one * scale * 0.9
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
        elemsBinder.name.text = short_name
        local previewType = CommonHelper.CheckPreviewType(itemConfig.type)
        elemsBinder.previewBtn:SetActive(previewType == 2 or isTitle)
    end
end

function M:OnCurrencyClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.15
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.item_des_10090, pos)
end

function M:OnUnoActivityExchangeInfo(data)
    table.sort(data, function(a, b)
        if not a.leftNum then
            a.leftNum = a.exchangeMaxTime - a.exchangeTime
        end
        if not b.leftNum then
            b.leftNum = b.exchangeMaxTime - b.exchangeTime
        end
        local leftNumA = a.leftNum
        local leftNumB = b.leftNum
        if (leftNumA <= 0 or leftNumB <= 0) and (leftNumA ~= leftNumB) then
            return leftNumA > 0
        else
            return a.id < b.id
        end
    end)
    self.shop_list_view:UpdateListData(data)
end

function M:OnCurrencyChange()
    local uiElemsBinder = self.uiElemsBinder
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.KDActCoin)
    uiElemsBinder.currencyNum.text = FormatUtil.FormatThreeNum(cnt)
end

function M:OnKdzyExchange(data,req_data)
    UIHelper.HideView(UIViewDef.ActivityShopBuy)
    local shop_data = self.kdModel:GetShopData()
    if shop_data == nil then
        return
    end
    for i, v in ipairs(shop_data.products) do
        if v.id == req_data.id and v.product.category ~= EnumDefine.Category.Title then
            local item = {
                itemID = v.product.itemId,
                count = v.product.count * req_data.num
            }
            CommonHelper.ShowReward({item})
            break
        end
    end
    self.kdModel:kdzyExchangeInfo(self.acitivty_id)
    self.is_exchange = true
end

function M:OnKdzyExchangeInfo(data,req_data)
    local shop_data = self.kdModel:GetShopData()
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

function M:ShowBubble(trigger_type)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.msgBg:SetActive(true)
    local show_msg = BubbleCfg.enter.key
    local sound_name = BubbleCfg.enter.sound
    if trigger_type == TriggerType.Click then
        --点击
        local rdx = math.random(1,#BubbleCfg.click)
        show_msg = BubbleCfg.click[rdx].key
        sound_name = BubbleCfg.click[rdx].sound
    end
    uiElemsBinder.msgContent.text = i18NStr[show_msg]
    self:StopBubbleTimer()
    SoundManager.StopAudioByType(SoundType.Voice)
    local len = SoundManager.PlayWithRole(BubbleCfg.role_id,BubbleCfg.skin_id,BubbleCfg.model,sound_name,SoundType.Voice)
    self.bubbleTimer = self.timerTable:Append(function ()
        uiElemsBinder.msgBg:SetActive(false)
    end,len or BubbleCfg.showTime,1)
end

function M:ShowSpine()
    local uiElemsBinder = self.uiElemsBinder
    if self.role_idx == 1 then
        uiElemsBinder.spine1:SetActive(true)
        uiElemsBinder.spine2:SetActive(false)
    else
        uiElemsBinder.spine1:SetActive(false)
        uiElemsBinder.spine2:SetActive(true)
    end

end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    uiElemsBinder.refreshTime.text = i18NStr.activity_kakegurui_event_shop_tip
    local msg1 = i18NStr.act_kakegurui_event_rule_text_1 or ""
    local msg2 = i18NStr.act_kakegurui_event_rule_text_12 or ""
    uiElemsBinder.infoContent.text = msg1..msg2

end

return M