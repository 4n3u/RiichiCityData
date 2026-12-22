--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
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

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DrawNewbieSelfSelectedRulerViewBinder
---@field titleTxt UnityEngine.UI.Text
---@field contentTxt UnityEngine.UI.Text
---@field closeBtn ButtonAnimation
---@field empty_node UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field empty_txt UnityEngine.UI.Text
---@field animator UnityEngine.Animator
---@field item UnityEngine.GameObject
function M:OnBindVariable()
    ---@type DrawNewbieSelfSelectedRulerViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.skin_list = nil;
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.skin_list_view = SimpleListView.new(self.uiElemsBinder.items, self.uiElemsBinder.item, self.OnInitSkinHead, self.OnUpdateSkinHead, self)
end

function M:OnInitSkinHead(item_info)
    local elemsBinder = item_info.elemsBinder
    --UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickSkinHead, item_info)
end

---@param item_info table
---@param data optionalSkinChooseInfo
---@param data_idx number
function M:OnUpdateSkinHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.head.sprite = UIHelper.LoadHeadSimple(data.roleId, data.skinId,0, self.uiResLoaderCmptCache)
end

function M:OnShow()
    local skin_list = self.shopModel:GetOptionListSkins()
    if skin_list == nil then
        self.shopModel:optionalSkinGetChooseList();
    else
        self:OnGetSkinList();
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.optionalSkinGetChooseList, self.OnGetSkinList)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnGetSkinList(event, data)
     self.skin_list = self.shopModel:GetOptionListSkins()
     self.skin_list_view:UpdateListData(self.skin_list)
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
