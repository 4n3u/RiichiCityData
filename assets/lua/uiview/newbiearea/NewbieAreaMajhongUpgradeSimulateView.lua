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
---@class NewbieAreaMajhongUpgradeSimulateViewBinder
---@field simulate UnityEngine.GameObject
---@field upgrade UnityEngine.GameObject
---@field title UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type NewbieAreaMajhongUpgradeSimulateViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type NewbieAreaModel
    self.newbieAreaModel = GameModules.ModelMgr:GetModel(EModelType.NewbieAreaModel)
    self.simulateBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.simulate)
    self.upgradeBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.upgrade)
    self.simulateTasksBinder = {};
    self.upgradeTasksBinder = {};
    for i, v in pairs(self.simulateBinder.tasks) do
        self.simulateTasksBinder[i] = CommonHelper.GetUIElemBinder(v);
    end
    for i, v in pairs(self.upgradeBinder.tasks) do
        self.upgradeTasksBinder[i] = CommonHelper.GetUIElemBinder(v);
    end
end

function M:OnShow(idx,isFirstShow)
    --self.timerTable = TimerTable.new()
    self.isFirstShow = isFirstShow
    self.curShowType = idx;
    self:RefreshViewInfo()
    self:PlayAnim();
    CommonHelper.GameFlowLog("newby_main_mahjong_view",idx-1)
end

function M:PlayAnim()
    self.uiElemsBinder.animRoot:SetActive(true);
    if self.isFirstShow then
        self.uiElemsBinder.animator:Play("NMUS_Child",0,0);
    else
        self.uiElemsBinder.animator:Play("NMUS",0,0);
    end
    self.isFirstShow = false;
end

function M:OnRefresh(idx,isFirstShow)
    self.isFirstShow = isFirstShow;
    self.curShowType = idx;
    self:RefreshViewInfo()
    self:PlayAnim();
end
function M:RefreshViewInfo()
    if self.curShowType == 4 then--模拟
        self.uiElemsBinder.simulate:SetActive(true)
        self.uiElemsBinder.upgrade:SetActive(false)
        self.uiElemsBinder.title.text = i18NStr.newcomer_Mahjong_tab4_title
    else
        self.uiElemsBinder.simulate:SetActive(false)
        self.uiElemsBinder.upgrade:SetActive(true)
        self.uiElemsBinder.title.text = i18NStr.newcomer_Mahjong_tab3_title
    end
    if self.newbieAreaModel:GetPromoteData() then
        self:RefreshData();
    else
        self.newbieAreaModel:newerPromoteInfo();
    end
end

function M:RefreshData()
    local datas = self.newbieAreaModel:GetPromoteData();
    local data = datas[self.curShowType-1];
    if data then
        local tasks = data.tasks;
        local taskBinder;
        if self.curShowType == 4 then--模拟
            taskBinder = self.simulateTasksBinder;
        else--强化
            taskBinder = self.upgradeTasksBinder;
        end
        for i, binder in pairs(taskBinder) do
            binder.ggbutton:SetActive(false);
            binder.qwbutton:SetActive(false);
            binder.lqbutton:SetActive(false);
            binder.collect:SetActive(false);
            binder.done:SetActive(false);
            if tasks[i] then
                local task = tasks[i];
                if task.status == EnumDefine.TaskStatus.Received then
                    binder.ggbutton:SetActive(true)
                    binder.done:SetActive(true);
                elseif task.status == EnumDefine.TaskStatus.Finish then
                    binder.lqbutton:SetActive(true)
                    binder.collect:SetActive(true);
                else
                    binder.qwbutton:SetActive(true)
                end
                binder.progress.text = "("..task.times .."/"..task.awardTimes..")";
                local award = task.award[1];
                binder.text.text = tostring(award.count)
                local cfg = Configuration.item_config[award.itemId];
                binder.icon.sprite = UIHelper.LoadItemIcon(cfg,1,self.uiResLoaderCmptCache)
                binder.icon:SetNativeSize()
            end
        end
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    Event.AddSelfListener(self, NetEvt.newerPromoteInfo, self.OnNewerPromoteInfo)
    for i, v in pairs(self.upgradeTasksBinder) do
        UITools.AddSelfClickHandleSafe(self,v.ggbutton,self.OnClickUpgradeGgbutton,i)
        UITools.AddSelfClickHandleSafe(self,v.qwbutton,self.OnClickUpgradeQwbutton,i)
        UITools.AddSelfClickHandleSafe(self,v.lqbutton,self.OnClickUpgradeLqbutton,i)
        UITools.AddSelfClickHandleSafe(self,v.rewardItem,self.OnClickReward,i)
    end
    for i, v in pairs(self.simulateTasksBinder) do
        UITools.AddSelfClickHandleSafe(self,v.ggbutton,self.OnClickSimulateGgbutton)
        UITools.AddSelfClickHandleSafe(self,v.qwbutton,self.OnClickSimulateQwbutton,i)
        UITools.AddSelfClickHandleSafe(self,v.lqbutton,self.OnClickSimulateLqbutton,i)
        UITools.AddSelfClickHandleSafe(self,v.rewardItem,self.OnClickReward,i)
    end
end

function M:OnClickReward(go, index)
    local datas = self.newbieAreaModel:GetPromoteData();
    local data = datas[self.curShowType-1];
    local task = data.tasks[index];
    CommonHelper.ShowItemTips(go, task.award[1].itemId,task.award[1].category,task.award[1].count)
end

function M:OnClickUpgradeGgbutton(go,index)
    local tab = 2;
    if index == 2 then
        tab = 3;
    end
    UIHelper.ShowView(UIViewDef.MahjongStudyMain,1,nil,tab)
    UIHelper.HideView(UIViewDef.NewbieAreaMajhongUpgrageMain)
end
function M:OnClickUpgradeQwbutton(go,index)
    local tab = 2;
    if index == 2 then
        tab = 3;
    end
    UIHelper.ShowView(UIViewDef.MahjongStudyMain,1,nil,tab)
    local datas = self.newbieAreaModel:GetPromoteData();
    local data = datas[self.curShowType-1];
    local task = data.tasks[index];
    CommonHelper.GameFlowLog("newby_main_mahjong_tab2_click",task.id);
    UIHelper.HideView(UIViewDef.NewbieAreaMajhongUpgrageMain)
end
function M:OnClickUpgradeLqbutton(go,index)
    local datas = self.newbieAreaModel:GetPromoteData();
    local data = datas[self.curShowType-1];
    local task = data.tasks[index];
    self.newbieAreaModel:newerPromoteReceive(task.id,0,task.award)
end
function M:OnClickSimulateGgbutton()
    UIHelper.ShowView(UIViewDef.MahjongStudyMain,2)
    UIHelper.HideView(UIViewDef.NewbieAreaMajhongUpgrageMain)
end
function M:OnClickSimulateQwbutton(go,index)
    UIHelper.ShowView(UIViewDef.MahjongStudyMain,2)
    local datas = self.newbieAreaModel:GetPromoteData();
    local data = datas[self.curShowType-1];
    local task = data.tasks[index];
    CommonHelper.GameFlowLog("newby_main_mahjong_tab3_click",task.id);
    UIHelper.HideView(UIViewDef.NewbieAreaMajhongUpgrageMain)
end
function M:OnClickSimulateLqbutton(go,index)
    local datas = self.newbieAreaModel:GetPromoteData();
    local data = datas[self.curShowType-1];
    local task = data.tasks[index];
    self.newbieAreaModel:newerPromoteReceive(task.id,0,task.award)
end

function M:OnNewerPromoteInfo(data)
    self:RefreshData()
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
    LocalizationUtil.UpdateUILanguage(self.simulateBinder)
    LocalizationUtil.UpdateUILanguage(self.upgradeBinder)
end

return M
