--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/15 16:57:26
    Comment: 商店福利页
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.is_open_custom_server = false
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.item_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.goodsItem, self.OnInitGoodsItem, self.OnUpdateGoodsItem, self)
end

function M:OnShow()
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.shopModel = shopModel
    --self.timerTable = TimerTable.new()
    self.min_level = 2
    self.max_level = 9
    self.cur_welfare_level = nil
    --self.cur_welfare_level = self.min_level
    self.cache_welfare_data = {}
     local lv = self.ParentView:GetJumpWelfareLevel()
     if lv ~= nil then
        self.cur_welfare_level = lv
        shopModel:getWelfareInfo(lv)
     else
        shopModel:getWelfareInfo(nil,true)
     end
    self:UpdateLevelBtn()
    self:OnCMDRefreshCurrency()

end

function M:OnRefresh()
    --self.cur_welfare_level = self.min_level
    if self.cur_welfare_level == nil then
        self.cur_welfare_level = self.min_level
    end
    self.cache_welfare_data = {}
    self.shopModel:getWelfareInfo(self.cur_welfare_level)
    self:UpdateLevelBtn()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.levelUpBtn, self.OnClickLevelUp)
    UITools.AddSelfButtonClick(self, uiElemsBinder.receiveBtn, self.OnClickReceive)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftArrow, self.OnClickLeftArrow)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightArrow, self.OnClickRightArrow)
    UITools.AddSelfButtonClick(self, uiElemsBinder.infoBtn, self.OnClickInfoBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.advancedBtn, self.OnClickAdvancedBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShop)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopTipBtn, self.OnClickShopTip)
    Event.AddSelfListener(self, NetEvt.getWelfareInfo, self.OnGetWelfareInfo)
    Event.AddSelfListener(self, NetEvt.receiveWelfareAward, self.OnReceiveWelfareAward)
    Event.AddSelfListener(self, NetEvt.cmd_user_red_dot, self.OnCmdWelfareChange)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCMDRefreshCurrency)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.cache_welfare_data = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickGoodsItem(go, item_info)
    UIHelper.ShowView(UIViewDef.ItemTips, item_info.data, go.transform.position)
end

function M:OnInitGoodsItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickGoodsItem, item_info)
end

function M:OnUpdateGoodsItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local cfg_item = Configuration.item_config[data.itemID]
    if cfg_item == nil then
        logError("cfg_item not exist %s", data.itemID)
        return
    end

    if cfg_item.type == EnumDefine.ItemType.AvatarFrame then

        elemsBinder.icon.gameObject:SetActive(false)
        elemsBinder.avatarFrame:SetActive(true)
        local frame_id = data.itemID
        CommonHelper.SetAvatarFrame(frame_id,elemsBinder.avatarFrame.transform)
    else
        elemsBinder.icon.gameObject:SetActive(true)
        elemsBinder.avatarFrame:SetActive(false)
        if cfg_item.type == EnumDefine.ItemType.PersonalHead then
            elemsBinder.icon.sprite = UIHelper.LoadCustomHead(data.itemID,nil,nil,nil,self.uiResLoaderCmptCache)
        else
            elemsBinder.icon.sprite = UIHelper.LoadItemIcon(cfg_item, data.num, self.uiResLoaderCmptCache)
        end
        elemsBinder.icon:SetNativeSize()
    end

    elemsBinder.numTxt.text = data.num
    if cfg_item.frame == nil or cfg_item.frame == "" then
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_items")
    else
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg_item.frame)
    end
    if cfg_item.type == EnumDefine.ItemType.Tablecloth then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    elseif cfg_item.type == EnumDefine.ItemType.SpecialEffect or cfg_item.type == EnumDefine.ItemType.LiZhiEffect then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    elseif cfg_item.type == EnumDefine.ItemType.PersonalHead then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
    else
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
    end
end

function M:UpdateWelfareInfo(data)
     --userRank
     local uiElemsBinder = self.uiElemsBinder
     local str = string.format("<color=#b01d58>%s</color>",data.upgradePoints - data.rechargePoints)
     uiElemsBinder.needExp.text = string.format(i18NStr.SHOP_WELFARE_UP,str)  
     uiElemsBinder.slider.fillAmount = data.rechargePoints / data.upgradePoints
     CommonHelper.LoadTitle(uiElemsBinder.curTitleImg, data.titleID, self.uiResLoaderCmptCache)
     CommonHelper.LoadTitle(uiElemsBinder.nextTitleImg, data.currentTitleID, self.uiResLoaderCmptCache)
     --self:RegisterRed(RedEnumDefine.RedName.HallFriendEnter,self.uiElemsBinder.friendBtnReddot)
     if data.rank <= data.userRank then
        uiElemsBinder.levelUpBtn:SetState(EnumDefine.ButtonState.Gray)
        -- uiElemsBinder.levelUpBtn.gameObject:SetActive(false)
        if data.isGetAward then
            uiElemsBinder.receiveBtn:SetState(EnumDefine.ButtonState.Gray)
            uiElemsBinder.receiveBtn.btnTxt.text = i18NStr.WELFARE_RECEIVED_BTN
            --uiElemsBinder.receiveBtnRed:SetActive(false)
        else
            uiElemsBinder.receiveBtn:SetState(EnumDefine.ButtonState.Normal)
            uiElemsBinder.receiveBtn.btnTxt.text = i18NStr.WELFARE_RECEIVE_BTN
            --uiElemsBinder.receiveBtnRed:SetActive(true)
        end
        uiElemsBinder.notReached:SetActive(false)
        uiElemsBinder.reached:SetActive(true)
        CommonHelper.LoadTitle(uiElemsBinder.reachedTitleImg, data.currentTitleID, self.uiResLoaderCmptCache)
        uiElemsBinder.sliderTxt.text = string.format("%s/%s", data.rechargePoints, data.upgradePoints)
     else
        uiElemsBinder.levelUpBtn:SetState(EnumDefine.ButtonState.Normal)
        -- uiElemsBinder.levelUpBtn.gameObject:SetActive(true)
        uiElemsBinder.receiveBtn:SetState(EnumDefine.ButtonState.Gray)
        uiElemsBinder.receiveBtn.btnTxt.text = i18NStr.WELFARE_RECEIVE_BTN
        --uiElemsBinder.receiveBtnRed:SetActive(false)
        uiElemsBinder.notReached:SetActive(true)
        uiElemsBinder.reached:SetActive(false)
        uiElemsBinder.sliderTxt.text = string.format("%s/%s", data.rechargePoints, data.upgradePoints)
     end
     local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.HallShopBankWelfareTab,data.rank})
     self:RegisterRed(redPath,uiElemsBinder.receiveBtnRed)
     uiElemsBinder.sendGiftNum.text = data.giveGiftTimes
     uiElemsBinder.refreshNum.text = data.sundryRefresh
     uiElemsBinder.feelAddPercent.text = string.format("%s%%", data.feelAddition)
     --uiElemsBinder.friendMax.text = 60
     uiElemsBinder.freeRefresh.text = data.sundryFree
     uiElemsBinder.logMaxNum.text = data.collectLimit
     uiElemsBinder.friendMaxNum.text = data.friendLimit or 0
     uiElemsBinder.designNamePercent.text = data.designNum or 15

     self.item_list_view:UpdateListData(data.awardItem)
end

function M:OnClickLevelUp()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
    CommonHelper.GameFlowLog("shop2_goods_bonus_upgrade_click");
end

function M:OnClickReceive()
    self.shopModel:receiveWelfareAward(self.cur_welfare_level)
    CommonHelper.GameFlowLog("shop2_goods_bonus_collect_click");
    
end

function M:UpdateLevelBtn()
    if self.cur_welfare_level == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.leftArrow:SetActive(self.cur_welfare_level > self.min_level)
    uiElemsBinder.rightArrow:SetActive(self.cur_welfare_level < self.max_level)
end

function M:UpdateCustomerServerBtn(val)
    local uiElemsBinder = self.uiElemsBinder
    if val >= EnumDefine.CustomerCondition.MinRecharge then
        uiElemsBinder.aDimage.material = nil
        uiElemsBinder.aDicon.material = nil
        self.is_open_custom_server = true
    else
        local gray_mat = uiElemsBinder.advanceImg.material
        uiElemsBinder.aDimage.material = gray_mat
        uiElemsBinder.aDicon.material = gray_mat
        self.is_open_custom_server = false
    end   
end

function M:OnClickLeftArrow()
    if self.cur_welfare_level <= 1 then
        return
    end

    self.cur_welfare_level = self.cur_welfare_level - 1
    local cache_data = self.cache_welfare_data[self.cur_welfare_level]
    if cache_data == nil then
        self.shopModel:getWelfareInfo(self.cur_welfare_level)
    else
        self:UpdateWelfareInfo(cache_data)
    end
    self:UpdateLevelBtn()
end

function M:OnClickRightArrow()
    self.cur_welfare_level = self.cur_welfare_level + 1
    local cache_data = self.cache_welfare_data[self.cur_welfare_level]
    if cache_data == nil then
        self.shopModel:getWelfareInfo(self.cur_welfare_level)
    else
        self:UpdateWelfareInfo(cache_data)
    end
    self:UpdateLevelBtn()
end

function M:OnClickInfoBtn()
    UIHelper.ShowView(UIViewDef.WelfareTip)
    CommonHelper.GameFlowLog("shop2_goods_bonus_info_click");
end

function M:OnClickShop()
    
    self.ParentView:ClickShop()
    CommonHelper.GameFlowLog("shop_bonus_shop_entry")
    CommonHelper.GameFlowLog("shop_bouns_shop_display")
    
    
end

function M:OnClickShopTip()
    CommonHelper.GameFlowLog("shop_bonus_shop_entry_rules")
    UIHelper.ShowView(UIViewDef.TianShenShopTip)
end

function M:OnClickAdvancedBtn()
    
    if self.is_open_custom_server then
        UIHelper.ShowView(UIViewDef.CustomerService)
        CommonHelper.GameFlowLog("shop2_bank_voucher_VIPCS_click",1)
    else
        CommonHelper.ShowTips(i18NStr.VIP_CUSTOMER_SERVICE_PROMPT_0)
        CommonHelper.GameFlowLog("shop2_bank_voucher_VIPCS_click",0)
    end
end

function M:OnGetWelfareInfo(data, req_data)
    self.cache_welfare_data[data.rank] = data
    if self.cur_welfare_level == nil then
        if req_data.isFirst then
            self.cur_welfare_level = data.rank
        else
            self.cur_welfare_level = data.userRank + 1
            if self.cur_welfare_level < self.min_level then
                self.cur_welfare_level = self.min_level
            end
            if self.cur_welfare_level > self.max_level then
                self.cur_welfare_level = self.max_level
            end
            if self.cur_welfare_level ~= data.rank then
                self.shopModel:getWelfareInfo(self.cur_welfare_level)
                return
            end
        end
    end
   self:UpdateCustomerServerBtn(data.rechargePoints)
   self:UpdateWelfareInfo(data)
   self:UpdateLevelBtn()
end

function M:OnReceiveWelfareAward(data, req_data)
    local cache_data = self.cache_welfare_data[req_data.rank]
    if cache_data ~= nil then
        cache_data.isGetAward = true
        if req_data.rank == self.cur_welfare_level then
            self:UpdateWelfareInfo(cache_data)
        end
        CommonHelper.ShowReward(cache_data.awardItem or {})
    end
    self.shopModel:storeRed()
    --客户端手动清除所有福利红点
    --self.redTreeModel:TryClearAllChildRed(RedEnumDefine.RedName.HallShopBankWelfareTab)
    --CommonHelper.ShowTips(i18NStr.WELFARE_RECEIVE_SUCCESS)
end

function M:OnCmdWelfareChange(data)
    local redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    local red_state = redDotModel:GetRedDotState(EnumDefine.RedPointEnum.SeniorAssistant)
    if red_state then
        self:UpdateCustomerServerBtn(EnumDefine.CustomerCondition.MinRecharge)
    end
end

function M:OnCMDRefreshCurrency()
    local uiElemsBinder = self.uiElemsBinder
    local count = self.bagpackModel:GetItemNum(EnumDefine.ItemID.TianShenCoin)
    uiElemsBinder.currencyCount.text = string.format("x%s",count)
end

function M:SetActive(flag)
    self.ViewGo:SetActive(flag)
end


function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.nowTxt.text = i18NStr.WELFARE_NOW_NAME
    uiElemsBinder.nextName.text = i18NStr.WELFARE_NEXT_NAME
    uiElemsBinder.nextName2.text = i18NStr.SHOP_WELFARE_NEXT
    uiElemsBinder.levelUpName.text = i18NStr.WELFARE_LEVEUP_NAME
    uiElemsBinder.levelUpBtnName.text = i18NStr.WELFARE_LEVEUP_BTN
    uiElemsBinder.receiveBtnName.text = i18NStr.WELFARE_RECEIVE_BTN
    uiElemsBinder.sendGiftNumName.text = i18NStr.WELFARE_SEND_GIFT
    uiElemsBinder.refreshNumName.text = i18NStr.WELFARE_REFRESH
    uiElemsBinder.feelAddName.text = i18NStr.WELFARE_FEEL_ADD
    uiElemsBinder.friendMaxName.text = i18NStr.WELFARE_FRIEND_MAX
    uiElemsBinder.freeRefreshName.text = i18NStr.WELFARE_FREE_REFRESH
    uiElemsBinder.logMaxName.text = i18NStr.WELFARE_LOG_MAX
    uiElemsBinder.reachedTxt.text = i18NStr.WELFARE_REACHED
    uiElemsBinder.friendMaxName.text = i18NStr.WELFARE_FRIEND_MAX
    uiElemsBinder.designName.text = i18NStr.DECORATION_NUM_LIMIT
    uiElemsBinder.shopTxt.text = i18NStr.shop_tab_vault
end

return M
