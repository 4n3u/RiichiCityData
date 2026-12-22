--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/1/29 15:19:16
    Comment: 信誉系统主界面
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

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type CreditSystemModel
    self.creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
    
    self.rewardBinderList = {}
    for i, go in ipairs(self.uiElemsBinder.rewardList) do
        self.rewardBinderList[i] = CommonHelper.GetUIElemBinder(go)
        UITools.AddSelfClickHandle(self, self.rewardBinderList[i].itemFrameObj, self.OnClickReward, i)
    end
    local spinePrefab = self.uiResLoaderCmptCache:LoadPrefab(EResType.Spine, '10008')
    self.spineGo = FunctionUtil.newObject(spinePrefab, self.uiElemsBinder.roleRTran)
end

function M:OnShow()
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.ViewCreditSystemMain)

    --self.timerTable = TimerTable.new()
    self.creditSystemModel:honorPage()
    CommonHelper.GameFlowLog("reputation_open")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickRule)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.recordBtn, self.OnClickRecord)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lvlDesBtn, self.OnClickLvlDes)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reportBtn, self.OnClickReport)
    
    Event.AddSelfListener(self, InternalEvt.honorPage, self.honorPage)
    Event.AddSelfListener(self, InternalEvt.recordList, self.recordList)
    Event.AddSelfListener(self, InternalEvt.honorTaskAward, self.honorTaskAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()    
    local isFirst = csharp.PlayerPrefs.GetInt('isFirstOpenCreditSystem', 1) == 1
    if isFirst or self.awardCount == 0 then
        self.creditSystemModel:SetRedDot(false)
        Event.Brocast(NetEvt.cmd_user_red_dot)
        if isFirst then
            csharp.PlayerPrefs.SetInt('isFirstOpenCreditSystem', 0)
        end
    end
    self.awardCount = nil
end

--界面销毁
function M:OnDestroy()
end

function M:honorPage(data)
    self.data = data
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.msgBg:SetActive(true)
    uiElemsBinder.msgContent.text = i18NStr["reputation_change_rank_"..data.level]
    uiElemsBinder.statusTipsTxt.text = string.format(i18NStr["reputation_tips_00"..data.level], data.levelRecoverTimes)
    uiElemsBinder.niceGameText.text = data.goodGameCount
    uiElemsBinder.haveDaysText.text = data.medalDays
    uiElemsBinder.curLevelIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CreditSystem", "left_reputation_icon_"..data.level)
    uiElemsBinder.curLevelIcon:SetNativeSize()
    if data.level == 5 then
        uiElemsBinder.curCreditScoreText.text = string.format(i18NStr.reputation_tips_006, data.point, data.weekPoints)
    else
        uiElemsBinder.curCreditScoreText.text = i18NStr.reputation_hint_001
    end    
    local lastPoint = 0
    self.awardCount = 0
    local canGet = data.level == 5
    for i, taskItemData in ipairs(data.pointTasks) do
        local taskItemBinder = self.rewardBinderList[i]
        local awardData = taskItemData.award[1]
        taskItemBinder.sourceText.text = taskItemData.point
        if awardData.category == EnumDefine.Category.Item then
            local item_cfg = Configuration.item_config[awardData.itemId]
            taskItemBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            if string.find(item_cfg.icon, 'avatar_frame') then
                taskItemBinder.itemIcon.transform.localScale = Vector3.one * 0.5
            else
                taskItemBinder.itemIcon.transform.localScale = Vector3.one * 0.6
            end
        elseif awardData.category == EnumDefine.Category.Title then
            taskItemBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadTitle(awardData.itemId)
            taskItemBinder.itemIcon.transform.localScale = Vector3.one * 0.45
        end
        taskItemBinder.itemIcon:SetNativeSize()
        taskItemBinder.proSld.value = (data.point - lastPoint) / (taskItemData.point - lastPoint)
        if taskItemData.status == EnumDefine.TaskStatus.Received then
            taskItemBinder.getedMask:SetActive(true)
        else
            taskItemBinder.lockMask:SetActive(not canGet or (taskItemData.status == EnumDefine.TaskStatus.Lock))
        end
        if canGet and taskItemData.status == EnumDefine.TaskStatus.Finish then
            self.awardCount = self.awardCount + 1
            taskItemBinder.reddotObj:SetActive(true)
        else
            taskItemBinder.reddotObj:SetActive(false)
        end
        lastPoint = taskItemData.point
    end
end

function M:honorTaskAward(req_data,rsp_data)
    self.creditSystemModel:honorPage()
    --[[local taskItemData = self.data.pointTasks[req_data.idx]
    taskItemData.status = EnumDefine.TaskStatus.Received
    local taskItemBinder = self.rewardBinderList[req_data.idx]
    taskItemBinder.getedMask:SetActive(true)
    taskItemBinder.reddotObj:SetActive(false)
    self.awardCount = self.awardCount - 1
    local notShowReward = true
    if taskItemData.award and taskItemData.award[1].category == EnumDefine.Category.Title then
        notShowReward = false
    end
    if notShowReward then
        CommonHelper.ShowReward(taskItemData.award)
    end]]
    local rewards = rsp_data.data
    if rewards and #rewards > 0 then
        local finalRewards = {}
        for i,reward in pairs(rewards) do
            if reward.category ~= EnumDefine.Category.Title then
                table.insert(finalRewards,reward)
            end
        end
        if #finalRewards > 0 then
            CommonHelper.ShowReward(finalRewards)
        end
    end
    CommonHelper.GameFlowLog("reputation_reward", req_data.idx)
end

function M:recordList(dataList, isReport)    
    UIHelper.ShowView(UIViewDef.CreditSystemRecord, isReport, dataList)
end

function M:OnClickReward(go, idx)
    if not self.data then
        return
    end
    local taskItemData = self.data.pointTasks[idx]
    if self.data.level == 5 and taskItemData.status == EnumDefine.TaskStatus.Finish then
        self.creditSystemModel:honorTaskAward(idx, taskItemData.id)
    else
        local awardData = taskItemData.award[1]
        if awardData.category == EnumDefine.Category.Item then
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = awardData.itemId, num = awardData.count}, go.transform.position)
        elseif awardData.category == EnumDefine.Category.Title then
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, awardData.itemId, go.transform.position + Vector3.New(0, 0.1))
        end        
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickRule()
    UIHelper.ShowView(UIViewDef.CreditSystemRule)
end

function M:OnClickRecord()
    self.creditSystemModel:honorFlow()
end

function M:OnClickLvlDes()
    UIHelper.ShowView(UIViewDef.CreditSystemLvlDes)
end

function M:OnClickReport()
    self.creditSystemModel:reportFlow()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
