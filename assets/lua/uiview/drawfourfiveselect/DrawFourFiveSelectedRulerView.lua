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
---@class DrawFourFiveSelectedRulerViewBinder
---@field titleTxt UnityEngine.UI.Text
---@field contentTxt UnityEngine.UI.Text
---@field closeBtn UnityEngine.GameObject
---@field empty_node UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field empty_txt UnityEngine.UI.Text
---@field animator UnityEngine.Animator
---@field item UnityEngine.GameObject
---@field items UnityEngine.RectTransform
function M:OnBindVariable()
    ---@type DrawFourFiveSelectedRulerViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.skin_list_view = SimpleListView.new(self.uiElemsBinder.items, self.uiElemsBinder.item, self.OnInitSkinHead, self.OnUpdateSkinHead, self)
end

function M:OnInitSkinHead(item_info)
end

---@param item_info table
---@param data optionalSkinChooseInfo
---@param data_idx number
function M:OnUpdateSkinHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local skinId = data and (data.skinId or data.skinID)
    local skinCfg = skinId and Configuration.role_skin_config[skinId]
    local roleId = data and data.roleId or (skinCfg and skinCfg.role_id)
    if elemsBinder.head and roleId and skinId then
        elemsBinder.head.sprite = UIHelper.LoadHeadSimple(roleId, skinId, 0, self.uiResLoaderCmptCache)
    end
end

function M:GetActivityId()
    if self.activityId then
        return self.activityId
    end
    local pack = self.activityModel and self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.FourFiveSelectedSkin)
    return pack and pack.optionalSkin and pack.optionalSkin.activityId
end

function M:OnShow(activityId)
    self.activityId = activityId or self:GetActivityId()
    if self.shopModel then
        self.shopModel:dualSkinGetChooseList(self.activityId)
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.dualSkinGetChooseList, self.OnGetSkinList)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnGetSkinList(data, req_data)
    if self.activityId and req_data and req_data.id and req_data.id ~= self.activityId then
        return
    end
    self.skin_list = self.shopModel and self.shopModel:GetDualListSkins() or data or {}
    if self.uiElemsBinder.empty_node then
        self.uiElemsBinder.empty_node:SetActive(#self.skin_list <= 0)
    end
    self.skin_list_view:UpdateListData(self.skin_list)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    if self.uiElemsBinder.contentTxt and i18NStr.activity_45rd_selfpick_outfit_rule then
        self.uiElemsBinder.contentTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_45rd_selfpick_outfit_rule)
    end

end

return M