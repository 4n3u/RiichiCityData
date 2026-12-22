--[[
    商城-特别推荐界面
]]
local TimerTable      = require "Common/TimerTable"
local SimpleListView  = require "UIView.Common.SimpleListView"
local UIViewBase      = require "Modules/UIView/UIViewBase"
local ShopBanner      = require "UIView/Shop/ShopBanner"
local M               = class(UIViewBase)

local cache_vec2 = Vector2.New(0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.bannerCmp = ShopBanner.new(uiElemsBinder.bannerNode,self.uiResLoaderCmptCache,"BannerShop",1288,self)
    self.tablistView = SimpleListView.new(self.uiElemsBinder.menuContentRTran, self.uiElemsBinder.menuItemObj, self.OnInitTabItem, self.OnUpdateTabItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.isFirstShow = true
    self:RefreshVIPState();    
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftArrowObj, self.OnClickArrow, false)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightArrowObj, self.OnClickArrow, true)
    --Banner注册点击事件
    self.bannerCmp:BindClickCallBack(function (idx,banner_data)    
        RouterHelper.RouterBanner(banner_data)
    end)   
    --Banner注册翻页事件
    self.bannerCmp:BindSwipeCallBack(function (idx,banner_data)    
        self:OnSwipeCallBack(idx,banner_data)
    end)   

    Event.AddSelfListener(self, NetEvt.specialBag, self.OnSpecialBag)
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
    self.bannerCmp:Destroy()
end

--界面销毁
function M:OnDestroy()
  
end

function M:OnInitTabItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickTabItem, item_info)
end

function M:OnUpdateTabItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local banner_count = self.bannerCmp:GetBannerCount()
    local banner_idx = self.bannerCmp:GetBannerIdx()
    local isSelect = data_idx == banner_idx
    elemsBinder.select:SetActive(isSelect);
    elemsBinder.lineObj:SetActive(not isSelect and data_idx ~= banner_count)
    local colorStr = isSelect and "<color=#ffffff>%s</color>" or "<color=#376993>%s</color>"
    elemsBinder.titleTxt.text = string.format(colorStr, i18NStr[data.title])
    colorStr = isSelect and "<color=#aecde0>%s</color>" or "<color=#91b9ce>%s</color>"
    elemsBinder.subheadTxt.text = string.format(colorStr,i18NStr[data.subTitle])
end

function M:OnClickTabItem(go, item_info)
    local banner_idx = self.bannerCmp:GetBannerIdx()
    local forward = item_info.data_idx > banner_idx
    banner_idx = item_info.data_idx
    self:UpdateBannerRes(banner_idx, not forward)
    self.bannerCmp:RefreshLastChangeTime()
    self.tablistView:ReloadDatas()
end

function M:RefreshVIPState( ... )
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity);
    activityModel:specialBag();
    self.BuyMonthTxt = i18NStr.VIP_BUY;
end

function M:OnSpecialBag( ... )
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity);
    local vipData = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.VipPay);
    if vipData ~= nil then
        local serverTime = CommonHelper.GetCurrSrvTime();
        if vipData.expiredAt > 0 and serverTime < vipData.expiredAt then--已拥有
            local d,h,m = DateUtil.TimeToDMS(vipData.expiredAt);
            if d <= 0 then
                d = 1;
            end
            self.BuyMonthTxt = string.format(i18NStr.VIP_REMAIN_TIME,d);
        else
            self.BuyMonthTxt = i18NStr.VIP_BUY;
        end
    end
end

function M:RefreshShopBanner(data, is_show_double)
    local banner_list = BannerHelper.GetShopShowBanner(is_show_double,data)
    self.bannerCmp:UpdateBannerList(banner_list)
    local banner_count = self.bannerCmp:GetBannerCount()
    local banner_idx = self.bannerCmp:GetBannerIdx()
    local width = 328 * banner_count - 8.5 * (banner_count - 1)
    self.uiElemsBinder.tabListRTran.sizeDelta = Vector2(math.min(width, 1520), 96)
    self.tablistView:UpdateListData(banner_list)
end

function M:OnSwipeCallBack(banner_idx,banner_data)
    local uiElemsBinder = self.uiElemsBinder
    local banner_count = self.bannerCmp:GetBannerCount()
    self.tablistView:ScrollToPercent(banner_idx > 3 and banner_idx / banner_count or 0)
    self.tablistView:ReloadDatas()
end

--[[
    backoff:后退， 只有手动移动才会后退
]]
function M:UpdateBannerRes(banner_idx, backoff)
    local uiElemsBinder = self.uiElemsBinder
    self.bannerCmp:UpdateBannerRes(banner_idx,backoff)
    local banner_count = self.bannerCmp:GetBannerCount()
    --Tab跳转
    self.tablistView:ScrollToPercent(banner_idx > 3 and banner_idx/banner_count or 0)
    if banner_count > 4 then
        uiElemsBinder.viewPortRTran.offsetMin = cache_vec2:Set(banner_idx == 1 and 0 or 30, 0)
        uiElemsBinder.viewPortRTran.offsetMax = cache_vec2:Set(banner_idx == banner_count and 0 or -30, 0)
    end
    self.tablistView:ReloadDatas()
    self.bannerCmp:RefreshLastChangeTime()
end

function M:OnClickArrow(go, forward)
    local banner_idx = self.bannerCmp:GetBannerIdx()
    local banner_count = self.bannerCmp:GetBannerCount()
    if forward then
        banner_idx = banner_idx + 1
        if banner_idx > banner_count then
            banner_idx = 1
        end
    else
        banner_idx = banner_idx - 1
        if banner_idx < 1 then
            banner_idx = banner_count
        end
    end

    self:UpdateBannerRes(banner_idx, not forward)
end

return M
