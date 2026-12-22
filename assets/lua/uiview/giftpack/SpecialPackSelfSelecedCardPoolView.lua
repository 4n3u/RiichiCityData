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
local SpecialPackBase = require "UIView/GiftPack/SpecialPackBase"

local M = class(SpecialPackBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class SpecialPackSelfSelecedCardPoolViewBinder
---@field gz_Button UnityEngine.GameObject
---@field xz_Button UnityEngine.GameObject
---@field btnText UnityEngine.UI.Text
---@field timeLeft UnityEngine.UI.Text
---@field avatar UnityEngine.UI.Image
---@field logo UnityEngine.UI.Image
---@field change UnityEngine.UI.Text
---@field avatar_Frame UnityEngine.GameObject
---@field openText UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type SpecialPackSelfSelecedCardPoolViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.super.OnInit(self, viewGo)
    self.prefs_key  = "specialpack_selfselected_cardpool"
    self.specialPackType  = EnumDefine.SpecialPackType.OptionalRole
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
end

function M:SetPackData(data)
    ---@type SpecialBag
    self.data = data
    self.bagpack_type = data.bagType
end

function M:OnShow()
    self.super.OnShow(self)
    self.shopModel:optionalPoolGetUpList(EnumDefine.CardPoolType.optionPool)
    self.shopModel:getDraw();
    CommonHelper.GameFlowLog("feature_targeted_gacha_tab")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.gz_Button, self.OnClickHelp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.xz_Button, self.OnClickBuy)
    UITools.AddSelfClickHandle(self, uiElemsBinder.avatar_Frame, self.OnClickChange)
    Event.AddSelfListener(self,NetEvt.optionalPoolChooseUp,self.OnOptionalPoolChooseUp)
    Event.AddSelfListener(self,NetEvt.optionalPoolStart,self.OnOptionalPoolChooseUp)
end

function M:OnOptionalPoolChooseUp(data)
    self.activityModel:specialBag();
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.DrawSelfSelectedContent,EnumDefine.CardPoolType.optionPool);
    CommonHelper.GameFlowLog("feature_targeted_gacha_rules")
end

function M:OnClickBuy()
    if self.data.optionalPool.isStart then
        CommonHelper.GameFlowLog("feature_targeted_gacha_go")
    else
        CommonHelper.GameFlowLog("feature_targeted_gacha_choose")
    end
    local isPassed = self.activityModel:GetSpecialPacksIsPassed(self.data.bagType)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self.activityModel:specialBag();
        return
    end
    if self.data.optionalPool.isStart == false then
        local poolData = self.shopModel:GetAimPool(EnumDefine.CardPoolType.optionPool)
        if poolData and poolData.canCompensate then
            UIHelper.ShowView(UIViewDef.DrawNewbieCompensate,1,poolData)
        else
            UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedCardPool);
        end
    else
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,self.data.optionalPool.pool)
    end
end

function M:OnClickChange()
    CommonHelper.GameFlowLog("feature_targeted_gacha_change")
    local isPassed = self.activityModel:GetSpecialPacksIsPassed(self.data.bagType)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self.activityModel:specialBag();
        return
    end

    if self.shopModel:CheckOptionRoleAllOwn(self.data.optionalPool.chooseUpRole) then
        CommonHelper.ShowTips(i18NStr.selfpick_gacha_change_toast);
        return;
    end
    UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedRole,self.data.optionalPool.parentPool,1,self.data.optionalPool.chooseUpRole);
end

function M:RefreshBaseInfo()
    if self.data.optionalPool.isStart then
        self.uiElemsBinder.openTips:SetActive(false)
        self.uiElemsBinder.time:SetActive(true);
        local left = CommonHelper.GetRemainTime(self.data.expiredAt);
        self.uiElemsBinder.timeLeft.text = CommonHelper.GetLeftTime(left);
        local boyOrGirl = i18NStr.selfpick_gacha_female_role
        if self.data.optionalPool.parentPool == 4 then
            boyOrGirl = i18NStr.selfpick_gacha_male_role
        end
        self.uiElemsBinder.tips.text = string.format(boyOrGirl,i18NStr["role_name_"..self.data.optionalPool.chooseUpRole]);
        self.uiElemsBinder.btnText.text = i18NStr.selfpick_gacha_btn_draw;
        self.uiElemsBinder.avatar_Frame:SetActive(true);
        self.uiElemsBinder.avatar.sprite = UIHelper.LoadHeadSimple(self.data.optionalPool.chooseUpRole, 0,0, self.uiResLoaderCmptCache)
    else
        self.uiElemsBinder.openTips:SetActive(true)
        self.uiElemsBinder.time:SetActive(false);
        self.uiElemsBinder.tips.text = i18NStr.selfpick_gacha_subtitle;
        self.uiElemsBinder.btnText.text = i18NStr.selfpick_gacha_btn_choose;
        self.uiElemsBinder.avatar_Frame:SetActive(false);
    end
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
