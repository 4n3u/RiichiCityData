--[[
    通用的兑换界面，商店和抽卡的兑换都继承自此
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local json = require "cjson"

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

--[[
    shop_tab_type:storeFirst
]]
function M:OnShow(product_info,shop_tab_type)
    self.shop_tab_type = shop_tab_type 
    self.product_info = product_info
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.shopModel = shopModel
    shopModel:getProductInfo(product_info.productID)
    local uiElemsBinder = self.uiElemsBinder
    if product_info.secondLabel == EnumDefine.storeSecond.title then
        uiElemsBinder.icon.gameObject:SetActive(false)
        self.buyNum = 1
        uiElemsBinder.frame.gameObject:SetActive(false)
        --借用avatarFrame，可以复用
        if uiElemsBinder.avatarFrame ~= nil then
            CommonHelper.LoadTitle(uiElemsBinder.avatarFrame, product_info.itemID, self.uiResLoaderCmptCache)
        end
        uiElemsBinder.productNum.text = product_info.num    
        uiElemsBinder.priceTxt.text = product_info.currencyNum
        local title_name = i18NStr["title_name_"..product_info.itemID]
        uiElemsBinder.nameTxt.text = string.format("%s x %s", title_name, product_info.num)
        uiElemsBinder.itemDes.text = ""
        uiElemsBinder.quality.gameObject:SetActive(false)
    else
        local item_cfg = Configuration.item_config[product_info.itemID] 
        if product_info.itemID == EnumDefine.VirtualItemID.Ticket then
            uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopItems, UIHelper.GetTickIcon(product_info.num))
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
            uiElemsBinder.icon:SetNativeSize()
        elseif product_info.itemID == EnumDefine.VirtualItemID.Coin then
            uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopItems, UIHelper.GetCoinIcon(product_info.num))
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
            uiElemsBinder.icon:SetNativeSize()
        else

            if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                uiElemsBinder.icon.gameObject:SetActive(false)
                if uiElemsBinder.avatarFrame ~= nil then
                    local frame_id = product_info.itemID
                    CommonHelper.SetAvatarFrame(frame_id,uiElemsBinder.avatarFrame.transform,nil, nil)
                end
            else   
                uiElemsBinder.icon.gameObject:SetActive(true)
                if item_cfg.type == EnumDefine.ItemType.PersonalHead then
                    uiElemsBinder.icon.sprite = UIHelper.LoadCustomHead(product_info.itemID,nil,nil,nil,self.uiResLoaderCmptCache)
                else
                    uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                end
                uiElemsBinder.icon:SetNativeSize()
            end

            if item_cfg.type == EnumDefine.ItemType.Tablecloth or item_cfg.type == EnumDefine.ItemType.SpecialEffect or item_cfg.type == EnumDefine.ItemType.LiZhiEffect then
                uiElemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
            else
                uiElemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
            end
        end

        if item_cfg.frame ~= nil and item_cfg.frame ~= "" then
            if item_cfg.type == EnumDefine.ItemType.Tablecloth or item_cfg.type == EnumDefine.ItemType.SpecialEffect or item_cfg.type == EnumDefine.ItemType.LiZhiEffect then
                --桌布特效加底框
                uiElemsBinder.frame.gameObject:SetActive(true)
                uiElemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_skill")
            else
                uiElemsBinder.frame.gameObject:SetActive(false)
            end
            
        else
            uiElemsBinder.frame.gameObject:SetActive(false)
        end
        
        uiElemsBinder.productNum.text = product_info.num    
        --currencyID
        if product_info.itemID == EnumDefine.ItemID.DailyGift then
            -- 每日福利特指猫头鹰币
            uiElemsBinder.priceTxt.text = i18NStr.SHOP_REC_FREE
            uiElemsBinder.priceTxt.gameObject:SetActive(true)
            if uiElemsBinder.dailyGiftLeft then
                uiElemsBinder.dailyGiftLeft.gameObject:SetActive(true)
            end
        else
            uiElemsBinder.priceTxt.text = product_info.currencyNum
        end
        uiElemsBinder.nameTxt.text = string.format("%s x %s", item_cfg.name, product_info.num)
        uiElemsBinder.itemDes.text = item_cfg.des
    
        self.buyNum = 1
        --是否是锁定的道具
        if uiElemsBinder.locked and item_cfg then
            local is_lock = item_cfg.is_lock == 1
            uiElemsBinder.locked:SetActive(is_lock)
        end
        --是否需要quality 背景
        CommonHelper.SetQualitySprite(uiElemsBinder.quality,item_cfg,self.uiResLoaderCmptCache)
        uiElemsBinder.quality:SetNativeSize()
    end

    if self.uiElemsBinder.addNumInput then
        self.timerTable = TimerTable.new()
        self.timerTable:Append(function()
            if self.uiElemsBinder.addNumInput.isFocused then
                self.isCheckFocused = true
            end
            if self.isCheckFocused and not self.uiElemsBinder.addNumInput.isFocused then
                self.buyNum = tonumber(self.uiElemsBinder.addNumInput.text)
                self:UpdateLimitBuyNum()
                self:UpdateBuyNum()
                self.isCheckFocused = false
            end
        end,0.15,-1)
    end

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn.gameObject, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask,self.OnClickClose)

    UITools.AddSelfButtonClick(self, uiElemsBinder.okbtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reducebtn, self.OnClickReduce)
    UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAdd)
    UITools.AddSelfClickHandle(self, uiElemsBinder.addTenBtn, self.OnClickAddMax)


    Event.AddSelfListener(self, NetEvt.getProductInfo, self.OnGetProductInfo)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, NetEvt.recycleGift, self.OnRecycleGift)

    UIEventListener.AddEventListener(self.uiElemsBinder.addBtn,UIEventType.LONG_PRESS_UPDATE,self.OnLongPressAddBtn,self)
    UIEventListener.AddEventListener(self.uiElemsBinder.reducebtn,UIEventType.LONG_PRESS_UPDATE,self.OnLongPressReducebtn,self)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:LogEventExchange()
    if self.product_info == nil then
        return
    end
    if self.shop_tab_type == EnumDefine.storeFirst.sundryExchange then
        CommonHelper.GameFlowLog("shop2_goods_others_item_exchange",self.product_info.itemID)  
    elseif self.shop_tab_type == EnumDefine.storeFirst.pointsShopExchange then
        local itemId = self.product_info.itemID
        local item_cfg = Configuration.item_config[itemId]
        if item_cfg then
            if CommonHelper.IsEquip(item_cfg.type) then
                CommonHelper.GameFlowLog("shop2_goods_exchange_pt_decoration_item_exchange",self.product_info.itemID) 
            else
                CommonHelper.GameFlowLog("shop2_goods_exchange_pt_gift_item_exchange",self.product_info.itemID) 
            end
        end
    elseif self.shop_tab_type == EnumDefine.storeFirst.stampExchange then
         CommonHelper.GameFlowLog("shop2_goods_exchange_stamp_item_exchange",self.product_info.itemID) 
    elseif self.shop_tab_type == EnumDefine.storeFirst.owlCoinExchange then
        CommonHelper.GameFlowLog("shop2_goods_exchange_coin_item_exchange",self.product_info.itemID)
    elseif self.shop_tab_type == EnumDefine.storeFirst.fangCouponExchange then
        CommonHelper.GameFlowLog("shop2_goods_exchange_voucher_exchange",self.product_info.itemID)
    elseif self.shop_tab_type == EnumDefine.storeFirst.owlCoin then
        CommonHelper.GameFlowLog("shop2_goods_coin_item_exchange",self.product_info.num)
    end
end

function M:OnClickOk()

    self:LogEventExchange()

    if self.own_product_info == nil then
        return
    end
    if self.own_product_info.isExchangeLimit and self.own_product_info.leftExchange <= 0 then
        CommonHelper.ShowTips(i18NStr.EXCHANGE_LEFT_NUM_LIMIT)
        return
    end
    if self.own_product_info.ownItemID == 10509 then
        local okHander = function()
            self:SureClickOk()
        end
        UIHelper.ShowView(UIViewDef.SkinSPUpdatePop,okHander)
        return
    end
    self:SureClickOk()
end

function M:SureClickOk()
    local total_cost_num = self.buyNum * self.product_info.currencyNum
    if self.own_product_info.ownCurrencyNum < total_cost_num then
        --CommonHelper.ShowTips(i18NStr.EXCHANGE_LEFT_NUM_LIMIT)
        local ownCurrencyID = self.own_product_info.ownCurrencyID
        CommonHelper.JumpBuyItem(ownCurrencyID, function()
            if self.is_from_shop then
                if ownCurrencyID == EnumDefine.ItemID.FangCoupon or ownCurrencyID == EnumDefine.ItemID.OwlCoin then
                    --跳转到商城直接关闭当前界面
                    self:Close()
                elseif ownCurrencyID == EnumDefine.ItemID.TournamentScore then
                    self:Close()
                else
                    self:Close()
                end
            elseif self.is_from_draw then
                if ownCurrencyID == EnumDefine.ItemID.DrawExchange then
                    --跳转到商城直接关闭当前界面
                    self:Close()
                    UIHelper.HideView(UIViewDef.DrawExchangeList)
                elseif ownCurrencyID == EnumDefine.ItemID.TournamentScore then
                    self:Close()
                else
                    self:Close()
                end
            end
        end)
        if ownCurrencyID == 10507 then
            CommonHelper.ShowTips(i18NStr.wish_coupon_store_tips)
        end
        return
    end
    self.shopModel:buyProduct(self.product_info.productID, self.buyNum)
end

function M:OnClickReduce()
    if self.buyNum <= 1 then
        return
    end
    self.buyNum = self.buyNum - 1
    self:UpdateLimitBuyNum()
    self:UpdateBuyNum()
    CommonHelper.GameFlowLog("shop_general_addminus_click");
end

function M:OnClickAdd()
    self.buyNum = self.buyNum + 1
    self:UpdateLimitBuyNum()
    self:UpdateBuyNum()
    CommonHelper.GameFlowLog("shop_general_addminus_click");
end


function M:OnLongPressAddBtn()
    self.buyNum = self.buyNum + 1
    self:UpdateLimitBuyNum()
    self:UpdateBuyNum()
end

function M:OnLongPressReducebtn()
    if self.buyNum <= 1 then
        return
    end
    self.buyNum = self.buyNum - 1
    self:UpdateLimitBuyNum()
    self:UpdateBuyNum()
end

function M:GetItemNumMax()
    ---@type BagpackModel
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local ownHaveNum = bagpackModel:GetItemNum(self.own_product_info.ownCurrencyID)
    local itemPrice = self.product_info.currencyNum
    local maxGetNum = 1
    if itemPrice == nil or itemPrice == 0 then
        maxGetNum = 1
    else
        maxGetNum = ownHaveNum // itemPrice
    end
    return maxGetNum
end

function M:OnClickAddMax()
    self.buyNum = self:GetItemNumMax()
    self:UpdateLimitBuyNum()
    self:UpdateBuyNum()
end

function M:UpdateLimitBuyNum()
    if self.buyNum == nil or self.buyNum == "" then
        self.buyNum = 1
    end
    if self.own_product_info.isExchangeLimit then
        if self.buyNum > self.own_product_info.leftExchange then
            self.buyNum = self.own_product_info.leftExchange
        end
    end
    if self.buyNum < 1 then
        self.buyNum = 1
    end
    local itemMaxNum = self:GetItemNumMax()
    if self.buyNum > itemMaxNum then
        self.buyNum = itemMaxNum
    end
    if self.buyNum < 1 then
        self.buyNum = 1
    end
end

local color_green = Color.New(62 / 255, 1, 107 / 255, 1)
local color_red = Color.New(245 / 255, 109 / 255, 150 / 255, 1)
local color_black = Color.New(52 / 255, 115 / 255, 159 / 255, 1)
function M:UpdateBuyNum()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.addNum.text = self.buyNum
    if self.uiElemsBinder.addNumInput then
        uiElemsBinder.addNumInput.text = self.buyNum
    end
    uiElemsBinder.totalCostNum.text = self.buyNum * self.product_info.currencyNum
    local total_cost_num = self.buyNum * self.product_info.currencyNum
    if self.own_product_info.ownCurrencyNum < total_cost_num then
        --uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Gray)
        if self.own_product_info.isExchangeLimit and self.own_product_info.leftExchange <= 0 then
            uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Gray)
        else
            uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Normal)
        end
        
        uiElemsBinder.totalCostNum.color = color_red
    else
        uiElemsBinder.totalCostNum.color = color_black
        if self.own_product_info.isExchangeLimit and self.buyNum > self.own_product_info.leftExchange then
            uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Gray)
        else
            uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Normal)
        end
    end

    if self.own_product_info.isExchangeLimit and self.own_product_info.leftExchange <= 1 then
        uiElemsBinder.addTenBtn:SetActive(false)
    else
        uiElemsBinder.addTenBtn:SetActive(true)
    end
end


function M:OnGetProductInfo(data, req_data)
    self.own_product_info = data
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.hasNum ~= nil then
        uiElemsBinder.hasNum.text = data.ownNum       
    end
    uiElemsBinder.totalHasNum.text = data.ownCurrencyNum
    if uiElemsBinder.leftNum ~= nil then
        uiElemsBinder.leftNum.text = data.leftExchange
    end

    if self.product_info.itemID == EnumDefine.ItemID.DailyGift then
        uiElemsBinder.costIcon.gameObject:SetActive(false)
    else
        local currencySprite = UIHelper.LoadCostIcon(data.ownCurrencyID, self.uiResLoaderCmptCache)
        uiElemsBinder.costIcon.sprite = currencySprite
        uiElemsBinder.costIcon2.sprite = currencySprite
        uiElemsBinder.costIcon3.sprite = currencySprite
        --界面上是默认关闭这些节点的，等请求到了数据再打开。
        uiElemsBinder.costIcon.gameObject:SetActive(true)
        uiElemsBinder.costIcon2.gameObject:SetActive(true)
        uiElemsBinder.costIcon3.gameObject:SetActive(true)
        uiElemsBinder.priceTxt.gameObject:SetActive(true)
    end


    
    self:UpdateBuyNum()
end

function M:OnBuyProduct(data, req_data)
    --self.own_product_info.leftExchange = self.own_product_info.leftExchange - 1
    --self.own_product_info.ownCurrencyNum = 
    self.shopModel:getProductInfo(self.product_info.productID)
end

function M:OnRecycleGift(data, req_data)
    self.shopModel:getProductInfo(self.product_info.productID)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder

    if uiElemsBinder.dailyGiftLeft then
        uiElemsBinder.dailyGiftLeft.text = string.format("%s%s",i18NStr.EXCHANGE_LEFT_NUM,0)
    end
    
    if uiElemsBinder.hasName ~= nil then
        uiElemsBinder.hasName.text = i18NStr.EXCHANGE_HAS_NAME
    end
    if uiElemsBinder.buyNumName ~= nil then
        uiElemsBinder.buyNumName.text = i18NStr.EXCHANGE_BUY_NUM
    end
    if uiElemsBinder.priceName ~= nil then
        uiElemsBinder.priceName.text = i18NStr.EXCHANGE_PRICE
    end
    if uiElemsBinder.totalName ~= nil then
        uiElemsBinder.totalName.text = i18NStr.EXCHANGE_TOTAL
    end
    if uiElemsBinder.hasName2 ~= nil then
        uiElemsBinder.hasName2.text = i18NStr.EXCHANGE_HAS_CONSUME
    end
end

return M
