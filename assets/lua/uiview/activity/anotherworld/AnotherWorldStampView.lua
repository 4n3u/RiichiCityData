--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/08/06 18:20:11
    Comment     : that is a child view
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

--道具tips类型
local GoodsShowType = {
    Goods = 1,
    Award = 2,
    Check = 3,
}

--购买状态
local BuyState = {
    CannotBuy = 0,
    CanBuy    = 1,
    BuyAld    = 2
}

function M:ctor()

end

function M:OnInit(viewGo)
 
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.stamps   = {}
    self.goods    = {}
    self.awards   = {}
    self.checks   = {}    
    --各种binder
    for idx,go in pairs(uiElemsBinder.stamps or {}) do
        local ele =  CommonHelper.GetUIElemBinder(go)
        ele.go:SetActive(false)
        self.stamps[idx] = ele
    end

    for idx,go in pairs(uiElemsBinder.goods or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.go:SetActive(false)
        self.goods[idx] = ele
    end

    for idx,go in pairs(uiElemsBinder.awards or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.go:SetActive(false)
        self.awards[idx] = ele
    end

    for idx,go in pairs(uiElemsBinder.checks or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.go:SetActive(false)
        self.checks[idx] = ele
    end
    self.activityModel          = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.anotherWorldStampModel = GameModules.ModelMgr:GetModel(EModelType.AnotherWorldStampModel)
    self.shopModel              = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.payModel               = GameModules.ModelMgr:GetModel(EModelType.Pay)
    self.timerTable             = TimerTable.new()
    self.pack_data              = nil
    self.activity_id            = 264001
    self.activity_data          = nil
    self.product_info           = nil
    self.display_cor            = nil
    self.is_playing             = false
    self.new_display            = false
end

function M:OnShow()
    self.anotherWorldStampModel:signPackActivityInfo(self.activity_id)
    --刷新本地红点
    local is_view = self.anotherWorldStampModel:GetIsViewPack()
    if not is_view then
        self.anotherWorldStampModel:SetViewPackDone()
        Event.Brocast(InternalEvt.refresh_local_special_redpoint)
    end
    self.anotherWorldStampModel:SetPopAld()
    self.anotherWorldStampModel:SetInPage(true)
    CommonHelper.GameFlowLog("shop2_stamp_card_tab_click") 
    CommonHelper.GameFlowLog("shop2_stamp_card_display")     
end

function M:SetPackData(data)
    self.pack_data = data
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.buyBtn, self.OnClickBuy)
    UITools.AddSelfClickHandle(self, uiElemsBinder.outBtn, self.OnClickOut)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRule)
    
    for idx,ele in pairs(self.goods or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickGoods,GoodsShowType.Goods,idx)
    end

    for idx,ele in pairs(self.awards or {}) do
        UITools.AddSelfClickHandle(self, ele.icon.gameObject, self.OnClickGoods,GoodsShowType.Award,idx)
    end
    
    for idx,ele in pairs(self.checks or {}) do
        UITools.AddSelfClickHandle(self, ele.icon.gameObject, self.OnClickGoods,GoodsShowType.Check,idx)
    end

    Event.AddSelfListener(self, NetEvt.signPackActivityInfo, self.OnSignPackActivityInfo)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnPcPaySuccess)
    Event.AddSelfListener(self, NetEvt.dmmPayCallback, self.OnDmmPayCallback)
    Event.AddSelfListener(self, InternalEvt.another_world_stamp_signin, self.OnAnotherWorldStampSignIn)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopDisplayCor()
    self.anotherWorldStampModel:SetSignInDisplayData(nil)
    self.anotherWorldStampModel:SetInPage(false)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickBuy()

    if self.product_info == nil then
        return
    end
    CommonHelper.GameFlowLog("shop2_stamp_card_buy_click") 
    if CommonHelper.IsOtherPay() then
        if AppInfo.Channel == ChannelName.steam then
            GameModules.ModelMgr:GetModel(EModelType.Pay):createPaymentOrderByItemData(self.product_info, SteamManager.Instance:GetSteamUserId(), self.product_info.productSKU)
        else
            UIHelper.ShowView(UIViewDef.PcPay, self.product_info)
        end
        return
    else
        GameModules.ModelMgr:GetModel(EModelType.Pay):IAPPay(self.product_info.productSKU,nil,self.product_info)
    end
end

function M:OnClickOut()
    CommonHelper.ShowTips(i18NStr.SOLD_OUT)
end

function M:OnClickRule()
    local conentDatas = {
        [1] = {titleStr = "STAMP_CARD_SUPPLIES_ALL",contentStr = "STAMP_CARD_RULES"},
        [2] = {titleStr = "STAMP_CARD_ROUTE_TITLE",contentStr = "STAMP_CARD_ROUTE"},
        [3] = {titleStr = "STAMP_CARD_BONUS_TITLE",contentStr = "STAMP_CARD_BONUS"},
    }
    UIHelper.ShowView(UIViewDef.CommSingleRule,conentDatas,"STAMP_CARD_RULES_TITLE")
end

function M:OnClickGoods(go,goods_show_type,idx)
    
    local page_data = self.anotherWorldStampModel:GetPageData()
    if page_data == nil then
        return
    end
    local awards = nil
    local show_pos = go.transform.position
    if goods_show_type == GoodsShowType.Goods then
        awards = page_data.allAwards
    end
    if goods_show_type == GoodsShowType.Award then
        awards = page_data.buyAwards
        show_pos.y = show_pos.y - 0.08
    end
    if goods_show_type == GoodsShowType.Check then
        awards = page_data.signAwards
        show_pos.y = show_pos.y - 0.08
    end
    if awards == nil then
        return
    end
    if awards[idx] == nil then
        return
    end
    local aim_id = awards[idx].itemId
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = aim_id, num = 1},show_pos)
end

function M:OnSignPackActivityInfo(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    local page_data = self.anotherWorldStampModel:GetPageData()
    if page_data == nil then
        return
    end
    --签到状态
    self:RefreshStampShow(page_data.signCount)
    --道具补给
    self:RefreshItemShow(self.goods,page_data.allAwards,GoodsShowType.Goods)
    --购买可获得奖励
    self:RefreshItemShow(self.awards,page_data.buyAwards,GoodsShowType.Award)
    --签到可获得奖励
    self:RefreshItemShow(self.checks,page_data.signAwards,GoodsShowType.Check)
    ---购买状态
    local is_out = page_data.buyState ~= BuyState.CanBuy
    if is_out then
        --售罄
        uiElemsBinder.outBtn:SetActive(true)
        uiElemsBinder.buyBtn:SetActive(false)
    else
        uiElemsBinder.outBtn:SetActive(false)
        uiElemsBinder.buyBtn:SetActive(true)
        --价格
        local product_info = page_data.productInfo
        if product_info == nil then
            uiElemsBinder.buyTxt.text = "--"
            return
        end
        --保存商品信息
        self.product_info =  product_info.productInfo
        --suk
        local suk = self.product_info.productSKU
        local product = self.payModel:GetProductWithID(suk)
        if product ~= nil and CommonHelper.IsOtherPay() == false then
            local price = product.metadata.localizedPrice
            uiElemsBinder.buyTxt.text = tostring(product.metadata.isoCurrencyCode).." "..LuaUtil.NumToStr(product.metadata.localizedPrice)
        else
            local currency, price,orinPrice = self.payModel:GetCurCurrency(suk)
            if currency == EnumDefine.PayCurrency.USD then
                uiElemsBinder.buyTxt.text = currency.." "..string.format("%.2f", price)
            else
                uiElemsBinder.buyTxt.text =currency.." "..math.floor(price)
            end
        end
    end
end

function M:OnAnotherWorldStampSignIn(data)
    if not self.is_playing then
        self.anotherWorldStampModel:signPackActivityInfo(self.activity_id)
    end
    self.new_display = true
end

function M:OnBuyProduct(data,req_data)
    --更新界面
    --do something --
end

function M:OnPcPaySuccess()
    self.anotherWorldStampModel:signPackActivityInfo(self.activity_id)
end

function M:OnDmmPayCallback()
    self.anotherWorldStampModel:signPackActivityInfo(self.activity_id)
end

function M:RefreshStampShow(day_num)
    for idx,ele in ipairs(self.stamps or {}) do
        ele.go:SetActive(true)
        if idx <= day_num then
            if day_num == idx then
                --当前这一天,下面这个数据用来标记是有需要做动画表现
                local display_data = self.anotherWorldStampModel:GetSignInDisplayData()
                --重置
                self.anotherWorldStampModel:SetSignInDisplayData(nil)
                if display_data == nil then
                    ele.done:SetActive(true)
                    local animtor = ele.done:GetComponent("Animator")
                    animtor:Update(1)
                else
                    --播放表现
                    self:StopDisplayCor()
                    self.display_cor = coroutine.start(self.StartDisplayCor,self,ele,display_data)
                end
            else
                local animtor = ele.done:GetComponent("Animator")
                ele.done:SetActive(true)
              
                animtor:Update(1)
            end
        else
            ele.done:SetActive(false)
        end
    end
end

function M:StopDisplayCor()
    if self.display_cor then
        coroutine.stop(self.display_cor)
        self.display_cor = nil
    end
    self.is_playing = false
end

function M:StartDisplayCor(ele,display_data)
    --盖章
    self.is_playing = true
    coroutine.wait(0.5)
    local animtor = ele.done:GetComponent("Animator")
    ele.done:SetActive(true)
    animtor:Update(0)
    if display_data then 
        CommonHelper.ShowReward(display_data,nil,"aw_reward_logo")
    end
    self.is_playing = false
    if self.new_display then
        self.anotherWorldStampModel:signPackActivityInfo(self.activity_id)
    end
    self.new_display = false
end

--道具的显示
function M:RefreshItemShow(binders,awards,show_type)
    for idx,ele in ipairs(binders or {}) do
        local award = awards[idx]
        if award then
            ele.go:SetActive(true)
            local item_id = award.itemId
            local item_cfg = Configuration.item_config[item_id]
            if item_cfg then
                ele.icon.gameObject:SetActive(true)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                local scale = Vector3.New(0.7,0.7,0.7)
                if show_type == GoodsShowType.Award or show_type == GoodsShowType.Check then
                    scale = Vector3.New(0.4,0.4,0.4)
                end
                ele.icon.transform.localScale = scale
                ele.icon:SetNativeSize()    
                ele.num.text = award.count
            end
        else
            ele.go:SetActive(false)
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.headerName1.text = i18NStr.STAMP_CARD_SUPPLIES_ALL
    uiElemsBinder.headerName2.text = i18NStr.STAMP_CARD_SUPPLIES
    uiElemsBinder.headerName3.text = i18NStr.STAMP_CARD_DAILYSUPPLIES
    uiElemsBinder.outTxt.text      = i18NStr.SOLD_OUT
    uiElemsBinder.updateTime.text  = DateUtil.TransLocalTimeByStr(i18NStr.STAMP_CARD_REFRESH)
    uiElemsBinder.timeTxt.text     = DateUtil.TransLocalTimeByStr(i18NStr.STAMP_CARD_DURINGTIME)
end

return M
