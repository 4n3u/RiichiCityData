--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/11/30 16:30:02
    Comment: 弹出的 购买界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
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
        self.christmasModel:xmasSpecialShopBuy(self.activity_data.activityId, product_info.id, 1)
        -- if product_info.leftNum == 0 then
        --     CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_SHOP_SOLD_OUT)
        -- else
        --     UIHelper.ShowView(UIViewDef.ActivityShopBuy,product_info,function(num,item_id)
        --         self.christmasModel:xmasSpecialShopBuy(self.activity_data.activityId, product_info.id, 1)
        --     end)
        -- end
    end
    self.buyListView.on_leave = function()
        -- if self.finish_cb ~= nil then
        --     self.finish_cb()
        -- end
        --self:Close()
        self.christmasModel:xmasQuit(self.activity_data.activityId)
    end
end

function M:OnShow(activity_data, shop_data, finish_cb)
    self.activity_data = activity_data
    self.finish_cb = finish_cb
    local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
    self.christmasModel = christmasModel
    --self.timerTable = TimerTable.new()
    self.shop_list_data = shop_data
    self.buyListView:Show(shop_data, true, "christmas22_shop_title_special", "AC_CHRISTMAS_SHOP_TAG")
    --self.buyListView:UpdateBuyList(shop_data)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.xmasSpecialShopBuy, self.OnxmasSpecialShopBuy)
    Event.AddSelfListener(self, NetEvt.xmasQuit, self.OnxmasQuit)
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
    self.christmasModel:xmasQuit(self.activity_data.activityId)
end

function M:OnxmasSpecialShopBuy(data, req_data)
    UIHelper.HideView(UIViewDef.ActivityShopBuy)
    local product
    for _, product_info in ipairs(self.shop_list_data) do
        if product_info.id == req_data.id then
            product = product_info.product
            CommonHelper.ShowReward({product_info.product})
            break
        end
    end
    if self.finish_cb ~= nil then
        self.finish_cb(product)
    end
    self:Close()
end

function M:OnxmasQuit()
    if self.finish_cb ~= nil then
        self.finish_cb()
    end
    self:Close()
end

return M
