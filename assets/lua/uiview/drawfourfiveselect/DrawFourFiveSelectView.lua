--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)
local MAX_UP_ROLE_COUNT = 2
local MALE_PARENT_POOL = EnumDefine.CardPoolType.CommonMale

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DrawFourFiveSelectViewBinder
---@field closeBtn UnityEngine.GameObject
---@field titleTxt UnityEngine.UI.Text
---@field okTxt UnityEngine.UI.Text
---@field newPoolNotGetText UnityEngine.UI.Text
---@field okbtn ButtonAnimation
---@field poster UnityEngine.UI.Image
---@field shopName UnityEngine.UI.Text
---@field shopDesc UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator
---@field pagenumbertext UnityEngine.UI.Text
---@field right_Button UnityEngine.GameObject
---@field left_Button UnityEngine.GameObject
---@field postertwo UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type DrawFourFiveSelectViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.roleDatas = {}
    self.curPage = 1
    self.confirmCallback = nil
end

function M:OnShow(roleDatas, confirmCallback, parentPoolId)
    self.roleDatas = roleDatas or {}
    self.confirmCallback = confirmCallback
    self.parentPoolId = parentPoolId
    self.curPage = 1
    self:RefreshInfo()
    if #self.roleDatas > 1 then
        self.timerTable = TimerTable.new()
        self.timerTable:Append(function()
            self:OnClickRight()
        end,3,1)
    end
end

function M:GetCurRoleData()
    return self.roleDatas[self.curPage]
end

function M:GetRoleId(data)
    return data and (data.itemId or data.roleId)
end

function M:RefreshInfo()
    local uiElemsBinder = self.uiElemsBinder
    local data = self:GetCurRoleData()
    local roleId = self:GetRoleId(data)
    uiElemsBinder.okTxt.text = i18NStr.activity_45rd_selfpick_gacha_btn_confirm_select
    if uiElemsBinder.newPoolNotGetText then
        uiElemsBinder.newPoolNotGetText.text = i18NStr.activity_45rd_selfpick_gacha_tip_confirm_note or i18NStr.selfpick_gacha_step3_text or ""
    end
    if uiElemsBinder.pagenumbertext then
        uiElemsBinder.pagenumbertext.text = string.format("%s/" .. MAX_UP_ROLE_COUNT, self.curPage)
    end
    local firstRoleId = self:GetRoleId(self.roleDatas[1])
    local secondRoleId = self:GetRoleId(self.roleDatas[2])
    if uiElemsBinder.poster then
        uiElemsBinder.poster.gameObject:SetActive(self.curPage == 1)
        if firstRoleId ~= nil then
            UIHelper.LoadRoleImg(firstRoleId, 0, 0, self.uiResLoaderCmptCache, uiElemsBinder.poster, EnumDefine.ShowRolePanel.AnnualReportHead)
        end
    end
    if uiElemsBinder.postertwo then
        uiElemsBinder.postertwo.gameObject:SetActive(self.curPage == 2)
        if secondRoleId ~= nil then
            UIHelper.LoadRoleImg(secondRoleId, 0, 0, self.uiResLoaderCmptCache, uiElemsBinder.postertwo, EnumDefine.ShowRolePanel.AnnualReportHead)
        end
    end
    if roleId ~= nil then
        if uiElemsBinder.shopName then
            uiElemsBinder.shopName.text = i18NStr["role_name_" .. roleId] or CommonHelper.GetRoleDefaultNickName(roleId, 0)
        end
        if uiElemsBinder.shopDesc then
            local parentPool = data and data.parentPool or self.parentPoolId
            if parentPool == MALE_PARENT_POOL then
                uiElemsBinder.shopDesc.text = i18NStr.activity_45rd_selfpick_gacha_type2 or i18NStr.selfpick_gacha_step3_male
            else
                uiElemsBinder.shopDesc.text = i18NStr.activity_45rd_selfpick_gacha_type1 or i18NStr.selfpick_gacha_step3_female
            end
        end
    end

    uiElemsBinder.left_Button.gameObject:SetActive(self.curPage > 1)
    uiElemsBinder.right_Button.gameObject:SetActive(self.curPage < MAX_UP_ROLE_COUNT)
    uiElemsBinder.okbtn:SetState(self.isAllLook and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray)

    self.uiElemsBinder.posterAnimator:Play("ACPP_TaskItem",0,0)
    CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_up_confirm_pop_show",self.curPage)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.left_Button, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.right_Button, self.OnClickRight)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okbtn, self.OnClickOk)
end

function M:OnClickLeft()
    if self.curPage <= 1 then
        return
    end
    self.curPage = self.curPage - 1
    self:RefreshInfo()
end

function M:OnClickRight()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.curPage >= MAX_UP_ROLE_COUNT then
        return
    end
    self.curPage = self.curPage + 1
    if self.curPage >= MAX_UP_ROLE_COUNT then
        self.isAllLook = true
    end
    self:RefreshInfo()
end

function M:OnClickOk()
    if not self.isAllLook then
        CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_gacha_tip_check_char_before_confirm)
        return
    end
    CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_up_pop_confirm_click")
    if self.confirmCallback then
        self.confirmCallback()
    end
    self:Close()
end

function M:OnClickClose()
    if self.uiElemsBinder.animator then
        self.uiElemsBinder.animator:Play("close_common")
        self:DelayClose(GameParam.NormalPopDelayTime)
    else
        self:Close()
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.isAllLook = false
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M