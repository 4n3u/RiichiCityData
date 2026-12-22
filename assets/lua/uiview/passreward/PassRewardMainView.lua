--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIListView = require "UIView/Common/UIListView"
local SimpleListView = require "UIView.Common.SimpleListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class PassRewardMainViewBinder
---@field lockBtn UnityEngine.GameObject
---@field preRewardBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field upLvBtn UnityEngine.GameObject
---@field expMaxGo UnityEngine.GameObject
---@field rightShowItem UnityEngine.GameObject
---@field showItem UnityEngine.GameObject
---@field taskShowView UnityEngine.GameObject
---@field rewardShowView UnityEngine.GameObject
---@field rewardRed UnityEngine.GameObject
---@field taskRed UnityEngine.GameObject
---@field dailyTaskRed UnityEngine.GameObject
---@field weekTaskRed UnityEngine.GameObject
---@field thisTaskRed UnityEngine.GameObject
---@field normalRewardRed UnityEngine.GameObject
---@field specialRewardRed UnityEngine.GameObject
---@field rewardShowListView UnityEngine.UI.ListView
---@field taskListView UnityEngine.UI.ListView
---@field sliderValueRect UnityEngine.RectTransform
---@field curLvText UnityEngine.UI.Text
---@field expText UnityEngine.UI.Text
---@field expLimitText UnityEngine.UI.Text
---@field titleDesc UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type PassRewardMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
local cache_vec3 = Vector3.New(0, 0, 0)

local maxLevel = 40

local tab_clolors = {
    Color.New(1,1,1, 1),
    Color.New(209/255,225/255,246/255,1),
}

local task_tab_clolors = {
    Color.New(54 / 255,92 / 255,134 / 255, 1),
    Color.New(209/255,225/255,246/255,1),
}

local MainTabType = {
    Reward = 1,     --奖励
    Task = 2,       --任务
}

local TaskTabType = {
    Daily      = 1, --每日任务
    Weekly     = 2, --每周任务
    Common     = 3, --活动周期任务
}

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.mainTabs = MultiToggleComp.new(uiElemsBinder.topTabList, 1, tab_clolors, self.OnMainTabChange, self)
    self.taskTabs = MultiToggleComp.new(uiElemsBinder.taskTabList, 1, task_tab_clolors, self.OnTaskTabChange, self)

    self.taskListView = UIListView.new(self.uiElemsBinder.taskListView, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.rewardListView = UIListView.new(self.uiElemsBinder.rewardShowListView, self.OnInitRewardItem, self.OnUpdateRewardItem, self)
    self.rewardListView:SetOnScrolling(self.OnScrolling)
    self.curMainSelectTab = MainTabType.Reward
    self.curTaskSelectTab = TaskTabType.Daily
    ---@type PassRewardModel
    self.PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
    ---@type PayModel
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
end

function M:OnShow(curMainSelectTab,isShowUnLockPanel)
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    local is_first_enter = self.PassRewardModel:GetIsFirstEnter()
    if is_first_enter then
        --uiElemsBinder.animRoot:Play("PassRewardMainPanel_Into")
        self.PassRewardModel:SetFirstEnterDone()
    else
        --uiElemsBinder.animRoot:Play("PassRewardMainPanel_Base")
    end
    uiElemsBinder.animRoot:Play("PassRewardMainPanel_Base")
    self.isShowUnLockPanel = isShowUnLockPanel
    self.curMainSelectTab = curMainSelectTab or MainTabType.Reward
    self.PassRewardModel:battlePassActivityInfo()
    self:InitSetRewardTagDatas()
    self.payModel:getExchangeRate()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.upLvBtn, self.OnClickUpLvBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.preRewardBtn, self.OnClickPreRewardBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lockBtn, self.OnClickLockBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.specialLockGo, self.OnClickLockBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.help, self.OnClickHelpBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.backRewardBtn, self.OnClickBackRewardBtn)

    Event.AddSelfListener(self, NetEvt.battlePassActivityInfo, self.OnBattlePassActivityInfo)
    Event.AddSelfListener(self, NetEvt.battlePassTaskInfo, self.OnBattlePassTaskInfo)
    Event.AddSelfListener(self, NetEvt.battlePassReceiveLevelAward, self.OnRefeshView)
    Event.AddSelfListener(self, NetEvt.battlePassReceiveTaskAward, self.OnRefeshTaskView)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnScrolling()
    self:SetTagRewards()
end

function M:OnClickBackRewardBtn()
    UIHelper.ShowView(UIViewDef.PassRewardBackSkin)
end

function M:OnClickHelpBtn()
    UIHelper.ShowView(UIViewDef.PassRewardRule)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickUpLvBtn()
    UIHelper.ShowView(UIViewDef.PassRewardUpLevel)
end

function M:OnClickPreRewardBtn()
    UIHelper.ShowView(UIViewDef.PassRewardShow)
end

function M:OnClickLockBtn()
    UIHelper.ShowView(UIViewDef.PassRewardUnlock)
end

function M:OnRefeshView()
    self.PassRewardModel:battlePassActivityInfo()
end

function M:OnRefeshTaskView()
    self.PassRewardModel:battlePassTaskInfo(self.curTaskSelectTab)
    self:RefershViewRed()
end

function M:OnBattlePassActivityInfo()
    ---@type BattlePassActivityInfo
    local data = self.PassRewardModel:GetBattlePassActivityInfo()
    if not data.levelRedPoint and (data.dailyTaskRedPoint or data.weeklyTaskRedPoint or data.commonTaskRedPoint) then
        self.curMainSelectTab = 2
    end
    self.mainTabs:SetSelect(self.curMainSelectTab)
    self:OnMainTabChange(self.curMainSelectTab)
    
    local curExp = data.exp % 1000
    local remainTime = CommonHelper.GetRemainTime(data.endTime)
    local date = DateUtil.Sec2DHMS(remainTime)--{day = day, hour = hour, min = min, sec = sec}
    if date.day > 0 then
        self.uiElemsBinder.titleDesc.text = string.format(i18NStr.MANUSCRIPT_LEFT_TIME_1,date.day,date.hour)
    elseif date.hour > 0 then
        self.uiElemsBinder.titleDesc.text = string.format(i18NStr.MANUSCRIPT_LEFT_TIME_2,date.hour,date.min)
    else
        self.uiElemsBinder.titleDesc.text = string.format(i18NStr.MANUSCRIPT_LEFT_TIME_3,date.min)
    end
    self.uiElemsBinder.expLimitText.text = string.format(i18NStr.MANUSCRIPT_WEEKLY_EXP_LIMIT,data.weeklyExp)
    self.uiElemsBinder.expText.text = string.format(i18NStr.MANUSCRIPT_EXP .. ": %s/%s",curExp, data.upgradeExp)
    self.uiElemsBinder.specialLockGo:SetActive(self.PassRewardModel:IsAdvancePassRewardLock())

    --满级后
    if data.level >= data.maxLevel then
        self.uiElemsBinder.curLvText.text = ""
        self.uiElemsBinder.cycleTxt.text = i18NStr.MANUSCRIPT_Loop_Reward
        self.uiElemsBinder.lv.text = ""
    else
        self.uiElemsBinder.curLvText.text = data.level
        self.uiElemsBinder.cycleTxt.text = ""
        self.uiElemsBinder.lv.text = "Lv."
    end

    local value = curExp / data.upgradeExp
    if value > 1 then
        value = 1
    end
    if value < 0 then
        value = 0
    end

    -- if data.level >= data.maxLevel then
    --     value = 1
    --     self.uiElemsBinder.expText.text = string.format(i18NStr.MANUSCRIPT_EXP .. ": %s/%s",data.upgradeExp, data.upgradeExp)
    -- end
    
    self.uiElemsBinder.sliderValueRect.sizeDelta = Vector2.New(823 * value,14)
    self:RefershBtnLock()
    self:RefershViewRed()
    if self.isShowUnLockPanel then
        UIHelper.ShowView(UIViewDef.PassRewardUnlock)
        self.isShowUnLockPanel = false
    end
end

function M:RefershBtnLock()
    local isAdvanceLock = self.PassRewardModel:IsAdvancePassRewardLock()
    local isCollectLock = self.PassRewardModel:IsCollectionPassRewardLock()
    local isExtraGiftLock = self.PassRewardModel:IsExtraGiftLock()
    local isShowBtn,btnType,btnDesc
    if isAdvanceLock then
        isShowBtn = true
        btnType = EnumDefine.BattlePassProductType.Advanced
        btnDesc = i18NStr.MANUSCRIPT_POLISHED_MANUSCRIPT
    elseif isCollectLock then
        isShowBtn = true
        btnType = EnumDefine.BattlePassProductType.Collection
        btnDesc = i18NStr.MANUSCRIPT_POLISHED_COLLECT
    elseif isExtraGiftLock then
        isShowBtn = true
        btnType = EnumDefine.BattlePassProductType.ExtraGift
        btnDesc = i18NStr.MANUSCRIPT_Limited_LoveBondPack
    else
        isShowBtn = false
    end
    self.btnType = btnType
    self.uiElemsBinder.lockBtn:SetActive(isShowBtn)
    self.uiElemsBinder.lockBtnDesc.text = btnDesc
end

function M:RefershViewRed()
    ---@type BattlePassActivityInfo
    local data = self.PassRewardModel:GetBattlePassActivityInfo()
    self.uiElemsBinder.taskRed:SetActive(data.dailyTaskRedPoint or data.weeklyTaskRedPoint or data.commonTaskRedPoint)
    self.uiElemsBinder.rewardRed:SetActive(data.levelRedPoint)
    self.uiElemsBinder.dailyTaskRed:SetActive(data.dailyTaskRedPoint)
    self.uiElemsBinder.weekTaskRed:SetActive(data.weeklyTaskRedPoint)
    self.uiElemsBinder.thisTaskRed:SetActive(data.commonTaskRedPoint)
    self.uiElemsBinder.backRewardRed:SetActive(data.packRedPoint)
end

function M:OnTaskTabChange(idx, pre_select_idx)
    if self.curTaskSelectTab == idx then
        return
    end
    self.curTaskSelectTab = idx
    self.PassRewardModel:battlePassTaskInfo(self.curTaskSelectTab)
end

function M:OnMainTabChange(idx, pre_select_idx)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.rewardShowView:SetActive(idx == MainTabType.Reward)
    uiElemsBinder.taskShowView:SetActive(idx == MainTabType.Task)
    if idx == MainTabType.Reward then
        self:RefershRewardView()
    elseif idx == MainTabType.Task then
        self.PassRewardModel:battlePassTaskInfo(self.curTaskSelectTab)
    end
    self.curMainSelectTab = idx
end

function M:OnBattlePassTaskInfo()
    self.taskTabs:SetSelect(self.curTaskSelectTab)
    self:RefershTaskView()
end

function M:RefershTaskView()
    local taskData = self.PassRewardModel:GetBattlePassTaskInfoData(self.curTaskSelectTab)
    self.taskListView:UpdateListData(taskData,true)
end

function M:InitSetRewardTagDatas()
    self.curRewardIndex = 1
    local battlePassTaskDatas = TableUtil.DeepCopy(self.PassRewardModel:GetBattlePassTaskCfg())
    self.rewardTagDatas = {}
    self.rewardTagDatas[1] = battlePassTaskDatas[10]
    self.rewardTagDatas[2] = battlePassTaskDatas[20]
    self.rewardTagDatas[3] = battlePassTaskDatas[30]
    self.rewardTagDatas[4] = battlePassTaskDatas[40]
    --self.rewardTagDatas[5] = battlePassTaskDatas[50]
    self.rewardTagDatas[5] = battlePassTaskDatas[41]
end

function M:RefershRewardView()
    local battlePassTaskDatas = TableUtil.DeepCopy(self.PassRewardModel:GetBattlePassTaskCfg())
    local battlePassActivityInfo = self.PassRewardModel:GetBattlePassActivityInfo()
    local curLv = battlePassActivityInfo.level
    local showLv = (curLv // 10 + 1) * 10
    if showLv >= maxLevel then
        showLv = maxLevel
    elseif showLv <= 10 then
        showLv = 10
    end
    self:SetTagRewards()
    battlePassTaskDatas[#battlePassTaskDatas] = nil
    self.rewardListView:UpdateListData(battlePassTaskDatas)
    self.rewardListView:ScrollTo(curLv)
end

function M:SetTagRewards()
    --value 会在0 - -8200 之间变化
    local value = math.abs(self.uiElemsBinder.rewardShowListView.scrollOffset)
    local index = 1
    if value <= 850 then
        index = 1
    elseif value <= 2663 then
        index = 2
    elseif value <= 4472 then
        index = 3
    elseif value <= 6285 then
        index = 4
    elseif value <= 7636 then
        index = 5
    else
        index = 5
    end
    self.curRewardIndex = index
    self:SetTagItem(self.rewardTagDatas[self.curRewardIndex])
    print("scrollOffset值："..value)
end

function M:SetTagItem(battlePassTaskData)
    self.showItemBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.showItem)
    local item_info = {}
    item_info.elemsBinder = self.showItemBinder
    item_info.data = battlePassTaskData
    UITools.RemoveSelfClickHandle(self, self.showItemBinder.normalRewardItem)
    UITools.AddSelfClickHandle(self, self.showItemBinder.normalRewardItem, self.OnClickNormalRewardItem, item_info)
    for index,rewardItem in pairs(self.showItemBinder.lockRewardList) do
        UITools.RemoveSelfClickHandle(self, rewardItem)
        UITools.AddSelfClickHandle(self, rewardItem, self.OnClickAdvanceRewardItem, item_info, index)
    end
    self:OnUpdateRewardItem(item_info,battlePassTaskData)
end

function M:OnClickGoodsItem(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local id = data.itemID
    local item_config = Configuration.item_config
    if item_config[id] then
        local num = data.num
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
    end
end

function M:OnInitTaskRewardItem(item_info)
    local elemsBinder = item_info.elemsBinder
    if elemsBinder.animator ~= nil then
        elemsBinder.animator:Update(0)
    end
    UITools.RemoveSelfClickHandle(self, elemsBinder.rewardItem)
    UITools.AddSelfClickHandle(self, elemsBinder.rewardItem, self.OnClickGoodsItem, item_info)
end

function M:OnUpdateTaskRewardItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    self:SetRewardItemData(elemsBinder,data,data.isGeted)
end

function M:OnInitTaskItem(itemGo,data)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.goToBtn, self.OnClickTaskGoto, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.drawBtn, self.OnClickTaskDraw, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.getedBtn, self.OnClickGetedBtn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.goodsItem, self.OnClickGoodsItem, item_info)
    elemsBinder.rewardList = SimpleListView.new(elemsBinder.rewardLayout, elemsBinder.rewardItem, self.OnInitTaskRewardItem, self.OnUpdateTaskRewardItem, self)
    return item_info
end

---@param data
function M:OnUpdateTaskItem(item_info, data, data_idx)
    ---@type TaskProgress
    local taskData = data
    local elemsBinder = item_info.elemsBinder;
    local desc = i18NStr[string.format("MANUSCRIPT_TASK_ACT_%s_%s", taskData.action, taskData.awardTimes)];
    if desc == nil then
        desc = taskData.action.." 配置任务次数错误数量 "..taskData.awardTimes
    end
    elemsBinder.taskNameText.text = desc
    if data.status == EnumDefine.TaskStatus.Finish then
        elemsBinder.finishedFlag.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.drawBtn.gameObject:SetActive(true)
    elseif data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.finishedFlag.gameObject:SetActive(true)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.drawBtn.gameObject:SetActive(false)
    else
        elemsBinder.finishedFlag.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(true)
        elemsBinder.drawBtn.gameObject:SetActive(false)
    end
    for i,v in pairs(taskData.award) do
        v.isGeted = data.status == EnumDefine.TaskStatus.Received
    end
    --奖励
    elemsBinder.rewardList:UpdateListData(taskData.award)

    elemsBinder.drawText.text = i18NStr.MANUSCRIPT_BTN_1
    elemsBinder.goToText.text = i18NStr.act_mor_diary_button2
    elemsBinder.finishedText.text = i18NStr.TASK_STATUS_RECEIVED
    elemsBinder.progressImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PassRewardTask", data.status == EnumDefine.TaskStatus.Finish and "center_neirong_shuliangdi1" or "center_neirong_shuliangdi2")
    elemsBinder.progressTxt.text = string.format("%s/%s", taskData.times, taskData.awardTimes)
    --[[if item_info.data.action == 2000 then
        elemsBinder.goToBtn:SetActive(false)
    end]]
    if elemsBinder.animator then
        elemsBinder.animator:Play("TaskItem2",0,0)
    end
end

function M:OnInitRewardItem(itemGo,data)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.normalRewardItem, self.OnClickNormalRewardItem, item_info)
    for index,rewardItem in pairs(elemsBinder.lockRewardList) do
        UITools.AddSelfClickHandle(self, rewardItem, self.OnClickAdvanceRewardItem, item_info, index)
    end
    return item_info
end

---@param data
function M:OnUpdateRewardItem(item_info, cfg, data_idx)
    local info = self.PassRewardModel:GetBattlePassActivityInfo()
    local curLv = info.level
    local elemsBinder = item_info.elemsBinder
    ---@type BattlePassLevelInfo
    local data = self.PassRewardModel:GetPassRewardLvInfo(cfg.lv)
    ---奖励配置
    local rewardCfg = cfg
    local normalRewardData = rewardCfg.normalRewards or {}
    local advanceRewardData = rewardCfg.advanceRewards or {}
    elemsBinder.normalRewardItem:SetActive(#normalRewardData >= 1)
    elemsBinder.normalRewardEmpty:SetActive(#normalRewardData < 1)
    elemsBinder.advanceRewardEmpty:SetActive(#advanceRewardData < 1)

    local normalGetedFlag = data.commonAwardStatus == EnumDefine.BattlePassLevelAwardStatus.Receive
    local advanceGetedFlag = data.payAwardStatus == EnumDefine.BattlePassLevelAwardStatus.Receive
    if normalRewardData[1] then
        local binder = CommonHelper.GetUIElemBinder(elemsBinder.normalRewardItem)
        local isLvLock = curLv < data.level
        self:SetRewardItemData(binder,normalRewardData[1],normalGetedFlag,isLvLock,data.commonAwardStatus == EnumDefine.BattlePassLevelAwardStatus.NotReceive)
    end

    for i,rewardItem in pairs(elemsBinder.lockRewardList) do
        if advanceRewardData[i] then
            rewardItem:SetActive(true)
            local binder = CommonHelper.GetUIElemBinder(rewardItem)
            local isAdvaceLock = self.PassRewardModel:IsAdvancePassRewardLock()
            local isLvLock = curLv < data.level
            local isLock = (isAdvaceLock == true or isLvLock == true)
            self:SetRewardItemData(binder,advanceRewardData[i],advanceGetedFlag,isLock,data.payAwardStatus == EnumDefine.BattlePassLevelAwardStatus.NotReceive)
        else
            rewardItem:SetActive(false)
        end
    end
    -- replaceTimes
    if rewardCfg.lv > maxLevel  then
        elemsBinder.lvText.text = i18NStr.MANUSCRIPT_Loop_Reward_2
        if elemsBinder.replaceTimes then
            elemsBinder.replaceTimes.text = string.format(i18NStr.MANUSCRIPT_Reward_times,info.cycleAwardCount)
        end
    else
        if elemsBinder.replaceTimes then
            elemsBinder.replaceTimes.text = ""
        end
        elemsBinder.lvText.text = string.format(i18NStr.MANUSCRIPT_LEVEL,rewardCfg.lv)
    end   
end

function M:SetRewardItemData(elemsBinder,data,isGeted,islock,isCanGet)
    local category = data.category
    local itemID = data.itemID
    if itemID == nil then
        itemID = data.itemId
    end
    if elemsBinder.locked then
        elemsBinder.locked:SetActive(islock)
    end
    if elemsBinder.canGetFlag then
        elemsBinder.canGetFlag:SetActive(isCanGet)
    end
    elemsBinder.getedImg.gameObject:SetActive(isGeted)
    if category == nil or category == EnumDefine.Category.Item then
        local cfg_item = Configuration.item_config[itemID]
        if cfg_item == nil then
            --logError("cfg_item not exist %s", itemID)
            return
        end
        local item_type = cfg_item.type
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        elemsBinder.itemLock:SetActive(cfg_item.is_lock == 1)
        if item_type == EnumDefine.ItemType.Tablecloth then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg or item_type == EnumDefine.ItemType.ClickEff then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        else
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end
        --elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg_item.frame)
    elseif category == EnumDefine.Category.Skin then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        local skin_cfg_item = Configuration.role_skin_config[itemID]
        if not skin_cfg_item then
            return
        end
        elemsBinder.icon.sprite = UIHelper.LoadHeadSimple(skin_cfg_item.role_id, skin_cfg_item.skin_id,nil, self.uiResLoaderCmptCache) --self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Head, itemID)
        --elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_prop")
    elseif category == EnumDefine.Category.Role then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = UIHelper.LoadHeadSimple(itemID, 0,nil, self.uiResLoaderCmptCache) --self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Head, itemID)
        --elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_prop")
    elseif category == EnumDefine.Category.Emotion then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Emoji, itemID)
        --elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_prop")
    elseif category == EnumDefine.Category.Title then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.46, 0.46, 0.46)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(itemID)
    end
    local num = data.num
    if num == nil then
        num = data.count
    end
    elemsBinder.numTxt.text = num
    elemsBinder.icon:SetNativeSize()
end


function M:OnClickTaskGoto(itemGo,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local action = data.action
    if action == 4009 then
        --商店-杂货铺
        UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.sundryExchange)
    elseif action == 2114 then
        --任务本周计划
        --[[self.taskTabs:SetSelect(TaskTabType.Weekly)
        self.curTaskSelectTab = TaskTabType.Weekly
        self:OnTaskTabChange()]]
        UIHelper.ShowView(UIViewDef.Task,2)
    elseif action == 3107 then
        --商店-造型商店
        UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.skin)
    elseif action == 2036 then
        UIHelper.ShowView(UIViewDef.ActivityOneRoundFight)
    elseif action == 1059 then
        UIHelper.ShowView(UIViewDef.Matching, false, 4)
    elseif action == 3003 then
        UIHelper.ShowView(UIViewDef.Draw)
    else
        local activity_task_jump_config = Configuration.activity_task_jump_config
        local task_jump_config = Configuration.task_jump_config
        if activity_task_jump_config[action] then
            CommonHelper.ActivityTaskJump(action)
        elseif task_jump_config[action] then
            CommonHelper.TaskJump(action)
        end
    end
    if action == 3107 or action == 3003 or action == 801 or action == 4009 or action == 803 or action == 2114 then
        self:Close()
    end
end

function M:OnClickTaskDraw(itemGo,item_info)
    ---@type TaskProgress
    local data = item_info.data
    if data == nil then
        return
    end
    self.PassRewardModel:battlePassReceiveTaskAward(self.curTaskSelectTab)
end

function M:OnClickNormalRewardItem(go,item_info)
    local rewardCfg = item_info.data
    if rewardCfg == nil then
        return
    end

    ---@type BattlePassLevelInfo
    local data = self.PassRewardModel:GetPassRewardLvInfo(rewardCfg.lv)
    if data.commonAwardStatus == EnumDefine.BattlePassLevelAwardStatus.NotReceive then
        self.PassRewardModel:battlePassReceiveLevelAward()
    else
        local normalRewardData = rewardCfg.normalRewards or {}
        local id = normalRewardData[1].itemID
        local num = normalRewardData[1].num
        local category = normalRewardData[1].category
        local item_config = Configuration.item_config
        if item_config[id] then
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
        end
    end
end

function M:OnClickAdvanceRewardItem(go,item_info,index)
    local rewardCfg = item_info.data
    if rewardCfg == nil then
        return
    end
    ---@type BattlePassLevelInfo
    local data = self.PassRewardModel:GetPassRewardLvInfo(rewardCfg.lv)
    if data.payAwardStatus == EnumDefine.BattlePassLevelAwardStatus.NotReceive then
        self.PassRewardModel:battlePassReceiveLevelAward()
    else
        local advanceRewardData = rewardCfg.advanceRewards or {}
        local id = advanceRewardData[index].itemID
        local num = advanceRewardData[index].num
        local item_config = Configuration.item_config
        if item_config[id] then
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
        else
            UIHelper.ShowView(UIViewDef.RoleSkin, id,10013,0)
        end
    end
end

function M:OnClickGetedBtn(itemGo,item_info)
    CommonHelper.ShowTips(i18NStr.TASK_STATUS_RECEIVED)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    local tabName = {i18NStr.MANUSCRIPT_TAB_REWARDS,i18NStr.MANUSCRIPT_TAB_TASKS}
    self.mainTabs:UpdateName(tabName)
    local tabName2 = {i18NStr.MANUSCRIPT_DAILY_TASK,i18NStr.MANUSCRIPT_WEEKLY_TASK,i18NStr.MANUSCRIPT_EXCLUSIVE_TASK}
    self.taskTabs:UpdateName(tabName2)
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        self.taskTabs:UpdateTxtStyle(Vector3.New(0, 0, -90), Vector2.New(145.0563, 42))
    else
        self.taskTabs:UpdateTxtStyle(Vector3.New(0, 0, 0), Vector2.New(42, 145.0563))
    end
end

return M
