
local SimpleListView = require "UIView.Common.SimpleListView"
local M           = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.shop_list_view       = nil
    self.shop_list_data       = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
    self:InitData()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.shop_list_view = SimpleListView.new(elemsBinder.content, elemsBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self:OnCurrencyChange()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.ticketBtn, self.OnClickTicket)
    UITools.AddSelfClickHandle(self, elemsBinder.addBtn, self.OnClickAdd)
    Event.AddSelfListener(self, NetEvt.clubShopList, self.OnClubShopList)
    Event.AddSelfListener(self, NetEvt.clubShopBuy, self.OnClubShopBuy)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
end

function M:InitData()
    self.clubModel:clubShopList()
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:IsActive()
    return self.go.activeSelf
end

function M:OnClickAdd()

    self.parent:JumpTask()
end

function M:OnClickTicket(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_" .. EnumDefine.ItemID.ClubCoin], pos)
end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.previewBtn, self.OnClickPv,item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.playBtn, self.OnClickPlay,item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.priceBg, self.OnClickBuy,item_info)
end

function M:OnUpdateShopItem(item_info, data, data_idx)
    
    local elemsBinder = item_info.elemsBinder
    local item_config = Configuration.item_config[data.exchangeItemId]
    if item_config then
        local iseff = item_config.type == EnumDefine.ItemType.SpecialEffect or item_config.type == EnumDefine.ItemType.LiZhiEffect
        local iseq = CommonHelper.IsEquip(item_config.type)
        elemsBinder.name.text = item_config.name
        elemsBinder.price.text = data.originItemNum
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_config.icon)
        elemsBinder.icon:SetNativeSize()
        if data.maxExchangeTimes == 0 then
            elemsBinder.lessTxt.text = ""
            elemsBinder.outTag:SetActive(false)
        else
            elemsBinder.lessTxt.text = string.format(i18NStr.SHOP_IN_STOCK,data.maxExchangeTimes - data.exchangeTimes)
            elemsBinder.outTag:SetActive(data.maxExchangeTimes - data.exchangeTimes <= 0)
        end
        elemsBinder.locked:SetActive(item_config.is_lock == 1)
        CommonHelper.SetQualitySprite(elemsBinder.quality,item_config,self.uiResLoaderCmptCache)
        elemsBinder.previewBtn:SetActive(iseq)
        elemsBinder.playBtn:SetActive(iseff)
        --解锁没有
        if data.clubLevel >= data.shopLevel then
            elemsBinder.notOpen:SetActive(false)
        else
            elemsBinder.notOpen:SetActive(true)
            elemsBinder.notOpenTxt.text = string.format(i18NStr.Club_Shop_Tips_1,data.shopLevel)
        end
    end
end

function M:OnClickPv(go,item_info)
    local data = item_info.data
    local id  = data.exchangeItemId
    CommonHelper.ShowEquiPreview(id, nil)
end

function M:OnClickPlay(go,item_info)
    local data = item_info.data
    local id  = data.exchangeItemId
    CommonHelper.ShowEquiPreview(id, nil)
end


function M:OnClickBuy(go,item_info)

    local data = item_info.data
    local monthRefresh = data.maxExchangeTimes > 0
    local left_num = data.maxExchangeTimes - data.exchangeTimes
    if data.maxExchangeTimes > 0 and (data.maxExchangeTimes - data.exchangeTimes <= 0) then
        return
    end

    if data.maxExchangeTimes == 0 then
        left_num = 999
    end
    local shop_data = {
        payment = {
   
            count = data.originItemNum,
            itemId = data.originItemId,
        },
        product  = {
            category = 0,
            itemId = data.exchangeItemId,
            count = data.exchangeItemNum,
        },
        leftNum = left_num,
        monthRefresh = monthRefresh,
        maxNum = data.maxExchangeTimes,
        exchangeNum = data.exchangeTimes,
    }

    UIHelper.ShowView(UIViewDef.ActivityShopBuy,shop_data,function (num)
        self.clubModel:clubShopBuy(data.id,num)
    end)
end

function M:OnClubShopList(data,req_data)
    local elemsBinder = self.elemsBinder
    table.sort(data.goods,function (a,b)
        
        local state_a = a.clubLevel >= a.shopLevel
        local state_b = b.clubLevel >= b.shopLevel
        if state_a and (not state_b) then
            return true
        elseif (not state_a) and state_b then
            return false
        elseif state_a and state_b then
            return a.exchangeItemId > b.exchangeItemId
        else

            return a.shopLevel < b.shopLevel
        end
    end)

    self.shop_list_data = data.goods
    self.shop_list_view:UpdateListData(data.goods)
    local d,h,m,s = DateUtil.TimeToDMS(data.weekResetTime)
    local msg = ""
    if d > 0 then 
        msg =  string.format(i18NStr.SHOP_LESS_TIME_1,d,h,m)
    else
        msg =  string.format(i18NStr.SHOP_LESS_TIME_2,h,m)
    end

    elemsBinder.refreshTime.text = string.format("%s %s",i18NStr.SHOP_REFRESH_NAME,msg)
end

function M:OnClubShopBuy(data,req_data)

    local count = req_data.num
    local id = req_data.goodsId
    local item_id = nil
    local item_count = 0
    for k,v in pairs(self.shop_list_data or {}) do
        if id == v.id then
            item_id = v.exchangeItemId
            item_count = v.exchangeItemNum 
            break
        end
    end
    local show_rewards = {{itemID = item_id ,num = item_count * count }}
    CommonHelper.ShowReward(show_rewards)
    self.clubModel:clubShopList()
    UIHelper.HideView(UIViewDef.ActivityShopBuy)
end

function M:OnCurrencyChange()
    local elemsBinder = self.elemsBinder
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.ClubCoin)
    elemsBinder.ticketText.text = FormatUtil.FormatAmout7(cnt)
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
end

function M:Destroy()
    Event.RemoveSelfListener(self)
end

return M