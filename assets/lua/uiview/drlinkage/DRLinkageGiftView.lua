--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

local cache_vec3 = Vector3.New(0, 0, 0)

local buttleImgStrMap = {}
buttleImgStrMap[10064] = "center_zidan_zidan4_di"
buttleImgStrMap[10065] = "center_zidan_zidan4_di"
buttleImgStrMap[10066] = "center_zidan_zidan1_di"
buttleImgStrMap[10067] = "center_zidan_zidan2_di"
buttleImgStrMap[10068] = "center_zidan_zidan3_di"
buttleImgStrMap[10069] = "center_zidan_zidan4_di"

local soundMap =
{
    [10032] = 5009,
    [10021] = 5009,
    [10031] = 5008,
    [20006] = 5008,
    [10033] = 5009,
}
--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRLinkageGiftViewBinder
---@field closeBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field currencyClick UnityEngine.GameObject
---@field changeBtn UnityEngine.GameObject
---@field rewardItemCycle UnityEngine.GameObject
---@field currencyText UnityEngine.UI.Text
---@field curExplorText UnityEngine.UI.Text
---@field roleNameImg UnityEngine.UI.Image
---@field roleImg UnityEngine.UI.Image
---@field sliderImg UnityEngine.UI.Image

function M:OnBindVariable()
    ---@type DRLinkageGiftViewBinder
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

    self.itemBinders = {}
    for i,go in pairs(self.uiElemsBinder.sendGiftList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        table.insert(self.itemBinders,binder)
    end

    self.rewardProgressBidnerList = {}
    for i,go in pairs(self.uiElemsBinder.rewardProgressList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        table.insert(self.rewardProgressBidnerList,binder)
    end

    self.cycleRewardItemBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.rewardItemCycle)

    self.finishState = 1
    self.bubblecaches = {}
end

function M:OnShow(roleIndex)
    self.timerTable = TimerTable.new()
    self.curRoleIndex = roleIndex
    self:OnRefershView()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.changeBtn, self.OnClickChangeBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyClick, self.OnClickCurrencyClick)

    Event.AddSelfListener(self, NetEvt.userItemList, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.drSendGift, self.OnDrSendGift)
    Event.AddSelfListener(self, InternalEvt.showBubble, self.PlayBubble)
    for index,bindr in pairs(self.itemBinders) do
        UITools.AddSelfClickHandle(self, bindr.icon.gameObject, self.OnClickGiftItem,index)
        UITools.AddSelfClickHandle(self, bindr.sendBtn, self.OnClickSendBtn,index)
        UITools.AddSelfClickHandle(self, bindr.getedBtn, self.OnClickGetedBtn,index)
    end
    for index,bindr in pairs(self.rewardProgressBidnerList) do
        UITools.AddSelfClickHandle(self, bindr.rewardIcon.gameObject, self.OnClickGiftRewardIcon,index)
    end
    UITools.AddSelfClickHandle(self, self.cycleRewardItemBinder.rewardIcon.gameObject, self.OnClickCycleRewardIcon)
    --UITools.AddSelfClickHandle(self, self.cycleRewardItemBinder.itemGo, self.OnClickCycleRewardItem)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnRefershView()
    --刷新角色
    ---@type drBackRoomInfo
    local drChapterInfoData = self.DRLinkageModel:GetdrBackRoomInfoData()
    local uiElemsBinder = self.uiElemsBinder
    local roleDatas = drChapterInfoData.roleExploreList
    local roleInfoData = roleDatas[self.curRoleIndex]
    self.finishState = roleInfoData.value >= 100 and 2 or 1
    uiElemsBinder.sendText.text = i18NStr["DR_ACTIVITY_INVESTIGATION_TEXT"..self.finishState]
    for i,v in pairs(uiElemsBinder.roleGoList) do
        v:SetActive(false)
    end
    if self.curRoleIndex == 2 then
        local isShowExtraRole = self.DRLinkageModel:CheckIsShowExraRole()
        uiElemsBinder.roleGoList[2]:SetActive(not isShowExtraRole)
        uiElemsBinder.roleGoList[5]:SetActive(isShowExtraRole)
        uiElemsBinder.roleNameImg.sprite = LocalizationUtil.GetLanSprite(isShowExtraRole and "center_mingcheng_mingzi5" or "center_mingcheng_mingzi2", "DRLinkageGift", self.uiResLoaderCmptCache)
    else
        uiElemsBinder.roleGoList[self.curRoleIndex]:SetActive(true)
        uiElemsBinder.roleNameImg.sprite = LocalizationUtil.GetLanSprite("center_mingcheng_mingzi"..self.curRoleIndex, "DRLinkageGift", self.uiResLoaderCmptCache)
    end
    uiElemsBinder.roleNameImg:SetNativeSize()

    uiElemsBinder.curExplorText.text = roleInfoData.value.."%"



    --刷新送礼进度列表
    local rewardListDatas = TableUtil.DeepCopy(roleInfoData.progressList)
    local firstData = {}
    firstData.id = 0
    firstData.rate = 0
    table.insert(rewardListDatas,firstData)
    for i,rewardListData in pairs(rewardListDatas) do
        local index = rewardListData.id + 1
        local rewardBinder = self.rewardProgressBidnerList[index]
        local rewardState = rewardListData.status
        local isHaveReward = rewardListData.awardList and #rewardListData.awardList > 0
        rewardBinder.percentText.text = rewardListData.rate.."%"
        local isHaveButtle = roleInfoData.value >= rewardListData.rate
        if isHaveReward then
            local reward = rewardListData.awardList[1]
            local item_cfg = Configuration.item_config[reward.itemId]
            if rewardBinder.fXnode then
                rewardBinder.fXnode:SetActive(rewardState >= EnumDefine.TaskStatus.Received)
            end
            rewardBinder.finishFlag:SetActive(rewardState >= EnumDefine.TaskStatus.Received)
            rewardBinder.getedFlag:SetActive(rewardState >= EnumDefine.TaskStatus.Received)
            rewardBinder.rewardNum.text = reward.count > 1 and reward.count or ""
            local isButtle = self.DRLinkageModel:IsBullet(reward.itemId)
            rewardBinder.rewardIcon.gameObject:SetActive(not isButtle)
            rewardBinder.buttleImg.gameObject:SetActive(false)
            rewardBinder.buttleGrey.gameObject:SetActive(false)
            if isButtle then
                if isHaveButtle then
                    rewardBinder.buttleImg.gameObject:SetActive(true)
                    rewardBinder.buttleGrey.gameObject:SetActive(false)
                    rewardBinder.buttleName.text = i18NStr["item_name_"..reward.itemId]
                    rewardBinder.buttleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DRLinkageSecretRoom", buttleImgStrMap[reward.itemId])
                    rewardBinder.buttleImg:SetNativeSize()
                else
                    rewardBinder.buttleImg.gameObject:SetActive(false)
                    rewardBinder.buttleGrey.gameObject:SetActive(true)
                end
            else
                rewardBinder.rewardIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                rewardBinder.rewardIcon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
                rewardBinder.rewardIcon:SetNativeSize()
            end
        else
            rewardBinder.rewardIcon.gameObject:SetActive(false)
            rewardBinder.buttleImg.gameObject:SetActive(false)
        end
    end

    --刷新循环奖励图标
    if roleInfoData.pointsAwardList and #roleInfoData.pointsAwardList > 0 then
        self.cycleRewardItemBinder.rewardIcon.gameObject:SetActive(true)
        self.cycleRewardItemBinder.notOpenImg:SetActive(false)
        self.cycleRewardItemBinder.finishPercentImg.gameObject:SetActive(true)
        self.cycleRewardItemBinder.notOpenText:SetActive(false)
        self.cycleRewardItemBinder.finishPercentImg.fillAmount = roleInfoData.points / 100
        self.cycleRewardItemBinder.percentText.text = roleInfoData.points
        local reward = roleInfoData.pointsAwardList[1]
        local item_cfg = Configuration.item_config[reward.itemId]
        self.cycleRewardItemBinder.rewardIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        self.cycleRewardItemBinder.rewardIcon:SetNativeSize()
        self.cycleRewardItemBinder.rewardNum.text = reward.count
        self.cycleRewardData = reward
    else
        self.cycleRewardItemBinder.rewardIcon.gameObject:SetActive(false)
        self.cycleRewardItemBinder.notOpenImg:SetActive(true)
        self.cycleRewardItemBinder.notOpenText:SetActive(true)
        self.cycleRewardItemBinder.finishPercentImg.gameObject:SetActive(false)
        self.cycleRewardItemBinder.percentText.text = ""
        self.cycleRewardData = nil
    end
    uiElemsBinder.sliderImg.fillAmount = roleInfoData.value / 100

    self:OnExpNumChange()
end

--[[function M:OnClickCycleRewardItem()
    ---@type drBackRoomInfo
    local drChapterInfoData = self.DRLinkageModel:GetdrBackRoomInfoData()
    local roleDatas = drChapterInfoData.roleExploreList
    local roleInfoData = roleDatas[self.curRoleIndex]

    self.DRLinkageModel:drReceiveBackRoomAward(0,roleInfoData.id)
end]]


function M:PlayBubble(val,state)
    local bubbleText
    local bubble = nil
    if #self.bubblecaches > 0 then
        bubble = self.bubblecaches[#self.bubblecaches]
        table.remove(self.bubblecaches)
    else
        bubble = FunctionUtil.newObject(self.uiElemsBinder.bubble, self.uiElemsBinder.ccContent)
    end
    local binder = CommonHelper.GetUIElemBinder(bubble)
    bubble:SetActive(true)
    if state == 1 then
        binder.tipsText.text = string.format(i18NStr["DR_ACTIVITY_SENDGIFT_TOAST1"],val).."%"
    elseif state == 2 then
        binder.tipsText.text = string.format(i18NStr["DR_ACTIVITY_SENDGIFT_TOAST2"],val)
    end
    self.bubble_timer = self.timerTable:Append(function()
        bubble:SetActive(false)
        table.insert(self.bubblecaches,bubble)
    end, 1.3, 1)
    SoundManager.StopAudioByType(SoundType.UIBg)
    SoundManager.Play("dr_buttleup", SoundType.UIBg)
end

function M:OnClickCycleRewardIcon(go,index)
    local reward = self.cycleRewardData
    if reward then
        local itemId = reward.itemId
        local isButtle = self.DRLinkageModel:IsBullet(itemId)
        if not isButtle then
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = reward.itemId, num = reward.count}, go.transform.position)
        end
    end
end

function M:OnClickGiftRewardIcon(go,index)
    ---@type drBackRoomInfo
    local drChapterInfoData = self.DRLinkageModel:GetdrBackRoomInfoData()
    local roleDatas = drChapterInfoData.roleExploreList
    local roleInfoData = roleDatas[self.curRoleIndex]
    local rewardListData = roleInfoData.progressList[index - 1]
    if rewardListData.awardList and #rewardListData.awardList > 0 then
        local itemId = rewardListData.awardList[1].itemId
        local isButtle = self.DRLinkageModel:IsBullet(itemId)
        if not isButtle then
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = rewardListData.awardList[1].itemId, num = rewardListData.awardList[1].count}, go.transform.position)
        end
    end
end


function M:OnClickGiftItem(go,index)
    local giftList = self.DRLinkageModel:GetGiftList()
    if giftList[index] then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = giftList[index], num = 1}, go.transform.position)
    end
end

function M:OnClickSendBtn(go,index)
    local giftList = self.DRLinkageModel:GetGiftList()
    local itemId = giftList[index]
    if itemId then
        self.DRLinkageModel:drSendGift(self.curRoleIndex,itemId)
    end
end

function M:OnClickGetedBtn(go,index)
    local giftList = self.DRLinkageModel:GetGiftList()
    local itemId = giftList[index]
    if itemId then
        local tip = i18NStr.DR_ACTIVITY_GIFT_TOAST
        UIHelper.ShowView(UIViewDef.CommonConfirm,tip,function()
            --确定
            UIHelper.ShowView(UIViewDef.DRLinkageDraw)
        end,function()
            --取消
        end)
    end
end

function M:OnDrSendGift(_,_,isStopAudio)
    ---@type drBackRoomInfo
    local drChapterInfoData = self.DRLinkageModel:GetdrBackRoomInfoData()
    local roleDatas = drChapterInfoData.roleExploreList
    local roleInfoData = roleDatas[self.curRoleIndex]
    local voiceId = soundMap[roleInfoData.roleId]
    self:OnRefershView()

    if isStopAudio then
        SoundManager.StopAudioByType(SoundType.Voice)
    else
        SoundManager.StopAudioByType(SoundType.Voice)
        SoundManager.PlayWithRole(roleInfoData.roleId,0,0, voiceId, SoundType.Voice)
    end
end


function M:OnExpNumChange()
    local heiBaiXiongTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.HeiBaiXiongCoin)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatAmout7(heiBaiXiongTextNum)
    self:RefershGiftNum()
end

--刷新送礼列表
function M:RefershGiftNum()
    local giftList = self.DRLinkageModel:GetGiftList()
    for index,giftItemId in ipairs(giftList) do
        local itemBinder = self.itemBinders[index]
        local itemNum = self.bagpackModel:GetItemNum(giftItemId)
        itemBinder.sendBtn:SetActive(itemNum > 0)
        itemBinder.getedBtn:SetActive(itemNum <= 0)
        itemBinder.giftNum.text = itemNum
        itemBinder.sendBtnImg.sprite = LocalizationUtil.GetLanSprite("center_you_1_zengsongbutton", "DRLinkageGift", self.uiResLoaderCmptCache)
        itemBinder.getedBtnImg.sprite = LocalizationUtil.GetLanSprite("center_you_1_quhuodebutton", "DRLinkageGift", self.uiResLoaderCmptCache)
        itemBinder.itemName.text = i18NStr["item_name_"..giftItemId]
        itemBinder.itemDes.text = i18NStr["DR_ACTIVITY_"..giftItemId.."_"..self.finishState]
        itemBinder.getedBtnImg:SetNativeSize()
    end
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageGuide)
end

function M:OnClickTipsBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageRule,3)
end

function M:OnClickChangeBtn()
    self.curRoleIndex = self.curRoleIndex + 1
    if self.curRoleIndex > 4 then
        self.curRoleIndex = 1
    end
    self:OnRefershView()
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
    SoundManager.StopAudioByType(SoundType.Voice)
    if self.timerTable ~= nil then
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
