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
local TimerTable = require "Common/TimerTable"
local SpecialPackBase = require "UIView/GiftPack/SpecialPackBase"

local M = class(SpecialPackBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class SpecialPackSelfSelecedSkinViewBinder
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
    ---@type SpecialPackSelfSelecedSkinViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.super.OnInit(self, viewGo)
    self.prefs_key  = "specialpack_selfselected_skin"
    self.specialPackType  = EnumDefine.SpecialPackType.OptionalSkin
end

function M:SetPackData(data)
    ---@type SpecialBag
    self.data = data
    self.bagpack_type = data.bagType
end

function M:OnShow()
    self.super.OnShow(self)
    self.shopModel:optionalSkinGetChooseList()
    self.delayTimerTable = TimerTable.new()
    CommonHelper.GameFlowLog("feature_targeted_outfit_tab")
    CommonHelper.GameFlowLog("feature_targeted_outfit_display")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.gz_Button, self.OnClickHelp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.xz_Button, self.OnClickBuy)
    UITools.AddSelfClickHandle(self, uiElemsBinder.avatar_Frame, self.OnClickChange)
    Event.AddSelfListener(self, NetEvt.optionalSkinGetChooseList, self.OnGetSkinList)
    --Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    --Event.AddSelfListener(self, InternalEvt.receive_new_skin, self.OnReceiveNewSkin)

end

function M:OnGetSkinList(data)
    --if self.shopModel:CheckOptionSkinAllOwn() then
    --    local data = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.OptionalSkin)
    --    UIHelper.ShowView(UIViewDef.DrawNewbieCompensate,2,data)
    --end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedRuler);
    CommonHelper.GameFlowLog("feature_targeted_outfit_rules")
end

function M:OnClickBuy()
    local isPassed = self.activityModel:GetSpecialPacksIsPassed(self.data.bagType)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self.activityModel:specialBag();
        return
    end
    if self.shopModel:CheckOptionSkinAllOwn() then
        local data = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.OptionalSkin)
        UIHelper.ShowView(UIViewDef.DrawNewbieCompensate,2,data)
        return;
    end
    if self.data.optionalSkin.isStart then
        UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.skinFeatured,nil,nil,self.data.optionalSkin.chooseSkin)
        CommonHelper.GameFlowLog("feature_targeted_outfit_go")
    else
        UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedRole,nil,2,nil);
        CommonHelper.GameFlowLog("feature_targeted_outfit_choose")
    end
end

function M:OnClickChange()
    CommonHelper.GameFlowLog("feature_targeted_outfit_change")
    local isPassed = self.activityModel:GetSpecialPacksIsPassed(self.data.bagType)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self.activityModel:specialBag();
        return
    end
    if self.shopModel:CheckOptionSkinCanChange(self.data.optionalSkin.chooseSkin) then
        CommonHelper.ShowTips(i18NStr.selfpick_outfit_change_toast)
        return;
    end
    local skin_cfg_item = Configuration.role_skin_config[self.data.optionalSkin.chooseSkin]
    local roleId = skin_cfg_item.role_id
    UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedRole,nil,2,roleId,self.data.optionalSkin.chooseSkin);
end

function M:RefreshBaseInfo()
    if self.data.optionalSkin.isStart then
        self.uiElemsBinder.openTips:SetActive(false)
        self.uiElemsBinder.time:SetActive(true);
        local left = CommonHelper.GetRemainTime(self.data.expiredAt);
        self.uiElemsBinder.timeLeft.text = CommonHelper.GetLeftTime(left);
        local skin_cfg_item = Configuration.role_skin_config[self.data.optionalSkin.chooseSkin]
        self.uiElemsBinder.tips.text = string.format(i18NStr.selfpick_oufit_step2_outfit,i18NStr["role_name_"..skin_cfg_item.role_id],i18NStr["skin_name_"..self.data.optionalSkin.chooseSkin]);
        self.uiElemsBinder.btnText.text = i18NStr.selfpick_oufit_btn_buy;
        self.uiElemsBinder.avatar_Frame:SetActive(true);
        self.uiElemsBinder.avatar.sprite = UIHelper.LoadHeadSimple(skin_cfg_item.role_id, self.data.optionalSkin.chooseSkin,0, self.uiResLoaderCmptCache)
    else
        self.uiElemsBinder.openTips:SetActive(true)
        self.uiElemsBinder.time:SetActive(false);
        self.uiElemsBinder.tips.text = i18NStr.selfpick_oufit_subtitle;
        self.uiElemsBinder.btnText.text = i18NStr.selfpick_oufit_step2_btn;
        self.uiElemsBinder.avatar_Frame:SetActive(false);
    end
end

function M:ShowActivityFinishTips()
    self.activityModel:specialBag();
    UIHelper.ShowView(UIViewDef.Prompt, i18NStr.selfpick_oufit_end, nil, function()
    end, nil, nil, true, nil)
end

function M:OnReceiveNewSkin(skin_id)
    print("OnReceiveNewSkin ",skin_id,self.data.optionalSkin.chooseSkin);
    if skin_id == self.data.optionalSkin.chooseSkin then
        self.delayTimerTable:Append(self.ShowActivityFinishTips,1.2,1,self);
    end
end

function M:OnClose()
    if self.delayTimerTable then
        self.delayTimerTable:Clear()
        self.delayTimerTable = nil;
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
