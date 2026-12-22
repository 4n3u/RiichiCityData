--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/11/30 16:29:00
    Comment: 圣诞任务界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local TaskStatus = EnumDefine.TaskStatus
local task_action_fill_config

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.task_list = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    task_action_fill_config = GameModules.ModelMgr:GetModel(EModelType.Activity):GetTaskActionFillConfig()
end

function M:OnShow(activity_data)
    --self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
    self.christmasModel = christmasModel
    christmasModel:xmasTaskProgress(activity_data.activityId)
    self:RefreshTasks()
    self:RefreshData()
    SoundManager.PlayWithPath(EResType.Audios_christmas, "zhiling", SoundType.Voice)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.infoBtn, self.OnClickInfo)
    UITools.AddSelfButtonClick(self, uiElemsBinder.infoBtn2, self.OnClickInfo2)
    UITools.AddSelfButtonClick(self, uiElemsBinder.homeBtn, self.OnClickHome)

    Event.AddSelfListener(self, NetEvt.xmasTaskProgress, self.OnxmasTaskProgress)
    Event.AddSelfListener(self, NetEvt.xmasReceiveTaskAward, self.OnxmasReceiveTaskAward)
    Event.AddSelfListener(self, NetEvt.xmasMainPageInfo, self.OnXmasMainPageInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self, NetEvt.xmasRollDice, self.OnxmasRollDice)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.task_data = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickInfo()
    UIHelper.ShowView(UIViewDef.ActivityChristmasRule, self.activity_data, EnumDefine.xmasRuleType.Task)
end

function M:OnClickInfo2()
end

function M:OnClickHome()
    self:Close()
    UIHelper.HideView(UIViewDef.ActivityChristmasMain)
end

function M:OnClickTaskReceive(go, item_info)
    self.christmasModel:xmasReceiveTaskAward(self.activity_data.activityId, item_info.data.id)
end

function M:OnClickTaskJump(go, item_info)
    --活动是否结束
    local mainView = UIHelper.FindView(UIViewDef.ActivityChristmasMain)
    local is_end = false
    if mainView ~= nil then
        is_end = mainView:IsExchangeTime()
    end
    if is_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    else
        --回到主界面与角色互动
        if item_info.data.action == 2011 then
            self:Close()
            return
        end
        CommonHelper.ActivityTaskJump(item_info.data.action)
    end
end

function M:OnClickGoods(go, item_info,idx)
    local data = item_info.data
    local id = data.award[idx].itemId
    local num = data.award[idx].count
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.receiveBtn, self.OnClickTaskReceive, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
    for idx,item in pairs(elemsBinder.rewards or {}) do
        UITools.AddSelfClickHandle(self, item, self.OnClickGoods, item_info,idx)
    end
    LocalizationUtil.UpdateUILanguage(elemsBinder, self.uiResLoaderCmptCache)
    elemsBinder.receiveTxt.text = i18NStr.AC_CHRISTMAS_TASK_RECEIVE
    elemsBinder.jumpTxt.text = i18NStr.AC_CHRISTMAS_TASK_GOTO
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local task_data = data
    local elemsBinder = item_info.elemsBinder
    local mask = elemsBinder.mask
  
    elemsBinder.mask:SetActive(false)
    elemsBinder.received:SetActive(false)
    elemsBinder.receiveBtn:SetActive(false)
    elemsBinder.jumpBtn:SetActive(false)
    elemsBinder.taskProgress.text = string.format("%s/%s", task_data.times, task_data.awardTimes)
    if task_action_fill_config[task_data.action] then
        elemsBinder.taskName.text = string.format(i18NStr["ACTIVITY_ACTION_"..task_data.action], task_data.awardTimes)
    else
        elemsBinder.taskName.text = i18NStr["ACTIVITY_ACTION_"..task_data.action]
    end
    if task_data.status == TaskStatus.Finish then
        elemsBinder.receiveBtn:SetActive(true)
    elseif task_data.status == TaskStatus.Received then
        elemsBinder.received:SetActive(true)
        mask:SetActive(true)
    elseif task_data.status == TaskStatus.Todo then
        if task_data.action ~= 2000 then
            elemsBinder.jumpBtn:SetActive(true)
        end
    end
    local awards = task_data.award
    for idx,item in pairs(elemsBinder.rewards) do
        if idx > #awards then
            item:SetActive(false)
        else
            item:SetActive(true)
            local ele = CommonHelper.GetUIElemBinder(item)
            local award = awards[idx]
            local itemId = award.itemId
            local item_cfg = Configuration.item_config[itemId]
            if item_cfg then
                --ele.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                ele.lockRoot.gameObject:SetActive(false)
                ele.use.gameObject:SetActive(false)
                ele.numTxt.text = award.count
                ele.icon:SetNativeSize()
                ele.avatarFrame:SetActive(false)
                ele.icon.gameObject:SetActive(true)
                local item_type = item_cfg.type
                if item_type == EnumDefine.ItemType.Tablecloth then
                    ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                elseif item_type == EnumDefine.ItemType.SpecialEffect then
                    ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                    ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                elseif item_type == EnumDefine.ItemType.AvatarFrame then
                    --头像框
                    ele.avatarFrame:SetActive(true)
                    ele.icon.gameObject:SetActive(false)
                    CommonHelper.SetAvatarFrame(itemId,ele.avatarFrame.transform)
                else
                    ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
                end
            end
        end
    end
end

function M:RefreshTasks()
    local data = self.christmasModel:GetTaskProgress()
    if data == nil then
        return
    end
    self.task_data = data
    GameModules.ModelMgr:GetModel(EModelType.Activity):SortTask(data)
    self.task_list:UpdateListData(data)
end

function M:RefreshData()
    local uiElemsBinder = self.uiElemsBinder
    local data = self.christmasModel:GetMainPageInfo()
    if data == nil then
        uiElemsBinder.coinNumTxt.text = 0
        uiElemsBinder.leftNumTxt.text = "0/0"
        return
    end
    
    uiElemsBinder.coinNumTxt.text = data.fukaseCoins
    uiElemsBinder.leftNumTxt.text = string.format("%s/%s", data.rollDiceLeftTimes, data.rollDiceTotalTimes)
    local time_str = os.date("%Y/%m/%d  %H:%M", self.activity_data.endTime)
    uiElemsBinder.timeTxt.text = string.format(i18NStr.AC_CHRISTMAS_END_TIME,time_str)

    local res_name = "christmas22_img_main01"
    --通过后换成礼物房
    if data.unTriggerStories == nil or #data.unTriggerStories <= 0 then
        res_name = "christmas22_img_main02"
    end
    self.uiElemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityChristmas, res_name)
end

function M:OnxmasTaskProgress(data, req_data)
    self:RefreshTasks()
end

function M:OnxmasReceiveTaskAward(data, req_data)
    for _, task in ipairs(self.task_data) do
        if task.id == req_data.id then
            CommonHelper.ShowReward(task.award)
            break
        end
    end
    self.christmasModel:xmasTaskProgress(self.activity_data.activityId)
    self.christmasModel:xmasMainPageInfo(self.activity_data.activityId)
end

function M:OnXmasMainPageInfo(data, req_data)
    self:RefreshData()
end

function M:OnCMDRefreshCurrency()
    local mainpage_info = self.christmasModel:GetMainPageInfo()
    local num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNumDir(EnumDefine.ItemID.FukaseCoin)
    if num ~= nil then
        mainpage_info.fukaseCoins = num
    end
    self.uiElemsBinder.coinNumTxt.text = mainpage_info.fukaseCoins
end

function M:OnxmasRollDice()
    self.christmasModel:xmasTaskProgress(self.activity_data.activityId)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    uiElemsBinder.refreshTime.text = i18NStr.AC_CHRISTMAS_TASK_REFRESH
    uiElemsBinder.tipsTxt.text = i18NStr.AC_CHRISTMAS_TASK_BUBBLE
end

return M
