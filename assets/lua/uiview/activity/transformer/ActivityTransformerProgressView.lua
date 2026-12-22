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
---@class ActivityTransformerProgressViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field progressText UnityEngine.UI.Text
---@field sliderImg UnityEngine.UI.Image

function M:OnBindVariable()
    ---@type ActivityTransformerProgressViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type ActivityTransformerModel
    self.ActivityTransformerModel = GameModules.ModelMgr:GetModel(EModelType.ActivityTransformerModel)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.rewardBinders = {}
    for i,go in pairs(self.uiElemsBinder.rewardList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        table.insert(self.rewardBinders,binder)
    end
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.ActivityTransformerModel:transformerActivityProgressInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)

    for index,binder in pairs(self.rewardBinders) do
        UITools.AddSelfClickHandle(self, binder.rewardClick, self.OnClickRewardClick,index)
    end

    Event.AddSelfListener(self, NetEvt.transformerActivityReceiveProgress, self.OnTransformerActivityReceiveProgress)
    Event.AddSelfListener(self, NetEvt.transformerActivityProgressInfo, self.RefershView)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnTransformerActivityReceiveProgress()
    self.ActivityTransformerModel:transformerActivityProgressInfo()
end

function M:RefershView()
    ---@type TransformerProgressInfoData
    self.giftPageData = self.ActivityTransformerModel:GetTransformerProgressInfoData()
    local fullTasksData = self.giftPageData.progressList
    if fullTasksData == nil then
        return
    end
    local maxTime = self.giftPageData.progressList[4].awardTimes
    for idx,binder in pairs(self.rewardBinders or {}) do
        local task_data = fullTasksData[idx]
        binder.normalIcon:SetActive(task_data.status == EnumDefine.TaskStatus.Todo)
        binder.lightIcon:SetActive(task_data.status == EnumDefine.TaskStatus.Finish)
        binder.getedIcon:SetActive(task_data.status == EnumDefine.TaskStatus.Received)
        binder.rewardText.text = task_data.rate.."%"
    end
    local preValue = self.giftPageData.allTimes / maxTime
    self.uiElemsBinder.progressText.text = self:FormatePercentNum(self.giftPageData.allTimes / maxTime)
    self.uiElemsBinder.sliderImg.fillAmount = preValue
end

--[[
    保留2位小数
]]
function M:FormatePercentNum(num)
    if num == 0 then
        return "0%"
    end
    return string.format("%.2f%%", num * 100)
end

function M:OnClickRewardClick(go,index)
    ---@type commonProgressInfo
    local taskData = self.giftPageData.progressList[index]
    if taskData.status == EnumDefine.TaskStatus.Finish then
        self.ActivityTransformerModel:transformerActivityReceiveProgress(taskData.id,taskData.awardList)
    else
        local rewardData = taskData.awardList
        local pos = go.transform.position
        pos.y = pos.y + 0.25
        local isGeted = taskData.status == EnumDefine.TaskStatus.Received
        UIHelper.ShowView(UIViewDef.CommActivityGiftTip,rewardData,pos,isGeted)
    end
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
