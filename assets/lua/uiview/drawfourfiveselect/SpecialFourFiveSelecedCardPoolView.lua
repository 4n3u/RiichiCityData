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
local MAX_UP_ROLE_COUNT = 2
local MALE_PARENT_POOL = EnumDefine.CardPoolType.CommonMale

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class SpecialFourFiveSelecedCardPoolViewBinder
---@field gz_Button UnityEngine.GameObject
---@field xz_Button UnityEngine.GameObject
---@field btnText UnityEngine.UI.Text
---@field timeLeft UnityEngine.Component
---@field avatar UnityEngine.UI.Image
---@field logo UnityEngine.UI.Image
---@field change UnityEngine.UI.Text
---@field avatar_Frame UnityEngine.GameObject
---@field openText UnityEngine.UI.Text
---@field tips UnityEngine.UI.Text
---@field openTips UnityEngine.GameObject
---@field avatartwo UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type SpecialFourFiveSelecedCardPoolViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.super.OnInit(self, viewGo)
    self.prefs_key = PrefsKey.specialpack_tabkey_154
    self.specialPackType = EnumDefine.SpecialPackType.FourFiveSelectedCardPool
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
end

function M:SetPackData(data)
    ---@type SpecialBag
    self.data = data
    self.bagpack_type = data.bagType
end

function M:GetPoolData()
    return self.shopModel and self.shopModel:GetAimPool(EnumDefine.CardPoolType.FourFivethDoubleUP)
end

function M:GetRoleName(roleId)
    return roleId and (i18NStr["role_name_" .. roleId] or "") or ""
end

function M:GetParentPool()
    if self.data and self.data.optionalPool then
        return self.data.optionalPool.parentPool
    end
    return nil
end

function M:GetParentPoolName(parentPool)
    if parentPool == MALE_PARENT_POOL then
        return i18NStr.DRAW_POOL_8 or ""
    end
    return i18NStr.DRAW_POOL_9 or ""
end

function M:IsActivityPassed()
    if self.activityModel and self.activityModel.GetSpecialPacksIsPassed then
        return self.activityModel:GetSpecialPacksIsPassed(self.specialPackType)
    end
    return false
end

function M:IsSelected()
    return self.data.optionalPool.isStart
end

function M:RefreshRoleAvatars()
    local ups = self.data.optionalPool.chooseUpRoles or {}
    local isSelected = self:IsSelected()
    if self.uiElemsBinder.avatar_Frame then
        self.uiElemsBinder.avatar_Frame:SetActive(isSelected)
    end
    if not isSelected then
        return
    end

    local roleId1 = ups[1]
    local roleId2 = ups[2]
    if self.uiElemsBinder.avatar and roleId1 then
        self.uiElemsBinder.avatar.sprite = UIHelper.LoadHeadSimple(roleId1, 0, 0, self.uiResLoaderCmptCache)
    end
    if self.uiElemsBinder.avatartwo and roleId2 then
        self.uiElemsBinder.avatartwo.sprite = UIHelper.LoadHeadSimple(roleId2, 0, 0, self.uiResLoaderCmptCache)
    end
end

function M:RefreshBaseInfo()
    local chooseUpRoles = self.data.optionalPool.chooseUpRoles or {}
    local isSelected = self:IsSelected()
    local uiElemsBinder = self.uiElemsBinder
    --uiElemsBinder.openTips:SetActive(isSelected)
    uiElemsBinder.btnText.text = isSelected and i18NStr.selfpick_gacha_btn_draw or i18NStr.selfpick_gacha_btn_choose
    uiElemsBinder.openText.text = i18NStr.activity_45rd_selfpick_gacha_subtitle or uiElemsBinder.openText.text
    --[[if self.data and self.data.expiredAt then
        local left = CommonHelper.GetRemainTime(self.data.expiredAt)
        uiElemsBinder.openText.text = CommonHelper.GetLeftTime(left)
    end]]
    uiElemsBinder.openText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_45rd_selfpick_gacha_time)

    if isSelected then
        local roleId1 = chooseUpRoles[1]
        local roleId2 = chooseUpRoles[2]
        uiElemsBinder.tips.text = string.format(i18NStr.activity_45rd_selfpick_gacha_select_who, self:GetRoleName(roleId1), self:GetRoleName(roleId2))
    else
        uiElemsBinder.tips.text = i18NStr.activity_45rd_selfpick_gacha_subtitle or uiElemsBinder.tips.text
    end
    self:RefreshRoleAvatars()
end

function M:OnShow()
    if self:IsActivityPassed() then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self.activityModel:specialBag()
        return
    end
    self:RefreshBaseInfo()
    local red = csharp.CryptoPrefs.GetInt(self.prefs_key, 0)
    if red == 0 then
        csharp.CryptoPrefs.SetInt(self.prefs_key, 1)
        Event.Brocast(InternalEvt.refresh_local_special_redpoint)
    end
    CommonHelper.GameFlowLog("activity_45rd_rec_dir_recruit_tab_click")
    CommonHelper.GameFlowLog("activity_45rd_rec_dir_recruit_pop_show")
end

function M:AddClickHandle(go, handler)
    if go == nil then
        return
    end
    UITools.AddSelfClickHandle(self, go.gameObject or go, handler)
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    self:AddClickHandle(uiElemsBinder.gz_Button, self.OnClickHelp)
    self:AddClickHandle(uiElemsBinder.xz_Button, self.OnClickBuy)
    self:AddClickHandle(uiElemsBinder.avatar_Frame, self.OnClickChange)
    Event.AddSelfListener(self, NetEvt.dualUpPoolStart, self.OnDualPoolChooseUp)
    Event.AddSelfListener(self, NetEvt.dualUpPoolChooseUp, self.OnDualPoolChooseUp)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnDualPoolChooseUp(data)
    self.activityModel:specialBag()
end

function M:OnClickHelp()
    CommonHelper.GameFlowLog("activity_45rd_rec_dir_recruit_rule_click")
    UIHelper.ShowView(UIViewDef.DrawFourFiveSelectedContent)
end

function M:OnClickBuy()
    if self:IsActivityPassed() then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        if self.activityModel then
            self.activityModel:specialBag()
        end
        return
    end
    local poolData = self:GetPoolData()
    if self:IsSelected() then
        CommonHelper.GameFlowLog("activity_45rd_rec_dir_recruit_go_recruit_click")
        UIHelper.ShowView(UIViewDef.Draw, nil, nil, EnumDefine.CardPoolType.FourFivethDoubleUP)
    elseif poolData and poolData.canCompensate then
        UIHelper.ShowView(UIViewDef.DrawNewbieCompensate, 3, poolData)
    else
        CommonHelper.GameFlowLog("activity_45rd_rec_dir_recruit_select_char_click")
        UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedCardPool, EnumDefine.CardPoolType.FourFivethDoubleUP)
    end
end

function M:OnClickChange()
    if self:IsActivityPassed() then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        if self.activityModel then
            self.activityModel:specialBag()
        end
        return
    end

    if not self:IsSelected() then
        logError("error! change btn not be show")
        return
    end
    if not self.data.optionalPool.canChangeUPs then -- self.shopModel:CheckDualRoleAllOwn(self.data.optionalPool.chooseUpRoles) then
        CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_gacha_change_toast);
        return;
    end
    CommonHelper.GameFlowLog("activity_45rd_rec_dir_recruit_switch_char_click")
    --UIHelper.ShowView(UIViewDef.DrawFourFiveUpRole, self:GetParentPool(poolData), EnumDefine.CardPoolType.FourFivethDoubleUP)
    UIHelper.ShowView(UIViewDef.DrawFourFiveChooseSkinOrRole, self:GetParentPool(),1,roleId,0)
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
