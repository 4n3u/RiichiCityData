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
---@class DrawNewbieRoleSelectViewBinder
---@field closeBtn UnityEngine.GameObject
---@field titleTxt UnityEngine.UI.Text
---@field okTxt UnityEngine.UI.Text
---@field newPoolNotGetText UnityEngine.UI.Text
---@field okbtn ButtonAnimation
---@field poster UnityEngine.UI.Image
---@field shopName UnityEngine.UI.Text
---@field shopDesc UnityEngine.UI.Text
---@field priceName UnityEngine.Component
---@field costIcon UnityEngine.Component
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type DrawNewbieRoleSelectViewBinder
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
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(roleData)
    ---@type optionalPoolUpInfo
    self.optionRoleData = roleData
    local uiElemsBinder = self.uiElemsBinder

    UIHelper.LoadRoleImg(self.optionRoleData.itemId, 0,0, self.uiResLoaderCmptCache, uiElemsBinder.poster, EnumDefine.ShowRolePanel.AnnualReportHead)
    uiElemsBinder.shopName.text = i18NStr["role_name_"..self.optionRoleData.itemId]
    if self.optionRoleData.parentPool == 4 then--男池
        uiElemsBinder.shopDesc.text = i18NStr.selfpick_gacha_step3_male
    else
        uiElemsBinder.shopDesc.text = i18NStr.selfpick_gacha_step3_female
    end
    CommonHelper.GameFlowLog("gacha_targeted_choose_char_confirm_popup")

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfButtonClick(self,uiElemsBinder.okbtn,self.OnClickOk)
    Event.AddSelfListener(self,NetEvt.optionalPoolChooseUp,self.OnOptionalPoolChooseUp)
    Event.AddSelfListener(self,NetEvt.optionalPoolStart,self.OnOptionalPoolChooseUp)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    local poolData = self.shopModel:GetAimPool(EnumDefine.CardPoolType.optionPool);
    if poolData.isStart then
        self.shopModel:optionalPoolChooseUp(EnumDefine.CardPoolType.optionPool,self.optionRoleData.itemId)
    else
        self.shopModel:optionalPoolStart(EnumDefine.CardPoolType.optionPool,0,self.optionRoleData.parentPool,self.optionRoleData.itemId)
    end
    CommonHelper.GameFlowLog("gacha_targeted_choose_char_confirm_popup_btn")
end

---@param data optionalPoolStartInfo
function M:OnOptionalPoolChooseUp(data)
    self:Close()
    self.shopModel:getDraw();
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
