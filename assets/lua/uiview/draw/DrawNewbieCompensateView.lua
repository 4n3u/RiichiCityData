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
---@class DrawNewbieCompensateViewBinder
---@field titleTxt UnityEngine.UI.Text
---@field contentTxt UnityEngine.UI.Text
---@field closeBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field empty_txt UnityEngine.Component
---@field animator UnityEngine.Animator
---@field item UnityEngine.GameObject
---@field okbtn UnityEngine.GameObject
---@field contentTxt3 UnityEngine.UI.Text
---@field contentTxt2 UnityEngine.UI.Text
---@field rewardItem1 UnityEngine.GameObject
---@field rewardItem2 UnityEngine.GameObject
function M:OnBindVariable()
    ---@type DrawNewbieCompensateViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.awardBinder1 = CommonHelper.GetUIElemBinder(self.uiElemsBinder.rewardItem1);
    self.awardBinder2 = CommonHelper.GetUIElemBinder(self.uiElemsBinder.rewardItem2);
end

---@param type number 1 角色 2皮肤
---@param data PoolInfo || SpecialBag
function M:OnShow(type, data)
    self.showType = type;
    self.data = data;
    self.uiElemsBinder.contentTxt2.text = i18NStr.selfpick_outfit_compensation_text2;
    self.uiElemsBinder.contentTxt3.text = i18NStr.selfpick_gacha_compensation_tips;
    local awards
    if type == 1 or type == 3 then
        self.uiElemsBinder.contentTxt.text = i18NStr.selfpick_gacha_compensation_text;
        awards = self.data.compensateAward;
    else
        self.uiElemsBinder.contentTxt.text = i18NStr.selfpick_outfit_compensation_text;
        awards = self.data.optionalSkin.compensateAwards;
    end
    local flowStr = ""
    if type == 1 then
        flowStr = "gacha_targeted_compensation"
    elseif type == 2 then
        flowStr = "outfit_targeted_compensation"
    elseif type == 3 then
        flowStr = "activity_45rd_pool_dir_recruit_comp_pop_show"
    elseif type == 4 then
        flowStr = "activity_45rd_self_outfit_comp_pop_show"
    end
    CommonHelper.GameFlowLog(flowStr)

    for k, award in pairs(awards) do
        local binder = self["awardBinder"..k];
        binder.costIcon.sprite = UIHelper.LoadCostIcon(award.itemId, self.uiResLoaderCmptCache)
        binder.priceTxt.text = i18NStr["item_name_"..award.itemId].." x1";
    end

end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.okbtn, self.OnClickOk)
    Event.AddSelfListener(self, NetEvt.optionalSkinStart, self.optionalSkinStart)
    Event.AddSelfListener(self, NetEvt.dualSkinStart, self.optionalSkinStart)
    Event.AddSelfListener(self, NetEvt.optionalPoolStart, self.optionalPoolStart)
    Event.AddSelfListener(self, NetEvt.dualUpPoolStart, self.dualUpPoolStart)
end

---@param data optionalPoolStartInfo
function M:optionalSkinStart(data)
    self:OnClickClose()
    CommonHelper.ShowReward(data.compensateAward,function()
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    end)
    self.activityModel:specialBag();
    UIHelper.HideView(UIViewDef.DrawNewbieSelfSelectedRole)
    UIHelper.HideView(UIViewDef.SpecialPack)
end

---@param data optionalSkinStartInfo
function M:optionalPoolStart(data)
    self:OnClickClose()
    CommonHelper.ShowReward(data.compensateAward,function()
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    end)
    self.activityModel:specialBag();
    self.shopModel:getDraw()
    UIHelper.HideView(UIViewDef.SpecialPack)
end

function M:dualUpPoolStart(data)
    self:OnClickClose()
    CommonHelper.ShowReward(data.compensateAward,function()
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    end)
    self.activityModel:specialBag();
    self.shopModel:getDraw()
    UIHelper.HideView(UIViewDef.SpecialPack)
end

function M:OnClickOk()
    if self.showType == 1 then
        self.shopModel:optionalPoolStart(EnumDefine.CardPoolType.optionPool,2);
        CommonHelper.GameFlowLog("gacha_targeted_compensation_btn")
    elseif self.showType == 2 then
        self.shopModel:optionalSkinStart(self.data.optionalSkin.activityId,1);
        CommonHelper.GameFlowLog("outfit_targeted_compensation_btn")
    elseif self.showType == 3 then
        self.shopModel:dualUpPoolStart(EnumDefine.CardPoolType.FourFivethDoubleUP,2);
        CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_comp_pop_get_click")
    elseif self.showType == 4 then
        self.shopModel:dualSkinStart(self.data.optionalSkin.activityId,1);
        CommonHelper.GameFlowLog("activity_45rd_self_outfit_comp_pop_get_click")
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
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
