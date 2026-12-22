--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/8/30 17:37:34
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

local tab_clolors = {
    Color.New(254/255, 249/255, 254/255, 1),
    Color.New(254/255, 249/255, 254/255, 1),
}

local shop_icon = {
    [10021] = "blazingsoul_icon_duelcoin_top",
    [10022] = "blazingsoul_icon_honor_top"
}

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.role_go = nil
    self.shop_tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.arena_list = SimpleListView.new(uiElemsBinder.arenaContent, uiElemsBinder.arenaItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.glory_list = SimpleListView.new(uiElemsBinder.gloryContent, uiElemsBinder.gloryItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.challengeModel = GameModules.ModelMgr:GetModel(EModelType.ChallengeModel)
    self.bagPackageModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.activity_id = nil
    self.shop_type = nil
end

function M:OnShow(shop_type)
    self.activity_id = self.ParentView:GetActivityId()
    self.uiElemsBinder.endTime.text = self.ParentView:GetActEndTimeDesc()
    self.glory_open = self.ParentView:IsGloryOpen()
    self.uiElemsBinder.notOpen:SetActive(not self.glory_open)
    self.uiElemsBinder.openTip.text = self.ParentView:GetGloryOpenTimeDesc()
    local old_select =  csharp.PlayerPrefs.GetInt(PrefsKey.challenge_view_shop,1)
    if shop_type ~= nil then
        old_select = shop_type
    end
    if old_select == 2 and not self.glory_open then
        old_select = 1
    end
    self.shop_tabs:SetSelect(old_select)
    self:OnTabChange(old_select) 
    SoundManager.PlayWithPathByRole(EResType.Audios_blazingsoul,"xiahai2",SoundType.RoleAct,10009)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.notOpen,self.OnClickNotOpen)
    Event.AddSelfListener(self, NetEvt.arenaMarketInfo, self.OnArenaMarketInfo)
    Event.AddSelfListener(self, NetEvt.arenaMarketBuy, self.OnArenaMarketBuy)
    Event.AddSelfListener(self, NetEvt.arenaMainPageInfo, self.OnArenaMainPageInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    local main_page_data = self.challengeModel:GetMainPageData()
    if main_page_data then
        main_page_data.shopRedPoint = false
        self.ParentView:RefreshRedPoint()
    end
end

--界面销毁
function M:OnDestroy()
end

------------------------------------------OHTER_EVENT---------------------------------

function M:OnClickClose()

    self:Close()
end

function M:OnClickHome()
    self.ParentView:OnClickClose()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityChallengeTip,i18NStr.ACT_CL_SHOP_TIP_TITLE,i18NStr.ACT_CL_SHOP_TIP_CONTENT)
end

function M:OnTabChange(idx, pre_select_idx)
    local uiElemsBinder = self.uiElemsBinder
    self.shop_type = idx - 1
    uiElemsBinder.arenaListView:SetActive(idx == 1)
    uiElemsBinder.gloryListView:SetActive(idx == 2)
    local is_open = true
    if is_open then
        self.challengeModel:arenaMarketInfo(self.activity_id,self.shop_type)
        csharp.PlayerPrefs.SetInt(PrefsKey.challenge_view_shop,idx)
    end
end

function M:OnClickNotOpen()

    CommonHelper.ShowTips(i18NStr.ACT_CL_SHOP_NOT_OPEN)
end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.goodsItem,self.OnClickGoodsItem,item_info)
end

function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local item_data = data
    local itemId = item_data.product.itemId
    local item_cfg = Configuration.item_config[itemId]
    local goods = elemsBinder.goodsItem

    if goods and item_cfg then
        local ele = CommonHelper.GetUIElemBinder(goods)

        if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
            ele.avatar:SetActive(true)
            ele.icon.gameObject:SetActive(false)
            CommonHelper.SetAvatarFrame(itemId,ele.avatar.transform)
        else
            ele.avatar:SetActive(false)
            ele.icon.gameObject:SetActive(true)
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            ele.icon:SetNativeSize()
            local item_type = item_cfg.type
            if item_type == EnumDefine.ItemType.Tablecloth then
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SpecialEffect then
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            else
                ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
            end
        end
        
        ele.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
        ele.lockRoot.gameObject:SetActive(false)
        ele.use.gameObject:SetActive(false)
        ele.numTxt.text = item_data.product.count 
    end
    elemsBinder.costIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeMain", shop_icon[item_data.payment.itemId])  
    elemsBinder.mask:SetActive(item_data.leftNum == 0)
    elemsBinder.name.text = i18NStr["item_name_"..itemId]
    if item_data.leftNum == 0 then
        elemsBinder.limit.text = string.format("<color=#e30a28>%s</color>",i18NStr.SOLD_OUT)  
    else
        local less = item_data.leftNum < 0 and "∞" or item_data.leftNum
        elemsBinder.limit.text = string.format(i18NStr.ACT_CL_LESS_COUNT,less)
    end
    elemsBinder.cost.text = item_data.payment.count
end

function M:OnClickShopItem(go,item_info)
    --弹出购买弹窗
    local data = item_info.data
    if data then
        log("data.product is %s",TableUtil.ToString(data))
        if data.leftNum == 0 then
            CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        else
            UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
                self.challengeModel:arenaMarketBuy(self.activity_id,self.shop_type,data.id,num,data.product.itemId)
            end)
        end
    end
end

function M:SortShopData(shop_list)

    if shop_list == nil then
        return 
    end
    table.sort(shop_list,function(a,b)
        local less_a = a.leftNum
        local less_b = b.leftNum
        local price_a = a.payment.count
        local price_b = b.payment.count
        if less_a == 0 and less_b ~= 0 then
            return false
        elseif less_a == 0 and less_b == 0 then
            if price_a > price_b then
                return true
            elseif price_a < price_b then
                return false
            else
                return a.product.itemId > b.product.itemId
            end
        elseif less_a ~= 0 and less_b == 0 then
            return true
        elseif less_a ~= 0 and less_b ~= 0 then
            if price_a > price_b then
                return true
            elseif price_a < price_b then
                return false
            else
                return a.product.itemId > b.product.itemId
            end
        end
    end)
end

function M:OnClickGoodsItem(go,item_info)

    local data = item_info.data
    if data then
        local id = data.product.itemId
        local num = 1
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
    end
end

function M:OnArenaMarketInfo(data,req_data)
    local market_data = self.challengeModel:GetShopData(self.shop_type)
    if market_data then
        self:SortShopData(market_data)
        if req_data.type == 0 then
            self.arena_list:UpdateListData(market_data)
        else
            self.glory_list:UpdateListData(market_data)
        end
    end
end

function M:OnArenaMarketBuy(data,req_data)
    if UIHelper.IsViewShow(UIViewDef.ActivityShopBuy) then
        UIHelper.HideView(UIViewDef.ActivityShopBuy)
    end
    local item_id = nil
    local count = 1
    local shop_data = self.challengeModel:GetShopData(req_data.type)
    if shop_data then

        for k,v in pairs(shop_data) do
            if v and v.id == req_data.id then
                item_id = v.product.itemId
                count = v.product.count
                break
            end
        end
        if item_id then
            local awards = {}
            awards[1] = {itemID = item_id, num = count * req_data.num, category = 0}
            CommonHelper.ShowReward(awards)
            self.challengeModel:arenaMarketInfo(self.activity_id,self.shop_type)
        end
    end
    self.challengeModel:arenaMainPageInfo(self.activity_id)
    ---更新背包道具
    self.bagPackageModel:userItemList()
end

function M:OnArenaMainPageInfo(data,req_data)

    self.glory_open = self.ParentView:IsGloryOpen()
    self.uiElemsBinder.notOpen:SetActive(not self.glory_open)
    self.uiElemsBinder.openTip.text = self.ParentView:GetGloryOpenTimeDesc()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.bubbleContent.text = i18NStr.ACT_CL_SHOP_BUBBLE
    local names = {i18NStr.ACT_CL_SHOP_1,i18NStr.ACT_CL_SHOP_2}
    self.shop_tabs:UpdateName(names)
    uiElemsBinder.name_txt_nor_1.text = i18NStr.ACT_CL_SHOP_1
    uiElemsBinder.name_txt_nor_2.text = i18NStr.ACT_CL_SHOP_2
end

return M
