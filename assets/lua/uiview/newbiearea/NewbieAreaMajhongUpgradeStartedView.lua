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

local review_cfg = {
    [4] = {
        name = "guide_new_06_title",
        show_type = 2,
        poster = "stu_poster_04",
        desc = "guide_new_06_desc",
        stage = 8,
        num = 4,
        log = 6,
    },

    [7] = {
        name = "guide_new_10_title",
        show_type = 2,
        poster = "stu_poster_07_1",
        desc = "guide_new_10_desc",
        stage = 11,
        num = 7,
        log = 10,
    },
    [8] = {
        name = "guide_new_11_title",
        show_type = 2,
        poster = "stu_poster_07_2",
        desc = "guide_new_11_desc",
        stage = 12,
        num = 7,
        log = 11,
    },
}
local guideChapter = {4,8,7};--章节对应的引导索引
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class NewbieAreaMajhongUpgradeStartedViewBinder
---@field otherbutton UnityEngine.GameObject
---@field scorebutton UnityEngine.GameObject
---@field zhentingbutton UnityEngine.GameObject
---@field tablebutton UnityEngine.GameObject
---@field yIbutton UnityEngine.GameObject
---@field hePaibutton UnityEngine.GameObject
---@field title UnityEngine.UI.Text
---
---@class NewbieAreaStartedItemBinder
---@field desc UnityEngine.UI.Text
---@field title UnityEngine.UI.Text
---@field icon UnityEngine.UI.Image
---@field num UnityEngine.UI.Text
---@field done UnityEngine.GameObject
---@field xsbutton UnityEngine.GameObject
function M:OnBindVariable()
    ---@type NewbieAreaMajhongUpgradeStartedViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type NewbieAreaStartedItemBinder
    self.otherbuttonBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.otherbutton)
    ---@type NewbieAreaStartedItemBinder
    self.scorebuttonBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.scorebutton)
    ---@type NewbieAreaStartedItemBinder
    self.zhentingbuttonBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.zhentingbutton)
    ---@type NewbieAreaStartedItemBinder
    self.tablebuttonBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.tablebutton)
    ---@type NewbieAreaStartedItemBinder
    self.yIbuttonBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.yIbutton)
    ---@type NewbieAreaStartedItemBinder
    self.hePaibuttonBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.hePaibutton)
    self.tasksBinders = {self.hePaibuttonBinder,self.yIbuttonBinder,self.tablebuttonBinder,self.zhentingbuttonBinder,self.scorebuttonBinder,self.otherbuttonBinder}
    ---@type NewbieAreaModel
    self.newbieAreaModel = GameModules.ModelMgr:GetModel(EModelType.NewbieAreaModel)
    self.newbieAreaModel:AnlaysisChapterConfig();
    self.curLearningChapter = nil;
end

function M:OnShow(index,isFirstShow,isShowSelfBg)
    --self.timerTable = TimerTable.new()
    self.isFirstShow = isFirstShow
    self.isShowSelfBg = isShowSelfBg
    self.uiElemsBinder.specialMask:SetActive(self.isShowSelfBg==true)
    self.uiElemsBinder.closebutton:SetActive(self.isShowSelfBg==true)
    if self.newbieAreaModel:GetPromoteData() == nil or isShowSelfBg then
        self.newbieAreaModel:newerPromoteInfo()
    else
        self:RefreshView();
    end
    self:PlayAnim();

    if self.isShowSelfBg then
        CommonHelper.GameFlowLog("study_academy_introdcution_view");
        self.uiElemsBinder.animRootRect.anchoredPosition = Vector3.New(-44, 0, 0)
    else
        self.uiElemsBinder.animRootRect.anchoredPosition = Vector3.New(0, 0, 0)
        CommonHelper.GameFlowLog("newby_main_mahjong_view",index-1)
    end
end

function M:PlayAnim()
    self.uiElemsBinder.animRoot:SetActive(true);
    if self.isFirstShow then
        self.uiElemsBinder.animator:Play("NAMUS_Child",0,0);
    else
        self.uiElemsBinder.animator:Play("NAMUS",0,0);
    end
    self.isFirstShow = false
end

function M:RefreshView()
    local data = self.newbieAreaModel:GetPromoteData();
    local taskData = data[1];
    for i, v in pairs(taskData.tasks) do
        local award = v.award[1];
        local binder = self.tasksBinders[i]
        if v.status == EnumDefine.TaskStatus.Received or v.status == EnumDefine.TaskStatus.Finish then
            binder.done:SetActive(true)
            if v.status == EnumDefine.TaskStatus.Finish then
                self.newbieAreaModel:newerPromoteReceive(v.id,0,v.award)
            end
        else
            binder.done:SetActive(false)
        end
        binder.num.text = tostring(award.count)
        local cfg = Configuration.item_config[award.itemId];
        binder.icon.sprite = UIHelper.LoadItemIcon(cfg,1,self.uiResLoaderCmptCache)
        binder.icon:SetNativeSize()
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.otherbutton, self.OnGotoLearning,6)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.scorebutton, self.OnGotoLearning,5)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.zhentingbutton, self.OnGotoLearning,4)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.tablebutton, self.OnGotoLearning,3)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.yIbutton, self.OnGotoLearning,2)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.hePaibutton, self.OnGotoLearning,1)
    UITools.AddSelfClickHandleSafe(self,self.tablebuttonBinder.xsbutton, self.OnClickXs,7)
    UITools.AddSelfClickHandleSafe(self,self.yIbuttonBinder.xsbutton, self.OnClickXs,8)
    UITools.AddSelfClickHandleSafe(self,self.hePaibuttonBinder.xsbutton, self.OnClickXs,4)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.closebutton, self.OnClickClose,6)
    --UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.specialMask, self.OnClickClose,6)
    Event.AddSelfListener(self,NetEvt.newerPromoteInfo,self.OnNewerPromoteInfo)
    Event.AddSelfListener(self,NetEvt.viewAction,self.OnViewAction)
end

function M:OnClickClose()
    if self.isShowSelfBg==true then
        self:Close()
    end
end

function M:OnViewAction(data,req_data)
    if self.curLearningChapter and req_data.actionId == EnumDefine.TaskActionServer["ViewNewAreaChapter"..self.curLearningChapter] then
        local data = self.newbieAreaModel:GetPromoteData();
        local taskData = data[1];
        local task = taskData.tasks[self.curLearningChapter];
        if task.status == EnumDefine.TaskStatus.Received then
            return
        end
        self.newbieAreaModel:newerPromoteReceive(task.id,0,task.award)
    end
end

function M:OnNewerPromoteInfo(event,data)
    self:RefreshView()
end

function M:OnClickXs(go,id)
    local config = review_cfg[id]
    if config == nil then
        return
    end
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    GameHelper.StopHallBGMTimer() --停止播放背景音乐的时候默认停止大厅bgm的循环
    --不开启
    self.guideModel:SetIsReview(true,false,true,self.isShowSelfBg)
    self.guideModel:SetGuideConfigEx(4,1)
    self.guideModel:SkipToStage(config.stage)
    self.guideModel:ResetStageStep()
    self.guideModel:StartGuide()
end

function M:OnGotoLearning(go,idx)
    self.curLearningChapter = idx
    UIHelper.ShowView(UIViewDef.NewbieAreaLearning,idx,review_cfg[guideChapter[idx]],self.isShowSelfBg)
    CommonHelper.GameFlowLog("newby_main_mahjong_tab1_click",idx);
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
    LocalizationUtil.UpdateUILanguage(self.otherbuttonBinder)
    LocalizationUtil.UpdateUILanguage(self.scorebuttonBinder)
    LocalizationUtil.UpdateUILanguage(self.zhentingbuttonBinder)
    LocalizationUtil.UpdateUILanguage(self.tablebuttonBinder)
    LocalizationUtil.UpdateUILanguage(self.yIbuttonBinder)
    LocalizationUtil.UpdateUILanguage(self.hePaibuttonBinder)
end

return M
