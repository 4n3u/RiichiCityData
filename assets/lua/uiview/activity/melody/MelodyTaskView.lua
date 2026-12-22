--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/1/3 17:21:05
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)


local TaskStatus = {
    Lock     = 0, -- 锁定
    Todo     = 1, -- 未完成，比如 打3场牌 当前未打牌
    Finish   = 2, -- 已完成，未领取
    Received = 3, -- 已领取
    Doing    = 4, -- 持续中，比如 打3场牌 当前打了1/2场
}
local TaskStage = { 'F', 'E', 'D', 'C', 'B', 'A', 'S', 'S+', 'SS', 'SS+', 'SSS', 'SSS+'}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type MelodyModel
    self.melodyModel = GameModules.ModelMgr:GetModel(EModelType.MelodyModel)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.taskListView = SimpleListView.new(self.uiElemsBinder.taskContentRTran, self.uiElemsBinder.taskItemObj, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnShow()
    self.melodyModel:anniversary2TaskList()
    self.timerTable = TimerTable.new()    
    self.timerTable:Append(self.HideMsg, 4, 1, self)
    SoundManager.PlayWithRole(10024,1002401,0, "3005", SoundType.Voice)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtnObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtnObj, self.OnClickRule)
    UITools.AddSelfClickHandle(self, uiElemsBinder.desBtnObj, self.OnClickDes)  
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightSwitchBtnObj, self.OnSwitchTask, 1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftSwitchBtnObj, self.OnSwitchTask, -1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsPopupObj, self.HideTips)
    UITools.AddSelfClickHandle(self, uiElemsBinder.unopenedTipsObj, self.HideTips)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskAwardObj, self.OnClickStageAward)
    
    Event.AddSelfListener(self, InternalEvt.anniversary2TaskList, self.anniversary2TaskList)
    Event.AddSelfListener(self, InternalEvt.anniversary2Receive, self.anniversary2Receive)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    SoundManager.StopAudioByType(SoundType.Voice)
    self.melodyModel:anniversary2Interface()
    self.hideCallback = nil
    self.curSelStageIdx = nil
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:HideMsg()
    self.uiElemsBinder.msgObj:SetActive(false)
end

function M:anniversary2TaskList(data, req_data)
    self.taskData = data
    self:RefreshStageTaskData(self.curSelStageIdx or data.currentStage)
end

function M:anniversary2Receive(data, taskItemData)
    self.lastStage = self.taskData.currentStage
    self.taskData = data
    self:RefreshStageTaskData(self.lastStage, true)
    CommonHelper.ShowReward(taskItemData.award, function()
        if self.lastStage + 1 == self.taskData.currentStage or self.lastStage == #TaskStage then
            self:ShowScoreTips(self.taskData.currentStage, function()
                local awards = self.taskData.stageList[self.lastStage].award
                CommonHelper.ShowReward(awards, function()
                    if self.taskData.currentStage < 9 then
                        CommonHelper.PlayStoryByConfig(Configuration["story_80030"..self.taskData.currentStage], function()                            
                            self:RefreshStageTaskData(self.taskData.currentStage)
                        end, true)
                    else
                        self:RefreshStageTaskData(self.taskData.currentStage)
                    end
                end)
            end)
            local stageStr = string.gsub(TaskStage[self.taskData.currentStage], '+', 'a')
            CommonHelper.GameFlowLog("activity_2anniv_levelup_"..stageStr.."_display")
        else
            self:RefreshStageTaskData(self.taskData.currentStage)            
        end
    end)
end

function M:RefreshStageTaskData(stageIdx, noShowTips)
    self.curSelStageIdx = math.min(stageIdx, #self.taskData.stageList)
    local curStageData = self.taskData.stageList[self.curSelStageIdx]
    local uiElemsBinder = self.uiElemsBinder
    local awardData = curStageData.award[1]    
    if awardData.category == EnumDefine.Category.Item then
        local item_cfg = Configuration.item_config[awardData.itemId]
        uiElemsBinder.taskAwardIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        uiElemsBinder.taskAwardIcon.transform.localScale = Vector3.one * 0.6
    elseif awardData.category == EnumDefine.Category.Title then
        uiElemsBinder.taskAwardIcon.sprite = self.uiResLoaderCmptCache:LoadTitle(awardData.itemId)
        uiElemsBinder.taskAwardIcon.transform.localScale = Vector3.one * 0.45
    end
    uiElemsBinder.taskAwardIcon:SetNativeSize()
    uiElemsBinder.awardNumTxt.text = awardData.count
    uiElemsBinder.lastLvlImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Melody", "score_lvl_"..self.curSelStageIdx)
    uiElemsBinder.lastLvlImg:SetNativeSize()
    uiElemsBinder.nextLvlImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Melody", "score_lvl_"..(self.curSelStageIdx+1))
    uiElemsBinder.nextLvlImg:SetNativeSize()
    uiElemsBinder.gotFlagObj:SetActive(curStageData.status == TaskStatus.Received)
    
    uiElemsBinder.rightSwitchBtnObj:SetActive(self.curSelStageIdx ~= #self.taskData.stageList)
    uiElemsBinder.leftSwitchBtnObj:SetActive(self.curSelStageIdx ~= 1)
    
    local curSrvTime = CommonHelper.GetCurrSrvTime()
    local isLock = self.taskData.currentStage < self.curSelStageIdx and true or curSrvTime < curStageData.startTime
    uiElemsBinder.taskListMaskObj:SetActive(isLock)
    if isLock then
        local tipsContent
        if curSrvTime < curStageData.startTime then
            tipsContent = string.format(i18NStr['act_2anniv_tips_time'], DateUtil.FormatServerTime3(curStageData.startTime))
        else
            tipsContent = string.format(i18NStr['act_2anniv_tips_rank_lock'], TaskStage[self.curSelStageIdx])
        end
        uiElemsBinder.contionTipsTxt.text = tipsContent
        if not noShowTips then
            self:ShowTaskUnopenedTips(tipsContent)            
        end
    else        
        local statusSort = { 2, 1, 3, 1} --排序：可领取-待完成-已领取
        local taskList = self.taskData.taskList[self.curSelStageIdx]
        local sortList = {[1]={}, [2]={}, [3]={}}
        for _, itemData in ipairs(taskList) do
            local sort = statusSort[itemData.status]
            table.insert(sortList[sort], itemData)
        end
        local sortResultList = {}
        for i = 1, #sortList do
            TableUtil.Append(sortResultList, sortList[i])
        end
        self.taskData.taskList[self.curSelStageIdx] = sortResultList
    end
    self.taskListView:UpdateListData(self.taskData.taskList[self.curSelStageIdx])
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.taskBtnObj, self.OnClickTaskBtn, item_info)
    for i, go in ipairs(elemsBinder.awardList) do
        UITools.AddSelfClickHandle(self, go, self.OnClickItemIcon, item_info, i)        
    end
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.taskItemAnim.enabled = true
    elemsBinder.taskItemAnim:Update(-data_idx*0.04)
    --转换成：前往、领取、未领取三种显示状态    
    local statusIdx = (data.status == 2 or data.status == 3) and data.status or 1
    local taskBtnNameKeys = {"TASK_STATUS_GOTO","TASK_STATUS_RECEIVE","TASK_STATUS_RECEIVED"}
    local taskTxtColor = {"#FFFFFF","#FFFFFF","#E8E9F6"}
    elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Melody", "task_item_bg_"..statusIdx)
    elemsBinder.btnBgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Melody", "task_btn_"..statusIdx)
    elemsBinder.btnTxt.text = i18NStr[taskBtnNameKeys[statusIdx]]
    local taskContent = string.format(i18NStr["ACTIVITY_ACTION_"..data.action], data.awardTimes)
    elemsBinder.taskContentTxt.text = string.format("<color=%s>%s</color>", taskTxtColor[statusIdx], taskContent)
    elemsBinder.progressTxt.text = string.format("<color=%s>(%d/%d)</color>", taskTxtColor[statusIdx], data.times, data.awardTimes)
    elemsBinder.progressSld.value = data.times/data.awardTimes
    elemsBinder.maskObj:SetActive(data.status == TaskStatus.Lock)
    
    for i, go in ipairs(elemsBinder.awardList) do
        local awardData = data.award[i]
        go:SetActive(awardData ~= nil)
        if awardData ~= nil then
            local elems = CommonHelper.GetUIElemBinder(go)
            local item_cfg = Configuration.item_config[awardData.itemId]
            elems.iconImg.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elems.iconImg:SetNativeSize()
            elems.numTxt.text = awardData.count
        end
    end
end

function M:OnClickTaskBtn(go, item_info)
    local status = item_info.data.status
    if status == TaskStatus.Finish then
        self.melodyModel:anniversary2Receive(item_info.data)
    elseif status == TaskStatus.Received then
    
    else
        if self.melodyModel:IsActivityEnd() then
            CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
            return
        end
        UIHelper.ShowView(UIViewDef.Matching, false, 4)
    end
end

function M:OnSwitchTask(go, step)
    local idx = self.curSelStageIdx + step
    if idx < 1 or idx > #self.taskData.stageList then
        return
    end
    self:RefreshStageTaskData(idx)
    self.taskListView:ScrollTo(1)
end

function M:OnClickStageAward(go)
    local awardData = self.taskData.stageList[self.curSelStageIdx].award[1]
    if awardData.category == EnumDefine.Category.Item then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = awardData.itemId, num = awardData.count}, go.transform.position)
    elseif awardData.category == EnumDefine.Category.Title then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, awardData.itemId, go.transform.position + Vector3.New(0, -0.3))
    end
end

function M:OnClickItemIcon(go, item_info, idx)
    local awardData = item_info.data.award[idx]
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = awardData.itemId, num = awardData.count}, go.transform.position)
end

function M:ShowTaskUnopenedTips(tipsContent)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.unopenedTipsObj:SetActive(true)
    uiElemsBinder.unopenedTipsTxt.text = tipsContent
    uiElemsBinder.unopenedTipsTxt.gameObject:SetActive(true)
    if self.tipsTimer then
        self.tipsTimer:Stop()
    end
    self.tipsTimer =  self.timerTable:Append(self.HideTips, 2, 1, self)
end

function M:ShowScoreTips(scoreLvl, callback)
    SoundManager.Play("scoreUp", SoundType.UIBg)    
    self.hideCallback = callback
    self.uiElemsBinder.tipsPopupObj:SetActive(true)
    self.uiElemsBinder.scoreLvlImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Melody", "score_lvl_"..scoreLvl)
    if self.tipsTimer then
        self.tipsTimer:Stop()
    end
    self.tipsTimer =  self.timerTable:Append(self.HideTips, 8, 1, self)
end

function M:HideTips()
    self.uiElemsBinder.tipsPopupObj:SetActive(false)
    self.uiElemsBinder.unopenedTipsObj:SetActive(false)
    if self.hideCallback then
        self.hideCallback()
        self.hideCallback = nil
    end
end

function M:OnClickRule()
    UIHelper.ShowView(UIViewDef.MelodyRule, 3)
end

function M:OnClickDes()
    UIHelper.ShowView(UIViewDef.MelodyHelp)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
