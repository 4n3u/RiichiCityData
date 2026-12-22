local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase     = require "Modules/UIView/UIViewBase"
local PrefabLoader   = require "Modules/Resource/PrefabLoader"
local TimerTable     = require "Common/TimerTable"
local M              = class(UIViewBase)

local BubbleCfg = {
    enter = {key = "sound_content_10048_8001",sound = "8001"},
    click = {
       {key = "sound_content_10048_8005",sound = "8005"},
       {key = "sound_content_10048_8006",sound = "8006"},
       {key = "sound_content_10048_8007",sound = "8007"},
    },
    showTime  = 5,
    spineName = "1004803",
    scale     = {0.45,0.45,0.45},
    pos       = {-651,-774,0},
    role_id   = 10048,
    skin_id   = 1004803,
    model     = 0
}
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
    self.anniversary35rdModel = GameModules.ModelMgr:GetModel(EModelType.Anniversary35rdModel)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.acitivty_id          = nil
    self.buy_ald              = false
    self.timerTable           = nil
    self.bubbleTimer          = nil
    self.roleGo               = nil
    self.shop_list_view       = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.shopItem, self.OnInitItem,self.OnUpdateItem, self)
end

function M:OnShow(acitivty_id)
    self.timerTable = TimerTable.new()
    self.acitivty_id = acitivty_id
    self:OnAnniversary35ShopInfo()
    self.anniversary35rdModel:anniversary35ShopInfo(self.acitivty_id)
    self:OnCurrencyChange()
    self:ShowSpine()
    self:ShowBubble()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg, self.OnCurrencyClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn,  self.OnClickHelp)

    Event.AddSelfListener(self, NetEvt.anniversary35ShopInfo, self.OnAnniversary35ShopInfo)
    Event.AddSelfListener(self, NetEvt.anniversary35ShopBuy, self.OnAnniversary35ShopBuy)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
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
end

--界面销毁
function M:OnDestroy()

end

function M:ShowSpine()
    
    local uiElemsBinder = self.uiElemsBinder
    self.roleGo = uiElemsBinder.roleGo
    UITools.RemoveSelfClickHandle(self, self.roleGo)
    UITools.AddSelfClickHandle(self, self.roleGo, self.OnClickRoleGo)
end

function M:ShowBubble(trigger_type)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.bubble:SetActive(true)
    local show_msg = BubbleCfg.enter.key
    local sound_name = BubbleCfg.enter.sound
    if trigger_type == TriggerType.Click then
        --点击
        local rdx = math.random(1,#BubbleCfg.click)
        show_msg = BubbleCfg.click[rdx].key
        sound_name = BubbleCfg.click[rdx].sound
    end
    uiElemsBinder.bubbleMsg.text = i18NStr[show_msg]
    self:StopBubbleTimer()
    SoundManager.StopAudioByType(SoundType.Voice)
    local len = SoundManager.PlayWithRole(BubbleCfg.role_id,BubbleCfg.skin_id,BubbleCfg.model,sound_name,SoundType.Voice)
    self.bubbleTimer = self.timerTable:Append(function ()
        uiElemsBinder.bubble:SetActive(false)
    end,len or BubbleCfg.showTime,1)
end


function M:StopBubbleTimer()
    if self.bubbleTimer then
        self.bubbleTimer:Stop()
        self.bubbleTimer = nil
    end
end

function M:OnClickRoleGo()

    self:ShowBubble(TriggerType.Click)
    CommonHelper.GameFlowLog("activity_35rd_Kazama_Shizuku_click")
    
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.Anniversary35rdAct,2)   
    CommonHelper.GameFlowLog("activity_35rd_rule_display")
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.Anniversary35rdGuide)
    CommonHelper.GameFlowLog("activity_35rd_info_display")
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
            self.anniversary35rdModel:anniversary35ShopBuy(self.acitivty_id,data.id,num)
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

    elemsBinder.cost.text = data.payment.count
    elemsBinder.num.text = i18NStr.THE_REMAINDER .. data.leftNum
    local isSoldOut = data.leftNum <= 0
    elemsBinder.outNode:SetActive(isSoldOut)
    elemsBinder.buyBtn:SetActive(not isSoldOut)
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
        if CommonHelper.IsEquip(itemConfig.type) then
            short_name = get_goods_short_name(itemConfig.name, split_char)
        end
        elemsBinder.name.text = short_name
        local previewType = CommonHelper.CheckPreviewType(itemConfig.type)
        elemsBinder.previewBtn:SetActive(previewType == 2 or isTitle)
    end
end


function M:OnClickClose()
    self.anniversary35rdModel:anniversary35Info(self.acitivty_id)
    self:Close()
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

function M:OnAnniversary35ShopInfo(data, reqData)
    local shop_data = self.anniversary35rdModel:GetShopData()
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

function M:OnAnniversary35ShopBuy(data,reqData)
    UIHelper.HideView(UIViewDef.ActivityShopBuy)
    for i, v in ipairs(self.shop_list_view.list_data) do
        if v.id == reqData.id and v.product.category ~= EnumDefine.Category.Title then
            local item = {
                itemID = v.product.itemId,
                count = reqData.num * v.product.count
            }
            CommonHelper.ShowReward({item})
            break
        end
    end
    self.anniversary35rdModel:anniversary35ShopInfo(self.acitivty_id)
    self.buy_ald = true
end

function M:OnCurrencyChange()
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.Anni35rdAct)
    self.uiElemsBinder.currencyNum.text = FormatUtil.FormatThreeNum(cnt)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    local shopEle = CommonHelper.GetUIElemBinder(self.uiElemsBinder.shopItem)
    shopEle.outTxt.text = i18NStr.activity_3_5anniv_title_002
end

return M