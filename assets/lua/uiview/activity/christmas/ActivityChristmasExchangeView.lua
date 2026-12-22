--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/11/30 16:29:38
    Comment: 兑换界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
    local mainpage_info = christmasModel:GetMainPageInfo()
    local tab_count = mainpage_info.highestFloor
    self.tab_count = tab_count
    local tab_list = {}
    for i = 1, tab_count do
        local go = UIHelper.GetChildObj(uiElemsBinder.gridList, uiElemsBinder.tab, i)
        tab_list[i] = go
    end
    UIHelper.HideLeftObj(uiElemsBinder.gridList, tab_count)
    self.tab_comp = MultiToggleComp.new(tab_list, 1, nil, self.OnTabChange, self)
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    local prefab = UIViewHelper.LoadView(UISubViewDef.ActivityChristmasBuyList.prefabName)
    if not prefab then
        logError("UIViewBase not load prefab -> %s", UISubViewDef.ActivityChristmasBuyList.prefabNam)
        return
    end

    local buyListGo = FunctionUtil.newObject(prefab, uiElemsBinder.buyListRoot)
    self.buyListView = self:CreateChildView(uiElemsBinder.buyListRoot, UISubViewDef.ActivityChristmasBuyList, buyListGo)
    self.buyListView.on_buy_click = function(product_info)
        self.christmasModel:xmasShopBuy(self.activity_data.activityId, self.cur_floor, product_info.id, 1)
        -- if self.shop_list_data[self.cur_floor].isOpen then
        --     -- if product_info.leftNum == 0 then
        --     --     CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_SHOP_SOLD_OUT)
        --     -- else
        --     --     UIHelper.ShowView(UIViewDef.ActivityShopBuy,product_info,function(num,item_id)
        --     --         self.christmasModel:xmasShopBuy(self.activity_data.activityId, self.cur_floor, product_info.id, 1)
        --     --     end)
        --     -- end
        --     self.christmasModel:xmasShopBuy(self.activity_data.activityId, self.cur_floor, product_info.id, 1)
        -- else
        --     CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_SHOP_FORBID_BUY)
        -- end
    end
end

local christmas_floor_key = "christmas_floor_key_"
function M:OnShow(activity_data)
    self.activity_data = activity_data
    local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
    self.christmasModel = christmasModel
    self.save_key = christmas_floor_key .. GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    self.cur_floor = csharp.PlayerPrefs.GetInt(self.save_key, 1)
    christmasModel:xmasShopInfo(activity_data.activityId, self.cur_floor)
    self.tab_comp:SetSelect(self.cur_floor)
    --self.timerTable = TimerTable.new()
    self.buyListView:Show({}, false, "christmas22_shop_title1", "AC_CHRISTMAS_SHOP_TAG")
    --local shop_reddot_info = self.christmasModel:GetShopReddot()
    --shop_reddot_info[self.cur_floor] = true
    self:OnTabChange(self.cur_floor)
    --self.christmasModel:SetShopUnlockReddot(self.cur_floor, false)
    self:UpdateBgImg()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn2, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.infoBtn, self.OnClickInfo)
    UITools.AddSelfButtonClick(self, uiElemsBinder.homeBtn, self.OnClickHome)

    Event.AddSelfListener(self, NetEvt.xmasShopInfo, self.OnxmasShopInfo)
    Event.AddSelfListener(self, NetEvt.xmasShopBuy, self.OnxmasShopBuy)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self, NetEvt.xmasMainPageInfo, self.OnXmasMainPageInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    --刷新下主界面信息
    self.christmasModel:xmasMainPageInfo(self.activity_data.activityId)
    self:Close()
end

function M:OnClickInfo()
    UIHelper.ShowView(UIViewDef.ActivityChristmasRule, self.activity_data, EnumDefine.xmasRuleType.Shop)
end

function M:OnClickHome()
    self:Close()
    UIHelper.HideView(UIViewDef.ActivityChristmasMain)
end

function M:UpdateReddotData(idx)
    if self.shop_list_data ~= nil then
        local shop_reddot_info = self.christmasModel:GetShopReddot()
        local isOpen = self.shop_list_data[idx].isOpen
        local is_udpate_reddot = false
        if not shop_reddot_info[idx] then
            shop_reddot_info[idx] = true
            is_udpate_reddot = true
        end
        local unlock_reddot = self.christmasModel:GetShopUnlockReddot()
        if unlock_reddot[idx] and isOpen then
            self.christmasModel:SetShopUnlockReddot(idx, false)
            is_udpate_reddot = true
        end
        if is_udpate_reddot then
            Event.Brocast(InternalEvt.update_shop_reddot)
        end
    end
end

function M:OnTabChange(idx, pre_select_idx)
    self.cur_floor = idx
    csharp.PlayerPrefs.SetInt(self.save_key, idx)
    --self.christmasModel:xmasShopInfo(self.activity_data.activityId, self.cur_floor)
    self:UpdateReddotData(idx)
    
    self:UpdateCurFloorData()
    self:UpdateRedDot()
    
end

function M:UpdateCurFloorData()
    if self.shop_list_data ~= nil then
        self.buyListView:UpdateBuyList(self.shop_list_data[self.cur_floor].products, not self.shop_list_data[self.cur_floor].isOpen)
        self.buyListView:UpdateLimitName(string.format(i18NStr.AC_CHRISTMAS_SHOP_TAG2, self.cur_floor))
    end
end

function M:UpdateRedDot()
    local shop_reddot_info = self.christmasModel:GetShopReddot()
    local mainpage_info = self.christmasModel:GetMainPageInfo()
    local shop_list_data = self.shop_list_data
    if shop_list_data == nil then
        return
    end
    local unlock_reddot = self.christmasModel:GetShopUnlockReddot()
    for i = 1, self.tab_count do
        local isOpen = false
        if shop_list_data[i] ~= nil then
            isOpen = shop_list_data[i].isOpen
        end
        local binder = self.tab_comp.elemsBinders[i]
        binder.lockTag:SetActive(not isOpen)
        --判断红点
        if isOpen and mainpage_info ~= nil then
            --mainpage_info.fukaseCoins
            if unlock_reddot[i] then
                --新解锁的，直接显示红点
                binder.reddot:SetActive(true)
            else
                local can_buy =  false
                --次商店只能深渊币购买
                for _, shop_data in ipairs(shop_list_data[i].products) do
                    if shop_data.leftNum > 0 and mainpage_info.fukaseCoins >= shop_data.payment.count then
                        can_buy = true
                        break
                    end
                end
                binder.reddot:SetActive(can_buy and not shop_reddot_info[i])
            end
        else
            binder.reddot:SetActive(false)
        end
        --binder
    end
end

function M:UpdateBgImg()
    local mainpage_info = self.christmasModel:GetMainPageInfo()
    if mainpage_info ~= nil then
        local res_name = "christmas22_img_main01"
        --通过后换成礼物房
        if mainpage_info.unTriggerStories == nil or #mainpage_info.unTriggerStories <= 0 then
            res_name = "christmas22_img_main02"
        end
        self.uiElemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityChristmas, res_name)
    end
end

function M:OnxmasShopInfo(data, req_data)
    self.shop_list_data = data
    self:UpdateReddotData(self.cur_floor)
    self:UpdateCurFloorData()
    for i = 1, self.tab_count do
        local isOpen = false
        if data[i] ~= nil then
            isOpen = data[i].isOpen
        end
        local binder = self.tab_comp.elemsBinders[i]
        binder.lockTag:SetActive(not isOpen)
    end
    self:UpdateRedDot()
end

function M:OnxmasShopBuy(data, req_data)
    for _, product_info in ipairs(self.shop_list_data[req_data.floor].products) do
        if product_info.id == req_data.id then
            CommonHelper.ShowReward({product_info.product})
            break
        end
    end
    self.christmasModel:xmasShopInfo(self.activity_data.activityId)
    --self:Close()
end

function M:OnCMDRefreshCurrency()
    local mainpage_info = self.christmasModel:GetMainPageInfo()
    local num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNumDir(EnumDefine.ItemID.FukaseCoin)
    if mainpage_info ~= nil then
        if num ~= nil then
            mainpage_info.fukaseCoins = num
            if self.shop_list_data ~= nil then
                self:OnxmasShopInfo(self.shop_list_data)
            end
        end
    end
end

function M:OnXmasMainPageInfo(data, req_data)
    if self.shop_list_data ~= nil then
        self:OnxmasShopInfo(self.shop_list_data)
    end
    self:UpdateBgImg()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    --LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    local tab_names = {}
    for i = 1, self.tab_count do
        tab_names[i] = i18NStr["AC_CHRISTMAS_SHOP_TAB_" .. i]
    end
    self.tab_comp:UpdateName(tab_names)
end

return M
