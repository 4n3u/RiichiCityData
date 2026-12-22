--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRLinkageGameDiscussViewBinder
---@field closeBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field currencyClick UnityEngine.GameObject
---@field enterBtn UnityEngine.GameObject
---@field lockBeforeLockText UnityEngine.GameObject
---@field noneImg UnityEngine.GameObject
---@field buttleBagBtn UnityEngine.GameObject
---@field descScrolView UnityEngine.UI.ScrollRect
---@field currencyText UnityEngine.UI.Text
---@field chapterDesc UnityEngine.UI.Text
---@field roleImg UnityEngine.UI.Image

function M:OnBindVariable()
    ---@type DRLinkageGameDiscussViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)


    ---@type DRLinkageModel
    self.DRLinkageModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.selectIdx = 1
    self.tab_comp = MultiToggleComp.new(self.uiElemsBinder.tabList, self.selectIdx, nil, self.OnTabChange, self)

    self.tabBinderList = {}
    for i,go in pairs(self.uiElemsBinder.tabList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        table.insert(self.tabBinderList,binder)
    end

    self.reviewItemBinderList = {}
    for i,go in pairs(self.uiElemsBinder.reviewItemList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        table.insert(self.reviewItemBinderList,binder)
    end

    self.curRewardItemBiner = CommonHelper.GetUIElemBinder(self.uiElemsBinder.curRewardItem)
end

function M:OnShow(chapterId,next_story_id,lunpoChapterId)
    --self.DRLinkageModel:drDoneChapter(lunpoChapterId,next_story_id)
    self.isOnShow = true
    self.timerTable = TimerTable.new()
    self.selectIdx = chapterId or 1
    self.DRLinkageModel:drChapterInfo()
    self.uiElemsBinder.dRLinkageGameDiscussAnim:Update(0)
    self.timerTable:Append(function()
        self.uiElemsBinder.detailsShowAnim:Play("RCdetailsShow",0,0)
    end,0,1,nil,nil,true)
    if next_story_id then
        local story_name = self.DRLinkageModel:GetStroyNameById(next_story_id)
        CommonHelper.PlayStoryByFileName(story_name,function()
            self.DRLinkageModel:drDoneChapter(lunpoChapterId,next_story_id)
        end,true)
    end
end

function M:OnTabChange(idx)
    if not self.uiElemsBinder then
        return
    end
    self.selectIdx = idx
    self:OnRefershView()
    self.uiElemsBinder.detailsShowAnim:Play("RCdetailsShow",0,0)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.enterBtn, self.OnClickEnterBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buttleBagBtn, self.OnClickButtleBagBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyClick, self.OnClickCurrencyClick)

    Event.AddSelfListener(self, NetEvt.drChapterInfo, self.OnRefershView)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, InternalEvt.showEnd, self.OnPlayEnd)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnExpNumChange()
    local heiBaiXiongTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.HeiBaiXiongCoin)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatAmout7(heiBaiXiongTextNum)
end

function M:OnRefershView()
    self:SetDefaultIndex()
    self:RefershButtleConent()
    self:RefershTabState()
    self:OnExpNumChange()
end

function M:OnCheckEndStory()
    if self.isOnShow then
        ---@type drChapterInfo
        local chapterDatas = self.DRLinkageModel:GetdrChapterInfoData()
        local isAllGet = true
        for i=1,7 do
            local chapterData = chapterDatas.chapterList[i]
            if chapterData and chapterData.status ~= EnumDefine.TaskStatus.Received then
                isAllGet = false
                break
            end
        end
        local drInfoData = self.DRLinkageModel:GetdrInfoData()
        if not drInfoData.doneEndStory and isAllGet then
            drInfoData.doneEndStory = true
            CommonHelper.PlayStoryByFileName("story_800515",function()
                self.DRLinkageModel:drDoneStory(2)
            end,true)
        end
    end
end

---@param chapterList drChapter[]
function M:GenerateIdMap(chapterList)
    if self.LockStrMap then
        return
    end
    local index = 1
    self.LockStrMap = {}
    for i,v in pairs(chapterList) do
        for i,v in pairs(v.storyList) do
            local storyName = self.DRLinkageModel:GetStroyNameById(v.id)
            if storyName then
                self.LockStrMap[v.id] = index
                index = index + 1
            end
        end
    end
end

function M:SetDefaultIndex()
    if self.isOnShow then
        ---@type drChapterInfo
        local chapterDatas = self.DRLinkageModel:GetdrChapterInfoData()
        local curChapterId
        for i=1,7 do
            local chapterData = chapterDatas.chapterList[i]
            if chapterData and chapterData.status == EnumDefine.TaskStatus.Todo then
                curChapterId = i
                break
            end
        end
        if not curChapterId then
            curChapterId = 7
        end
        self.selectIdx = curChapterId
        self.isOnShow = false
        self.tab_comp:SetSelect(self.selectIdx)
        if self.selectIdx >= 5 then
            self.uiElemsBinder.tabScrollView.verticalNormalizedPosition = 0
        end
    end
end

function M:RefershButtleConent()
    ---@type drChapterInfo
    local chapterDatas = self.DRLinkageModel:GetdrChapterInfoData()
    local chapterData = chapterDatas.chapterList[self.selectIdx]
    local isLock = chapterData.status == EnumDefine.TaskStatus.Lock
    local isShowDesc = chapterData.status < EnumDefine.TaskStatus.Finish
    local uiElemsBinder = self.uiElemsBinder
    self:GenerateIdMap(chapterDatas.chapterList)
    uiElemsBinder.noneImg:SetActive(isLock)
    uiElemsBinder.lockBeforeLockText:SetActive(isLock)
    uiElemsBinder.enterBtn:SetActive(not isLock)

    local reward = chapterData.awardList[1]
    local item_cfg = Configuration.item_config[reward.itemId]
    local title_cfg_item = Configuration.title_config[reward.itemId]
    if title_cfg_item ~= nil and reward.category == EnumDefine.Category.Title then
        self.curRewardItemBiner.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(reward.itemId)
        self.curRewardItemBiner.giftNum.text = ""
        self.curRewardItemBiner.iconTrans.localScale = Vector3.New(0.6, 0.6, 1)
        self.curRewardItemBiner.iconTrans.localRotation = Quaternion.Euler(0, 0, 15)
    else
        self.curRewardItemBiner.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        self.curRewardItemBiner.giftNum.text = reward.count
        self.curRewardItemBiner.iconTrans.localScale = Vector3.New(0.7, 0.7, 1)
        self.curRewardItemBiner.iconTrans.localRotation = Quaternion.Euler(0, 0, 0)
    end
    self.curRewardItemBiner.icon:SetNativeSize()
    self.curRewardItemBiner.getedFlag:SetActive(chapterData.status >= EnumDefine.TaskStatus.Received)
    UITools.RemoveSelfClickHandle(self, self.curRewardItemBiner.itemClick)
    UITools.AddSelfClickHandle(self, self.curRewardItemBiner.itemClick, self.OnClickReviewReward, reward.itemId)
    uiElemsBinder.chapterDesc.text = isLock and "" or i18NStr["DR_ACTIVITY_DEBATE_TEXT_CH"..self.selectIdx]

    local isPassFlag = true
    local showItemDatas = {}
    for i,v in pairs(chapterData.storyList) do
        local storyName = self.DRLinkageModel:GetStroyNameById(v.id)
        if storyName then
            table.insert(showItemDatas,v)
        else
            self.curDiscussData = v --当前对局论破的不间断讨论剧情ID就在里面
        end
        if not v.unlock then
            isPassFlag = false
        end
    end
    uiElemsBinder.passFlagImg:SetActive(isPassFlag)

    for i,binder in pairs(self.reviewItemBinderList) do
        local data = showItemDatas[i]
        if data then
            UITools.RemoveSelfClickHandle(self, binder.reviewBtn)
            UITools.AddSelfClickHandle(self, binder.reviewBtn, self.OnClickReviewBtn, data.id)
            UITools.RemoveSelfClickHandle(self, binder.itemGo)
            UITools.AddSelfClickHandle(self, binder.itemGo, self.OnClickReviewItemGo, data)
            binder.itemGo:SetActive(true)
            local storyIndex = self.LockStrMap[data.id] + 1
            if data.unlock then
                binder.reviewBtn:SetActive(true)
                binder.unLockGo:SetActive(false)
                binder.reviewItemName.text = i18NStr["DR_ACTIVITY_STORY"..storyIndex]
            else
                binder.reviewBtn:SetActive(false)
                binder.unLockGo:SetActive(true)
                binder.reviewItemName.text = ""
                binder.lockText.text = i18NStr.DR_ACTIVITY_LOCKED
            end
        else
            binder.itemGo:SetActive(false)
        end
    end
    for i,go in pairs(uiElemsBinder.chapterNameGoList) do
        go:SetActive(i == self.selectIdx)
    end
end

function M:OnClickReviewItemGo(go,data)
    if not data.unlock then
        local storyIndex = self.LockStrMap[data.id] + 1
        CommonHelper.ShowTips(i18NStr["DR_ACTIVITY_UNLOCK_TOAST_STORY"..storyIndex])
    end
end

function M:OnClickReviewReward(go,itemId)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    local title_cfg_item = Configuration.title_config[itemId]
    if title_cfg_item ~= nil then
        pos.y = pos.y + 0.05
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, itemId, pos)
    else
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemId, num = 1}, go.transform.position)
    end

end

function M:OnClickReviewBtn(go,charptid)
    local charptid = charptid
    local storyName = self.DRLinkageModel:GetStroyNameById(charptid)
    if storyName then
        CommonHelper.PlayStoryByFileName(storyName,function()
            SoundManager.PlayBgMusic(EnumDefine.SoundName.DylinkageBgm)
        end,true)
    end
end


function M:RefershTabState()
    ---@type drChapterInfo
    local chapterData = self.DRLinkageModel:GetdrChapterInfoData()
    for i,data in pairs(chapterData.chapterList) do
        local tabBinder = self.tabBinderList[data.id]
        local isLock = data.status == EnumDefine.TaskStatus.Lock
        if isLock then
            --选中状态
            if self.selectIdx == data.id then
                tabBinder.selectLock:SetActive(true)
                tabBinder.selectLocking:SetActive(false)
                tabBinder.selectFinishFlag:SetActive(false)
            else
                tabBinder.normalLock:SetActive(true)
                tabBinder.normalLocking:SetActive(false)
                tabBinder.normalFinishFlag:SetActive(false)
            end
        else
            local isLocking = data.status == EnumDefine.TaskStatus.Todo
            --没锁且选中状态
            if self.selectIdx == data.id then
                tabBinder.selectLock:SetActive(false)
                tabBinder.selectLocking:SetActive(isLocking)
                tabBinder.selectFinishFlag:SetActive(not isLocking)
            else
                tabBinder.normalLock:SetActive(false)
                tabBinder.normalLocking:SetActive(isLocking)
                tabBinder.normalFinishFlag:SetActive(not isLocking)
            end
        end
    end
end

function M:OnClickEnterBtn()
    ---@type drChapterInfo
    local chapterDatas = self.DRLinkageModel:GetdrChapterInfoData()
    local chapterData = chapterDatas.chapterList[self.selectIdx]
    if chapterData.storyList[1].unlock == false then
        local story_name = self.DRLinkageModel:GetStroyNameById(chapterData.storyList[1].id)
        CommonHelper.PlayStoryByFileName(story_name,function ()
            self.DRLinkageModel:drDoneChapter(chapterData.id,chapterData.storyList[1].id)
            --[[local IsInGameScene = self.DRLinkageModel:IsInGmameScene()
            if IsInGameScene then
                return
            end]]
            if story_name == "story_800502" then
                UIHelper.ShowView(UIViewDef.DRLinkageNewButtle,10064,function()
                    UIHelper.ShowView(UIViewDef.DRDiscussionMain,chapterData.id,chapterData.storyList[2].id,chapterData.storyList[2].unlock,chapterData.storyList[3].id)
                end)
            else
                local story3Data = chapterData.storyList[3]
                if story3Data then
                    UIHelper.ShowView(UIViewDef.DRDiscussionMain,chapterData.id,chapterData.storyList[2].id,chapterData.storyList[2].unlock,chapterData.storyList[3].id)
                else
                    Event.Brocast(InternalEvt.showEnd)
                end
            end
        end,true)
    else
        if #chapterData.storyList <= 1 then
            local story_name = self.DRLinkageModel:GetStroyNameById(chapterData.storyList[1].id)
            CommonHelper.PlayStoryByFileName(story_name,function ()
                SoundManager.PlayBgMusic(EnumDefine.SoundName.DylinkageBgm)
            end,true)
            return
        end

        if chapterData.storyList[2].unlock == false then
            UIHelper.ShowView(UIViewDef.DRDiscussionMain,chapterData.id,chapterData.storyList[2].id,chapterData.storyList[2].unlock,chapterData.storyList[3].id)
        else
            if chapterData.storyList[3].unlock == true then
                --全解锁了  那就只进去看看
                UIHelper.ShowView(UIViewDef.DRDiscussionMain,chapterData.id,chapterData.storyList[2].id,chapterData.storyList[2].unlock)
            else
                local next_story_id = chapterData.storyList[3].id
                if next_story_id then
                    local story_name = self.DRLinkageModel:GetStroyNameById(next_story_id)
                    CommonHelper.PlayStoryByFileName(story_name,function()
                        self.DRLinkageModel:drDoneChapter(chapterData.id,next_story_id)
                    end,true)
                end
            end
        end
    end
end

function M:OnPlayEnd()
    self.timerTable:Append(function()
        local drInfoData = self.DRLinkageModel:GetdrInfoData()
        if not drInfoData.doneEndStory then
            drInfoData.doneEndStory = true
            CommonHelper.PlayStoryByFileName("story_800515",function()
                self.DRLinkageModel:drDoneStory(10000)
            end,true)
        end
    end,1,1)
end

function M:OnClickButtleBagBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageButtleBag)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageGuide)
end

function M:OnClickTipsBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageRule,4)
end

function M:OnClickCurrencyClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..10059], pos)
end

function M:OnClickClose()
    self:Close()
end


function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
