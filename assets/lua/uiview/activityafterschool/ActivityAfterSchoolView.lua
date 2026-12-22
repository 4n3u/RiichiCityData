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

local itemsMap = {10906,10007,32003}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityAfterSchoolViewBinder
---@field jumpBtn UnityEngine.GameObject
---@field logo UnityEngine.UI.Image
---@field titleText UnityEngine.UI.Text
---@field activityTimeText UnityEngine.UI.Text
---@field jumpBtnText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type ActivityAfterSchoolViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow(activityData)
    self.activityData = activityData
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.jumpBtn, self.OnClickJumpBtn)
    for index,itemGo in pairs(uiElemsBinder.rewardList) do
        UITools.AddSelfClickHandle(self, itemGo, self.OnClickItemGo,index)
    end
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

function M:OnClickJumpBtn()
    CommonHelper.GameFlowLog("activity_school_display")
    UIHelper.ShowView(UIViewDef.ActivityAfterSchoolMain,self.activityData)
end

function M:OnClickItemGo(go,index)
    if index == 1 then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, itemsMap[index], go.transform.position)
    else
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemsMap[index], num = 1}, go.transform.position)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    local serverTime = CommonHelper.GetCurrSrvTime()

    local activity_data =  self.activityModel:GetActivityData(EnumDefine.ActivityType.AfterSchool)
    if serverTime > activity_data.endTime then
        uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_afterschool_time_003)
    else
        uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_afterschool_time_002)
    end
end

return M
