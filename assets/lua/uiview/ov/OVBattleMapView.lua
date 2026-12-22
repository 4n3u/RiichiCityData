local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local LockColor = Color.New(128/255, 128/255, 128/255, 1)
local NormalColor = Color.New(1, 1, 1, 1)

local LevelStatus = {
    Lock = 0,
    Unlock = 1,
    Done = 2,
}

local AnimType = {
    Right_Idle = "IDLE",
    Right_Walk = "WALK",
    Left_Idle = "IDLE2",
    Left_Walk = "WALK2",
}

local RoleMoveSpeed = 600

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type OVModel
    self.ovModel = GameModules.ModelMgr:GetModel(EModelType.OVModel)

    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.levelsElemsBinder = {}
    for i, v in ipairs(self.uiElemsBinder.levels) do
        self.levelsElemsBinder[i] = CommonHelper.GetUIElemBinder(v)
    end

    self.data = nil
    self.curRoleId = nil
    self.roleGo = nil
    self.roleElemBinder = nil
    self.countDownLevels = {}

    self.roleCurLevelIndex = 0
    self.roleTargetLevelIndex = 0
    self.isRoleRight = nil
    self.isOpen = true
    self.isWaitOpen = false
end

function M:OnShow(data)
    self.timerTable = TimerTable.new()

    if data then
        self:RefreshTaskStatus(data)
    end

    local activityData = self.ovModel:GetActivityData()
    if activityData then
        self:ChangeRole(activityData.roleId)
    end

    self.isOpen = true
    self.ovModel:ovLevelInfo()
    self.ovModel:ovActivityInfo()

    self:OnCurrencyChange()

    self.ovModel:RefreshBGM()

    UIHelper.HideView(UIViewDef.OVTask)

    UpdateBeat:Add(self.OnUpdate, self)
end

function M:OnUpdate()
    if self.roleCurLevelIndex == self.roleTargetLevelIndex then
        return
    end

    local skeleton = self.roleElemBinder.skeleton
    local isRight = self.roleTargetLevelIndex > self.roleCurLevelIndex
    local step = isRight and 1 or -1
    local targetIndex = self.roleCurLevelIndex + step

    if self.isRoleRight ~= isRight then
        self.isRoleRight = isRight
        local animName = isRight and AnimType.Right_Walk or AnimType.Left_Walk
        skeleton.AnimationState:SetAnimation(0, animName, true)
    end

    local targetLevel = self.uiElemsBinder.levels[targetIndex]
    local targetPos = targetLevel.transform.localPosition
    local curPos = self.uiElemsBinder.roleRoot.localPosition

    local dir = targetPos - curPos
    local distance = dir.magnitude
    local moveDist = RoleMoveSpeed * Time.deltaTime

    if moveDist >= distance then
        self.roleCurLevelIndex = targetIndex
        curPos = targetPos
    else
        curPos = curPos + dir.normalized * moveDist
    end

    self.uiElemsBinder.roleRoot.localPosition = curPos

    if self.roleCurLevelIndex == self.roleTargetLevelIndex then
        local animName = isRight and AnimType.Right_Idle or AnimType.Left_Idle
        skeleton.AnimationState:SetAnimation(0, animName, true)
        if self.isWaitOpen then
            self.isWaitOpen = false
            self:OpenLevelInfo()
        end
    end
end

function M:OpenLevelInfo()
    local data = self.data.levels[self.roleCurLevelIndex]
    if not data then
        return
    end
    UIHelper.ShowView(UIViewDef.OVBattleLevelInfo, data)
end

function M:ChangeRole(roleId)
    if self.curRoleId == roleId then
        return
    end

    self.curRoleId = roleId
    self:LoadRole(roleId)
end

function M:LoadRole(roleId)
    self:UnloadRole()

    local resName = "ov_q_" .. roleId
    local rolePrefab = self.uiResLoaderCmptCache:LoadPrefab(EResType.NormalSpine, resName)
    self.roleGo = FunctionUtil.newObject(rolePrefab, self.uiElemsBinder.spineRoot)
    self.roleElemBinder = CommonHelper.GetUIElemBinder(self.roleGo)
end

function M:UnloadRole()
    if not self.roleGo then
        return
    end

    FunctionUtil.destroy(self.roleGo)
    self.roleGo = nil
    self.roleElemBinder = nil
end

function M:RefreshMap()
    local uiElemsBinder = self.uiElemsBinder
    local currentIndex = self.data.currentIndex
    local serverTime = CommonHelper.GetCurrSrvTime()
    self.countDownLevels = {}
    for i, v in ipairs(self.levelsElemsBinder) do
        local levelData = self.data.levels[i]
        local isCur = currentIndex == i

        if i == #self.levelsElemsBinder then
            uiElemsBinder.levels[i]:SetActive(isCur)
        end

        v.selected:SetActive(isCur)
        v.selectedIcon:SetActive(isCur)

        local isLock = levelData.status == LevelStatus.Lock or i > currentIndex
        v.title.color = isLock and LockColor or NormalColor

        v.unlock:SetActive(false)

        v.clear:SetActive(levelData.status == LevelStatus.Done)

        local remainTime = levelData.stratTime - serverTime
        v.lockTipsText.gameObject:SetActive(remainTime > 0)
        if remainTime > 0 then
            table.insert(self.countDownLevels, i)
        end
    end

    if self.isOpen then
        self.isOpen = false
        uiElemsBinder.roleRoot.localPosition = uiElemsBinder.levels[currentIndex].transform.localPosition
        self.roleCurLevelIndex = currentIndex
        self.roleTargetLevelIndex = currentIndex
    elseif self.roleTargetLevelIndex == self.roleCurLevelIndex then -- 只有在角色没移动的时候进行设置
        self.roleTargetLevelIndex = currentIndex
    end

    -- 居中
    local viewWidth = uiElemsBinder.mapScrollView.transform.rect.width
    local contentWidth = uiElemsBinder.mapScrollViewContent.rect.width
    local x = uiElemsBinder.levels[currentIndex].transform.localPosition.x - viewWidth * 0.5
    uiElemsBinder.mapScrollView.horizontalNormalizedPosition = Mathf.Clamp(x / (contentWidth - viewWidth), 0, 1)

    self.timerTable:StopAll()

    if #self.countDownLevels > 0 then
        self:UpdateCountDownLevels()
        self.timerTable:Append(function()
            self:UpdateCountDownLevels()
        end, 1, -1)
    end
end

function M:UpdateCountDownLevels()
    local hasUnlock = false
    for i = #self.countDownLevels, 1, -1 do
        local index = self.countDownLevels[i]
        local remainTime = self:InnerUpdateCountDownLevel(index)
        if remainTime <= 0 then
            hasUnlock = true
            table.remove(self.countDownLevels, i)
        end
    end
    if hasUnlock then
        self.ovModel:ovLevelInfo()
    end
end

function M:InnerUpdateCountDownLevel(index)
    local data = self.data.levels[index]
    local elemsBinder = self.levelsElemsBinder[index]
    local orgRemainTime = data.stratTime - CommonHelper.GetCurrSrvTime()
    local remainTime = math.max(0, orgRemainTime)
    elemsBinder.lockTipsText.text = DateUtil.FormatTime2HMS2(remainTime)
    elemsBinder.lockTipsText.gameObject:SetActive(remainTime > 0)
    return remainTime
end

function M:RefreshTaskStatus(data)
    data = data or self.ovModel:GetActivityData()
    if not data then
        return
    end
    self.uiElemsBinder.taskRedPoint:SetActive(data.redPointTask)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.helpButton, self.OnHelpButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ruleButton, self.OnRuleButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.storyButton, self.OnStoryButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.homeButton, self.OnHomeButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.taskButton, self.OnTaskButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.currency, self.OnCurrencyClick)

    for i, v in ipairs(uiElemsBinder.levels) do
        UITools.AddSelfClickHandleSafe(self, v, self.OnLevelClick, i)
    end

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
    Event.AddSelfListener(self, NetEvt.ovLevelInfo, self.OnOVLevelInfo)
    Event.AddSelfListener(self, NetEvt.ovActivityInfo, self.OnOVActivityInfo)
end

function M:OnClickClose()
    self:Close()
end

function M:OnHelpButtonClick()
    UIHelper.ShowView(UIViewDef.OVHelp)
end

function M:OnRuleButtonClick()
    UIHelper.ShowView(UIViewDef.OVRule)
end

function M:OnStoryButtonClick()
    UIHelper.ShowView(UIViewDef.OVStory)
end

function M:OnHomeButtonClick()
    self.ovModel:CloseAllPanel(true)
end

function M:OnTaskButtonClick()
    UIHelper.ShowView(UIViewDef.OVTask)
    CommonHelper.GameFlowLog("activity_ov_home_btn_task_click")
end

function M:OnCurrencyClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.15

    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.item_des_10087, pos)
    CommonHelper.GameFlowLog("activity_ov_home_btn_token_info_click")
end

function M:OnLevelClick(go, index)
    if not self.data or self.roleCurLevelIndex ~= self.roleTargetLevelIndex then
        return
    end

    local data = self.data.levels[index]
    if not data then
        return
    end

    if self.roleTargetLevelIndex == index then
        self:OpenLevelInfo()
    else
        self.isWaitOpen = true
        self.roleTargetLevelIndex = index
    end
end

function M:OnCurrencyChange()
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.OVCoin)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatAmout7(cnt)
end

function M:OnOVLevelInfo(data)
    self.data = data
    self:RefreshMap()

    if data.isFirstView then
        self.ovModel:PlayStory(2, true)
    end
end

function M:OnOVActivityInfo(data)
    self:RefreshTaskStatus(data)
    self:ChangeRole(data.roleId)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    UpdateBeat:Remove(self.OnUpdate, self)
    self:UnloadRole()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    self.data = nil

    self.ovModel:RefreshBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M