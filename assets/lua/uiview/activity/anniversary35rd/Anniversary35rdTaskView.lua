local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase     = require "Modules/UIView/UIViewBase"
local PrefabLoader   = require "Modules/Resource/PrefabLoader"
local TimerTable     = require "Common/TimerTable"
local M              = class(UIViewBase)
local GrayColor      = Color.New(167 / 255,169 / 255,173 / 255)
local GrayTitleColor =  Color.New(121 / 255,121 / 255,121 / 255)

local TaskStatus = EnumDefine.TaskStatus
local TaskSortConfig = {
    [TaskStatus.Received] = 1,
    [TaskStatus.Lock]     = 2,
    [TaskStatus.Todo]     = 2,
    [TaskStatus.Doing]    = 2,
    [TaskStatus.Finish]   = 3,
}

--气泡配置
local BubbleCfg = {
    enter = {key = "sound_content_10042_8001",sound = "8001"},
    click = {
       {key = "sound_content_10042_8005",sound = "8005"},
       {key = "sound_content_10042_8006",sound = "8006"},
       {key = "sound_content_10042_8007",sound = "8007"},
    },
    showTime  = 5,
    spineName = "1004203",
    scale     = {0.35,0.35,0.35},
    pos       = {-95,-420,0},
    role_id   = 10042,
    skin_id   = 1004203,
    model     = 0
}


local TriggerType = {
    Enter = 0,
    Click = 1
}


function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.anniversary35rdModel = GameModules.ModelMgr:GetModel(EModelType.Anniversary35rdModel)
    self.prefabLoader         = PrefabLoader.new()
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.activity_id          = nil
    self.timerTable           = nil
    self.bubbleTimer          = nil
    self.roleGo               = nil
    self.is_rewards           = false
    self.taskListView         = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)            
end

function M:OnShow(activity_id)
    self.activity_id = activity_id
    self.timerTable = TimerTable.new()
    self.anniversary35rdModel:anniversary35TaskProgress(self.activity_id)
    self:OnCurrencyChange()
    self:ShowSpine()
    self:ShowBubble()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg, self.OnClickCurrency)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn,  self.OnClickHelp)

    Event.AddSelfListener(self, NetEvt.anniversary35TaskProgress, self.OnAnniversary35TaskProgress)
    Event.AddSelfListener(self, NetEvt.anniversary35ReceiveTaskAward, self.OnAnniversary35ReceiveTaskAward)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
end


--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopBubbleTimer()

    if self.is_rewards then
        self.anniversary35rdModel:anniversary35Info(self.activity_id)
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnInitTaskItem(itemInfo)
    local elemsBinder = itemInfo.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.goBtn, self.OnClickTaskGo, itemInfo)
    UITools.AddSelfClickHandle(self, elemsBinder.rewardBtn, self.OnClickTaskReward, itemInfo)
    UITools.AddSelfClickHandle(self, elemsBinder.icon.gameObject, self.OnClickItem, itemInfo)
end

function M:OnClickTaskGo(go, itemInfo)
    local data = itemInfo.data
    CommonHelper.ActivityTaskJump(data.action)
end

function M:ShowSpine()

    local uiElemsBinder = self.uiElemsBinder
    self.roleGo = uiElemsBinder.roleGo
    UITools.RemoveSelfClickHandle(self, self.roleGo)
    UITools.AddSelfClickHandle(self, self.roleGo, self.OnClickRoleGo)

end

function M:ShowBubble(trigger_type)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.bubble:SetActive(true)
    local show_msg = BubbleCfg.enter.key
    local sound_name = BubbleCfg.enter.sound
    if trigger_type == 1 then
        --点击
        local rdx = math.random(1,#BubbleCfg.click)
        show_msg = BubbleCfg.click[rdx].key
        sound_name = BubbleCfg.click[rdx].sound
    end
    uiElemsBinder.bubbleMsg.text = i18NStr[show_msg]
    self:StopBubbleTimer()
    SoundManager.StopAudioByType(SoundType.Voice)
    local len = SoundManager.PlayWithRole(BubbleCfg.role_id,BubbleCfg.skin_id,BubbleCfg.model,sound_name,SoundType.Voice)
    self.bubbleTimer = self.timerTable:Append(function ()
        uiElemsBinder.bubble:SetActive(false)
    end,len or BubbleCfg.showTime,1)
end

function M:StopBubbleTimer()
    if self.bubbleTimer then
        self.bubbleTimer:Stop()
        self.bubbleTimer = nil
    end
end

function M:OnClickRoleGo()

    self:ShowBubble(TriggerType.Click)
    CommonHelper.GameFlowLog("activity_35rd_Mori_Luka_click")
end

function M:OnClickTaskReward(go, itemInfo)
    local data = itemInfo.data
    self.anniversary35rdModel:anniversary35ReceiveTaskAward(self.activity_id,data.id,0)
end

function M:OnClickItem(go, itemInfo)
    local data = itemInfo.data
    local award = data.award[1]
    CommonHelper.ShowItemTips(go, award.itemId, award.category)
end

function M:OnUpdateTaskItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    local nameKey = "ACTIVITY_ACTION_" .. data.action
    if not i18NStr[nameKey] then
        logError("key not found:%s", nameKey)
        elemsBinder.title.text = nameKey
    else
        elemsBinder.title.text = string.format(i18NStr[nameKey], data.awardTimes)
    end
    elemsBinder.progress.text = string.format("%s/%s", data.times, data.awardTimes)
    elemsBinder.slider.fillAmount = data.times / data.awardTimes
    local award = data.award[1]
    elemsBinder.num.text = "x"..award.count
    local status = data.status
    elemsBinder.sliderRtf.sizeDelta = Vector2.New(459 * (data.times / data.awardTimes),6)
    elemsBinder.goBtn:SetActive(status == TaskStatus.Todo or status == TaskStatus.Doing)
    elemsBinder.rewardBtn:SetActive(status == TaskStatus.Finish)
    elemsBinder.mask:SetActive(status == TaskStatus.Received)
    if status == TaskStatus.Finish then
        elemsBinder.dir:SetActive(true)
    else
        elemsBinder.dir:SetActive(false)
    end

    if status == TaskStatus.Received then
        elemsBinder.progress.color = GrayColor
        elemsBinder.title.color = GrayTitleColor
    end
end


function M:OnClickClose()
    self:Close()
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.15
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.item_des_10090, pos)
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.Anniversary35rdAct,1)
    CommonHelper.GameFlowLog("activity_35rd_rule_display")
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.Anniversary35rdGuide)
    CommonHelper.GameFlowLog("activity_35rd_info_display")
end

--刷新货币数量
function M:OnCurrencyChange()
    local uiElemsBinder = self.uiElemsBinder
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.Anni35rdAct)
    uiElemsBinder.currencyNum.text = FormatUtil.FormatThreeNum(cnt)
end

function M:OnAnniversary35TaskProgress()
    local task_data = self.anniversary35rdModel:GetTaskData()
    if task_data == nil then
        return
    end
    table.sort(task_data, function(a, b)
        local sortA = TaskSortConfig[a.status]
        local sortB = TaskSortConfig[b.status]
        if sortA ~= sortB then
            return sortA > sortB
        else
            return a.id < b.id
        end
    end)
    self.taskListView:UpdateListData(task_data)
end

function M:OnAnniversary35ReceiveTaskAward(data,req_data,rewards)
    if rewards then
        CommonHelper.ShowReward(rewards)
    end
    self.anniversary35rdModel:anniversary35TaskProgress(self.activity_id)
    self.is_rewards = true
end


function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.actTime.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_3_5anniv_tip_005)
end

return M