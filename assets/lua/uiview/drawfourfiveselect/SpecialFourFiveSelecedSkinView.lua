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
---@class SpecialFourFiveSelecedSkinViewBinder
---@field gz_Button UnityEngine.GameObject
---@field xz_Button UnityEngine.GameObject
---@field btnText UnityEngine.UI.Text
---@field timeLeft UnityEngine.UI.Text
---@field logo UnityEngine.UI.Image
---@field openText UnityEngine.UI.Text
---@field tips UnityEngine.UI.Text
---@field openTips UnityEngine.GameObject
---@field avatar_Frame UnityEngine.GameObject
---@field avatarone UnityEngine.UI.Image
---@field avatartwo UnityEngine.UI.Image
---@field change UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type SpecialFourFiveSelecedSkinViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.super.OnInit(self, viewGo)
    self.prefs_key = PrefsKey.specialpack_tabkey_155
    self.specialPackType = EnumDefine.SpecialPackType.FourFiveSelectedSkin
end

function M:SetPackData(data)
    ---@type SpecialBag
    self.data = data
    self.bagpack_type = data.bagType
end

function M:GetOptionalSkinData()
    return self.data and self.data.optionalSkin
end

function M:GetChooseSkins()
    local optionalSkin = self:GetOptionalSkinData()
    if optionalSkin == nil then
        return {}
    end
    if optionalSkin.chooseSkins then
        return optionalSkin.chooseSkins
    end
    return {}
end

function M:IsSelected()
    local optionalSkin = self:GetOptionalSkinData()
    return optionalSkin and optionalSkin.isStart == true and #self:GetChooseSkins() > 0
end

function M:IsActivityPassed()
    if self.activityModel and self.activityModel.GetSpecialPacksIsPassed then
        return self.activityModel:GetSpecialPacksIsPassed(self.specialPackType)
    end
    return false
end

function M:GetSkinRoleId(skinId)
    local skinCfg = skinId and Configuration.role_skin_config[skinId]
    return skinCfg and skinCfg.role_id
end

function M:GetSkinName(skinId)
    return skinId and (i18NStr["skin_name_" .. skinId] or "") or ""
end

function M:RefreshSkinAvatars(skinIds)
    local skinIds = skinIds or {}
    local skinNum = #skinIds
    local isSelected = self:IsSelected()
    if skinNum == 1 then
        self.uiElemsBinder.avatar_Frame:SetActive(false)
        self.uiElemsBinder.avatar_FrameOne:SetActive(true)
    elseif skinNum >= 2 then
        self.uiElemsBinder.avatar_Frame:SetActive(true)
        self.uiElemsBinder.avatar_FrameOne:SetActive(false)
    else
        self.uiElemsBinder.avatar_Frame:SetActive(false)
        self.uiElemsBinder.avatar_FrameOne:SetActive(false)
    end
    if not isSelected then
        return
    end

    if skinNum == 1 then
        local skinId1 = skinIds[1]
        local roleId1 = self:GetSkinRoleId(skinId1)
        self.uiElemsBinder.oneAvatar.sprite = UIHelper.LoadHeadSimple(roleId1, skinId1,0, self.uiResLoaderCmptCache)
        self.uiElemsBinder.change.text = i18NStr.selfpick_gacha_btn_change
    elseif skinNum >= 2 then
        local skinId1 = skinIds[1]
        local skinId2 = skinIds[2]
        local roleId1 = self:GetSkinRoleId(skinId1)
        local roleId2 = self:GetSkinRoleId(skinId2)
        if self.uiElemsBinder.avatarone and roleId1 then
            self.uiElemsBinder.avatarone.sprite = UIHelper.LoadHeadSimple(roleId1, skinId1, 0, self.uiResLoaderCmptCache)
        end
        if self.uiElemsBinder.avatartwo and roleId2 then
            self.uiElemsBinder.avatartwo.sprite = UIHelper.LoadHeadSimple(roleId2, skinId2, 0, self.uiResLoaderCmptCache)
        end
        self.uiElemsBinder.onechange.text = i18NStr.selfpick_gacha_btn_change
    end
end

function M:RefreshBaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local isSelected = self:IsSelected()
    local skinIds = self.data.optionalSkin.chooseSkins

    --[[if uiElemsBinder.openTips then
        uiElemsBinder.openTips:SetActive(not isSelected)
    end]]
    if uiElemsBinder.btnText then
        uiElemsBinder.btnText.text = isSelected and (i18NStr.selfpick_oufit_btn_buy or uiElemsBinder.btnText.text)
                or (i18NStr.selfpick_oufit_step2_btn or uiElemsBinder.btnText.text)
    end
    --[[if uiElemsBinder.openText then
        uiElemsBinder.openText.text = i18NStr.activity_45rd_selfpick_outfit_tip1 or uiElemsBinder.openText.text
    end]]
    uiElemsBinder.openText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_45rd_selfpick_gacha_time)
    if uiElemsBinder.tips then
        if isSelected then
            local names = {}
            for _, skinId in ipairs(skinIds) do
                table.insert(names, self:GetSkinName(skinId))
            end
            if #names > 1 then
                uiElemsBinder.tips.text = string.format(i18NStr.activity_45rd_selfpick_gacha_select_who, names[1], names[2])
            else
                uiElemsBinder.tips.text = string.format(i18NStr.activity_45rd_selfpick_oufit_select_one, names[1])
            end
        else
            uiElemsBinder.tips.text = i18NStr.activity_45rd_selfpick_outfit_subtitle or uiElemsBinder.tips.text
        end
    end
    if uiElemsBinder.timeLeft and uiElemsBinder.timeLeft.text ~= nil and self.data and self.data.expiredAt then
        local left = CommonHelper.GetRemainTime(self.data.expiredAt)
        uiElemsBinder.timeLeft.text = CommonHelper.GetLeftTime(left)
    end

    self:RefreshSkinAvatars(skinIds)
end

function M:OnShow()
    self.super.OnShow(self)
    if self:IsActivityPassed() then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self.activityModel:specialBag()
        return
    end
    self.shopModel:dualSkinGetChooseList()
    self.delayTimerTable = TimerTable.new()
    CommonHelper.GameFlowLog("activity_45rd_rec_self_outfit_tab_click")
    CommonHelper.GameFlowLog("activity_45rd_rec_self_outfit_pop_show")
end

function M:AddClickHandle(go, handler)
    if go == nil then
        return
    end
    UITools.AddSelfClickHandle(self, go.gameObject or go, handler)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    self:AddClickHandle(uiElemsBinder.gz_Button, self.OnClickHelp)
    self:AddClickHandle(uiElemsBinder.xz_Button, self.OnClickBuy)
    self:AddClickHandle(uiElemsBinder.avatar_Frame, self.OnClickChange)
    self:AddClickHandle(uiElemsBinder.avatar_FrameOne, self.OnClickChange)
--[[    Event.AddSelfListener(self, NetEvt.optionalSkinGetChooseList, self.OnOptionalSkinGetChooseList)
    Event.AddSelfListener(self, NetEvt.optionalSkinStart, self.OnOptionalSkinChanged)
    Event.AddSelfListener(self, NetEvt.optionalSkinChoose, self.OnOptionalSkinChanged)]]
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickHelp()
    CommonHelper.GameFlowLog("activity_45rd_rec_self_outfit_rule_click")
    UIHelper.ShowView(UIViewDef.DrawFourFiveSelectedRuler, self:GetOptionalSkinData() and self:GetOptionalSkinData().activityId)
end

function M:OnClickBuy()
    if self:IsActivityPassed() then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self.activityModel:specialBag()
        return
    end
    local isAllOwn,remainSkinState,onlyOneRoleId,onlyOneSkinId  = self.shopModel:CheckDualSkinAllOwn()
    if isAllOwn then
        local data = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.FourFiveSelectedSkin)
        UIHelper.ShowView(UIViewDef.DrawNewbieCompensate,4,data)
        return
    end

    if self.data.optionalSkin.isStart then
        UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.skinFeatured,nil,nil,self.data.optionalSkin.chooseSkins[1])
        CommonHelper.GameFlowLog("activity_45rd_rec_self_outfit_go_buy_click")
    else
        UIHelper.ShowView(UIViewDef.DrawFourFiveChooseSkinOrRole,nil,2,onlyOneRoleId,onlyOneSkinId,nil,remainSkinState)
        CommonHelper.GameFlowLog("activity_45rd_rec_self_outfit_select_outfit_click")
    end
end

function M:OnClickChange()
    CommonHelper.GameFlowLog("activity_45rd_rec_self_outfit_switch_outfit_click")
    local isPassed = self.activityModel:GetSpecialPacksIsPassed(self.data.bagType)
    if isPassed then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        self.activityModel:specialBag();
        return
    end
    if self.shopModel:CheckDualSkinCanChange(self.data.optionalSkin.chooseSkins) then
        CommonHelper.ShowTips(i18NStr.selfpick_outfit_change_toast)
        return
    end
    local selectSkinId = self.data.optionalSkin.jumpSkinId or self.data.optionalSkin.chooseSkins[1]
    local skin_cfg_item = Configuration.role_skin_config[selectSkinId]
    local roleId = skin_cfg_item.role_id
    UIHelper.ShowView(UIViewDef.DrawFourFiveChooseSkinOrRole,nil,2,roleId,selectSkinId,self.data.optionalSkin.chooseSkins,self.data.optionalSkin.remainSkinNum)
end

function M:OnOptionalSkinGetChooseList(data, req_data)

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