--[[
    %@des
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

local fudaiItemIdToRoleMap = {}
fudaiItemIdToRoleMap[34021] = {10021,10014,10007,10011}
fudaiItemIdToRoleMap[34022] = {10009,10013,10023,10010}
fudaiItemIdToRoleMap[34023] = {10022,10015,10029,10030}

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ShopFuDaiDetailViewBinder
---@field closeBtn UnityEngine.GameObject
---@field titleTxt UnityEngine.UI.Text
---@field shopDesc UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field shopItem UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field animator UnityEngine.Animator
---@field useText UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type ShopFuDaiDetailViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.shop_list_view = SimpleListView.new(uiElemsBinder.content,uiElemsBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
end

function M:OnShow(itemId)
    local listData = fudaiItemIdToRoleMap[itemId]
    self.shop_list_view:UpdateListData(listData)
    self.uiElemsBinder.titleTxt.text = i18NStr["item_name_" ..itemId]
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
end

function M:OnUpdateShopItem(item_info, roleId)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.roleImg.sprite = UIHelper.LoadBigHead(roleId, 0,0, self.uiResLoaderCmptCache)
    --elemsBinder.roleImg.sprite = UIHelper.LoadHeadSimple(roleId, 0,0, self.uiResLoaderCmptCache)
    elemsBinder.roleImg:SetNativeSize()
    elemsBinder.shopName.text = i18NStr["role_name_" .. roleId]
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.useText.text = i18NStr.GIFT_EXCHANGE_SUB_TIPS_2
    self.uiElemsBinder.shopDesc.text = i18NStr.GIFT_EXCHANGE_SUB_TIPS_1
end

return M
