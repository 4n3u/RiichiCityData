--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/4/19 10:46:16
    Comment: 
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)
local tab_clolors = {
    Color.New(84/255, 56/255, 39/255, 1),
    Color.New(84/255, 56/255, 39/255, 1),
}

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.shop_tabs = MultiToggleComp.new(uiElemsBinder.tab_list, 1, tab_clolors, self.OnTabChange, self)
    self.topsecret_list = SimpleListView.new(uiElemsBinder.topContent, uiElemsBinder.topItem, self.OnInitTopItem, self.OnUpdateShopItem, self)
end

function M:OnShow()
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.bagpackModel  = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.activity_data =  self.ParentView:GetActivityData()
    self.activityModel:gameActivityExchangeInfo(self.activity_data.activityId);
    self.exchangeList = {};
    --local game_progress_data = self.activityModel:GetGameProgressData()
    --self.game_progress_data = game_progress_data
    --log("the exchangeList is %s",TableUtil.ToString(game_progress_data.exchangeList))
    self.cur_shop_type = EnumDefine.HedgeShopType.TopSecretExchange
    --if self.game_progress_data then
    --    self:OnTabChange(self.cur_shop_type)
    --end
    self:RefreshNum()
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipsBtn,self.OnClickShopTip)
    Event.AddSelfListener(self, NetEvt.exchangeAward, self.OnExchangeAward)
    Event.AddSelfListener(self, NetEvt.userItemList, self.OnUserItemList)
    Event.AddSelfListener(self, NetEvt.gameActivityExchangeInfo, self.OnUserGameProgress)
    --- Event.AddSelfListener(self, NetEvt.receiveGameAward, self.OnRecieveGameAward)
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

function M:OnClickShopTip()

    UIHelper.ShowView(UIViewDef.ActivityHedgeTip,self.activity_data)
end

function M:OnTabChange(idx, pre_select_idx)

    self.cur_shop_type = idx
    local shop_list = self:GetShopListByTag(idx)
    self.topsecret_list:UpdateListData(shop_list)
    local target = self.uiElemsBinder.tab_list[idx]
    local oldtarget =  self.uiElemsBinder.tab_list[pre_select_idx]

    if target then
        target.transform:DOLocalMoveY(-15,0.2)
    end

    if oldtarget then
        oldtarget.transform:DOLocalMoveY(15,0.2)
    end
end

--------------------

function M:OnInitTopItem(item_info)

    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.goodsItem,self.OnClickGoodsItem,item_info)
end

function M:OnUpdateShopItem(item_info, data, data_idx)

    -- UIHelper.ShowView(UIViewDef.ShopExchange, item_info.data[k], shop_tab_cfg_item.tab_type)
    local elemsBinder = item_info.elemsBinder

    log("the item info is_%s",TableUtil.ToString(item_info.data))
    local itemId = item_info.data.product.itemId
    local item_cfg = Configuration.item_config[itemId]
    local goods = elemsBinder.goodsItem
    local exchangeList = self.exchangeList
    local exchange_data = exchangeList[item_info.data.netIdx]

    if goods and item_cfg then
        local ele = CommonHelper.GetUIElemBinder(goods)
        ele.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
        ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        ele.lockRoot.gameObject:SetActive(false)
        ele.use.gameObject:SetActive(false)
        ele.numTxt.text = item_info.data.product.count
        ele.icon:SetNativeSize()

        local item_type = item_cfg.type
        if item_type == EnumDefine.ItemType.Tablecloth then
            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        else
            ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end

    end
    elemsBinder.name.text = i18NStr["item_name_"..itemId]
    elemsBinder.limit.text = string.format("%s%s",i18NStr.THE_REMAINDER, exchange_data.maxDailyTimes - exchange_data.dailyTimes)
    elemsBinder.cost.text = item_info.data.payment.count;
    elemsBinder.out.text = i18NStr.SOLD_OUT
    --是否已经兑换完了
   if exchange_data.maxTimes ~= 0 and (exchange_data.dailyTimes >= exchange_data.maxDailyTimes or exchange_data.times >= exchange_data.maxTimes) then
      --兑换完了
      elemsBinder.mask:SetActive(true)
      elemsBinder.out.gameObject:SetActive(true)
      elemsBinder.limit.gameObject:SetActive(false)
   else
    --是否能兑换

      local hasNum = self.bagpackModel:GetItemNum(item_info.data.payment.itemId)
      if hasNum >= item_info.data.payment.count then
          ---可兑换
      end
      elemsBinder.redPoint:SetActive(false)
      elemsBinder.mask:SetActive(false)
      elemsBinder.out.gameObject:SetActive(false)
      elemsBinder.limit.gameObject:SetActive(true)
   end

end

function M:GetShopListByTag(tag)

    local list = {}
  
    local shop_list = self.exchangeList
    for k,v in ipairs(shop_list) do
        if v and v.tag == tag then
            v.netIdx = k
            table.insert(list,v)
        end
    end

    local exchangeList = self.exchangeList
    --排序
    table.sort(list,function(a,b)
        local exchange_a = exchangeList[a.netIdx]
        local exchange_b = exchangeList[b.netIdx]
        local out_a = false
        local out_b = false
        if exchange_a.maxTimes ~= 0 and (exchange_a.dailyTimes >= exchange_a.maxDailyTimes or exchange_a.times >= exchange_a.maxTimes) then
            out_a = true
        end
        if exchange_b.maxTimes ~= 0 and (exchange_b.dailyTimes >= exchange_b.maxDailyTimes or exchange_b.times >= exchange_b.maxTimes) then
            out_b = true
        end

        if out_a == false and out_b == false then
            return a.netIdx < b.netIdx
        elseif out_a == false and out_b == true then
            return true
        elseif out_a == true and out_b == false then
            return false
        elseif out_a == true and out_b == true then
            return  a.netIdx < b.netIdx
        end
    end)
    return list
end

function M:OnClickShopItem(go,item_info)

    --是否售完
    local is_out = false
    local exchangeList = self.exchangeList
    local exchange_data = exchangeList[item_info.data.netIdx]
    if exchange_data.maxTimes ~= 0 and (exchange_data.dailyTimes >= exchange_data.maxDailyTimes or exchange_data.times >= exchange_data.maxTimes) then
        is_out = true
    end

    if is_out then
        CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        return 
    end
    local originItemId = item_info.data.payment.itemId;
    --是否足够
    local hasNum = self.bagpackModel:GetItemNum(originItemId)
    if hasNum < item_info.data.payment.count then
        CommonHelper.ShowTips(i18NStr.EX_NOT_ENOUGH)
        return 
    end
    local exchangeList = self.exchangeList
    local exchange_data = exchangeList[item_info.data.netIdx]
    item_info.data.exchangeItemId = item_info.data.product.itemId
    item_info.data.exchangeItemNum = item_info.data.product.count
    item_info.data.originItemNum = item_info.data.payment.count
    item_info.data.originItemId  = item_info.data.payment.itemId
    UIHelper.ShowView(UIViewDef.ActivityExchange,item_info.data,exchange_data,nil,function(count)
        self.activityModel:exchangeAward(self.activity_data.activityId, item_info.data.netIdx, count)
    end)
end

function M:OnClickGoodsItem(go,item_info)

    local id = item_info.data.product.itemId
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end


function M:OnExchangeAward(data, req_data)

    local game_activity_data = self.activity_data.gameActivity
    local exchangeList = self.exchangeList
    for _, exchange_record in ipairs(exchangeList) do
        if exchange_record.exchangeItem == req_data.exchangeItem then
            local exchange_data = exchangeList[_]

            CommonHelper.ShowReward({[1] = {itemID = exchange_data.product.itemId, num = req_data.count * exchange_data.product.count}})
            break
        end
    end

    self.activityModel:gameActivityExchangeInfo(self.activity_data.activityId)
    self.activityModel:gameActivityInfo(self.activity_data.activityId)
    self.bagpackModel:userItemList()
end

function M:OnUserItemList(data, req_data)
    self:RefreshNum()
end

function M:OnUserGameProgress(data,req_data)
    self.exchangeList = data;
    --local game_progress_data = self.activityModel:GetGameProgressData()
    --self.game_progress_data = game_progress_data
    local shop_list = self:GetShopListByTag(self.cur_shop_type)
    self.topsecret_list:UpdateListData(shop_list)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder 

    local shop_item = CommonHelper.GetUIElemBinder(uiElemsBinder.topItem)
    shop_item.out.text = i18NStr.SOLD_OUT
    shop_item.priceTxt.text = i18NStr.UNIT_PRICE
    local names = {i18NStr.ACTIVITY_SHOP_TYPE_1, i18NStr.ACTIVITY_SHOP_TYPE_2,i18NStr.ACTIVITY_SHOP_TYPE_3}
    self.shop_tabs:UpdateName(names)
end


--刷新兑换物品数量
function M:RefreshNum()

   local has_num = self.bagpackModel:GetItemNum(10070)
   self.uiElemsBinder.numTxt.text = string.format("%s",has_num)
   LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end


return M
