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

local M = class(UIViewBase)

---@class GoodsItem
---@field frame UnityEngine.UI.Image
---@field icon UnityEngine.UI.Image
---@field nameTxt UnityEngine.UI.Text
---@field text_02 UnityEngine.GameObject
---@field numTxt UnityEngine.UI.Text
---@field costValueTxt UnityEngine.UI.Text
---@field costItemIcon UnityEngine.UI.Image
---@field buyBtn ButtonAnimation
---@field checkBtn UnityEngine.UI.Button

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityAIChallengeExchangeShopViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field currencyIconImg UnityEngine.UI.Image
---@field currencyCountTxt UnityEngine.UI.Text
---@field goodsGrid UnityEngine.RectTransform
---@field tipText UnityEngine.GameObject


function M:OnBindVariable()
    ---@type ActivityAIChallengeExchangeShopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local goods=self.uiElemsBinder.goodsGrid
    for i = 1, goods.childCount do
        goods:GetChild(i-1).gameObject:SetActive(false)
    end
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    ---@type AIChallengeModel
    self.aiChallengeModel=GameModules.ModelMgr:GetModel(EModelType.AIChallengeModel)
    self.aiChallengeModel:aiChallengeExchangeInfo(self.aiChallengeModel.ActivityData.activityId)

    --加载货币图标和数量
    local cfg_item=Configuration.item_config[EnumDefine.ItemID.AIChallengeExchangeCoin]
    self.uiElemsBinder.currencyIconImg.sprite=UIHelper.LoadItemIcon(cfg_item,0,self.uiResLoaderCmptCache)
    self.uiElemsBinder.tipText.text=DateUtil.TransLocalTimeByStr(i18NStr.ai_study_challenge_store_text1)
    self:RefreshCurrency()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.aiChallengeExchangeInfo, self.aiChallengeExchangeInfo)
    Event.AddSelfListener(self, NetEvt.aiChallengeExchange, self.aiChallengeExchange)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)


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
    local uiElemsBinder=self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

function M:RefreshStoreItems()
    local goods=self.uiElemsBinder.goodsGrid
    for i = 1, goods.childCount do
        goods:GetChild(i-1).gameObject:SetActive(false)
    end
    ---@type AIChallengeStoreItemInfo
    local items=self.storeItemInfos
    for k,v in pairs(items) do
        local good=goods:GetChild(k-1).gameObject
        good:SetActive(true)
        ---@type GoodsItem
        local elemsBinder=CommonHelper.GetUIElemBinder(good)
        if v.product.category == EnumDefine.Category.Title then
            local item_cfg=Configuration.title_config[v.product.itemId]
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(item_cfg.id)
            elemsBinder.nameTxt.text =i18NStr["title_name_"..item_cfg.id]
        else
            local item_cfg = Configuration.item_config[v.product.itemId]
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.nameTxt.text = item_cfg.name
        end
        local pay_item_cfg=Configuration.item_config[v.payment.itemId]

        elemsBinder.icon:SetNativeSize()
        UITools.RemoveSelfClickHandle(self, elemsBinder.buyBtn)
        UITools.RemoveSelfClickHandle(self, good)
        UITools.RemoveSelfClickHandle(self, elemsBinder.checkBtn)

        UITools.AddSelfButtonClick(self, elemsBinder.buyBtn, self.OnGoodClick,v)
        UITools.AddSelfClickHandle(self, good,self.OnGoodClick,v)
        UITools.AddSelfClickHandle(self, elemsBinder.checkBtn,self.OnClickPreview,v)
        local item_cfg = Configuration.item_config[v.product.itemId]
        if v.product.category == EnumDefine.Category.Title or (item_cfg and item_cfg.type == EnumDefine.ItemType.AvatarFrame) then
            elemsBinder.checkBtn.gameObject:SetActive(true)
        else
            elemsBinder.checkBtn.gameObject:SetActive(false)
        end

        local remainBuy=v.exchangeMaxTime-v.exchangeTime
        if remainBuy >0 then
            elemsBinder.numTxt.text=remainBuy
            elemsBinder.buyBtn:SetState(EnumDefine.ButtonState.Normal)
            elemsBinder.costItemIcon.sprite=self.uiResLoaderCmptCache:LoadItem(pay_item_cfg.icon)
            elemsBinder.costValueTxt.text=tostring(v.payment.count)
            elemsBinder.costItemIcon.gameObject:SetActive(true)
            elemsBinder.sellOutTxt.gameObject:SetActive(false)

        else
            elemsBinder.numTxt.text="0"
            elemsBinder.buyBtn:SetState(EnumDefine.ButtonState.Gray)
            elemsBinder.costItemIcon.gameObject:SetActive(false)
            elemsBinder.costValueTxt.text=""
            elemsBinder.sellOutTxt.gameObject:SetActive(true)
            elemsBinder.sellOutTxt.text=i18NStr.SOLD_OUT
        end

    end

end

function M:RefreshCurrency()
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.AIChallengeExchangeCoin)
    self.uiElemsBinder.currencyCountTxt.text=FormatUtil.FormatAmout7(currNum)
end
-------------------事件-------------------------------------

function M:OnClickClose()
    self:Close();
end

function M:OnGoodClick(go,item_info)
    --弹出购买弹窗
    local data = item_info
    local activityId=self.aiChallengeModel.ActivityData.activityId
    local curItemId=data.id
    if data then
        data.leftNum = data.exchangeMaxTime - data.exchangeTime
        if data.exchangeMaxTime - data.exchangeTime <= 0 then
            CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        else
            log("data.product is %s",TableUtil.ToString(data))
            UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num)
                UIHelper.HideView(UIViewDef.ActivityShopBuy)
                self.aiChallengeModel:aiChallengeExchange(activityId,curItemId,num)
            end)
        end

    end
end

--商品预览
function M:OnClickPreview(go,goodData)

    local data = goodData
    local id = data.product.itemId
    if data.product.category == EnumDefine.Category.Title then
        CommonHelper.ShowEquiPreview(30000,nil,nil,id)
    else
        CommonHelper.ShowEquiPreview(id, data)
    end


end

---@param data AIChallengeStoreItemInfo[]
function M:aiChallengeExchangeInfo(data)
    self.storeItemInfos=data
    self:RefreshStoreItems()
    self:RefreshCurrency()
end
function M:aiChallengeExchange(data)
    --再请求一次商品信息
    self.aiChallengeModel:aiChallengeExchangeInfo(self.aiChallengeModel.ActivityData.activityId)
end


return M
