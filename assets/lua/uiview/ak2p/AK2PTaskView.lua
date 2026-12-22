local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local TaskLevelIconConfig = {
    [0] = "right_item1_icon_b",
    [100] = "right_item1_icon_s",
    [200] = "right_item1_icon_a",
    [300] = "right_item1_icon_b",
}

local ROLE_ID = 20009
local SOUND_ID = 8006

local TASK_STATUS_SORT = {
    [EnumDefine.TaskStatus.Finish] = 1,
    [EnumDefine.TaskStatus.Todo] = 2,
    [EnumDefine.TaskStatus.Doing] = 2,
    [EnumDefine.TaskStatus.Received] = 3,
    [EnumDefine.TaskStatus.Lock] = 4,
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type AK2PModel
    self.ak2pModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)

    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.taskListView = SimpleListView.new(uiElemsBinder.taskListView, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)

    self.progressAwardItems = {}
    for i, v in ipairs(uiElemsBinder.progressAwardItems) do
        self.progressAwardItems[i] = CommonHelper.GetUIElemBinder(v)
        UITools.AddSelfClickHandleSafe(self, v, self.OnProgressAwardItemClick, i)
    end

    self.bubbleTimer = nil
    self.roleGo = nil
    self.data = nil
end

function M:OnInitTaskItem(itemInfo)
    local elemsBinder = itemInfo.elemsBinder

    UITools.AddSelfClickHandleSafe(self, elemsBinder.jumpButton, self.OnJumpButtonClick, itemInfo)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.getButton, self.OnGetButtonClick, itemInfo)
end

function M:OnUpdateTaskItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    local levelIcon = TaskLevelIconConfig[data.level] or TaskLevelIconConfig[0]
    elemsBinder.qualityIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AK2PTask", levelIcon)
    elemsBinder.progressText.text = string.format("%s/%s", data.times, data.awardTimes)
    local desKey = string.format("act_ak_main_task_%s_%s", data.action, data.awardTimes)
    elemsBinder.descText.text = i18NStr[desKey]

    local award = data.award[1]
    local itemConfig = Configuration.item_config[award.itemId]
    if itemConfig then
        elemsBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadItem(itemConfig.icon)
        elemsBinder.itemIcon:SetNativeSize()
    end

    elemsBinder.itemCntText.text = award.count

    local status = data.status

    elemsBinder.jumpButton:SetActive(status == EnumDefine.TaskStatus.Todo or status == EnumDefine.TaskStatus.Doing)
    elemsBinder.getButton:SetActive(status == EnumDefine.TaskStatus.Finish)
    elemsBinder.finish:SetActive(status == EnumDefine.TaskStatus.Received)

    elemsBinder.redDot:SetActive(status == EnumDefine.TaskStatus.Finish)
end

function M:OnJumpButtonClick(go, itemInfo)
    local data = itemInfo.data
    local isJump, isCloseSelf = CommonHelper.ActivityTaskJump(data.action)
    if isCloseSelf then
        self.ak2pModel:CloseAllPanel()
    end
end

function M:OnGetButtonClick(go, itemInfo)
    local data = itemInfo.data
    self.ak2pModel:akReceiveTaskAward(data.id, 0)
end

function M:OnShow(data)
    self.ak2pModel:akTaskInfo()
    self:OnCurrencyChange()
    self:LoadRole()
    self:PlayBubble()
end

function M:LoadRole()
    self:UnloadRole()

    local resName = CommonHelper.GetSpineResName(ROLE_ID,0, 0)
    local rolePrefab = self.uiResLoaderCmptCache:LoadPrefab(EResType.Spine, resName)
    self.roleGo = FunctionUtil.newObject(rolePrefab, self.uiElemsBinder.roleRoot)
end

function M:UnloadRole()
    if not self.roleGo then
        return
    end

    FunctionUtil.destroy(self.roleGo)
    self.roleGo = nil
end

function M:UnloadRole()
    if not self.roleGo then
        return
    end

    FunctionUtil.destroy(self.roleGo)
    self.roleGo = nil
end

function M:PlayBubble()
    local uiElemsBinder = self.uiElemsBinder

    self:StopBubble()

    uiElemsBinder.bubble:SetActive(true)
    local key = CommonHelper.GetSoundContentName(ROLE_ID, 0, 0, SOUND_ID)
    uiElemsBinder.bubbleText.text = i18NStr[key]

    local len = SoundManager.PlayWithRole(ROLE_ID, 0, 0, SOUND_ID, SoundType.Voice)
    self.bubbleTimer = Timer.New(function()
        uiElemsBinder.bubble:SetActive(false)
    end, len, 1)
    self.bubbleTimer:Start()
end

function M:StopBubble()
    SoundManager.StopAudioByType(SoundType.Voice)
    self.uiElemsBinder.bubble:SetActive(false)
    if self.bubbleTimer then
        self.bubbleTimer:Stop()
        self.bubbleTimer = nil
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.homeButton, self.OnHomeButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.fragmentButton, self.OnCurrencyClick, EnumDefine.ItemID.AKFragment)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.stakesButton, self.OnCurrencyClick, EnumDefine.ItemID.AKStakes)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.roleRoot.gameObject, self.OnRoleClick)

    Event.AddSelfListener(self, NetEvt.akTaskInfo, self.OnAkTaskInfo)
    Event.AddSelfListener(self, NetEvt.akReceiveTaskAward, self.OnAkReceiveTaskAward)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
    Event.AddSelfListener(self, NetEvt.cmd_activity_task_finish, self.OnCMDActivityTaskFinish)
end

function M:OnClickClose()
    self.ak2pModel:akInfo()
    self:Close()
end

function M:OnHomeButtonClick()
    self.ak2pModel:CloseAllPanel()
end

function M:OnCurrencyClick(go, itemId)
    self.ak2pModel:OpenCurrencyTips(go, itemId)
end

function M:OnRoleClick()
    self:PlayBubble()
end

function M:OnAkTaskInfo(data)
    self.data = data

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.totalStakesText.text = data.allTimes

    table.sort(data.dailyTaskProgress, function(a, b)
        local sortA = TASK_STATUS_SORT[a.status]
        local sortB = TASK_STATUS_SORT[b.status]

        local levelA = a.level
        local levelB = b.level

        if sortA ~= sortB then
            return sortA < sortB
        elseif levelA ~= levelB then
            return levelA < levelB
        else
            return a.id < b.id
        end
    end)

    self.taskListView:UpdateListData(data.dailyTaskProgress)

    local progress = Mathf.Clamp(data.allTimes / data.progressList[#data.progressList].awardTimes, 0, 1)
    uiElemsBinder.progressSlider.value = progress

    for i, v in ipairs(data.progressList) do
        local item = self.progressAwardItems[i]
        self:UpdateProgressAwardItem(item, v)
    end
end

function M:UpdateProgressAwardItem(item, data)
    item.progressText.text = data.awardTimes

    local status = data.status
    item.finish:SetActive(status == EnumDefine.TaskStatus.Finish)
    item.redDot:SetActive(status == EnumDefine.TaskStatus.Finish)
    item.icon:SetActive(status ~= EnumDefine.TaskStatus.Received)
    item.received:SetActive(status == EnumDefine.TaskStatus.Received)
end

function M:OnProgressAwardItemClick(go, index)
    if not self.data then
        return
    end

    local data = self.data.progressList[index]
    if data.status == EnumDefine.TaskStatus.Finish then
        self.ak2pModel:akReceiveTaskAward(data.id, 1)
        CommonHelper.GameFlowLog("activity_ak_mission_token2_click", index)
    elseif data.status ~= EnumDefine.TaskStatus.Received then
        CommonHelper.ShowTips(i18NStr.act_ak_main_mission_toast)
    end
end

function M:OnAkReceiveTaskAward(data)
    self.ak2pModel:akTaskInfo()
    CommonHelper.ShowReward(data)
end

function M:OnCurrencyChange()
    local uiElemsBinder = self.uiElemsBinder

    local fragmentCnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AKFragment)
    uiElemsBinder.fragmentText.text = FormatUtil.FormatAmout7(fragmentCnt)

    local stakesCnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AKStakes)
    uiElemsBinder.stakesText.text = FormatUtil.FormatAmout7(stakesCnt)
end

function M:OnCMDActivityTaskFinish()
    self.ak2pModel:akTaskInfo()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:UnloadRole()
    self:StopBubble()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

    local lan = LocalizationUtil.GetLanguage()

    local tipsSorts
    if lan == LanguageType.Korean or lan == LanguageType.Japanese then
        tipsSorts = uiElemsBinder.tipsSorts2
    else
        tipsSorts = uiElemsBinder.tipsSorts1
    end
    for i, v in ipairs(tipsSorts) do
        v:SetAsLastSibling()
    end
end

return M