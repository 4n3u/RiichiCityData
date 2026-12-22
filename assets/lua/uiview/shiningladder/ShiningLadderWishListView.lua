--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ShiningLadderWishListViewBinder
---@field diableCollectButtonObj UnityEngine.GameObject
---@field collectButtonObj UnityEngine.GameObject
---@field ruleButtonObj UnityEngine.GameObject
---@field tipsBgObj UnityEngine.GameObject
---@field tipDecTxt UnityEngine.UI.Text
---@field timeDescTxt UnityEngine.UI.Text
---@field titleDescTxt UnityEngine.UI.Text
---@field itemObj UnityEngine.GameObject
---@field listViewRTran UnityEngine.RectTransform
---@field contentRTran UnityEngine.RectTransform
---@field diableCollectTextTxt UnityEngine.UI.Text
---@field collectTextTxt UnityEngine.UI.Text
---@field sendTextTxt UnityEngine.UI.Text
---@field fullTextTxt UnityEngine.UI.Text
---@field maskObj UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ShiningLadderWishListViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ShiningLadderModel
    self.shiningLadderModel = GameModules.ModelMgr:GetModel(EModelType.ShiningLadderModel)
    ---@type SimpleListView
    self.giftList = SimpleListView.new(self.uiElemsBinder.contentRTran, self.uiElemsBinder.itemObj, self.OnInitGoodItem, self.OnUpdateGoodItem, self)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnSend(go, item_info)
    ---@type sparkleOneWish
    local data = item_info.data;
    local config = Configuration.shining_ladder_gift_config[data.fansItemID]
    if config.buyType == 1 then
        local has_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.ItemID.OwlCoin)
        if has_num < config.cost then
            CommonHelper.ShowTips(i18NStr.SHOP_EXCHANGE_COIN_LACK)
            return;
        end
    else
        local has_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.ItemID.FangCoupon)
        if has_num < config.cost then
            CommonHelper.ShowTips(i18NStr.SHOP_EXCHANGE_TICKET_LACK)
            return;
        end
    end
    self.shiningLadderModel:sparkleFansItemGive(self.roleId,config.itemID,1,true)
end

function M:OnInitGoodItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    --UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.sendButtonObj, self.OnSend, item_info)
    --UITools.AddSelfDoubleClickHandle(self, elemsBinder.collect, self.OnSend, item_info)
end

---@class SimpleListViewItem
---@field sendButtonObj UnityEngine.GameObject
---@field fullButtonObj UnityEngine.GameObject
---@field sendTextTxt UnityEngine.UI.Text
---@field fullTextTxt UnityEngine.UI.Text
---@field hPSliderSld UnityEngine.UI.Slider
---@field progressTxt UnityEngine.UI.Text
---@field iconImg UnityEngine.UI.Image
---@field itemNameTxt UnityEngine.UI.Text
---@field iconCostImg UnityEngine.UI.Image
---@param data sparkleOneWish
---@param item_info SimpleListViewItem
function M:OnUpdateGoodItem(item_info, data, data_idx)
    ---@type SimpleListViewItem
    local elemsBinder = item_info.elemsBinder
    local config = Configuration.shining_ladder_gift_config[data.fansItemID]
    elemsBinder.iconImg.sprite = self.uiResLoaderCmptCache:LoadItem(config.icon)
    elemsBinder.iconImg:SetNativeSize();
    if config.buyType == 1 then
        elemsBinder.iconCostImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common","common_icon_coin_small")
    else
        elemsBinder.iconCostImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common","common_icon_quan_small")
    end
    elemsBinder.iconCostImg:SetNativeSize();
    elemsBinder.countTxt.text = config.cost;
    if data.currentNum > data.targetNum then
        elemsBinder.progressTxt.text = data.targetNum.."/"..data.targetNum
    else
        elemsBinder.progressTxt.text = data.currentNum.."/"..data.targetNum
    end

    elemsBinder.itemNameTxt.text = i18NStr[config.name];
    if data.currentNum >= data.targetNum then
        elemsBinder.sendButtonObj:SetActive(false)
        elemsBinder.fullButtonObj:SetActive(true)
    else
        elemsBinder.sendButtonObj:SetActive(true)
        elemsBinder.fullButtonObj:SetActive(false)
    end
    elemsBinder.hPSliderSld.value = data.currentNum / data.targetNum
end

function M:OnShow(roleId)
    if roleId == nil then
        roleId = self.shiningLadderModel.curCheckRoleId;
    end
    self.roleId = roleId;
    self.wishConfig = Configuration.shining_ladder_wish_config[roleId]
    --print("roleId =",roleId,TableUtil.ToString(Configuration.shining_ladder_wish_config));
    self.shiningLadderModel:sparkleWishList(roleId);
    self.shiningLadderModel:sparkleFansInfo(roleId);
    self.curFansLevel = nil;
    --self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.sparkleWishList, self.OnSparkleWishList)
    Event.AddSelfListener(self, NetEvt.sparkleWishSupply, self.OnSparkleWishSupply)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.maskObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ruleButtonObj, self.OnClickRuleButton)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeTipsObj, self.OnClickCloseButton)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.collectButtonObj, self.OnClickCollectButton)

    Event.AddSelfListener(self, NetEvt.sparkleFansItemGive, self.OnSparkleFansItemGive)
    Event.AddSelfListener(self, NetEvt.sparkleFansInfo, self.OnSparkleFansInfo)
end

function M:OnSparkleFansInfo()
    local data = self.shiningLadderModel.fansData[self.roleId];
    if data then
        if self.curFansLevel ~= nil and self.curFansLevel ~= data.selfRank then
            UIHelper.ShowView(UIViewDef.ShiningLadderFansLevelReward,data.selfRank);
            self.shiningLadderModel:SysLevelRewardRedPointState(true);
        end
        self.curFansLevel = data.selfRank;
    end
end

function M:OnSparkleFansItemGive(data,req_data)
    self.shiningLadderModel:sparkleWishList(self.roleId);
end

function M:OnSparkleWishList()
   self:RefreshViewInfo();
end

function M:OnSparkleWishSupply()
    self.shiningLadderModel:sparkleWishList(self.roleId);
    self.shiningLadderModel:sparkleEnterRoom(self.roleId,false);
end

function M:RefreshViewInfo()
    self.wishdata = self.shiningLadderModel:GetWishList(self.roleId)
    self.giftList:UpdateListData(self.wishdata.wishList)
    if self.shiningLadderModel:CanSupply(self.roleId) then
        self.uiElemsBinder.collectButtonObj:SetActive(true)
        self.uiElemsBinder.diableCollectButtonObj:SetActive(false)
    else
        self.uiElemsBinder.collectButtonObj:SetActive(false)
        self.uiElemsBinder.diableCollectButtonObj:SetActive(true)
        if self.wishdata.supplyStatus == 3 then
            self.uiElemsBinder.diableCollectTextTxt.text = i18NStr.SHINING_LADDER_WISHES_TIPS3
        elseif self.wishdata.supplyStatus == 4 then
            self.uiElemsBinder.diableCollectTextTxt.text = i18NStr.SHINING_LADDER_WISHES_GIVE
        else
            self.uiElemsBinder.diableCollectTextTxt.text = i18NStr.SHINING_LADDER_WISHES_TIPS2
        end
    end
    self.uiElemsBinder.titleDescTxt.text = string.format(i18NStr.SHINING_LADDER_WISHES,i18NStr["role_name_" .. self.roleId])
    self.uiElemsBinder.timeDescTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.SHINING_LADDER_WISHES_INFO)
end

function M:OnClickClose()
    self:Close();
end

function M:OnClickCollectButton()
    self.shiningLadderModel:sparkleWishSupply(self.roleId)
end

function M:OnClickRuleButton()
    self.uiElemsBinder.tipsBgObj:SetActive(true)
    self.uiElemsBinder.tipDecTxt.text = string.format(i18NStr.SHINING_LADDER_WISHES_TIPS1,i18NStr["role_name_" .. self.roleId])
end

function M:OnClickCloseButton()
    self.uiElemsBinder.tipsBgObj:SetActive(false)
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
