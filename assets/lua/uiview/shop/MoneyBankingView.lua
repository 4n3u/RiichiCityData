--[[
    Copyright(c) HappyWoods
    Creator     : Jack.xiao
    Date        : 2023/12/21
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local DOTween = csharp.DOTween
local cache_vec3 = Vector3.New(0, 0, 0)
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

local productLabel_tag_cfg = {
    [EnumDefine.productLabel.activity] = { 
        key = "SHOP_ACT_TAG",
        spr = "store_tips_tag_1"
    },
    [EnumDefine.productLabel.weekly] =  { 
        key = "SHOP_WEEKLY",
        spr = "store_tips_tag_2"
    },
    [EnumDefine.productLabel.timeLimit] =  {
         key = "DRAW_LIMIT_TAG",
         spr = "store_tips_tag_3"
    },
    [EnumDefine.productLabel.sellpack] = {
        key = "SHOP_BAG_TAG",
        spr = "store_tips_tag_2"
    }
}

local colorBlue = Color.New(60 / 255,129 / 255,167 / 255,1)
local colorGold = Color.New(229 / 255,142 / 255,4 / 255,1)

local menus_configs = {
    {   --一番券
        tab_type = EnumDefine.storeFirst.fangCouponRecharge,
        name = "SHOP_MENU_2",
        currency = { "ticketBg" },
        redpoint = false,
        local_key = "fangCouponRecharge_red",
        local_val = 1,
        discountTag = true,
    },
    {   --服饰券
        tab_type = EnumDefine.storeFirst.costumeCouponRecharge,
        name = "SHOP_MENU_3",
        currency = { "outfitBg" },
        redpoint = false,
        local_key = "costumeCouponRecharge_red",
        local_val = 1,
        discountTag = true,
    },
    {   --猫头鹰币
        tab_type = EnumDefine.storeFirst.owlCoin,
        name = "SHOP_MENU_5",
        currency = { "coinBg","ticketBg" },
        redpoint = false,
        local_key = "owlCoin_red",
        local_val = 1,
    },
    {   --福利
        tab_type = EnumDefine.storeFirst.welfare,
        name = "SHOP_MENU_8",
        currency = { "coinBg", "outfitBg","drawBg","ticketBg" },
        redpoint = false,
        local_key = "welfare_red",
        local_val = 1,
    },
    {   --福利兑换商店
        tab_type = EnumDefine.storeFirst.tianShenShop,
        name = "shop_tab_vault",
        currency = { "coinBg", "outfitBg","drawBg","ticketBg" },
        redpoint = false,
        local_key = "tianshen_shop_red",
        local_val = 1,
}
}

local VIP_ITEM_SKU = "com.riichicity.happywoods_3300101"

--这个方法会深入到children里面
local get_menu_idx_by_type = function(tab_type)
    for k,v in pairs(menus_configs) do
        if v.children  then
            for _,child in pairs(v.children or {}) do
                if child.tab_type == tab_type then
                    return k,_
                end
            end
        else
            if v.tab_type == tab_type then
                return k,nil
            end
        end
    end
end

--货币栏
local all_cfg = {"tournamentScoreBg","stampBg","ticketBg","outfitBg","drawBg","coinBg","giftBg","drawExBg"}

local get_currency_cfg = function(tab1,tab2)
    for k,v in pairs(menus_configs) do
        if v.tab_type == tab1 then
            if tab2 == nil then
                return v.currency or {}
            else
                for _,sub in pairs(v.children or {}) do
                    if sub.tab_type == tab2 then
                        return sub.currency or {}
                    end
                end
            end
        end
     end
     return  {}
end

local priceColor = {
    Color.New(60/255, 129/255, 167/255, 1),
    Color.New(254/255, 184/255, 65/255, 1),
}

local get_time_step = function(nTime)

    local d, h, m, s
    d = math.floor(nTime / 3600 / 24)
    nTime = nTime - 3600 * 24 * d
    h = math.floor(nTime / 3600)
    nTime = nTime - 3600 * h
    m = math.floor(nTime / 60)
    s = nTime - 60 * m
    return d,h,m,s
end

---物品名字去掉前缀
local get_goods_short_name= function(origin_name,split_char)
    if origin_name == nil  then
        return 
    end
    local names = string.split(origin_name, split_char)
    if #names > 1 then
        local res = names[2]
        for i = 3,#names do
            res = res..split_char..names[i]
        end
      return  FormatUtil.Trim(res) 
    end
    return names[1]
end

--角色打折
local role_exchange_origin = {
    [10016] = { origin_price = 260 }
}


function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.rechargeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.rechargeNode)
    self.shopBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.shopNode)   
    self.currencyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.currencyNode)

    self.menuListViewItemInfos = {}

    self.menu_list_view = SimpleListView.new(uiElemsBinder.menuContent, uiElemsBinder.menuItem, self.OnInitMenuItem, self.OnUpdateMenuItem, self)
    self.recharge_list_view = SimpleListView.new(self. rechargeBinder.content, self.rechargeBinder.rechangeItem, self.OnInitReChargeItem, self.OnUpdateReChargeItem, self)
    self.shop_list_view = SimpleListView.new(self.shopBinder.content, self.shopBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)

    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    ---@type PayModel
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.shopWelfareView = nil

    self.select_root_idx = 1  --选中第一级菜单
    --
    self.product_list_data = nil

    self.is_not_rec_daily_gift =  false  --是否还没领取
    --
    self.print_cor = nil
    self.is_select = false

    --剩余刷新时间
    self.refresh_left_time = 0

    self.storeActivity = nil
    self.replay_timer = nil
end

function M:OnInitChildView()
    local tmpUIElemsBinder = self.uiElemsBinder
    self.shopWelfareView = self:CreateChildView(nil, UISubViewDef.ShopWelfare, tmpUIElemsBinder.welfareRoot)
    self.tianShenShopView = self:CreateChildView(nil, UISubViewDef.TianShenShop, tmpUIElemsBinder.tianShenShopNode)
    self.topcurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, tmpUIElemsBinder.currencyNode)
    self.topcurrencyView.position = EnumDefine.TopCurrencyPos.Shop
end

function M:OnShow(tab_type,welfare_lv,returnBgmName)
    self.timerTable = TimerTable.new()
    self.delayTable = TimerTable.new()
    self.soundTable = TimerTable.new()
    self.returnBgmName = returnBgmName
    local init_tab = tab_type or EnumDefine.storeFirst.fangCouponRecharge
    --有google play 但是是 官方包
    self.topcurrencyView:Show()
    -- self:RollText()
    if not self.payModel:IsIAPInit() and CommonHelper.IsOtherPay() == false then
        self.payModel:InitIAP()
    end
    self.packData = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.VipPay)

    self.menu_list_view:UpdateListData(menus_configs)
    self.welfare_lv = welfare_lv
    self.is_not_rec_daily_gift  = self.shopModel:GetIsDailyNot()

    self.isShow95Discount = CommonHelper.Is95Discount();
    self:SetSelectMenu(init_tab)
    self.payModel:getExchangeRate()
    --播放入场音效
    SoundManager.PlayWithPath("shop", "se_enter_shop", SoundType.GameAct)
    local bg_name = "bgm_shop"
    if not SoundManager.IsPlayBgMusic(bg_name) and self.timerTable then
        self.timerTable:Append(function()
            SoundManager.PlayBgMusic(bg_name)
        end,1,1)
    end

    --福利商店信息
    self.shopModel:getWelfareInfo(nil)
    self:OnRefreshWelfareInfo()
end

function M:OnRefresh(tab)
    if tab ~= nil then 
        self:SetSelectMenu(tab)
    end
end


function M:OnClickVipGet()
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.VipPay);
    CommonHelper.GameFlowLog("monthlycard_bank_voucher_click")
end

function M:RefreshVipPrice( ... )
    local product = self.payModel:GetProductWithID(VIP_ITEM_SKU)
    local priceStr = i18NStr.MONTHLY_PASS_VOUCHERS_BTN1
    self.rechargeBinder.greyBG:SetActive(false)
    local isHaveVip = self.packData and self.packData.expiredAt and CommonHelper.GetRemainTime(self.packData.expiredAt) > 0
    if isHaveVip then
        local d,h,m = DateUtil.TimeToDMS(self.packData.expiredAt);
        if d <= 153 then
            priceStr = i18NStr.MONTHLY_PASS_VOUCHERS_BTN2
        elseif d > 180 then
            self.rechargeBinder.greyBG:SetActive(true)
            priceStr = i18NStr.MONTHLY_PASS_VOUCHERS_BTN1
        end
        self.rechargeBinder.remainTime.text = string.format(i18NStr.VIP_TOOL_TIME_REMAIN,d,h,m)

        if d < 3 then
            self.rechargeBinder.priceDesc.text = i18NStr.MONTHLY_PASS_VOUCHERS_TIPS1
        elseif d > 3 and d <= 120 then
            self.rechargeBinder.priceDesc.text = i18NStr.MONTHLY_PASS_VOUCHERS_TIPS2
        elseif d > 120 and d <= 180 then
            self.rechargeBinder.priceDesc.text = ""
        elseif d > 180 and d <= 210 then
            self.rechargeBinder.priceDesc.text = i18NStr.VIP_ACTIVITY_CANNOT_BUY
        end
    else
        self.rechargeBinder.priceDesc.text = i18NStr.MONTHLY_PASS_VOUCHERS_TIPS1
        self.rechargeBinder.remainTime.text = i18NStr.VIP_TIME_TIPS
    end

    if product ~= nil and CommonHelper.IsOtherPay() == false then
        self.rechargeBinder.btnGetTxt.text = product.metadata.isoCurrencyCode.." "..LuaUtil.NumToStr(product.metadata.localizedPrice)
    else
        local currency, price,orinPrice = self.payModel:GetCurCurrency(VIP_ITEM_SKU)
        if currency == EnumDefine.PayCurrency.USD then
            self.rechargeBinder.btnGetTxt.text =priceStr.." "..currency.." "..string.format("%.2f", price)
        else
            self.rechargeBinder.btnGetTxt.text =priceStr.." "..currency.." "..math.floor(price)
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
     UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn1, self.OnClickRule1) 
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn2, self.OnClickRule2) 
    UITools.AddSelfClickHandle(self, uiElemsBinder.tianShenShop, self.OnClickWelfareInfo)


    UITools.AddSelfClickHandle(self, self.rechargeBinder.btnGet, self.OnClickVipGet)
    UITools.AddSelfClickHandle(self, self.rechargeBinder.vipBg, self.OnClickVipGet)

    -----------------------------------------NET_EVENT
    Event.AddSelfListener(self, NetEvt.getProductList, self.OnGetProductList)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, NetEvt.payCallback, self.OnPayCallback)
    Event.AddSelfListener(self, NetEvt.dmmPayCallback, self.OnDmmPayCallback)
    Event.AddSelfListener(self, NetEvt.cmd_welfare_rank_up, self.OnRefershWelfareRed)
    Event.AddSelfListener(self, NetEvt.storeRed, self.OnRefershWelfareRed)
    Event.AddSelfListener(self, NetEvt.cmd_vip_award, self.RefreshVipPrice)
    Event.AddSelfListener(self, NetEvt.getWelfareInfo, self.OnRefreshWelfareInfo)
    Event.AddSelfListener(self, InternalEvt.ON_IAP_INIT_RESULT, self.OnIAPInitResult)

    --支付成功
    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnPcPaySuccess)
    Event.AddSelfListener(self, NetEvt.userItemList, self.OnUserItemList)
    Event.AddSelfListener(self, NetEvt.getExchangeRate, self.OnGetExchangeRate)

    uiElemsBinder.koreanRuleText.fnOnHrefClick = function(funName,paramStr)
        CommonHelper.ShowStoveRuleAlert();
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:PlayActBgMusic(returnBgmName)
    local bg_name = returnBgmName
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

function M:OnClose()
    self.shopModel:storeRed()
    if self.returnBgmName then
        self:PlayActBgMusic(self.returnBgmName)
        self.returnBgmName = nil
        return
    end
    --重新播回正常bgm
    local shopView = UIHelper.FindView(UIViewDef.Shop)
    if shopView and shopView.IsShow then
        return
    end
    local drawView = UIHelper.FindView(UIViewDef.Draw)
    if drawView and drawView.IsShow then
        GameHelper.PlayPoolDefaultBGM()
    else
        GameHelper.PlayDefaultBGM()
    end
end

--界面销毁
function M:OnDestroy()
    if self.print_cor then
        coroutine.stop(self.print_cor)
        self.print_cor = nil
    end
    DOTween.Kill("roll_shop_text")
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.delayTable then
        self.delayTable:Clear()
        self.delayTable = nil
    end

    if self.soundTable then
        self.soundTable:Clear()
        self.soundTable = nil
    end

    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end

    self:StopReplayTimer()
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("shop2_back")
    self:Close()
end
-----------------------------------------------MENU_START--------------------------------


function M:RefreshRollText( ... )
    if CommonHelper.Is95Discount() then
        self.uiElemsBinder.trumpetTxt.text = i18NStr.SHOP_AD_ROLL_2
    else
        self.uiElemsBinder.trumpetTxt.text = i18NStr.SHOP_AD_ROLL_1
    end
end

function M:RollText()
    -- -跑马灯
    self:RefreshRollText();
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.trumpetRtf)
    local text_len = self.uiElemsBinder.trumpetRtf.rect.width
    local ac1 = self.uiElemsBinder.trumpetRtf.transform:DOLocalMoveX(-text_len - (292 / 2),10)
    ac1:SetEase(csharp.Ease.Linear)
    local ac2 = self.uiElemsBinder.trumpetRtf.transform:DOLocalMoveX(292,0)
    local seq = DOTween.Sequence()
    seq:SetId("roll_shop_text")
    seq:SetAutoKill(true)
    seq:Append(ac1)
    seq:Append(ac2)
    seq:SetLoops(-1)
end


function M:OnRefreshWelfareInfo(data,req_data)
    self:PlayWelfareInfo()

end

function M:PlayWelfareInfo()
    local uiElemsBinder = self.uiElemsBinder
    local welfare_data = self.shopModel:GetCurWelfareData()
    if welfare_data == nil then
        return
    end
    local point = welfare_data.rechargePoints
    CommonHelper.LoadTitle(uiElemsBinder.shopTitle, welfare_data.titleID, self.uiResLoaderCmptCache)
    uiElemsBinder.progress.fillAmount = welfare_data.rechargePoints / welfare_data.upgradeNextPoints
    if point < 6 then
        local msg = i18NStr.bonus_6above or "距离升级还差%s"
        uiElemsBinder.shopLv.text = string.format(msg,welfare_data.upgradeNextPoints - welfare_data.rechargePoints)
    elseif point >= 20000 then
        uiElemsBinder.shopLv.text = i18NStr.bonus_max
    else
        local msg = i18NStr.bonus_6above or "距离升级还差%s"
        uiElemsBinder.shopLv.text = string.format(msg,welfare_data.upgradeNextPoints - welfare_data.rechargePoints)
    end
end

function M:StopReplayTimer()
    if self.replay_timer then
        self.replay_timer:Stop()
        self.replay_timer = nil
    end
end

function M:SetSelectMenu(tab_type)
    self.is_select = true
    local tab_idx1 = get_menu_idx_by_type(tab_type)
    if tab_idx1 == nil then
        tab_idx1 = 1
        tab_type = EnumDefine.storeFirst.fangCouponRecharge
    end
    if EnumDefine.storeFirst.fangCouponRecharge then
        self:RefreshVipPrice()
    end
    self.select_root_idx = tab_idx1
    local menu_config = menus_configs[tab_idx1]
    if  menu_config and menu_config.root_type then
        self:SelectMenu(menu_config.root_type,tab_type)
    else
        self:SelectMenu(tab_type)
    end
    self.menu_list_view:ReloadDatas()
end

function M:GetJumpWelfareLevel()
    return self.welfare_lv
end

function M:OnClickRule1()
    if AppInfo.Channel == ChannelName.dmm then
        csharp.Application.OpenURL("https://dmg.mahjong-jp.com/legal2")
    else
        csharp.Application.OpenURL("https://mahjong-jp.com/legal2")
    end
end

function M:OnClickRule2()
    if AppInfo.Channel == ChannelName.dmm then
        csharp.Application.OpenURL("https://dmg.mahjong-jp.com/legal1")
    else
        csharp.Application.OpenURL("https://mahjong-jp.com/legal1")
    end
end


function M:ClickWelfare()
    local itemInfo = self.menuListViewItemInfos[4]
    self:OnClickMenuHeaderItem(nil, itemInfo)
end


function M:ClickShop()
    local itemInfo = self.menuListViewItemInfos[5]
    self:OnClickMenuHeaderItem(nil, itemInfo)
end

function M:OnClickWelfareInfo()
    CommonHelper.GameFlowLog("shop_bouns_shop_entry")

    self:ClickWelfare()
end

function M:OnInitMenuItem(item_info, data, index)
    local elemsBinder = item_info.elemsBinder
    item_info.itemGo.name = "MenuItem_" .. index
    self.menuListViewItemInfos[index] = item_info
    UITools.RemoveSelfClickHandle(self, elemsBinder.header)
    UITools.AddSelfClickHandle(self, elemsBinder.header, self.OnClickMenuHeaderItem, item_info)
    for k,go in pairs(elemsBinder.body_list or {}) do
        UITools.RemoveSelfClickHandle(self, go)
        UITools.AddSelfClickHandle(self, go, self.OnClickMenuBodyItem, item_info,k)
    end
end

function M:OnUpdateMenuItem(item_info, data)

    local cur_idx = item_info.data_idx
    local elemsBinder = item_info.elemsBinder
    local color_format = "<color=#ffffff>%s</color>"
    local select = false
    if cur_idx == self.select_root_idx  then
        elemsBinder.select:SetActive(true)
        color_format = "<color=#274c75>%s</color>"
        elemsBinder.arrow.color = Color.New(14/255,84/255,134/255,1)
        select = true
        CommonHelper.SetLocalNewTagState(data.local_key,data.local_val)
    else
        elemsBinder.arrow.color = Color.New(1,1,1,1)
        elemsBinder.select:SetActive(false)
        elemsBinder.body:SetActive(false)
    end

    --是否进行了偏移
    if self.is_cut_out then
        elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_1")
    else
        elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_0")
    end
    elemsBinder.select_img:SetNativeSize()
  
    elemsBinder.arrow.gameObject:SetActive(data.children ~= nil )
 

    local has_red_point = self:GetHasRedPoint(data)
    if data.tab_type == EnumDefine.storeFirst.welfare then
        elemsBinder.newTag:SetActive(false)
        self:RegisterRed(RedEnumDefine.RedName.HallShopBankWelfareTab,elemsBinder.redPoint)
    elseif data.tab_type == EnumDefine.storeFirst.tianShenShop then
        elemsBinder.newTag:SetActive(false)
        self:RegisterRed(RedEnumDefine.RedName.HallShopBankTianShenTab,elemsBinder.redPoint)
    else
        elemsBinder.redPoint:SetActive(false)
        elemsBinder.newTag:SetActive(has_red_point)
    end

    if data.discountTag == true and CommonHelper.Is95Discount() then
        elemsBinder.discount:SetActive(true);
        elemsBinder.discountText.text = i18NStr.SHOP_DISCOUNT;
    else
        elemsBinder.discount:SetActive(false);
    end
    
    elemsBinder.name_txt.text = string.format(color_format,i18NStr[data.name]) 
    
    local body_open = elemsBinder.body.activeSelf 
    if body_open then
        elemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0,0,0)
    else
        elemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0,0,-90)
    end
end

function M:OnClickMenuHeaderItem(go,item_info)
    local idx = item_info.data_idx
    local data = item_info.data
    --打点
    local elemsBinder = item_info.elemsBinder
    if idx ~= self.select_root_idx then
        self.select_root_idx = idx
        elemsBinder.nameAin.enabled = true
        elemsBinder.name_txt.gameObject:SetActive(false)
        elemsBinder.name_txt.gameObject:SetActive(true)
        self:SelectMenu(data.tab_type)
        self:LogEvent(data.tab_type,nil)
    end
    self.menu_list_view:ReloadDatas()
end

function M:OnClickMenuBodyItem(go,item_info,idx)    
    self.select_root_idx = item_info.data_idx
    
    local elemsBinder = item_info.elemsBinder
    local ele = CommonHelper.GetUIElemBinder(elemsBinder.body_list[idx])
    ele.nameAin.enabled = true
    ele.name_txt.gameObject:SetActive(false)
    ele.name_txt.gameObject:SetActive(true)
    self.menu_list_view:ReloadDatas()
    local data = item_info.data
    local child_type = data.children[idx].tab_type
    self:SelectMenu(data.tab_type,child_type)
    self:LogEvent(data.tab_type,child_type,true)
end

-----------------------------------------------MENU_END--------------------------------

-----------------------------------------------RECHARGE_START--------------------------------
function M:OnInitReChargeItem(item_info)

    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.item, self.OnClickRechargeItem, item_info)
end


function M:OnUpdateReChargeItem(item_info,data)

    local elemsBinder = item_info.elemsBinder
    local item_cfg_item = Configuration.item_config[data.itemID]
    elemsBinder.name.text = string.format("%s %s", data.num, item_cfg_item.name)
    elemsBinder.doubleTxt.text = i18NStr.SHOP_DOUBLE_RE
    elemsBinder.doubleTxt2.text = i18NStr.SHOP_DOUBLE_RE
    
    if elemsBinder.totoalGetNode and data.extraNum then
        elemsBinder.totoalGetNode:SetActive(data.extraNum > 0 and data.totalNum > 0)
        local get_str = string.format("<color=#fffc00>%s</color>",data.totalNum)
        elemsBinder.totalGetTxt.text = string.format(i18NStr.shop_tab_discount_offer_vouchers or "" ,get_str)
    end

    if elemsBinder.bonusTag and data.extraNum then
        elemsBinder.bonusTag:SetActive(data.extraNum > 0)
        elemsBinder.bonusAdd.text = string.format("+%s",data.extraNum)
    end

    --区分了官网和其他包
    if data.extraNum and data.extraNum > 0 then
        --office
        elemsBinder.doubleTagOr:SetActive(false)
        elemsBinder.doubleTag:SetActive(data.labelType == 1)
        elemsBinder.addition.text = string.format("+%s",data.num)
        elemsBinder.currencyIcon.gameObject:SetActive(false)
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.94,0.94,0.94)
    else
        elemsBinder.doubleTagOr:SetActive(data.labelType == 1)
        elemsBinder.doubleTag:SetActive(false)
        elemsBinder.additionOr.text = string.format("+%s",data.num)
        elemsBinder.currencyIcon.gameObject:SetActive(true)
        elemsBinder.icon.transform.localScale = cache_vec3:Set(1,1,1)
    end

    local icon_name = UIHelper.GetTickIcon(data.num)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopItems, icon_name)
    elemsBinder.addNode:SetActive(false)
    elemsBinder.discountTag:SetActive(false)
    elemsBinder.orinPrice:SetActive(false)
    
    --通过IAP 读取价格
     local product = self.payModel:GetProductWithID(data.productSKU)
     if product ~= nil and CommonHelper.IsOtherPay() == false then

         elemsBinder.price.text = string.format("%s  %s",product.metadata.isoCurrencyCode,LuaUtil.NumToStr(product.metadata.localizedPrice))   
     else
         local currency, price,orinPrice = self.payModel:GetCurCurrency(data.productSKU)
         if currency == EnumDefine.PayCurrency.USD then
             elemsBinder.price.text = string.format("%s  %.2f", currency,price)
         else
             elemsBinder.price.text = string.format("%s  %s",currency,math.floor(price))    
         end
         elemsBinder.price.color = priceColor[1];
         if CommonHelper.Is95Discount() then
            if orinPrice ~= price then
                elemsBinder.discountTag:SetActive(true)
                elemsBinder.orinPrice:SetActive(true)
                if currency == EnumDefine.PayCurrency.USD then
                    elemsBinder.orinPriceDesc.text = string.format("%s  %.2f", currency,orinPrice)
                else
                    elemsBinder.orinPriceDesc.text = string.format("%s  %s",currency,math.floor(orinPrice))    
                end
                elemsBinder.price.color = priceColor[2];
            end
         end
     end  

    --折扣
    if data.discount ~= nil and data.discount > 0 then
        elemsBinder.addNode:SetActive(true)
    else
        elemsBinder.addNode:SetActive(false)
    end

end

function M:OnClickRechargeItem(go,item_info) 
    local currencyID = item_info.data.currencyID
    self:LogEventClickItem(EnumDefine.storeFirst.fangCouponRecharge,item_info)
    if  (currencyID == 0 or currencyID == nil) then
        --直接拉起支付
        CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.ChargeTryFirstDay)
        if CommonHelper.IsOtherPay() then
            if AppInfo.Channel == ChannelName.steam then
                self.payModel:createPaymentOrderByItemData(item_info.data, SteamManager.Instance:GetSteamUserId(), item_info.data.productSKU)
            else
                UIHelper.ShowView(UIViewDef.PcPay,item_info.data)
            end
            return
        else
            self.payModel:IAPPay(item_info.data.productSKU,nil,item_info.data)
        end
    end
end
-----------------------------------------------RECHARGE_END--------------------------------

function M:OnInitShopItem(item_info)

    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.recBtn, self.OnClickRec, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.previewBtn, self.OnClickPreview, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.playBtn, self.OnClickPlay, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.iconPreview, self.OnClickPreview, item_info)
end

function M:OnUpdateShopItem(item_info,data,data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.role:SetActive(false)
    elemsBinder.done:SetActive(false)
    elemsBinder.recBtn:SetActive(false)
    elemsBinder.buyBtn.gameObject:SetActive(true)
    elemsBinder.buyBtn:SetState(EnumDefine.ButtonState.Normal)
    elemsBinder.discountNode:SetActive(false)
    elemsBinder.addNode:SetActive(false)
    elemsBinder.fromTag.gameObject:SetActive(false)
    elemsBinder.timeNode:SetActive(false)
    elemsBinder.redPoint:SetActive(false)
    elemsBinder.avatar:SetActive(false)
    elemsBinder.quality.gameObject:SetActive(false)
    if elemsBinder.discountTag ~= nil then
        elemsBinder.discountTag:SetActive(false)
        elemsBinder.orinPrice:SetActive(false)
    end
    if elemsBinder.bonusTag ~= nil and data.extraNum then
        elemsBinder.bonusTag:SetActive(data.extraNum > 0)
        elemsBinder.bonusAdd.text = string.format("+%s",data.extraNum)
    end 
    if elemsBinder.totoalGetNode and data.extraNum then
        elemsBinder.totoalGetNode:SetActive( data.extraNum > 0 and data.totalNum > 0)
        local get_str = string.format("<color=#fffc00>%s</color>",data.totalNum)
        elemsBinder.totalGetTxt.text = string.format(i18NStr.shop_tab_discount_offer_outfit_tokens or "",get_str)
    end
    elemsBinder.icon.gameObject:SetActive(true)
    elemsBinder.lessTxt.gameObject:SetActive(false)
    elemsBinder.iconBg:SetActive(false)
    elemsBinder.previewBtn:SetActive(false)
    elemsBinder.playBtn:SetActive(false)
    elemsBinder.locked:SetActive(false)
    elemsBinder.iconPreview:SetActive(false)
    elemsBinder.cutNode:SetActive(false)
    elemsBinder.shopNameImg.gameObject:SetActive(false)

    --道具
    local item_cfg_item = Configuration.item_config[data.itemID]
    if item_cfg_item == nil then
        -- CommonHelper.ShowTips("null config is data.itemID"..data.itemID)
    end
    local item_type = item_cfg_item.type
    --一些多语言
    elemsBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
    elemsBinder.recTxt.text = i18NStr.SHOP_REC_FREE
    elemsBinder.doneTxt.text = i18NStr.SHOP_REC_FREE
    elemsBinder.icon.transform.localPosition = cache_vec3:Set(0,13,0)
    if data.itemID == EnumDefine.VirtualItemID.OutfitTokens then
        --服饰券
        elemsBinder.avatar:SetActive(false)
        elemsBinder.name.text =  string.format("%s %s", data.num, item_cfg_item.name)
        local icon_name = UIHelper.GetOutfitIcon(data.num)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopItems, icon_name)

        if data.extraNum and data.extraNum > 0 then
            elemsBinder.icon.transform.localPosition = cache_vec3:Set(0,24,0)
        end
        
        if  data.currencyID == EnumDefine.VirtualItemID.Ticket then
            elemsBinder.priceIcon.gameObject:SetActive(true)
            elemsBinder.priceIcon.sprite =  UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
            elemsBinder.price.text = data.currencyNum
        else
             --通过IAP 读取价格
            elemsBinder.priceIcon.gameObject:SetActive(false)
            local product = self.payModel:GetProductWithID(data.productSKU)
            if product ~= nil and CommonHelper.IsOtherPay() == false then
                elemsBinder.price.text = string.format("%s  %s",product.metadata.isoCurrencyCode ,LuaUtil.NumToStr(product.metadata.localizedPrice)) 
            else
                local currency, price,orinPrice = self.payModel:GetCurCurrency(data.productSKU)
                if currency == EnumDefine.PayCurrency.USD then
                    elemsBinder.price.text = string.format("%s  %.2f",currency, price)
                else
                    elemsBinder.price.text = string.format("%s  %s",currency,math.floor(price))  
                end
                if CommonHelper.Is95Discount() then
                    if orinPrice ~= price then
                        elemsBinder.discountTag:SetActive(true)
                        elemsBinder.orinPrice:SetActive(true)
                        if currency == EnumDefine.PayCurrency.USD then
                            elemsBinder.orinPriceDesc.text = string.format("%s  %.2f", currency,orinPrice)
                        else
                            elemsBinder.orinPriceDesc.text = string.format("%s  %s",currency,math.floor(orinPrice))    
                        end
                    end
                end
            end
        end

    elseif data.itemID == EnumDefine.VirtualItemID.Coin then
        elemsBinder.fromTag.gameObject:SetActive(false)
        elemsBinder.avatar:SetActive(false)
        elemsBinder.icon.gameObject:SetActive(true)
        elemsBinder.name.text = string.format("%s %s", data.num, item_cfg_item.name)
        elemsBinder.price.text = data.currencyNum
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopItems, UIHelper.GetCoinIcon(data.num))
        elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
        elemsBinder.priceIcon.gameObject:SetActive(true)
    else        
        local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
        local short_name = item_cfg_item.name
        if CommonHelper.IsEquip(item_type) then
          short_name = get_goods_short_name(item_cfg_item.name,split_char)
        end

        elemsBinder.name.text = short_name
        elemsBinder.price.text = data.currencyNum
        elemsBinder.fromTag.gameObject:SetActive(false)
       
        if item_type == EnumDefine.ItemType.GiftBag or item_type == EnumDefine.ItemType.OptionalGift then
            if data.productPrice ~= nil and data.productPrice ~= 0 then
                --RMB购买价格
                --通过iap获取
                elemsBinder.priceIcon.gameObject:SetActive(false)
                local product = self.payModel:GetProductWithID(data.productSKU)
                if product ~= nil and CommonHelper.IsOtherPay() == false then
                    elemsBinder.price.text =  string.format("%s  %s",product.metadata.isoCurrencyCode, LuaUtil.NumToStr(product.metadata.localizedPrice))     
                else
                    local currency, price,orinPrice = self.payModel:GetCurCurrency(data.productSKU)
                 
                    if currency == EnumDefine.PayCurrency.USD then
                        elemsBinder.price.text = string.format("%s  %.2f", currency,price)
                    else
                        elemsBinder.price.text = string.format("%s  %s",currency,math.floor(price)) 
                    end
                    if CommonHelper.Is95Discount() then
                        if orinPrice ~= 0 then
                            elemsBinder.discountTag:SetActive(true)
                            elemsBinder.orinPrice:SetActive(true)
                            if currency == EnumDefine.PayCurrency.USD then
                                elemsBinder.orinPriceDesc.text = string.format("%s  %.2f", currency,orinPrice)
                            else
                                elemsBinder.orinPriceDesc.text = string.format("%s  %s",currency,math.floor(orinPrice))    
                            end
                        end
                    end
                end
            else
                if data.itemID == EnumDefine.ItemID.DailyGift then
                    elemsBinder.priceIcon.gameObject:SetActive(false)
                    local can_rec = self.is_not_rec_daily_gift and (not data.isExchangeLimit)
                    elemsBinder.redPoint:SetActive(can_rec)
                    if can_rec then
                        elemsBinder.recBtn:SetActive(true)
                    else
                        elemsBinder.done:SetActive(true)
                    end
                    elemsBinder.buyBtn.gameObject:SetActive(false)
                else
                    elemsBinder.priceIcon.gameObject:SetActive(true)
                    elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
                end
            end
        else
            elemsBinder.priceIcon.gameObject:SetActive(true)
            elemsBinder.timeNode:SetActive(false)
            elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
        end

        if item_type == EnumDefine.ItemType.LiZhiEffect or item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.Tablecloth or item_type == EnumDefine.ItemType.SceneEffect then
            --特殊处理
            elemsBinder.iconBg:SetActive(true)
            elemsBinder.avatar:SetActive(false)
            elemsBinder.icon.gameObject:SetActive(true)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg_item.icon)

        elseif item_type == EnumDefine.ItemType.HallBg then --背景的售卖
            elemsBinder.name.text = ""
            elemsBinder.icon.gameObject:SetActive(false)
            elemsBinder.shopNameImg.gameObject:SetActive(true)
            elemsBinder.shopNameImg.sprite = LocalizationUtil.GetLanSprite("bg_sale_name_"..data.itemID, EnumDefine.AtlasName.ShopNewBackGround, self.uiResLoaderCmptCache)
            elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopNewBackGround,"bg_sale_poster_"..data.itemID)

        elseif item_type == EnumDefine.ItemType.AvatarFrame then
            elemsBinder.avatar:SetActive(true)
            elemsBinder.icon.gameObject:SetActive(false)
            local frame_id = data.itemID
            CommonHelper.SetAvatarFrame(frame_id,elemsBinder.avatar.transform)
        elseif item_type == EnumDefine.ItemType.PersonalHead then
            lemsBinder.avatar:SetActive(false)
            elemsBinder.icon.gameObject:SetActive(true)
            elemsBinder.icon.sprite = UIHelper.LoadCustomHead(data.itemID,nil,nil,nil,self.uiResLoaderCmptCache)
        else
            elemsBinder.avatar:SetActive(false)
            elemsBinder.icon.gameObject:SetActive(true)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg_item.icon)
        end
    end

    --限时
    if data.leftTime ~= nil and data.leftTime > 0 then
        elemsBinder.timeNode:SetActive(true)
        elemsBinder.timeTxt.text = i18NStr.SHOP_GIFTPACK_TIMELIMIT
        local d,h,m = get_time_step( data.leftTime)
        local time_str
        if d > 0 then
            --显示天数
            time_str = string.format(i18NStr.SHOP_LESS_TIME_1,d,h,m)
        else
            --显示小时
            time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,m)
        end
        elemsBinder.timeTxt.text = time_str
    else
        elemsBinder.timeNode:SetActive(false)
    end
     --折扣
     if data.discount ~= nil and data.discount > 0 then
        elemsBinder.discountNode:SetActive(true)
        elemsBinder.discount_num.text = data.discount
    else
        elemsBinder.discountNode:SetActive(false)
    end


    --库存
    if data.exchangeLeft ~= nil then
        if  data.exchangeLeft == 0  then
            elemsBinder.outTag.gameObject:SetActive(true)
            elemsBinder.buyBtn:SetState(EnumDefine.ButtonState.Gray)
        elseif data.exchangeLeft > 0  and not CommonHelper.IsEquip(item_type) then
            elemsBinder.lessTxt.gameObject:SetActive(true)
            elemsBinder.lessTxt.text = string.format(i18NStr.SHOP_IN_STOCK,data.exchangeLeft)
        end
    end

    --标签 活动
    if productLabel_tag_cfg[data.labelType] then
        local pfg =  productLabel_tag_cfg[data.labelType]
        elemsBinder.fromTag.gameObject:SetActive(true)
        elemsBinder.fromTag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShopNew", pfg.spr)
        elemsBinder.fromTxt.text = i18NStr[pfg.key]
    end

    elemsBinder.icon:SetNativeSize()
    --是否需要预览按钮
    local preview_type = CommonHelper.CheckPreviewType(item_type)
    elemsBinder.playBtn:SetActive(preview_type == 1)
    elemsBinder.previewBtn:SetActive(preview_type == 2)
    elemsBinder.iconPreview:SetActive(preview_type == 2 or preview_type == 1)
    --是否有品质底图
    CommonHelper.SetQualitySprite(elemsBinder.quality,item_cfg_item,self.uiResLoaderCmptCache)
    --是否是锁定商品
    local is_lock = item_cfg_item.is_lock == 1 
    if elemsBinder.locked then
        elemsBinder.locked:SetActive(is_lock)
    end

    if data.isExchangeLimit then
        if CommonHelper.IsEquip(item_type) then
            elemsBinder.outTag.gameObject:SetActive(false)
            elemsBinder.ownBtn:SetActive(true)
            elemsBinder.buyBtn.gameObject:SetActive(false)
        else
            elemsBinder.ownBtn:SetActive(false)
            elemsBinder.outTag.gameObject:SetActive(true)
            elemsBinder.buyBtn:SetState(EnumDefine.ButtonState.Gray)
        end
    else
        elemsBinder.ownBtn:SetActive(false)
        elemsBinder.outTag.gameObject:SetActive(false)
    end
end

function M:OnClickShopItem(go,item_info)    
    local menu_config = menus_configs[self.select_root_idx]
    self:LogEventClickItem(menu_config.tab_type,item_info)
    --每日礼包售完不展示
    if item_info.data.isExchangeLimit and item_info.data.itemID == EnumDefine.ItemID.DailyGift then
        UIHelper.ShowView(UIViewDef.DrawExchange, item_info.data, true,menu_config.tab_type)
        return 
    end

   
    local currencyID = item_info.data.currencyID
    if (menu_config.tab_type == EnumDefine.storeFirst.fangCouponExchange or menu_config.tab_type == EnumDefine.storeFirst.costumeCouponRecharge) and (currencyID == 0 or currencyID == nil) then
        --直接拉起支付
        local os_type = Channel.current.ostype
        CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.ChargeTryFirstDay)

        --pc的
        if CommonHelper.IsOtherPay() then
            if AppInfo.Channel == ChannelName.steam then
               self.payModel:createPaymentOrderByItemData(item_info.data, SteamManager.Instance:GetSteamUserId(), item_info.data.productSKU)
            else
                UIHelper.ShowView(UIViewDef.PcPay,item_info.data)
            end
            return
        else
            GameModules.ModelMgr:GetModel(EModelType.Pay):IAPPay(item_info.data.productSKU,nil,item_info.data)
        end
        return
    end
    
    if item_info.data.itemID == EnumDefine.VirtualItemID.Coin then
        UIHelper.ShowView(UIViewDef.ShopExchange, item_info.data, menu_config.tab_type)
        return
    end

    local id = item_info.data.itemID
    local item_cfg_item = Configuration.item_config[id]

    if item_cfg_item then
        if CommonHelper.IsEquip(item_cfg_item.type) then 
            UIHelper.ShowView(UIViewDef.DrawExchange, item_info.data, true,menu_config.tab_type)
            return
        end
    end
    
    UIHelper.ShowView(UIViewDef.ShopExchange, item_info.data, menu_config.tab_type)
end


function M:OnClickRec(go,item_info)

    local data = item_info.data
    if data and (not data.isExchangeLimit) then
        self.shopModel:buyProduct(data.productID, 1)
    end
end

function M:OnClickPreview(go,item_info)
    local data = item_info.data
    local id = data.itemID
    CommonHelper.ShowEquiPreview(id,data)
end

function M:OnClickPlay(go,item_info)
    local data = item_info.data
    local id = data.itemID
    CommonHelper.ShowEquiPreview(id,data)
end

function M:SelectMenu(tab1,tab2)    
    local uiElemsBinder = self.uiElemsBinder
    local offset_max =  self.shopBinder.bgRtf.offsetMax
    local offset_min =  self.shopBinder.bgRtf.offsetMin
    
    self.shopBinder.bgRtf.offsetMax = Vector2.New(offset_max.x,-137)
    self.shopBinder.bgRtf.offsetMin = Vector2.New(offset_min.x,68.65)

    uiElemsBinder.ruleNode:SetActive(false)
    uiElemsBinder.koreanRuleNode:SetActive(false)
    uiElemsBinder.shopNode:SetActive(false)
    uiElemsBinder.rechargeNode:SetActive(false)
    uiElemsBinder.welfareRoot:SetActive(false)
    uiElemsBinder.tianShenShopNode:SetActive(false)

    if tab1 == EnumDefine.storeFirst.fangCouponRecharge or tab1 == EnumDefine.storeFirst.costumeCouponRecharge then
        if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
            uiElemsBinder.ruleNode:SetActive(true)
        end
    end
    if tab1 == EnumDefine.storeFirst.fangCouponRecharge or tab1 == EnumDefine.storeFirst.costumeCouponRecharge then
        if CommonHelper.IsShowKoreanBuyRule() then
            uiElemsBinder.koreanRuleNode:SetActive(true)
        end
    end
    if tab1 == EnumDefine.storeFirst.fangCouponRecharge then  --一番劵
        self.shopModel:getProductList(tab1,0,true)
    elseif tab1 == EnumDefine.storeFirst.welfare then --福利
        self.shopModel:getProductList(tab1,0,true)
        uiElemsBinder.welfareRoot:SetActive(true)
        self.shopWelfareView:Show()
    elseif tab1 == EnumDefine.storeFirst.tianShenShop then
        uiElemsBinder.tianShenShopNode:SetActive(true)
        self.tianShenShopView:Show()
        CommonHelper.GameFlowLog("shop_bonus_shop_click")
    else --其他
        self.shopModel:getProductList(tab1,0,true)
    end
    --刷新货币显示
    self:RefreshCurrencyBar(tab1,tab2)
    --任务相关
    if tab1 == EnumDefine.storeFirst.welfare then
        CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewShopWafare)
    end
end

--添加打点
function M:LogEvent(tab1,tab2,ignore)
    if tab1 == EnumDefine.storeFirst.fangCouponRecharge then  --一番劵
        CommonHelper.GameFlowLog("shop2_sidebar_voucher")
    elseif tab1 == EnumDefine.storeFirst.welfare then --福利
        CommonHelper.GameFlowLog("shop2_sidebar_bonus")
    elseif tab1 == EnumDefine.storeFirst.owlCoin then
        CommonHelper.GameFlowLog("shop2_sidebar_coin")
    elseif tab1 == EnumDefine.storeFirst.costumeCouponRecharge then --服饰券
        CommonHelper.GameFlowLog("shop2_sidebar_outfittoken")
    end
end

--点击某商品埋点
function M:LogEventClickItem(tab_type,item_info)
    if item_info == nil then
        return 
    end
    if item_info.data then
        local data = item_info.data
        if tab_type == EnumDefine.storeFirst.fangCouponRecharge then
            CommonHelper.GameFlowLog("shop2_goods_voucher_item_click",data.num)  
        elseif tab_type == EnumDefine.storeFirst.costumeCouponRecharge then
            CommonHelper.GameFlowLog("shop2_goods_outfittoken_item_click",data.num)  
        elseif tab_type == EnumDefine.storeFirst.owlCoin then
            CommonHelper.GameFlowLog("shop2_goods_coin_item_click",data.num)    
        end
    end
end

function M:RefreshCurrencyBar(tab1,tab2)

    local cfg = get_currency_cfg(tab1,tab2)
    local need_show = {}
    for k,v in pairs(cfg or {}) do
        need_show[v] = true
    end

    for k,v in pairs(all_cfg) do
        if need_show[v] then
            self.currencyBinder[v].transform.parent.gameObject:SetActive(true)
        else
            self.currencyBinder[v].transform.parent.gameObject:SetActive(false)
        end
    end
end

function M:OnRefershWelfareRed( ... )
    self.menu_list_view:ReloadDatas()
end

function M:GetHasRedPoint(data)

    if data.children == nil then
        if data.redpoint then
            local val = CommonHelper.GetLocalNewTagShow(data.local_key,data.local_val)
            return val
        end
    else
        for k,v in pairs(data.children) do
            if v.redpoint then
                local val = CommonHelper.GetLocalNewTagShow(v.local_key,v.local_val)
                if val then
                    return true
                end
            end
        end
    end
    return false
end

--是否有福利红点
function M:HasWelfareRedpoint( ... )
    return self.shopModel:GetIsWelfareRed()
end

local pc_filter_product_dic = {
    ["com.riichicity.happywoods_1000101"] = true,
    ["com.riichicity.happywoods_1000108"] = true,
    ["com.riichicity.happywoods_1002601"] = true,
}

--商品信息
function M:OnGetProductList(data, req_data)
    if data.firstLabel == EnumDefine.storeFirst.giftBag then
        return;
    end
    local presStoreActivity = self.storeActivity;
    self.storeActivity = data.storeActivity;
    local is_recharge_tab = data and ( data.firstLabel == EnumDefine.storeFirst.fangCouponRecharge or  data.firstLabel == EnumDefine.storeFirst.costumeCouponRecharge)
    if is_recharge_tab and CommonHelper.IsFilter0_99UsdProduct() then
        --去掉第一个0.99美元的商品
        for i = #data.productList, 1, -1 do
            if pc_filter_product_dic[data.productList[i].productSKU] then
                table.remove(data.productList, i)
            end
        end

    end

    local menu_config = menus_configs[self.select_root_idx]

    self.product_list_data = data 
    if data.firstLabel == EnumDefine.storeFirst.fangCouponRecharge then
        self.recharge_list_view:UpdateListData(data.productList)
        --是否显示首充双倍
        self.is_show_double = false
        for k,v in pairs(data.productList or {}) do
            if v and v.labelType == EnumDefine.productLabel.firstDouble then
                self.is_show_double = true
            end
        end
    elseif data.firstLabel == EnumDefine.storeFirst.costumeCouponRecharge then
        --服饰券
        self.shop_list_view:UpdateListData(data.productList)
    else  
        --其他商品
        local normal = {}
        local out = {}
        for k,v in pairs(data.productList) do
            if v.isExchangeLimit  then
                table.insert(out,v)
            else
                table.insert(normal,v)
            end
        end
        for k,v in pairs(out) do
            table.insert(normal,v)
        end
        data.productList = normal
        self.shop_list_view:UpdateListData(data.productList)
    end

    local is_reload_menus = false

    if self.isShow95Discount == true and CommonHelper.Is95Discount() == false then
        is_reload_menus = true
        self.isShow95Discount = false;
        -- self:RefreshRollText();
    end

    --重新加载menus
    if is_reload_menus then
       self.menu_list_view:UpdateListData(menus_configs)
    end

    if menu_config.tab_type == data.firstLabel then
        self.delayTable:Append(function()
            self:ActiveEleNode(data.firstLabel)
        end,0,1)
    end
end

--激活节点 防止闪烁 !~
function M:ActiveEleNode(firstLabel)
   local uiElemsBinder = self.uiElemsBinder
   if firstLabel == EnumDefine.storeFirst.fangCouponRecharge then  --一番劵
        uiElemsBinder.rechargeNode:SetActive(true)
   elseif firstLabel == EnumDefine.storeFirst.owlCoin then --猫头鹰币
        uiElemsBinder.shopNode:SetActive(true)
   elseif firstLabel == EnumDefine.storeFirst.costumeCouponRecharge then --服饰券
        uiElemsBinder.shopNode:SetActive(true)
   end
end

function M:OnBuyProduct(data, req_data)    
    if data ~= nil and #data > 0 and req_data.isFromPack ~= true then
        CommonHelper.ShowReward(data)
    end
    --需要刷新下界面
    local menu_config = menus_configs[self.select_root_idx]
    if menu_config ~= nil then
        local params2 = 0
        self.shopModel:getProductList(menu_config.tab_type,params2,true)
    end
end

function M:OnPayCallback()
    --刷新礼包信息
    local menu_config = menus_configs[self.select_root_idx]
    if menu_config.tab_type == EnumDefine.storeFirst.fangCouponRecharge then
        --刷新下双倍信息
        self.shopModel:getProductList(EnumDefine.storeFirst.fangCouponRecharge, 0,true)
    elseif menu_config.tab_type == EnumDefine.storeFirst.costumeCouponRecharge then
        self.shopModel:getProductList(EnumDefine.storeFirst.costumeCouponRecharge, 0,true)
    end
end

function M:OnDmmPayCallback()
    self:OnPayCallback()
end

function M:OnIAPInitResult(result)
    if result then
        self:UpdateIAPProduct()
    end
end

--[[
    根据iap返回的信息填充商品价格
]]
function M:UpdateIAPProduct()
    if not self.payModel:IsIAPInit() then
        return
    end
    local menu_config = menus_configs[self.select_root_idx]
    if menu_config.tab_type == EnumDefine.storeFirst.fangCouponRecharge and self.product_list_data then
        self.recharge_list_view:UpdateListData(self.product_list_data.productList)
    end
end

function M:OnPcPaySuccess()
    if CommonHelper.IsOtherPay() then
        self.shopModel:getProductList(EnumDefine.storeFirst.fangCouponRecharge,0,true)
        --刷新礼包信息
        local menu_config = menus_configs[self.select_root_idx]
        if menu_config.tab_type == EnumDefine.storeFirst.costumeCouponRecharge then
            self.shopModel:getProductList(EnumDefine.storeFirst.costumeCouponRecharge, 0,true)
        end
    end

    self.shopModel:getWelfareInfo(nil)

end

function M:OnUserItemList()

end

function M:OnGetExchangeRate(data,req_data)
    if CommonHelper.IsOtherPay() then
        local menu_config = menus_configs[self.select_root_idx]
        if menu_config.tab_type == EnumDefine.storeFirst.fangCouponRecharge or menu_config.tab_type == EnumDefine.storeFirst.costumeCouponRecharge then
            return 
        end
        self.shop_list_view:ReloadDatas()
    end
    self:RefreshVipPrice()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.BANKING_SYS_TIT
    uiElemsBinder.koreanRuleText.text = i18NStr.STOVE_REFUND_STATEMENT_BUTTON
    local shopBinder = self.shopBinder
    local shopItem = CommonHelper.GetUIElemBinder(shopBinder.shopItem)
    if shopItem.bonusTxt then
        shopItem.bonusTxt.text = i18NStr.shop_tab_discount_offer
    end

    LocalizationUtil.UpdateUILanguage(shopItem)
    local rechargeBinder = self.rechargeBinder
    local reItem = CommonHelper.GetUIElemBinder(rechargeBinder.rechangeItem)
    if reItem.bonusTxt then
        reItem.bonusTxt.text = i18NStr.shop_tab_discount_offer
    end
    LocalizationUtil.UpdateUILanguage(reItem)
    LocalizationUtil.UpdateUILanguage(rechargeBinder)
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
