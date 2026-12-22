--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/5 18:23:30
    Comment: 商店
]]
local TimerTable = require "Common/TimerTable"
local json = require "cjson"
local UIListView = require "UIView/Common/UIListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local TopCurrencyView = require "UIView.Common.TopCurrencyView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local EnumDefine = EnumDefine
local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(209 / 255, 209 / 255, 249 / 255, 1),
}

local sub_tab_colors = {
    Color.New(1, 1, 1, 1),
    Color.New(29 / 255, 12 / 255, 93 / 255, 1),
    Color.New(176 / 255, 174 / 255, 194 / 255, 0.4),
}

local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0, 0)


local poster_sprite = {
    [1] = "activity_notice_shop",
    [2] = "shop_banner_back",
    [3] = "shop_img_banner_fulidian",
    [4] = "shop_banner_special_pack"
}

--一级二级标签配置，目前是固定
-- 需要重新显示红点的,需要变更local_val，不然红点刷不出的 exp: local_val = 1 => local_val = 2

local shop_tab_config = {
    {
        tab_type = EnumDefine.storeFirst.recharge,
        sub_tabs = {
            {sub_type = EnumDefine.storeSecond.fangCoupon, disable = false, redpoint = false, local_key = "recharge_fangcoupon_new",local_val = 1},
            {sub_type = EnumDefine.storeSecond.clothCoin, disable = false, redpoint = false, local_key = "recharge_fangcoupon_new",local_val = 1},
            --{sub_type = EnumDefine.storeSecond.prop, disable = false},
        }
    },
    {
        tab_type = EnumDefine.storeFirst.exchange,
        sub_tabs = {
            {sub_type = EnumDefine.storeSecond.owlCoin, disable = false, redpoint = false,local_key = "exchange_owlcoin_new",local_val = 1},
            --{sub_type = EnumDefine.storeSecond.gift, disable = false},
            --{sub_type = EnumDefine.storeSecond.awaken, disable = false},
            {sub_type = EnumDefine.storeSecond.prop, disable = false, redpoint = false,local_key = "exchange_prop_new",local_val = 1},
            {sub_type = EnumDefine.storeSecond.equip, disable = false, redpoint = true,local_key = "exchange_equip_new",local_val = 1},
        }
    },
    {
        tab_type = EnumDefine.storeFirst.giftBag,
        sub_tabs = {
            -- {sub_type = EnumDefine.storeSecond.gift, disable = true},
            --{sub_type = EnumDefine.storeSecond.giftBag, disable = false},
            {sub_type = EnumDefine.storeSecond.activityGift, disable = false, redpoint = false,local_key = "giftbag_activitygift_new",local_val = 1},
            {sub_type = EnumDefine.storeSecond.weekGift, disable = false, redpoint = true,local_key = "giftbag_weekgift_new",local_val = 1},
            {sub_type = EnumDefine.storeSecond.monthGift, disable = false, redpoint = true,local_key = "giftbag_monthgift_new",local_val = 1},
        }
    },
    {
        tab_type = EnumDefine.storeFirst.sundry,
        hidde_sub_tab_root = true,
        redpoint = false,
        local_key = "sundry_root_new",
        local_val = 1
        --无子标签
    },
    {
        tab_type = EnumDefine.storeFirst.wefare,
        hidde_sub_tab_root = true,
        redpoint = false,
        local_key = "wefare_root_new",
        local_val = 1
        --无子标签
    },
    {
        tab_type = EnumDefine.storeFirst.skin,
        hidde_sub_tab_root = true,
        content_idx = 5, -- scrollview 的content
        redpoint = true,
        local_key = "skin_root_new",
        local_val = 1
    },
    {
        tab_type = EnumDefine.storeFirst.stamp,
        sub_tabs = {
            {sub_type = EnumDefine.storeSecond.prop, disable = false, redpoint = false,local_key = "stamp_prop_new",local_val = 1},
            {sub_type = EnumDefine.storeSecond.equip, disable = false, redpoint = false,local_key = "stamp_equip_new",local_val = 1},
        }
    },
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.refreshElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.sundryRefresh)
    self.tab_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 1, tab_clolors, self.OnTabChange, self)
    self.sub_tab_comp = MultiToggleComp.new(uiElemsBinder.sub_tab_list, 1, sub_tab_colors, self.OnSubTabChange, self)
    self.skin_list_view = UIListView.new(uiElemsBinder.skinListView, self.OnInitShopSkin, self.OnUpdateShopSkin, self)
    self.skin_list_view:SetCenterOnFun(uiElemsBinder.skinSwipe, self.OnCenterOn)

    local list_views = {}
    self.list_views = list_views
    for _,item in ipairs(uiElemsBinder.listviews) do
        list_views[_] =  UIListView.new(uiElemsBinder.listviews[_], self.OnInitPageItem, self.OnUpdatePageItem, self)
        list_views[_]:SetCenterOnFun(uiElemsBinder.swipes[_], self.OnPageCenterOn)
    end
    self.poster_index = 1
end

function M:OnInitPageItem(itemGo)

    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    for k , v in ipairs(elemsBinder.items) do
        local ele = CommonHelper.GetUIElemBinder(v)
        UITools.AddSelfClickHandle(self, v, self.OnClickShopItem, item_info,k)
        UITools.AddSelfClickHandle(self,ele.playBtn,self.OnClickPlayPreview,item_info,k)
        UITools.AddSelfClickHandle(self,ele.previewBtn,self.OnClickPlayPreview,item_info,k)
    end
    return item_info
end

function M:OnUpdatePageItem(item_info, data, data_idx)

    for idx,item in ipairs( item_info.elemsBinder.items) do
        local info = {}
        info.elemsBinder =  CommonHelper.GetUIElemBinder(item)
        if data[idx] then
            self:OnUpdateShopItem(info, data[idx])
            item.gameObject:SetActive(true)
        else
            item.gameObject:SetActive(false)
        end
    end
    -- 
end

function M:OnPageCenterOn(item_info, idx, pre_item_info)

    local truely_idx = math.min(self.cur_select_tab_idx,5)
    self:UpdateArrowShow(truely_idx,idx)
end


function M:OnInitChildView()
    local tmpUIElemsBinder = self.uiElemsBinder
    self.topcurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, tmpUIElemsBinder.rTPanel)
    self.shopWelfareView = self:CreateChildView(nil, UISubViewDef.ShopWelfare, tmpUIElemsBinder.welfareRoot)
    self.topcurrencyView.position = EnumDefine.TopCurrencyPos.Shop;
end

function M:OnShow(tab_type, sub_tab_type,welfare_lv)

    self.topcurrencyView:Show()
    self.timerTable = TimerTable.new()
    self.posterTable = TimerTable.new()
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    self.payModel = payModel
    self.shopModel = shopModel
    self.welfare_lv = welfare_lv
    self.roll_poster_list = {}
    if tab_type == nil then
        tab_type = EnumDefine.storeFirst.recharge
    end
    self:InitRootTabNewTag()
    self:OnTabChange(tab_type)
    self.tab_comp:SetSelect(tab_type)
    if sub_tab_type ~= nil then
        self:GoToSubTab(tab_type, sub_tab_type)
    end
    --有google play 但是是 官方包
    if not payModel:IsIAPInit() and CommonHelper.IsOtherPay() == false then
        payModel:InitIAP()
    end
    self.timerTable:Append(self.OnMinuteTimer, 60, -1, self)
    local canvas_size_w, canvas_size_h = DeviceManager.GetUIToWolrdFactor()
    self.uiElemsBinder.logo:SetActive(false)
    log("canvas_size %s, %s", canvas_size_w, canvas_size_h)
    if canvas_size_w >= 2330 then
        self.uiElemsBinder.logo:SetActive(true)
    end
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    self.payModel:getExchangeRate()
    CommonHelper.GameFlowLog("shop_visit");
end

function M:GetJumpWelfareLevel()
    return self.welfare_lv
end

function M:OnRefresh(tab_type, sub_tab_type)
    if tab_type == nil then
        tab_type = EnumDefine.storeFirst.recharge
    end
    self:OnTabChange(tab_type, self.cur_select_tab_idx)
    self.tab_comp:SetSelect(tab_type)
    if sub_tab_type ~= nil then
        self:GoToSubTab(tab_type, sub_tab_type)
    end
end

function M:GoToSubTab(tab_type, sub_tab_type)
    local tab_cfg_item = shop_tab_config[tab_type]
    local sub_tabs = tab_cfg_item.sub_tabs
    local select_sub_tab_idx
    if sub_tabs ~= nil then
        for _, info in ipairs(sub_tabs) do
            if info.sub_type == sub_tab_type then
                select_sub_tab_idx = _
                break
            end
        end
    end
    if select_sub_tab_idx ~= nil then
        self:OnSubTabChange(select_sub_tab_idx, self.cur_select_sub_idx)
        self.sub_tab_comp:SetSelect(select_sub_tab_idx)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.legal1, self.OnClickLegal1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.legal2, self.OnClickLegal2)
    UITools.AddSelfClickHandle(self, uiElemsBinder.firstBtn,self.OnClickFirst)
    UITools.AddSelfClickHandle(self,uiElemsBinder.actBtn,self.OnClickActivityPoster)
    UITools.AddSelfClickHandle(self, uiElemsBinder.stampIcon, self.OnClickStampIcon)

    local refreshElemsBinder = self.refreshElemsBinder
    UITools.AddSelfButtonClick(self, refreshElemsBinder.refreshBtn, self.OnClickRefreshBtn)

    for idx, v in ipairs(uiElemsBinder.arrowBtns) do

        local ele = CommonHelper.GetUIElemBinder(v)
        UITools.AddSelfButtonClick(self, ele.rightArrow, self.OnClickRightArrow,idx)
        UITools.AddSelfButtonClick(self,ele.leftArrow,self.OnClickLeftArrow,idx)
    end

    Event.AddSelfListener(self, NetEvt.getProductList, self.OnGetProductList)
    Event.AddSelfListener(self, NetEvt.refreshSundry, self.OnRefreshSundry)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, NetEvt.payCallback, self.OnPayCallback)

    Event.AddSelfListener(self, InternalEvt.ON_IAP_INIT_RESULT, self.OnIAPInitResult)
    --支付成功
    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnPcPaySuccess)
    Event.AddSelfListener(self, NetEvt.userItemList, self.OnUserItemList)
    Event.AddSelfListener(self, NetEvt.getExchangeRate, self.OnGetExchangeRate)

    --跳转到福利界面
    Event.AddSelfListener(self, InternalEvt.jump_welfare_view, self.OnJumpWelfareView)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.skin_product_list = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.posterTimer ~= nil then
        self.posterTimer:Stop()
        self.posterTimer = nil
    end

    if self.posterTable ~= nil then
        self.posterTable:Clear()
        self.posterTable = nil
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    self:Close()
    CommonHelper.GameFlowLog("shop_topbar_back_click");
end

function M:OnClickLegal1()
    csharp.Application.OpenURL("https://mahjong-jp.com/legal1")
end

function M:OnClickLegal2()
    csharp.Application.OpenURL("https://mahjong-jp.com/legal2")
end

--点击海报效果
function M:OnClickFirst()


    local poster = self.roll_poster_list[self.poster_index]

    if poster == nil then
        return 
    end

    if poster.type == 1 then
        CommonHelper.GameFlowLog("shop_adpost_firsttopup_click");
        local aim_main_type = EnumDefine.storeFirst.recharge
        local aim_sub_type = EnumDefine.storeSecond.fangCoupon

        if self.cur_select_tab_idx ~= aim_main_type then
            self.tab_comp:SetSelect(aim_main_type)
            self:OnTabChange(aim_main_type,self.cur_select_tab_idx)
        end

        if self.cur_select_sub_idx ~= aim_sub_type then
            self.sub_tab_comp:SetSelect(aim_sub_type)
            self:OnSubTabChange(aim_sub_type,self.cur_select_sub_idx)
        end

    elseif poster.type == 2 then

        local aim_main_type = EnumDefine.storeFirst.skin
        if self.cur_select_tab_idx ~= aim_main_type then
            self.tab_comp:SetSelect(aim_main_type)
            self:OnTabChange(aim_main_type,self.cur_select_tab_idx)
        end

    elseif poster.type ==  3 then
        UIHelper.ShowView(UIViewDef.WelfareTip)
        CommonHelper.GameFlowLog("shop_adpost_bonuspoint_click");
    elseif poster.type == 4 then
        UIHelper.ShowView(UIViewDef.SpecialPack, true)
        CommonHelper.GameFlowLog("shop_adpost_firsttopuppack_click");
    end
end

function M:OnClickRightArrow(go,idx)
    local list_view = self.list_views[idx]
    if list_view == nil then
        local shop_tab_cfg_item = shop_tab_config[idx]
        if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.skin then
            list_view = self.skin_list_view
        end
    end
    if list_view then
        local curIndex = list_view.select_data_idx or 1
        local after = list_view:CheckHasAfter(curIndex + 1)
        if after then
            list_view:SmoothScrollTo(curIndex + 1)
        end        
    end
    CommonHelper.GameFlowLog("shop_general_leftright_click");
end


function M:OnClickLeftArrow(go,idx)
    local list_view = self.list_views[idx]
    if list_view == nil then
        local shop_tab_cfg_item = shop_tab_config[idx]
        if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.skin then
            list_view = self.skin_list_view
        end
    end

    if list_view then
        local curIndex = list_view.select_data_idx or 1
        local before = list_view:CheckHasAfter(curIndex - 1)        
        if before then
            list_view:SmoothScrollTo(curIndex - 1)
        end       
    end
    CommonHelper.GameFlowLog("shop_general_leftright_click");
end

function M:UpdateArrowShow(idx,cur)
    local list_view = self.list_views[idx]
    local arrow_idx = idx
    if list_view == nil then
        local shop_tab_cfg_item = shop_tab_config[idx]
        if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.skin then
            list_view = self.skin_list_view
            arrow_idx = 6
        end
    end
    if list_view then
        if cur == nil then
            cur = list_view.select_data_idx or 1
        end
        local before = list_view:CheckHasAfter(cur - 1)
        local after = list_view:CheckHasAfter(cur + 1)

        local go = self.uiElemsBinder.arrowBtns[arrow_idx]
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.leftArrow.gameObject:SetActive(before)
        ele.rightArrow.gameObject:SetActive(after)
    end
end

--点击活动海报
function M:OnClickActivityPoster()

    local aim_main_type = EnumDefine.storeFirst.skin
    if self.cur_select_tab_idx ~= aim_main_type then
        self.tab_comp:SetSelect(aim_main_type)
        self:OnTabChange(aim_main_type,self.cur_select_tab_idx)
    end
end

function M:OnClickStampIcon( go )
    local data = {itemID=EnumDefine.ItemID.Stamp,num=0};
    UIHelper.ShowView(UIViewDef.ItemTips, data, go.transform.position)
end

function M:OnClickRefreshBtn()
    if self.product_list_data == nil then
        return
    end
    CommonHelper.GameFlowLog("shop_goods_misc_refresh_click");
    local refreshItemID = self.product_list_data.refreshItemID
    if refreshItemID ~= nil and refreshItemID ~= 0 then
        local item_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(refreshItemID)
        if self.product_list_data.refreshItemNum > item_num then
            local item_cfg_item = Configuration.item_config[refreshItemID]
            CommonHelper.ShowTips(string.format(i18NStr.SHOP_BUY_ITEM_LACK, item_cfg_item.name))
            return
        end
    end

    UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.SHOP_REFRESH_TIPS, function()
        self.shopModel:refreshSundry()
    end)
end

function M:RefreshStampInfo()
    GameModules.ModelMgr:GetModel(EModelType.Bagpack):ReqItemData(EnumDefine.ItemID.Stamp);
end

--初始化sub tag new tag
function M:RefreshRootTabAndInitSubNewTag(tab_cfg_item,tab_idx)
    if tab_cfg_item then
        if tab_cfg_item.sub_tabs then
            for k,sub_cfg_item in pairs(tab_cfg_item.sub_tabs or {}) do
                if sub_cfg_item.redpoint then
                    local show = CommonHelper.GetLocalNewTagShow(sub_cfg_item.local_key,sub_cfg_item.local_val)
                    self.sub_tab_comp.elemsBinders[k].newTag:SetActive(show)
                else
                    self.sub_tab_comp.elemsBinders[k].newTag:SetActive(false)
                end
            end
        else
            if tab_cfg_item.redpoint then
                if self.tab_comp.elemsBinders[tab_idx].newTag.activeSelf then
                    CommonHelper.SetLocalNewTagState(tab_cfg_item.local_key,tab_cfg_item.local_val)
                end
                self.tab_comp.elemsBinders[tab_idx].newTag:SetActive(false)
            end
        end
    end   
end

--刷新root tab 红点
function M:InitRootTabNewTag()
    for k,tab_cfg in pairs(shop_tab_config or {}) do
        local go = self.uiElemsBinder.tab_list[k]
        local ele = CommonHelper.GetUIElemBinder(go)
        if tab_cfg.sub_tabs then
            local show = false
            for _,v in pairs(tab_cfg.sub_tabs or {}) do
                if v.redpoint then
                    local flag = CommonHelper.GetLocalNewTagShow(v.local_key,v.local_val)
                    if flag then
                        show = true
                        break
                    end
                end
            end
            ele.newTag:SetActive(show)
        else
            if tab_cfg.redpoint then
                local show = CommonHelper.GetLocalNewTagShow(tab_cfg.local_key,tab_cfg.local_val)
                ele.newTag:SetActive(show)
            end
        end
    end
end

--刷新sub tab 红点
function M:RefreshSubNewTag(shop_tab_cfg_item,tab_idx,cur_sub_idx)

    --子tab 
    local sub_tabs = shop_tab_cfg_item.sub_tabs
    if sub_tabs then
        local uiElemsBinder = self.uiElemsBinder
        local root_show = false
        for k,sub_cfg in pairs(sub_tabs or {}) do
            local item = uiElemsBinder.sub_tab_list[k]
            local ele = CommonHelper.GetUIElemBinder(item)
            if sub_cfg.redpoint then
                if k == cur_sub_idx and ele.tagNode.activeSelf and ele.newTag.activeSelf  then
                    ele.newTag:SetActive(false)
                    CommonHelper.SetLocalNewTagState(sub_cfg.local_key,sub_cfg.local_val)
                end
            end
        end
        --判断根红点要不要显示
        local root_show = false
        for k,sub_cfg in pairs(sub_tabs) do
            if sub_cfg.redpoint then
                local flag = CommonHelper.GetLocalNewTagShow(sub_cfg.local_key,sub_cfg.local_val)
                if flag then
                    root_show = true
                    break
                end
            end
        end
       local root_ele = CommonHelper.GetUIElemBinder(uiElemsBinder.tab_list[tab_idx])
       root_ele.newTag:SetActive(root_show)
    end
end

function M:ShopEventRecord( shop_tab_cfg_item )
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop);
    shopModel.storeFirst = shop_tab_cfg_item.tab_type;
    if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.recharge then
        CommonHelper.GameFlowLog("shop_sidebar_topup_click");
    elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.exchange then
        CommonHelper.GameFlowLog("shop_sidebar_exchange_click");
    elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.giftBag then
        CommonHelper.GameFlowLog("shop_sidebar_pack_click");
    elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.sundry then
        CommonHelper.GameFlowLog("shop_sidebar_misc_click");
    elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.wefare then
        CommonHelper.GameFlowLog("shop_sidebar_bonus_click");
    elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.skin then
        CommonHelper.GameFlowLog("shop_sidebar_skin_click");
    elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.stamp then
        CommonHelper.GameFlowLog("shop_sidebar_stamp_click");      
    end

end


function M:OnTabChange(idx, pre_select_idx)

    local shop_tab_cfg_item = shop_tab_config[idx]
    self.cur_select_tab_idx = idx
    local uiElemsBinder = self.uiElemsBinder
    if pre_select_idx ~= nil and uiElemsBinder.scorll_roots[pre_select_idx] ~= nil then
        uiElemsBinder.scorll_roots[pre_select_idx]:SetActive(false)
        --箭头
    end
    self:ShopEventRecord(shop_tab_cfg_item);
    local arrowIdx = pre_select_idx
    if pre_select_idx == 7 then
        arrowIdx = 5
    end

    local arrow_content = uiElemsBinder.arrowBtns[arrowIdx]
    if arrow_content then
        arrow_content:SetActive(false)
    end

    if uiElemsBinder.scorll_roots[idx] ~= nil then
        uiElemsBinder.scorll_roots[idx]:SetActive(true)
        --箭头
    end

    arrowIdx = idx
    if idx == 7 then
        arrowIdx = 5
    end

    arrow_content = uiElemsBinder.arrowBtns[arrowIdx]
    if arrow_content then
        arrow_content:SetActive(true)
    end

    uiElemsBinder.subTabList:SetActive(not shop_tab_cfg_item.hidde_sub_tab_root)
    if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.sundry then
        uiElemsBinder.sundryRefresh:SetActive(true)
    else
        uiElemsBinder.sundryRefresh:SetActive(false)
    end

    if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.stamp then
        uiElemsBinder.stampInfo:SetActive(true)
        self.topcurrencyView:ShowOutfit(false)
        self:RefreshStampInfo()
    else
        uiElemsBinder.stampInfo:SetActive(false)
        self.topcurrencyView:ShowOutfit(true)
    end

    --初始化sub tab new tag
    self:RefreshRootTabAndInitSubNewTag(shop_tab_cfg_item,self.cur_select_tab_idx)

    if shop_tab_cfg_item.sub_tabs ~= nil then
        self.cur_select_sub_idx = 1
        self.sub_tab_comp:SetSelect(1)
      
        self.sub_tab_comp:ClearDisableItems()
        local sub_tab_len = #shop_tab_cfg_item.sub_tabs
        for i = 1, sub_tab_len do
            uiElemsBinder.sub_tab_list[i]:SetActive(true)
            self.sub_tab_comp.elemsBinders[i].tagNode:SetActive(true)
            local sub_cfg_item = shop_tab_cfg_item.sub_tabs[i]
            if sub_cfg_item.disable then
                self.sub_tab_comp:DisableItem(i)
            end
        end

        for i = sub_tab_len + 1, #uiElemsBinder.sub_tab_list do
            uiElemsBinder.sub_tab_list[i]:SetActive(false)
            self.sub_tab_comp.elemsBinders[i].tagNode:SetActive(false)
        end
        local sub_tab_names = shop_tab_cfg_item.sub_tab_names
        self.sub_tab_comp:UpdateName(sub_tab_names)
        --刷第一个sub_tag红点
        self:RefreshSubNewTag(shop_tab_cfg_item,self.cur_select_tab_idx ,self.cur_select_sub_idx)
    end

    if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.wefare then
        self.shopWelfareView:Show()
    else
        if shop_tab_cfg_item.sub_tabs ~= nil then
            local sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_idx]
            if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.giftBag then
                --子标签需要根据是否有内容隐藏
                self.shopModel:getProductList(shop_tab_cfg_item.tab_type, 0,true)
            else
                self.shopModel:getProductList(shop_tab_cfg_item.tab_type, sub_cfg_item.sub_type,true)
            end    
        else
            self.shopModel:getProductList(shop_tab_cfg_item.tab_type,0,true)
        end
    end 

end

function M:OnSubTabChange(idx, pre_select_idx)
    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    self.cur_select_sub_idx = idx
    if shop_tab_cfg_item.sub_tabs ~= nil then
        local sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_idx]
        self.shopModel:getProductList(shop_tab_cfg_item.tab_type, sub_cfg_item.sub_type,true)
        if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.exchange then
            if sub_cfg_item.sub_type == EnumDefine.storeSecond.owlCoin then
                 CommonHelper.GameFlowLog("shop_goods_coin_click");
            elseif sub_cfg_item.sub_type == EnumDefine.storeSecond.prop then
                 CommonHelper.GameFlowLog("shop_goods_item_click");
            elseif sub_cfg_item.sub_type == EnumDefine.storeSecond.equip then
                 CommonHelper.GameFlowLog("shop_goods_decoration_click");
            end
        elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.giftBag then
            if sub_cfg_item.sub_type == EnumDefine.storeSecond.weekGift then
                 CommonHelper.GameFlowLog("shop_goods_pack_weekly_click");
            elseif sub_cfg_item.sub_type == EnumDefine.storeSecond.monthGift then
                 CommonHelper.GameFlowLog("shop_goods_pack_monthly_click");
            end
        elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.stamp then
            if sub_cfg_item.sub_type == EnumDefine.storeSecond.prop then
                 CommonHelper.GameFlowLog("shop_goods_stamp_item_click");
            elseif sub_cfg_item.sub_type == EnumDefine.storeSecond.equip then
                 CommonHelper.GameFlowLog("shop_goods_stamp_decoration_click");
            end
        elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.recharge then
            if sub_cfg_item.sub_type == EnumDefine.storeSecond.fangCoupon then
                 CommonHelper.GameFlowLog("shop_goods_voucher_click");
            elseif sub_cfg_item.sub_type == EnumDefine.storeSecond.clothCoin then
                 CommonHelper.GameFlowLog("shop_goods_outfittoken_click");
            end
        end
    else
        self.shopModel:getProductList(shop_tab_cfg_item.tab_type,0,true)
    end

    self:RefreshSubNewTag(shop_tab_cfg_item,self.cur_select_tab_idx,self.cur_select_sub_idx)
end

function M:ItemClickRecord( shop_tab_cfg_item, _itemData)
     if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.exchange then
        local sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_idx]
        if sub_cfg_item ~= nil then
            if sub_cfg_item.sub_type == EnumDefine.storeSecond.owlCoin then
                CommonHelper.GameFlowLog("shop_goods_coin_item_click",_itemData.num);
            elseif sub_cfg_item.sub_type == EnumDefine.storeSecond.prop then
                CommonHelper.GameFlowLog("shop_goods_item_item_click",_itemData.itemID);
            elseif sub_cfg_item.sub_type == EnumDefine.storeSecond.equip then
                CommonHelper.GameFlowLog("shop_goods_decoration_item_click",_itemData.itemID);
            end
        end
    elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.giftBag then
        local sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_idx]
        if sub_cfg_item ~= nil then
            if sub_cfg_item.sub_type == EnumDefine.storeSecond.weekGift then
                CommonHelper.GameFlowLog("shop_goods_pack_weekly_item_click",_itemData.itemID);
            elseif sub_cfg_item.sub_type == EnumDefine.storeSecond.monthGift then
                CommonHelper.GameFlowLog("shop_goods_pack_monthly_item_click",_itemData.itemID);
            end
        end
    elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.stamp then
        local sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_idx]
        if sub_cfg_item ~= nil then
            if sub_cfg_item.sub_type == EnumDefine.storeSecond.prop then
                CommonHelper.GameFlowLog("shop_goods_stamp_item_item_click",_itemData.itemID);
            elseif sub_cfg_item.sub_type == EnumDefine.storeSecond.equip then
                CommonHelper.GameFlowLog("shop_goods_stamp_decoration_item_click",_itemData.itemID);
            end
        end
    elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.sundry then
        CommonHelper.GameFlowLog("shop_goods_misc_item_click",_itemData.itemID);
    elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.skin then
        CommonHelper.GameFlowLog("shop_goods_skin_item_click",_itemData.itemID);
    elseif shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.recharge then
        local sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_idx]
        if sub_cfg_item ~= nil then
            if sub_cfg_item.sub_type == EnumDefine.storeSecond.fangCoupon then
                CommonHelper.GameFlowLog("shop_goods_voucher_item_click",_itemData.num);
            elseif sub_cfg_item.sub_type == EnumDefine.storeSecond.clothCoin then
                CommonHelper.GameFlowLog("shop_goods_outfittoken_item_click",_itemData.num);
            end
        end
    end
end


function M:OnClickShopItem(go, item_info, k)
    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    local currencyID = item_info.data[k].currencyID
    local _itemData = item_info.data[k];
    self:ItemClickRecord(shop_tab_cfg_item,_itemData);
    if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.recharge and (currencyID == 0 or currencyID == nil) then
        --直接拉起支付
        if CommonHelper.IsOtherPay() then
            if AppInfo.Channel == ChannelName.steam then
                GameModules.ModelMgr:GetModel(EModelType.Pay):createPaymentOrderByItemData(item_info.data[k], SteamManager.Instance:GetSteamUserId(), item_info.data[k].productSKU)
            else
                UIHelper.ShowView(UIViewDef.PcPay,item_info.data[k])
            end
            return
        else
            GameModules.ModelMgr:GetModel(EModelType.Pay):IAPPay(item_info.data[k].productSKU,nil,item_info.data[k])
        end
        return
    end
    
    --充值标签下的兑换
    if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.recharge then
        UIHelper.ShowView(UIViewDef.ShopExchange, item_info.data[k], shop_tab_cfg_item.tab_type)
        return
    end

    if item_info.data[k].itemID == EnumDefine.VirtualItemID.Coin and shop_tab_cfg_item.tab_type ~= EnumDefine.storeFirst.stamp then
        --猫头鹰币直接弹框提示
        -- local title_str = string.format(i18NStr.SHOP_EXCHANGE_COIN_TITLE, item_info.data[k].currencyNum, item_info.data[k].num)
        -- CommonHelper.ShowConfirm(title_str, function()
        --     if item_info.data[k].currencyNum > GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetTicketNum() then
        --         CommonHelper.ShowTips(i18NStr.SHOP_EXCHANGE_TICKET_LACK)
        --         return
        --     end
        --     self.shopModel:buyProduct(item_info.data[k].productID, 1)
        -- end)

        UIHelper.ShowView(UIViewDef.ShopExchange, item_info.data[k], shop_tab_cfg_item.tab_type)
        return
    end

    if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.giftBag then
        local sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_idx]
        if sub_cfg_item.sub_type ~= EnumDefine.storeSecond.giftBag then
            --新增加会入背包的礼包
            UIHelper.ShowView(UIViewDef.GiftExchange, item_info.data[k], shop_tab_cfg_item.tab_type, sub_cfg_item.sub_type)
            return
        end
    end

   

    --装扮类
    local sub_cfg_item = nil   
    if shop_tab_cfg_item.sub_tabs then
        sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_idx]
    end

    if sub_cfg_item and sub_cfg_item.sub_type == EnumDefine.storeSecond.equip then
        -- local currencyID = item_info.data.currencyID
        -- local currencyNum = item_info.data.currencyNum

        -- local item_cfg_item = Configuration.item_config[item_info.data.itemID]
        -- local title_str = string.format(i18NStr.SHOP_EXCHANGE_EQUIP_TITLE, item_info.data.currencyNum, item_cfg_item.name)
        -- CommonHelper.ShowConfirm(title_str, function()
        --     local hasNum = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(currencyID)
        --     if currencyNum > hasNum then
        --         CommonHelper.ShowConfirm(i18NStr.SHOP_EXCHANGE_TICKET_LACK_AND_BUY, function()
        --             UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.recharge)
        --         end)
        --         return
        --     end
        --     self.shopModel:buyProduct(item_info.data.productID, 1)
        -- end)
        UIHelper.ShowView(UIViewDef.DrawExchange, item_info.data[k], true)
        return
    end

    if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.stamp then
        local id = item_info.data[k].itemID;
        local item_cfg_item = Configuration.item_config[id];
        if item_cfg_item then
            if item_cfg_item.type == EnumDefine.ItemType.RiichiStick 
                or item_cfg_item.type == EnumDefine.ItemType.CardBack
                or item_cfg_item.type == EnumDefine.ItemType.Tablecloth 
                or item_cfg_item.type == EnumDefine.ItemType.SpecialEffect 
                or item_cfg_item.type == EnumDefine.ItemType.SceneEffect 
                or item_cfg_item.type == EnumDefine.ItemType.HallBg
                or item_cfg_item.type == EnumDefine.ItemType.AvatarFrame then 
                UIHelper.ShowView(UIViewDef.DrawExchange, item_info.data[k], true)
                return
            end
        end
    end
    UIHelper.ShowView(UIViewDef.ShopExchange, item_info.data[k], shop_tab_cfg_item.tab_type)
end

function M:OnClickPlayPreview(go,item_info,k)
    local data = item_info.data[k]
    local id = data.itemID
    CommonHelper.ShowEquiPreview(id,data)
end

function M:OnClickSkinPrice(go, item_info)
    --TODO:判断是否拥有， 已经拥有则不购买
    if item_info.data.isExchangeLimit then
        return
    end

    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    self:ItemClickRecord(shop_tab_cfg_item,item_info.data);
    local currencyID = item_info.data.currencyID
    local currencyNum = item_info.data.currencyNum
    if currencyID == EnumDefine.VirtualItemID.Coin or currencyID == EnumDefine.VirtualItemID.Ticket or currencyID == EnumDefine.VirtualItemID.OutfitTokens then
        -- local skin_cfg_item = Configuration.role_skin_config[item_info.data.itemID]
        -- local role_name = i18NStr["role_name_" .. skin_cfg_item.role_id]
        -- local skin_name = i18NStr["skin_name_" .. item_info.data.itemID]
        -- local item_name = string.format("%s%s", role_name, skin_name)
        -- local title_str = string.format(i18NStr.SHOP_EXCHANGE_SKIN_TITLE, currencyNum, item_name)
        -- local activityModel =  GameModules.ModelMgr:GetModel(EModelType.Activity) 
        -- if activityModel:GetHedgeActivity() then
        --新的皮肤购买弹窗
        UIHelper.ShowView(UIViewDef.ActivityBuySkin,item_info.data)
        --     return
        -- end
        -- CommonHelper.ShowConfirm(title_str, function()
        --     local hasNum = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(currencyID)
        --     if currencyNum > hasNum then
        --         CommonHelper.ShowConfirm(i18NStr.SHOP_EXCHANGE_TICKET_LACK_AND_BUY, function()
        --             UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.recharge)
        --         end)
        --         return
        --     end
        --     self.shopModel:buyProduct(item_info.data.productID, 1)
        -- end)
        return
    else

        UIHelper.ShowView(UIViewDef.ShopExchange, item_info.data, shop_tab_cfg_item.tab_type)
    end
end

function M:OnClickShopSkin(go, item_info)
    --跳转到个人中心界面
    UIHelper.HideView(UIViewDef.Role)
    local skin_cfg_item = Configuration.role_skin_config[item_info.data.itemID]
    UIHelper.ShowView(UIViewDef.RoleSkin, item_info.data.itemID,skin_cfg_item.role_id,0)
--    UIHelper.ShowView(UIViewDef.Role, skin_cfg_item.role_id, EnumDefine.RoleSubViewType.RoleSkin, item_info.data.itemID)
end

function M:OnInitShopSkin(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.lookBtn, self.OnClickShopSkin, item_info)
    UITools.AddSelfClickHandle(self, itemGo, self.OnClickSkinPrice, item_info)

    return item_info
end

function M:UpdateSkinTime(item_info)
    local elemsBinder = item_info.elemsBinder
    local data = item_info.data
    if data.leftTime > 0 then
        elemsBinder.labelIcon3:SetActive(true)
        local time_str
        if data.leftTime > 24 * 3600 then
            --显示天数
            local day = math.floor(data.leftTime / (24 * 3600))
            time_str = string.format(i18NStr.COMMON_DAY, day)
        else
            --显示小时
            time_str = DateUtil.FormatTime2HMBySec(data.leftTime)
        end
        time_str = string.format("<b>%s</b>", time_str)
        elemsBinder.timeTxt.text = string.format(i18NStr.SHOP_SKIN_LIMIT_TIME, time_str)
    else
        elemsBinder.labelIcon3:SetActive(false)
    end

    if data.labelType == EnumDefine.productLabel.hot then
        elemsBinder.labelIcon2:SetActive(true)
    else
        elemsBinder.labelIcon2:SetActive(false)
    end
end

function M:OnUpdateShopSkin(item_info, data, data_idx)
    local skin_cfg_item = Configuration.role_skin_config[data.itemID]
    local elemsBinder = item_info.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopSkins, "shop_skin_" .. data.itemID)
    elemsBinder.priceTxt.text = data.currencyNum
    elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
    item_info.data = data
    self:UpdateSkinTime(item_info)
    elemsBinder.nameTxt.text = i18NStr["skin_name_" .. data.itemID]
    elemsBinder.nameTxt2.text = i18NStr["role_name_" .. skin_cfg_item.role_id]
    elemsBinder.mask:SetActive(data.isExchangeLimit)
    elemsBinder.lookBtn:SetActive(not data.isExchangeLimit)
end

function M:OnInitShopItem(item_info, idx)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickShopItem, item_info)
end

function M:OnUpdateShopItem(item_info, data, data_idx, tab_idx)
    local elemsBinder = item_info.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    local item_cfg_item = Configuration.item_config[data.itemID]
    local item_type = item_cfg_item.type
    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    local is_outfit_exchange = false
    if data.itemID == EnumDefine.VirtualItemID.OutfitTokens and (data.productSKU == "" or data.productSKU == nil) then
        is_outfit_exchange = true
    end
    
    if data.itemID == EnumDefine.VirtualItemID.Ticket or data.itemID == EnumDefine.VirtualItemID.OutfitTokens then
        elemsBinder.avatarFrame:SetActive(false)
        elemsBinder.icon.gameObject:SetActive(true)
        elemsBinder.skillFrame.gameObject:SetActive(false)
        elemsBinder.nameTxt.text = string.format("%s %s", data.num, item_cfg_item.name)
        --costIcon
        --服饰券，可以通过兑换获取
        if data.itemID == EnumDefine.VirtualItemID.OutfitTokens and data.currencyID == EnumDefine.VirtualItemID.Ticket then
            elemsBinder.costIcon.gameObject:SetActive(true)
            elemsBinder.costName.gameObject:SetActive(false)
            elemsBinder.costIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
            elemsBinder.priceTxt.text = data.currencyNum
        else
            elemsBinder.costIcon.gameObject:SetActive(false)
            elemsBinder.costName.gameObject:SetActive(true)
             --通过IAP 读取价格
            local product = self.payModel:GetProductWithID(data.productSKU)
            if product ~= nil and CommonHelper.IsOtherPay() == false then
                elemsBinder.costName.text = product.metadata.isoCurrencyCode
                --elemsBinder.priceTxt.text = product.metadata.localizedPriceString
                elemsBinder.priceTxt.text = LuaUtil.NumToStr(product.metadata.localizedPrice)
            else
                -- log("product is nil %s", data.productSKU)
                --local price = self:GetConfigPrice(data.productID)
                local currency, price = self.payModel:GetCurCurrency(data.productSKU)
                elemsBinder.costName.text = currency
                if currency == EnumDefine.PayCurrency.USD then
                    elemsBinder.priceTxt.text = string.format("%.2f", price)
                else
                    elemsBinder.priceTxt.text = math.floor(price)
                end
            end
        end
       
        local icon_name
        if data.itemID == EnumDefine.VirtualItemID.OutfitTokens then
            icon_name = UIHelper.GetOutfitIcon(data.num)
        else
            icon_name = UIHelper.GetTickIcon(data.num)
        end
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopItems, icon_name)
        elemsBinder.icon.transform.anchoredPosition = cache_vec2:Set(0, 28, 0)
        --限时
        if data.leftTime ~= nil and data.leftTime > 0 then
            elemsBinder.timeLimitNode:SetActive(true)
            local timeLimitBinder = CommonHelper.GetUIElemBinder(elemsBinder.timeLimitNode)
            if data.itemID == EnumDefine.VirtualItemID.OutfitTokens then
                timeLimitBinder.timeLimitName.text = i18NStr.SHOP_OUTFIT_TIMELIMIT
            else
                timeLimitBinder.timeLimitName.text = i18NStr.SHOP_TICKET_TIMELIMIT
            end
            
            local time_str
            if data.leftTime > 24 * 3600 then
                --显示天数
                local day = math.floor(data.leftTime / (24 * 3600))
                time_str = string.format(i18NStr.COMMON_DAY, day)
            else
                --显示小时
                time_str = DateUtil.FormatTime2HMBySec(data.leftTime)
            end
            timeLimitBinder.timeLimitTxt.text = time_str
        else
            elemsBinder.timeLimitNode:SetActive(false)
        end
        --折扣
        if data.discount ~= nil and data.discount > 0 then
            elemsBinder.addNode:SetActive(true)
            local addNodeBinder = CommonHelper.GetUIElemBinder(elemsBinder.addNode)
            LocalizationUtil.UpdateUILanguage(addNodeBinder, self.uiResLoaderCmptCache)
            --discountBinder.discount_num.text = data.discount
        else
            elemsBinder.addNode:SetActive(false)
        end
    elseif data.itemID == EnumDefine.VirtualItemID.Coin then
        elemsBinder.avatarFrame:SetActive(false)
        elemsBinder.icon.gameObject:SetActive(true)
        elemsBinder.skillFrame.gameObject:SetActive(false)
        elemsBinder.nameTxt.text = string.format("%s %s", data.num, item_cfg_item.name)
        elemsBinder.priceTxt.text = data.currencyNum
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopItems, UIHelper.GetCoinIcon(data.num))
        elemsBinder.icon.transform.anchoredPosition = cache_vec2:Set(0, 40, 0)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Shop, "shop_frame_quan")
        elemsBinder.costIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
    else
        
        elemsBinder.nameTxt.text = item_cfg_item.name
        elemsBinder.priceTxt.text = data.currencyNum
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "shop_frame_goods")
        if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.giftBag then
            if data.productPrice ~= nil and data.productPrice ~= 0 then
                --RMB购买价格
                elemsBinder.costNode:SetActive(false)
                elemsBinder.costNode2:SetActive(true)
                --通过iap获取
                local product = self.payModel:GetProductWithID(data.productSKU)
                if product ~= nil and CommonHelper.IsOtherPay() == false then
                    elemsBinder.costName2.text = product.metadata.isoCurrencyCode
                    --elemsBinder.priceTxt.text = product.metadata.localizedPriceString
                    elemsBinder.priceTxt.text = LuaUtil.NumToStr(product.metadata.localizedPrice)
                else
                    -- log("product is nil %s", data.productSKU)
                    --local price = self:GetConfigPrice(data.productID)
                    local currency, price = self.payModel:GetCurCurrency(data.productSKU)
                    elemsBinder.costName2.text = currency
                    if currency == EnumDefine.PayCurrency.USD then
                        elemsBinder.priceTxt.text = string.format("%.2f", price)
                    else
                        elemsBinder.priceTxt.text = math.floor(price)
                    end
                end
                --elemsBinder.priceTxt.text = string.format("%.2f", data.productPrice)
                --elemsBinder.costName2.text = "USD"
            else
                elemsBinder.costNode:SetActive(true)
                elemsBinder.costNode2:SetActive(false)
                elemsBinder.costIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
            end
            --限时
            if data.leftTime ~= nil and data.leftTime > 0 then
                elemsBinder.timeLimitNode:SetActive(true)
                local timeLimitBinder = CommonHelper.GetUIElemBinder(elemsBinder.timeLimitNode)
                timeLimitBinder.timeLimitName.text = i18NStr.SHOP_GIFTPACK_TIMELIMIT
                local time_str
                if data.leftTime > 24 * 3600 then
                    --显示天数
                    local day = math.floor(data.leftTime / (24 * 3600))
                    time_str = string.format(i18NStr.COMMON_DAY, day)
                else
                    --显示小时
                    time_str = DateUtil.FormatTime2HMBySec(data.leftTime)
                end
                timeLimitBinder.timeLimitTxt.text = time_str
            else
                elemsBinder.timeLimitNode:SetActive(false)
            end
            --折扣
            if data.discount ~= nil and data.discount > 0 then
                elemsBinder.discountNode:SetActive(true)
                local discountBinder = CommonHelper.GetUIElemBinder(elemsBinder.discountNode)
                discountBinder.discount_num.text = data.discount
            else
                elemsBinder.discountNode:SetActive(false)
            end
        else
            elemsBinder.costIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
        end
        
        if item_cfg_item.type == EnumDefine.ItemType.SpecialEffect or item_cfg_item.type == EnumDefine.ItemType.Tablecloth then
            --特殊处理
            elemsBinder.icon.gameObject:SetActive(false)
            elemsBinder.skillFrame.gameObject:SetActive(true)
            elemsBinder.avatarFrame:SetActive(false)
            elemsBinder.skillIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg_item.icon)
        elseif item_cfg_item.type == EnumDefine.ItemType.AvatarFrame then
            elemsBinder.avatarFrame:SetActive(true)
            elemsBinder.icon.gameObject:SetActive(false)
            elemsBinder.skillFrame.gameObject:SetActive(false)
            if elemsBinder.avatarFrame ~= nil then
                local frame_id = data.itemID
                CommonHelper.SetAvatarFrame(frame_id,elemsBinder.avatarFrame.transform)
            end
        else
            elemsBinder.icon.gameObject:SetActive(true)
            elemsBinder.skillFrame.gameObject:SetActive(false)
            elemsBinder.avatarFrame:SetActive(false)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg_item.icon)
            elemsBinder.icon.transform.anchoredPosition = cache_vec2:Set(0, 42, 0)
        end

    end
    elemsBinder.icon:SetNativeSize()
    for _, label_go in ipairs(elemsBinder.lable_icons) do
        label_go:SetActive(data.labelType == _)
    end
    if elemsBinder.soldOut ~= nil then
        elemsBinder.soldOut:SetActive(data.isExchangeLimit)
    end

    --是否需要预览按钮
    local preview_type = CommonHelper.CheckPreviewType(item_type)
    elemsBinder.playBtn:SetActive(preview_type == 1)
    elemsBinder.previewBtn:SetActive(preview_type == 2)
    --是否有品质底图
    CommonHelper.SetQualitySprite(elemsBinder.quality,item_cfg_item,self.uiResLoaderCmptCache)

    --是否是锁定商品
    local is_lock = item_cfg_item.is_lock == 1 
    if elemsBinder.locked then
        elemsBinder.locked:SetActive(is_lock)
    end

    if CommonHelper.IsEquip(item_type) then
        if elemsBinder.skinOwn ~= nil then
            elemsBinder.skinOwn:SetActive(true)
        end
        if elemsBinder.otherLimit ~= nil then
            elemsBinder.otherLimit:SetActive(false)
        end
    else
        if elemsBinder.skinOwn ~= nil then
            elemsBinder.skinOwn:SetActive(false)
        end
        if elemsBinder.otherLimit ~= nil then
            elemsBinder.otherLimit:SetActive(true)
        end
    end
end

function M:OnCenterOn(item_info, idx, pre_item_info)
    if pre_item_info ~= nil then
        pre_item_info.elemsBinder.offset.localPosition = cache_vec3:Set(0, 0, 0)
    end
    if item_info ~= nil then
        item_info.elemsBinder.offset.localPosition = cache_vec3:Set(0, 18, 0)
    end
    --后一个
    local back_item_info = self.skin_list_view:GetItemInfoByDataIdx(idx + 1)
    if back_item_info ~= nil then
        back_item_info.elemsBinder.offset.localPosition = cache_vec3:Set(0, -12, 0)
    end
    --前一个
    if idx > 1 then
        local foward_item_info = self.skin_list_view:GetItemInfoByDataIdx(idx - 1)
        if foward_item_info ~= nil then
            foward_item_info.elemsBinder.offset.localPosition = cache_vec3:Set(0, 0, 0)
        end
    end

    self:UpdateArrowShow(self.cur_select_tab_idx,idx)
end

--[[
    根据iap返回的信息填充商品价格
]]
function M:UpdateIAPProduct()
    if not self.payModel:IsIAPInit() then
        return
    end
    if self.cur_select_tab_idx ~= EnumDefine.storeFirst.recharge then
        return
    end
    local truely_idx = math.min(self.cur_select_tab_idx,5)
    self.list_views[truely_idx]:UpdateListData( self:ParsePageDatas(self.product_list_data))
    self.list_views[truely_idx]:SmoothScrollTo(1)
end

function M:UpdateRefreshShop(data)
    local refreshElemsBinder = self.refreshElemsBinder
    refreshElemsBinder.refreshTime.text = DateUtil.FormatTime2MSBySec(data.leftTime)
    refreshElemsBinder.refreshNum.text = data.leftFreeTimes
    if data.leftFreeTimes ~= 0 then
        refreshElemsBinder.refreshBtnName.transform.anchoredPosition = cache_vec2:Set(-20, 0)
        refreshElemsBinder.refreshCost.gameObject:SetActive(false)
        refreshElemsBinder.refreshCostIcon.gameObject:SetActive(false)
        refreshElemsBinder.refreshBtn:SetState(EnumDefine.ButtonState.Normal)
    elseif data.refreshItemID == 0 then
        --付费刷新次数为0
        refreshElemsBinder.refreshBtnName.transform.anchoredPosition = cache_vec2:Set(-20, 0)
        refreshElemsBinder.refreshBtn:SetState(EnumDefine.ButtonState.Gray)
        refreshElemsBinder.refreshCost.gameObject:SetActive(false)
        refreshElemsBinder.refreshCostIcon.gameObject:SetActive(false)
    else
        refreshElemsBinder.refreshBtnName.transform.anchoredPosition = cache_vec2:Set(-75, 0)
        refreshElemsBinder.refreshCost.gameObject:SetActive(true)
        refreshElemsBinder.refreshCostIcon.gameObject:SetActive(true)
        refreshElemsBinder.refreshCost.text = string.format("x%s", data.refreshItemNum)
        refreshElemsBinder.refreshCostIcon.sprite = UIHelper.LoadCostIcon(data.refreshItemID, self.uiResLoaderCmptCache)
        local cur_item_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(data.refreshItemID)
        if cur_item_num < data.refreshItemNum then
            refreshElemsBinder.refreshBtn:SetState(EnumDefine.ButtonState.Gray)
        else
            refreshElemsBinder.refreshBtn:SetState(EnumDefine.ButtonState.Normal)
        end
    end
end

--刷新tip
function M:RefreshTip(data)

    local uiElemsBinder = self.uiElemsBinder
    local aim_type =  EnumDefine.storeFirst.recharge
    local show_double_tip = data.firstLabel ==  aim_type and self.cur_select_tab_idx == aim_type and data.isShowDouble == true
    local show_double_post = (data.isShowDouble == true)
    -- uiElemsBinder.doubleTip.gameObject:SetActive(show_double_tip)
    -- uiElemsBinder.firstBtn:SetActive(show_double_post)
end

function M:OnSecondTimer( ... )
    if self.product_list_data == nil then
        return
    end
    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    local tab_type = shop_tab_cfg_item.tab_type;
        
    if EnumDefine.storeFirst.stamp ~= tab_type then
        return
    end
    if self.product_list_data.leftTime <= 0 then
        self.timerTable:Append(function ( ... )
            local _shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
            local _tab_type = _shop_tab_cfg_item.tab_type;
            if _tab_type ~= EnumDefine.storeFirst.stamp then
                return;
            end
            self:OnRefresh(5);
        end, 3, 1, nil)
        return
    end
    self.product_list_data.leftTime = self.product_list_data.leftTime - 1;
    if self.product_list_data.leftTime < 0 then
        self.product_list_data.leftTime = 0
    end
     self.uiElemsBinder.stampRefreshTime.text =  DateUtil.FormatTime2MSBySec(self.product_list_data.leftTime);
end

function M:OnMinuteTimer()
    if self.product_list_data == nil then
        return
    end
    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    local tab_type = shop_tab_cfg_item.tab_type
    if EnumDefine.storeFirst.skin == tab_type then
        if self.skin_product_list ~= nil then
            for _, data in ipairs(self.skin_product_list) do
                data.leftTime = data.leftTime - 60
                if data.leftTime < 0 then
                    data.leftTime = 0
                end
                local item_info = self.skin_list_view:GetItemInfoByDataIdx(_)
                if item_info ~= nil then
                    self:UpdateSkinTime(item_info)
                end
            end
        end
        
    end
    if EnumDefine.storeFirst.sundry ~= tab_type then
        return
    end

    if self.product_list_data.leftTime <= 0 then
        return
    end
    self.product_list_data.leftTime = self.product_list_data.leftTime - 1
    if self.product_list_data.leftTime < 0 then
        self.product_list_data.leftTime = 0
    end
    self.refreshElemsBinder.refreshTime.text = DateUtil.FormatTime2MSBySec(self.product_list_data.leftTime)
end

function M:OnGetProductList(data, req_data)
    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    log("the product list is %s",TableUtil.ToString(data))
    if req_data.firstLabel == EnumDefine.storeFirst.giftBag and req_data.secondLabel == 0 then
        --过滤掉productlist
        local second_lable_2_product_list = {}
        for _, p in ipairs(data.productList) do
            local product_list = second_lable_2_product_list[p.secondLabel]
            if product_list == nil then
                product_list = {}
                second_lable_2_product_list[p.secondLabel] = product_list
            end
            table.insert(product_list, p)
        end
        local activity_gift_product_list = second_lable_2_product_list[EnumDefine.storeSecond.activityGift]
        if activity_gift_product_list == nil or #activity_gift_product_list <= 0 then
            --隐藏活动礼包
            self.sub_tab_comp:SetActive(1, false)
            self.sub_tab_comp.elemsBinders[1].tagNode:SetActive(false)
            if self.cur_select_sub_idx == 1 then
                --跳转到选择第二个
                self.cur_select_sub_idx = 2
                self.sub_tab_comp:SetSelect(2)
                --刷sub tag红点
                local cfg = shop_tab_config[self.cur_select_tab_idx]
                self:RefreshSubNewTag(cfg,self.cur_select_tab_idx,self.cur_select_sub_idx)
                data.productList = second_lable_2_product_list[EnumDefine.storeSecond.weekGift] or {}
            end
        else
            if self.cur_select_sub_idx == 1 then
                data.productList = second_lable_2_product_list[EnumDefine.storeSecond.activityGift] or {}
            end
        end
    end

    self.product_list_data = data
    
    if data.firstLabel == shop_tab_cfg_item.tab_type then
        if data.firstLabel == EnumDefine.storeFirst.sundry or data.firstLabel == EnumDefine.storeFirst.stamp then
            local truely_idx = math.min(self.cur_select_tab_idx,5)
            self.list_views[truely_idx]:UpdateListData(self:ParsePageDatas(data))
            self.list_views[truely_idx]:SmoothScrollTo(1)
            self:UpdateArrowShow(truely_idx,nil)

        elseif data.firstLabel == EnumDefine.storeFirst.skin then
            
            --新增排序规则
            table.sort(data.productList,function(a,b)
                local limit_a =  a.isExchangeLimit
                local limit_b =  b.isExchangeLimit

                if limit_a == true and limit_b == false then
                    return false
                elseif limit_a == false and limit_b == true then
                    return true
                else
                    local currency_a = a.currencyNum
                    local currency_b = b.currencyNum
                    if currency_a > currency_b then
                        return false
                    elseif currency_a < currency_b then
                        return true
                    else
                        return a.itemID < b.itemID
                    end
                end
            end)
            self.skin_product_list = data.productList
            self.skin_list_view:UpdateListData(data.productList)
            local data_len = #data.productList
            if data_len >= 2 then
                self.skin_list_view:SmoothScrollTo(2)
            end
            self.uiElemsBinder.arrowLeft:SetActive(data_len > 3)
            self.uiElemsBinder.arrowRight:SetActive(data_len > 3)
            self.uiElemsBinder.skinEmptyNode:SetActive(#data.productList <= 0)
        else
            if data.secondLabel == nil or data.secondLabel == shop_tab_cfg_item.sub_tabs[self.cur_select_sub_idx].sub_type then
                local truely_idx = math.min(self.cur_select_tab_idx,5)
                self.list_views[truely_idx]:UpdateListData(self:ParsePageDatas(data))
                self.list_views[truely_idx]:SmoothScrollTo(1)
                self:UpdateArrowShow(truely_idx,nil)
            elseif data.secondLabel == 0 then
                local truely_idx = math.min(self.cur_select_tab_idx,5)
                self.list_views[truely_idx]:UpdateListData(self:ParsePageDatas(data))
                self.list_views[truely_idx]:SmoothScrollTo(1)
                self:UpdateArrowShow(truely_idx,nil)
            end
        end
    end

    if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.sundry then
        self:UpdateRefreshShop(data)
    end

    --刷新new_tag
    -- for _, cfg_item in ipairs(shop_tab_config) do
    --     if cfg_item.tab_type == EnumDefine.storeFirst.skin then
    --         self.tab_comp.elemsBinders[_].newTag:SetActive(data.storeActivity == 1 or data.storeActivity == 2)
    --         break
    --     end
    -- end

    --log
  
    self.uiElemsBinder.tab_list[EnumDefine.storeFirst.skin]:SetActive(data.isExistSkin)

    self:RefreshTip(data)
    local list = {}

    table.insert(list,{img = poster_sprite[3], type = 3 })
    if data.storeActivity ~= 0 then
        table.insert(list,{img = poster_sprite[2], type = 2})
    end

    if data.isShowDouble  then
        table.insert(list, {img = poster_sprite[1], type = 1 })
    end
    
    if data.isFirstBag then
        table.insert(list,{img = poster_sprite[4], type = 4})
    end
    
    if self.posterTimer == nil and #list > 0 then
        local uiElemsBinder = self.uiElemsBinder
        local spname = list[1].img
        local sprite = LocalizationUtil.GetLanSprite(spname, EnumDefine.AtlasName.Shop, self.uiResLoaderCmptCache)
        uiElemsBinder.posterImg.sprite = sprite
        uiElemsBinder.firstBtn:SetActive(true)
    end
    self.roll_poster_list = list
    self:CreatePosterTimer()
end

local pc_filter_product_dic = {
    ["com.riichicity.happywoods_1000101"] = true,
    ["com.riichicity.happywoods_1000108"] = true,
    ["com.riichicity.happywoods_1002601"] = true,
}

--转成页数据，4个为一组
function M:ParsePageDatas(data)
    --其他渠道支付的隐藏0.99USD的商品
    local is_recharge_tab = data and data.firstLabel == EnumDefine.storeFirst.recharge and (data.secondLabel == EnumDefine.storeSecond.fangCoupon or data.secondLabel == EnumDefine.storeSecond.clothCoin)
    if is_recharge_tab and CommonHelper.IsOtherPay() and AppInfo.Channel ~= "steam" then
        --去掉第一个0.99美元的商品
        for i = #data.productList, 1, -1 do
            if pc_filter_product_dic[data.productList[i].productSKU] then
                table.remove(data.productList, i)
            end
        end
    end

    --新增排序规则
    if data == nil then
        return {}
    end
    
    if data.firstLabel ~= EnumDefine.storeFirst.recharge then
        local normal = {}
        local out = {}
        for k,v in pairs(data.productList) do
            
            if v.isExchangeLimit  then
                table.insert(out,v)
            else
                table.insert(normal,v)
            end
        end
        table.sort(out,function(a,b)
            return a.itemID < b.itemID
        end)
        for k,v in pairs(out) do
            table.insert(normal,v)
        end
        data.productList = normal
    end

    local page_datas = {}
    local num = 0
    local idx = 1
    for k ,v in ipairs(data.productList) do
     
        if num >= 4 then
            idx = idx + 1
            num = 0
        end

        if page_datas[idx] == nil then
            page_datas[idx] = {}
        end
        num = num + 1
        table.insert(page_datas[idx],v)
    end

    return page_datas
end

function M:OnRefreshSundry(data)
    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    if EnumDefine.storeFirst.sundry == shop_tab_cfg_item.tab_type then
        local truely_idx = math.min(self.cur_select_tab_idx,5)
        self.list_views[truely_idx]:UpdateListData(self:ParsePageDatas(data))
        self.list_views[truely_idx]:SmoothScrollTo(1)
    end
    self:UpdateRefreshShop(data)
    self.product_list_data = data
    self:RefreshTip(data)
end

function M:OnBuyProduct(data, req_data)
    --是否购买皮肤
    local skin_product = nil
    if self.skin_product_list ~= nil then
        for _, product in ipairs(self.skin_product_list) do
            if product.productID == req_data.productID then
                skin_product = product
                break
            end
        end
    end
    if skin_product ~= nil then
        CommonHelper.ShowReward({[1] = {category = EnumDefine.Category.Skin, itemID = skin_product.itemID, num = 1}})
    else
        if data ~= nil and #data > 0 then
            CommonHelper.ShowReward(data)
        end
    end
   
    --GameModules.ModelMgr:GetModel(EModelType.Bagpack):ReqCurrency()
    --如果是有购买限制的需要刷新下界面
    local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
    if shop_tab_cfg_item.sub_tabs ~= nil then
        local sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_idx]
        self.shopModel:getProductList(shop_tab_cfg_item.tab_type, sub_cfg_item.sub_type)
    else
        self.shopModel:getProductList(shop_tab_cfg_item.tab_type)
    end
    --如果是购买的皮肤 直接装扮上
    -- if self.skin_product_list ~= nil then
    --     for _, product in ipairs(self.skin_product_list) do
    --         if product.productID == req_data.productID then
    --             local shin_cfg_item = Configuration.role_skin_config[product.itemID]
    --             local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    --             playerModel:updateRoleInfo(shin_cfg_item.role_id, product.itemID)
    --             --更新下皮肤列表信息(角色界面)
    --             --playerModel:getSkinInfo(shin_cfg_item.role_id)
    --             break
    --         end
    --     end
    -- end

    --装扮类之间装扮上
    if self.product_list_data ~= nil and self.product_list_data.productList ~= nil then
        for _, product in ipairs(self.product_list_data.productList) do
            if product.productID == req_data.productID and product.secondLabel == EnumDefine.storeSecond.equip then
                local item_cfg_item = Configuration.item_config[product.itemID]
                if item_cfg_item ~= nil then

                end
                if item_cfg_item.type == EnumDefine.ItemType.AvatarFrame then
                   local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
                   playerModel:equipAvatarFrame(product.itemID)
                else
                    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
                    bagpackModel:equipItem(product.itemID)
                end
                break
            end
        end
    end
    if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.stamp then
        self:RefreshStampInfo()
    end
end

function M:OnPayCallback()
     --刷新下双倍信息
     self.shopModel:getProductList(EnumDefine.storeFirst.recharge, EnumDefine.storeSecond.fangCoupon)
     --刷新礼包信息
     local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
     if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.giftBag and shop_tab_cfg_item.sub_tabs ~= nil then
         local sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_idx]
         self.shopModel:getProductList(shop_tab_cfg_item.tab_type, sub_cfg_item.sub_type)
     end
end

function M:OnIAPInitResult(result)

    if result then
        self:UpdateIAPProduct()
    end
end

function M:OnUserItemList( ... )
    local item_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.ItemID.Stamp);
    self.uiElemsBinder.stampCount.text = item_num;
    if self.product_list_data ~= nil then
        self.uiElemsBinder.stampRefreshTime.text =  DateUtil.FormatTime2MSBySec(self.product_list_data.leftTime);
    end
end

function M:OnPcPaySuccess(data)
    if CommonHelper.IsOtherPay() then
        --如果pcpay打开则关闭它
        self.shopModel:getProductList(EnumDefine.storeFirst.recharge, EnumDefine.storeSecond.fangCoupon)
        --刷新礼包信息
        local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
        if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.giftBag and shop_tab_cfg_item.sub_tabs ~= nil then
            local sub_cfg_item = shop_tab_cfg_item.sub_tabs[self.cur_select_sub_idx]
            self.shopModel:getProductList(shop_tab_cfg_item.tab_type, sub_cfg_item.sub_type)
        end
    end
end

function M:OnGetExchangeRate(data, req_data)
    if CommonHelper.IsOtherPay() then
        if self.cur_select_tab_idx ~= EnumDefine.storeFirst.recharge then
            return
        end
        local truely_idx = math.min(self.cur_select_tab_idx,5)
        self.list_views[truely_idx]:UpdateListData( self:ParsePageDatas(self.product_list_data))
        self.list_views[truely_idx]:SmoothScrollTo(1)
    end
end


function M:OnJumpWelfareView()

    if self.cur_select_tab_idx == EnumDefine.storeFirst.wefare then
        return  
    end
    self.tab_comp:SetSelect(EnumDefine.storeFirst.wefare)
    self:OnTabChange(EnumDefine.storeFirst.wefare,self.cur_select_tab_idx)
end

--海报切换
function M:CreatePosterTimer()
    local uiElemsBinder = self.uiElemsBinder
    if self.posterTimer == nil then
        self.posterTimer = self.posterTable:Append(function()
        --切换海报
        local total = #self.roll_poster_list
        self.poster_index = self.poster_index + 1
        if self.poster_index > total then
            self.poster_index  = 1
        end
        local spname = self.roll_poster_list[self.poster_index].img
        if spname then
            local sprite = LocalizationUtil.GetLanSprite(spname, EnumDefine.AtlasName.Shop, self.uiResLoaderCmptCache)
            uiElemsBinder.posterImg.sprite = sprite
        end
        end,4, -1, nil, true)
    end
end


function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    if self.IsShow then
        for _, list_view in ipairs(self.list_views) do
            list_view:ReloadDatas()
        end
    end
    
    local tab_names = {}
    for _, tab_cfg_item in ipairs(shop_tab_config) do
        tab_names[_] = i18NStr["SHOP_TAB_NAME_" .. tab_cfg_item.tab_type]
        if tab_cfg_item.sub_tabs ~= nil then
            local sub_tab_names = {}
            tab_cfg_item.sub_tab_names = sub_tab_names
            for _, sub_cfg_item in ipairs(tab_cfg_item.sub_tabs) do
                sub_tab_names[_] = i18NStr["SHOP_SUB_TAB_NAME_" .. sub_cfg_item.sub_type]
            end
        end
    end

    self.tab_comp:UpdateName(tab_names)
    local refreshElemsBinder = self.refreshElemsBinder
    refreshElemsBinder.refreshBtnName.text = i18NStr.SHOP_REFRESH_BTN_NAME
    refreshElemsBinder.refreshName.text = i18NStr.SHOP_REFRESH_NAME
    refreshElemsBinder.refreshTimeName.text = i18NStr.SHOP_REFRESH_TIME_NAME
    refreshElemsBinder.timeName.text = i18NStr.SHOP_REFRESH_TIME
    -- uiElemsBinder.doubleTip.text = i18NStr.RECHARGE_DOUBLE_DESC

    if self.IsShow and self.cur_select_tab_idx ~= nil then
        local shop_tab_cfg_item = shop_tab_config[self.cur_select_tab_idx]
        if shop_tab_cfg_item.tab_type == EnumDefine.storeFirst.skin then
            self.skin_list_view:ReloadDatas()
        else

            local truely_idx = math.min(self.cur_select_tab_idx,5)

            --判空
            if self.list_views[truely_idx] then
                self.list_views[truely_idx]:ReloadDatas()
            end
        end
        
        if shop_tab_cfg_item.sub_tab_names ~= nil then
            self.sub_tab_comp:UpdateName(shop_tab_cfg_item.sub_tab_names)
        end
    end

    if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        uiElemsBinder.legal1:SetActive(true)
        uiElemsBinder.legal2:SetActive(true)
    else
        uiElemsBinder.legal1:SetActive(false)
        uiElemsBinder.legal2:SetActive(false)
    end

    uiElemsBinder.empty_txt.text = i18NStr.ROLE_UNKNOW_TIPS
    uiElemsBinder.skinTipsTxt.text = i18NStr.SHOP_SKIN_BUY_TIPS

    if self.posterTimer ~= nil then
        local spname = self.roll_poster_list[self.poster_index].img
        local sprite = LocalizationUtil.GetLanSprite(spname, EnumDefine.AtlasName.Shop, self.uiResLoaderCmptCache)
        if sprite then
            uiElemsBinder.posterImg.sprite = sprite
        end 
    end
end


return M
