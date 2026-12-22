--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/10/12 12:19:37
    Comment: 
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
    ---@type ExTeamGiftDetailData
    self.personalRewardDatas = nil
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.list_view = SimpleListView.new(self.uiElemsBinder.rewardConent, self.uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnShow()
    self.starActivityModel:exTeamGiftDetail()
end

function M:RefershView()
    self.personalRewardDatas = self.starActivityModel:GetExTeamGiftDetailData()
    self.uiElemsBinder.curRewardValueText.text = self.personalRewardDatas.point
    local showList = self.personalRewardDatas.userTaskList or {}
    if self.personalRewardDatas.cycleAward then
        --插入循环复用奖励
        local data = {}
        local reward = {}
        table.insert(reward,self.personalRewardDatas.cycleAward)
        data.cycleAward = reward
        data.cycleBasePoint = self.personalRewardDatas.cycleBasePoint
        data.cyclePoint = self.personalRewardDatas.cyclePoint
        data.status =  data.cyclePoint >= data.cycleBasePoint and EnumDefine.TaskStatus.Finish or EnumDefine.TaskStatus.Todo
        data.point = 99999
        data.isCycle = true
        table.insert(showList,data)
    end
    local sortRewardList = self:SortRewardList(showList)
    self.list_view:UpdateListData(sortRewardList)
    self:SetCanGetBtn(showList or {})
end

function M:SetCanGetBtn(userTaskList)
    local isCanGet = false
    for i,v in ipairs(userTaskList) do
        if v.status == EnumDefine.TaskStatus.Finish then
            isCanGet = true
            break
        end
    end
    if isCanGet then
        self.uiElemsBinder.getRewardBtn:SetState(EnumDefine.ButtonState.Normal)
        self.uiElemsBinder.getRewardBtnRed:SetActive(true)
    else
        self.uiElemsBinder.getRewardBtn:SetState(EnumDefine.ButtonState.Gray)
        self.uiElemsBinder.getRewardBtnRed:SetActive(false)
    end
end

function M:SortRewardList(userTaskList)
    local TaskStatus = EnumDefine.TaskStatus
    table.sort(userTaskList,function(a, b)
        local progress_a = a
        local progress_b = b
        if progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Finish then
            return a.point < b.point
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Todo then
            return true
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status == TaskStatus.Todo and  progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Todo then
            return a.point < b.point
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Received and  progress_b.status == TaskStatus.Todo then
            return false
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Received then
            return a.point < b.point
        end
    end)
    return userTaskList
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.getRewardBtn, self.OnClickGetRewardBtn)

    Event.AddSelfListener(self, NetEvt.exTeamGiftDetail, self.RefershView)
    Event.AddSelfListener(self, NetEvt.exTeamGiftAward, self.RefershView)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickTipsBtn(go)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.FLKZ_SUPPORT_SPECIAL_2, go.transform.position)
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(elemsBinder, elemsBinder.tipsBtn, self.OnClickTipsBtn)
    item_info.list = SimpleListView.new(elemsBinder.conent, elemsBinder.rewardItem, self.OnInitRewardItem, self.OnUpdateRewardItem, self)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data.isCycle and data.cyclePoint then
        local valueColorStr = data.cyclePoint >= data.cycleBasePoint and "<color=#2dc9b9>%s</color>" or "<color=#c8575c>%s</color>"
        elemsBinder.rewardValue.text = string.format(valueColorStr, data.cyclePoint).."/"..data.cycleBasePoint
        elemsBinder.tipsBtn:SetActive(true)
        elemsBinder.rewardLanText.text = i18NStr.FLKZ_SUPPORT_SPECIAL_1
        elemsBinder.getedFlag:SetActive(false)
    else
        elemsBinder.tipsBtn:SetActive(false)
        elemsBinder.rewardValue.text = data.point
        elemsBinder.rewardLanText.text = i18NStr.FLKZ_SUPPORT_TOTAL_TARGET
        elemsBinder.getedFlag:SetActive(data.status == EnumDefine.TaskStatus.Received)
    end
    item_info.list:UpdateListData(data.award or data.cycleAward)
end

function M:OnInitRewardItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.ClickReward, item_info)
end

function M:OnUpdateRewardItem(item_info, data, data_idx)
    local item_cfg = Configuration.item_config[data.itemId or data.itemID]
    local elemsBinder = item_info.elemsBinder
    elemsBinder.bindLock:SetActive(item_cfg.is_lock == 1)
    if item_cfg ~= nil then
        ItemHelper.UpdateItemData(elemsBinder, data, self.uiResLoaderCmptCache)
    end
end

function M:ClickReward(go,item_info )
    local awardData = item_info.data;
    local pos = go.transform.position;
    pos.y = pos.y - 0.05;
    UIHelper.ShowView(UIViewDef.ItemTips, awardData, pos)
end

function M:OnClickGetRewardBtn()
    self.starActivityModel:exTeamGiftAward()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
