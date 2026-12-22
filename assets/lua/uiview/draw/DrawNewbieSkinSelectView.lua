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

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DrawNewbieSkinSelectViewBinder
---@field closeBtn UnityEngine.GameObject
---@field titleTxt UnityEngine.UI.Text
---@field okTxt UnityEngine.UI.Text
---@field newPoolNotGetText UnityEngine.UI.Text
---@field okbtn ButtonAnimation
---@field useText UnityEngine.Component
---@field originPrice UnityEngine.UI.Text
---@field poster UnityEngine.UI.Image
---@field shopName UnityEngine.UI.Text
---@field shopDesc UnityEngine.UI.Text
---@field priceName UnityEngine.UI.Text
---@field costIcon UnityEngine.UI.Image
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type DrawNewbieSkinSelectViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(optionSkinData)
    --self.timerTable = TimerTable.new()
    ---@type optionalSkinChooseInfo
    self.optionSkinData = optionSkinData
    local uiElemsBinder = self.uiElemsBinder
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    uiElemsBinder.originPrice.text = self.optionSkinData.currencyNum
    uiElemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopSkins, "shop_skin_big_" .. self.optionSkinData.skinId)

    local skin_cfg_item = Configuration.role_skin_config[self.optionSkinData.skinId]
    uiElemsBinder.shopName.text = i18NStr["skin_name_"..self.optionSkinData.skinId]
    uiElemsBinder.shopDesc.text = i18NStr["role_name_"..skin_cfg_item.role_id]
    uiElemsBinder.costIcon.sprite = UIHelper.LoadCostIcon(self.optionSkinData.currencyId, self.uiResLoaderCmptCache)

    if self.optionSkinData.skinId == 1001202 or self.optionSkinData.skinId == 1001203 then
        uiElemsBinder.shopDesc.text =  string.format("<color=#FF464A>%s</color>",i18NStr.SPECIAL_SKIN_BUY_TIP_1001202)
    else
        uiElemsBinder.shopDesc.text = i18NStr["role_name_"..skin_cfg_item.role_id]
    end
    CommonHelper.GameFlowLog("outfit_targeted_choose_char_confirm_popup")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfButtonClick(self,uiElemsBinder.okbtn,self.OnClickOk)
    Event.AddSelfListener(self,NetEvt.optionalSkinStart,self.OnOptionalSkinChooseUp)
    Event.AddSelfListener(self,NetEvt.optionalSkinChoose,self.OnOptionalSkinChooseUp)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    CommonHelper.GameFlowLog("outfit_targeted_choose_char_confirm_popup_btn")
    ---@type SpecialBag
    local poolData =  self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.OptionalSkin)
   if poolData.optionalSkin.isStart then
        self.shopModel:optionalSkinChoose(poolData.optionalSkin.activityId,self.optionSkinData.skinId)
    else
        self.shopModel:optionalSkinStart(poolData.optionalSkin.activityId,0,self.optionSkinData.skinId)
    end
end

function M:OnOptionalSkinChooseUp(data,req_data)
    self:Close();
    self.activityModel:specialBag();
    local tips = string.format(i18NStr.selfpick_oufit_popup,i18NStr["skin_name_"..req_data.skinId]);
    UIHelper.ShowView(UIViewDef.Prompt, tips, nil, function()
        UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.skinFeatured,nil,nil,req_data.skinId)
        CommonHelper.GameFlowLog("outfit_targeted_buy2")
    end, nil, i18NStr.selfpick_oufit_btn_buy, true, nil)
    CommonHelper.GameFlowLog("outfit_targeted_buy1")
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
