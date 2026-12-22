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
---@class ActivityAIChallengePopViewBinder
---@field activityImg UnityEngine.GameObject
---@field goTxt UnityEngine.UI.Text
---@field gotoBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ActivityAIChallengePopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(cb)
    --self.timerTable = TimerTable.new()
    self.cb=cb
    if self.cb ~= nil then
        self.cb()
    end

end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder=self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.gotoBtn,self.OnClickGo)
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

-------------------事件-------------------------------------

function M:OnClickClose()
    self:Close();
end

function M:OnClickGo()
    if self.activityModel == nil then
        ---@type ActivityModel
        self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    end
    local activity_data=self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.AIChallenge)
    if activity_data then
        --CommonHelper.GameFlowLog("activity_sg_test_icon_click")
        --UIHelper.ShowView(UIViewDef.Activity,activity_data)
        local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.AIChallenge)
        UIHelper.ShowView(UIViewDef.ActivityAIChallengeMain, activity_data)
    end
    --CommonHelper.GameFlowLog("activity_aichallenge_activity_click")

    self:Close();
end

return M
