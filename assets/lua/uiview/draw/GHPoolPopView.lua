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
---@class GHPoolPopViewBinder
---@field closeBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field sureBtn UnityEngine.GameObject
---@field cancleBtn UnityEngine.GameObject
---@field descText UnityEngine.UI.Text
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type GHPoolPopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
local roleIndexMap = {
    [1] = 10052,
    [2] = 10053,
    [3] = 10054,
    [4] = 10055,
    [5] = 10056,
}

function M:OnInit(viewGo)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
end

function M:OnShow(poolType,lastDrawRoleId,curRoleId)
    self.poolType = poolType
    self.lastDrawRoleId = lastDrawRoleId
    self.curRoleId = curRoleId
    local lastDrawRoleName = i18NStr["role_name_"..lastDrawRoleId]
    local curRoleName = i18NStr["role_name_"..curRoleId]
    self.uiElemsBinder.descText.text = string.format(i18NStr.DRAW_GH_POOL_TIPS_3,lastDrawRoleName,curRoleName)

    self.shopModel.curGhPoolDrawData = nil
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.sureBtn, self.OnClickSureBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickSureBtn()
    local selectIds = {}
    for i,roleId in pairs(roleIndexMap) do
        if roleId ~= self.lastDrawRoleId then
            table.insert(selectIds,roleId)
        end
    end
    self.shopModel:drawPoolChooseUp(self.poolType,selectIds,true)
    self:OnClickClose()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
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
