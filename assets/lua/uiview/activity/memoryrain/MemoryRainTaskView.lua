--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MemoryRainTaskBinder
---@field tabBG1 UnityEngine.GameObject
---@field tabBG2 UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field homeBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field bgMask UnityEngine.GameObject
---@field mofangValueClick UnityEngine.GameObject
---@field fill1 UnityEngine.UI.Image
---@field fill2 UnityEngine.UI.Image
---@field fill3 UnityEngine.UI.Image
---@field text1 UnityEngine.UI.Text
---@field text2 UnityEngine.UI.Text
---@field bgMaskText UnityEngine.UI.Text
---@field mofangValueText UnityEngine.UI.Text

---@class MemoryRainTaskRewardBinder
---@field itemLightBg UnityEngine.GameObject
---@field getedImg UnityEngine.GameObject
---@field passFlagBg UnityEngine.UI.Image
---@field passText UnityEngine.UI.Text
---@field passFlagBg2 UnityEngine.UI.Image

function M:OnBindVariable()
    ---@type MemoryRainTaskViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
local tab_clolors = {
    Color.New(55 / 255, 70 / 255, 142 / 255, 1),
    Color.New(1, 1, 1, 1),
}

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type MemoryRainModel
    self.MemoryRainDiaryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryRainModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type rainMemSplTaskInfoData[]
    self.rainMemSplTaskInfoData = {}
    self.tab_comp = MultiToggleComp.new(self.uiElemsBinder.tabList, 1, tab_clolors, self.OnTabChange, self)
    ---@type MemoryRainTaskRewardBinder[]
    self.rewardItemBinderList = {}
    for i,v in pairs(self.uiElemsBinder.rewardItemList) do
        self.rewardItemBinderList[i] = CommonHelper.GetUIElemBinder(v)
    end
    self.curTabType = 1
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.MemoryRainDiaryModel:rainMemSplTaskInfo()
    self.curTabType = 1
    self.isEnter = true
    self.uiElemsBinder.rewardItemRect:SetActive(false)
    self.uiElemsBinder.fixAnim:SetActive(false)
    self:PlayActBgMusic("bgm_mo_With_memories_LP")
    Event.Brocast(InternalEvt.hide_taskRed)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.ruleBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mofangValueClick,self.OnClickMofangValueClick)

    Event.AddSelfListener(self, NetEvt.rainMemSplTaskInfo, self.OnRainMemSplTaskInfo)
    Event.AddSelfListener(self, NetEvt.rainMemSplTaskBuy, self.OnRainMemSplTaskBuy)


    ---@param binder MemoryRainTaskRewardBinder
    for idx,binder in pairs(self.rewardItemBinderList) do
        UITools.AddSelfClickHandle(self,binder.clickGo,self.OnClickTaskReward,idx)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.MemoryRainDiaryModel:HideTipsPanel()
    Event.Brocast(InternalEvt.replay_mainAnimator)
end

function M:PlayActBgMusic(bg_name)
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath("storyBgm", bg_name, SoundType.back, true)
    end
end


function M:OnRainMemSplTaskBuy()
    self.MemoryRainDiaryModel:rainMemSplTaskInfo()
end

function M:OnRainMemSplTaskInfo()
    local uiElemsBinder = self.uiElemsBinder
    self.rainMemSplTaskInfoData = self.rainMemSplTaskInfoData or {}
    local rainMemSplTaskInfoData = self.MemoryRainDiaryModel:GetCurRainMemSplTaskInfoData()
    for i,v in pairs(rainMemSplTaskInfoData) do
        self.rainMemSplTaskInfoData[v.type] = v
    end
    self:OnRefreshView()
end

function M:OnRefreshView()
    self.uiElemsBinder.rewardItemRect:SetActive(true)
    local curData = self.rainMemSplTaskInfoData[self.curTabType]
    if self.isEnter then
        --如果是刚进来，那么判断解锁情况，教堂修复的优先打开
        if self.rainMemSplTaskInfoData[2] and self.rainMemSplTaskInfoData[2].unlock then
            self.curTabType = 2
            curData = self.rainMemSplTaskInfoData[self.curTabType]
            self.tab_comp:SetSelect(2)
        end
    end
    self.isEnter = false

    ---@type MemoryRainTaskBinder
    local uiElemsBinder = self.uiElemsBinder
    local matrialValue = self.bagpackModel:GetItemNum(EnumDefine.ItemID.MatrialValue)
    uiElemsBinder.mofangValueText.text = matrialValue
    uiElemsBinder.bgMask:SetActive(not curData.unlock)
    uiElemsBinder.tabBG1:SetActive(curData.type == 1)
    uiElemsBinder.tabBG2:SetActive(curData.type == 2)
    uiElemsBinder.bgMaskText.text = i18NStr["act_mor_tasks_unlock_"..curData.type]
    local passNum = 0
    ---@param taskData rainMemSplTaskProductData
    for idx,taskData in pairs(curData.productList) do
        local taskBinder = self.rewardItemBinderList[idx]
        if taskData.leftNum > 0 and taskData.unlock then
            taskBinder.itemLightBg:SetActive(true)
        else
            taskBinder.itemLightBg:SetActive(false)
        end
        taskBinder.passText.text = taskData.payment.count
        taskBinder.grandPrize:SetActive(curData.bigAwardId == taskData.id)
        taskBinder.getedImg:SetActive(taskData.leftNum <= 0)

        local item_cfg = Configuration.item_config[taskData.product.itemId]
        if nil == item_cfg then
            --local titleCfg = Configuration.title_config[taskData.product.itemId]
            taskBinder.rewardIcon.sprite = self.uiResLoaderCmptCache:LoadTitle(taskData.product.itemId)
        else
            taskBinder.rewardIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        end

        taskBinder.rewardIcon:SetNativeSize()
        taskBinder.passFlagBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MemoryRainTask", taskData.unlock and "center_group1_bottom-plate_passed" or "center_group1_bottom-plate_not20passed")
        taskBinder.passFlagBg2.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MemoryRainTask", taskData.unlock and "center_group1_level_passed" or "center_group1_level_not-passed")
        if taskData.unlock then
            passNum = passNum + 1
        end
    end
    self:SetCurPassByValue(passNum)
end

function M:OnClickTaskReward(go,idx)
    local curData = self.rainMemSplTaskInfoData[self.curTabType]
    local rewardData = curData.productList[idx]
    if rewardData.leftNum > 0 and rewardData.unlock then
        self.MemoryRainDiaryModel:PlayEffAudio()
        self.uiElemsBinder.fixAnim:SetActive(true)
        self.timerTable:Append(function()
            self.uiElemsBinder.fixAnim:SetActive(false)
            self.MemoryRainDiaryModel:rainMemSplTaskBuy(rewardData.id,self.curTabType,rewardData.product)
        end,1,1)
    else
        local itemCfg = Configuration.item_config[rewardData.product.itemId or rewardData.product.itemID]
        if itemCfg then
            UIHelper.ShowView(UIViewDef.ItemTips, rewardData.product, go.transform.position)
        else
            local pos = go.transform.position
            pos.y = pos.y + 0.12
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, rewardData.product.itemId, pos)
        end
    end
end

function M:OnTabChange(idx, pre_select_idx)
    self.MemoryRainDiaryModel:PlayClickAudio()
    self.curTabType = idx
    self:OnRefreshView()
end

function M:OnClickTip()
    self.MemoryRainDiaryModel:PlayClickAudio()
    UIHelper.ShowView(UIViewDef.MemoryRainRule)
end

function M:OnClickMofangValueClick(go)
    self.MemoryRainDiaryModel:PlayClickAudio()
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.2
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.act_mor_tasks_item_des, pos)
end

function M:OnClickHome()
    self.MemoryRainDiaryModel:PlayClickAudio()
    local moGameModel = GameModules.ModelMgr:GetModel(EModelType.MOGameModel)
    moGameModel:ComeHome()
end

function M:OnClickClose()
    self.MemoryRainDiaryModel:PlayClickAudio()
    self:PlayActBgMusic("bgm_mo_Palpitation_AfterRain")
    self:Close()
end

--设置当前进度
function M:SetCurPassByValue(passValue)
    if passValue == nil or passValue < 0 then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    if passValue <= 4 then
        uiElemsBinder.fill2.fillAmount = 0
        uiElemsBinder.fill3.fillAmount = 0
        uiElemsBinder.fill1.fillAmount = (passValue - 1) / 3
    elseif passValue <= 5 then
        uiElemsBinder.fill1.fillAmount = 1
        uiElemsBinder.fill3.fillAmount = 0
        uiElemsBinder.fill2.fillAmount = 1
    elseif passValue <= 8 then
        uiElemsBinder.fill1.fillAmount = 1
        uiElemsBinder.fill2.fillAmount = 1
        uiElemsBinder.fill3.fillAmount = (passValue - 5) / 3
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    self.uiElemsBinder.text1.text =i18NStr.act_mor_event_time .. DateUtil.TransLocalTimeByStr(i18NStr.act_mor_time)
    self.uiElemsBinder.text2.text = i18NStr.act_mor_tasks_des
    local tabNames = {i18NStr.act_mor_sugoroku_e8,i18NStr.act_mor_sugoroku_e9}
    self.tab_comp:UpdateName(tabNames)
end

return M
