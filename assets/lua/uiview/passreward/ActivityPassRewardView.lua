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

local passRewardSkinIds = {1001404,1001305,1000504,1002904,1000305}

local passRewardRoleIds = {10014,10013,10005,10029,10003}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityPassRewardViewBinder
---@field joinBtn UnityEngine.GameObject
---@field timeDesc UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type ActivityPassRewardViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.joinBtn, self.OnClickJoinBtn)
    for i,rewardGo in pairs(self.uiElemsBinder.rewardList) do
        UITools.AddSelfClickHandle(self, rewardGo, self.OnClickRewardGo,i)
    end
    for i,roleHeadGo in pairs(self.uiElemsBinder.roleHeadGo) do
        UITools.AddSelfClickHandle(self, roleHeadGo, self.OnClickRoleHeadGoGo,i)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickRoleHeadGoGo(go,index)
    local skinId = passRewardSkinIds[index]
    local roleId = passRewardRoleIds[index]
    UIHelper.ShowView(UIViewDef.RoleSkin, skinId,roleId,0)
end

function M:OnClickRewardGo(go,index)
    if index == 1 then
        UIHelper.ShowView(UIViewDef.RoleSkin, 1000706,10007,0)
    elseif index == 2 then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 14352, num = 1}, go.transform.position)
    elseif index == 3 then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 15218, num = 1}, go.transform.position)
    elseif index == 4 then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 17022, num = 1}, go.transform.position)
    end
end

function M:OnClickJoinBtn()
    ---@type PassRewardModel
    local PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
    if PassRewardModel:CheckSelfActivityEnd() then
        return
    end
    UIHelper.ShowView(UIViewDef.PassRewardMain)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.rewardTitle.text = i18NStr.MANUSCRIPT_Reward_Description
    uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.MANUSCRIPT_TIME)
end

return M
