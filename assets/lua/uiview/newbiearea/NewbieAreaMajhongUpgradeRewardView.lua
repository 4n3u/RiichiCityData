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

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class NewbieAreaMajhongUpgradeRewardViewBinder
---@field guideImg UnityEngine.UI.Image
---@field guideDesc UnityEngine.UI.Text
---@field title UnityEngine.UI.Text
---@field taskTitle UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type NewbieAreaMajhongUpgradeRewardViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type NewbieAreaModel
    self.newbieAreaModel = GameModules.ModelMgr:GetModel(EModelType.NewbieAreaModel)
    self.taskList = {};
    for i, v in pairs(self.uiElemsBinder.taskList) do
        self.taskList[i] = CommonHelper.GetUIElemBinder(v);
        local rewards = self.taskList[i].tools;
        self.taskList[i].rewardsItems = {};
        for k, reward in pairs(rewards) do
            self.taskList[i].rewardsItems[k] = CommonHelper.GetUIElemBinder(reward);
        end
    end
end

function M:OnShow(idx,isFirstShow)
    self.isFirstShow = isFirstShow
    if self.newbieAreaModel:GetPromoteData() then
        self:RefreshView();
    else
        self.newbieAreaModel:newerPromoteInfo();
    end
    self:PlayAnim();
    CommonHelper.GameFlowLog("newby_main_mahjong_view",idx-1)
end

function M:PlayAnim()
    self.uiElemsBinder.animRoot:SetActive(true);
    if self.isFirstShow then
        self.uiElemsBinder.animator:Play("NAMUR_Child",0,0);
    else
        self.uiElemsBinder.animator:Play("NAMUR",0,0);
    end
    self.isFirstShow = false;
end

function M:RefreshView()
    ---@type NewerPromoteModule[]
    local data = self.newbieAreaModel:GetPromoteData();
    for i, v in pairs(data) do
        local binders = self.taskList[i];
        local rewardBinders = binders.rewardsItems;
        for k, rewardItem in pairs(rewardBinders) do
            if v.awards[k] then
                binders.tools[k]:SetActive(true);
                if v.status == EnumDefine.TaskStatus.Finish then
                    rewardItem.collectFrame:SetActive(true)
                    rewardItem.done:SetActive(false)
                elseif v.status == EnumDefine.TaskStatus.Received then
                    rewardItem.collectFrame:SetActive(false)
                    rewardItem.done:SetActive(true)
                else
                    rewardItem.collectFrame:SetActive(false)
                    rewardItem.done:SetActive(false)
                end
                local item_cfg = Configuration.item_config[v.awards[k].itemId];
                rewardItem.icon.sprite = UIHelper.LoadItemIcon(item_cfg,1,self.uiResLoaderCmptCache)
                rewardItem.icon:SetNativeSize()
            else
                binders.tools[k]:SetActive(false);
            end
            local taskCount = #v.tasks;
            local finishIndex = 0;
            for _i, obj in pairs(binders.progress) do
                local parent = obj.transform.parent.gameObject;
                if _i > taskCount then
                    parent:SetActive(false)
                else
                    parent:SetActive(true)
                    obj:SetActive(false)
                    ---@type TaskProgress
                    local task = v.tasks[_i];
                    if task.status == EnumDefine.TaskStatus.Received then
                        finishIndex = finishIndex + 1;
                        binders.progress[finishIndex]:SetActive(true)
                    end
                end
            end
        end
    end
end

--订阅事件
function M:OnInitEvent()
    for i, v in pairs(self.taskList) do
        UITools.AddSelfClickHandleSafe(self,v.obj, self.OnClickTask,i+1);
        for k, rewardItem in pairs(v.tools) do
            UITools.AddSelfClickHandleSafe(self,rewardItem, self.OnClickReward,i,k);
        end
    end
    Event.AddSelfListener(self, NetEvt.newerPromoteInfo, self.ShowNewPromoteInfo)
end

function M:OnClickReward(go,idx,rewardIdx)
    ---@type NewerPromoteModule[]
    local datas = self.newbieAreaModel:GetPromoteData();
    if datas[idx].status == EnumDefine.TaskStatus.Finish then
        self.newbieAreaModel:newerPromoteReceive(datas[idx].id,1,datas[idx].awards)
    else
        local award = datas[idx].awards[rewardIdx];
        CommonHelper.ShowItemTips(go, award.itemId,award.category,award.count)
    end
end

---@param data NewerPromoteInfo
function M:ShowNewPromoteInfo(data)
    self:RefreshView();
end

function M:OnClickTask(go,idx)
    self.ParentView:GotoPage(idx);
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
