--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/11/15 11:50:49
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIListView = require "UIView.Common.UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(229 / 255, 229 / 255, 227 / 255),
}

local task_txt_colors = {
    [1] = Color.New(65 / 255, 84 / 255, 98 / 255, 1),
    [2] = Color.New(139 / 255, 82 / 255, 57 / 255, 1),
}

---@class InviteActivityData
---@field inviteCode string 邀请码
---@field inviteUserNum number 邀请的人数
---@field inviterUserId number 邀请人的用户ID
---@field taskProgress TaskProgressData[] 任务进度
---@field isOlder boolean 是否是老用户
---@field newerValid boolean 新用户是否有效

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type InviteActivityData
    self.inviteActivityData = nil
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)

    self.task_list_view = UIListView.new(self.uiElemsBinder.listView, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    CommonHelper.GameFlowLog("activity_invite_display")
    self:RefershView()
end

function M:RefershView()
    self.inviteActivityData = self.activityModel:GetInvitedActivityData()
    self.isPlayerCanBeInvited = not self.inviteActivityData.isOlder
    self.isShowNewPlayer = not self.inviteActivityData.newerValid
    --显示任务
    local task_list_data = self:SortTask(self.inviteActivityData.taskProgress)
    self.task_list_view:UpdateListData(task_list_data)
    --新手不可分享
    self.uiElemsBinder.enjoyBtn:SetActive(not self.isPlayerCanBeInvited)
    --显示邀请人数
    self.uiElemsBinder.curInviteText.text = string.format(i18NStr.act_refer_tips_number,self.inviteActivityData.inviteUserNum)
    --邀请码展示
    self.uiElemsBinder.inviteText.text = self.inviteActivityData.inviteCode == "" and "*******" or self.inviteActivityData.inviteCode
    --兑换状态判断展示
    if not self.isShowNewPlayer and self.inviteActivityData.inviterUserId == 0 and self.isPlayerCanBeInvited then
        self.uiElemsBinder.beInvitedBtn:SetState(EnumDefine.ButtonState.Normal)
        self.uiElemsBinder.inputField.gameObject:SetActive(true)
        self.uiElemsBinder.inputTips.gameObject:SetActive(false)
        self.uiElemsBinder.inputField.placeholder.text = i18NStr.act_refer_tips_enter
    else
        self.uiElemsBinder.inputTips.gameObject:SetActive(true)
        self.uiElemsBinder.inputField.gameObject:SetActive(false)
        self.uiElemsBinder.beInvitedBtn:SetState(EnumDefine.ButtonState.Gray)
        if not self.inviteActivityData.isOlder and self.isShowNewPlayer then
            self.uiElemsBinder.inputTips.text = i18NStr.act_refer_tips_match
        else
            if self.inviteActivityData.inviterUserId ~= 0 then
                self.uiElemsBinder.inputTips.text = i18NStr.act_refer_tips_claimed
            elseif not self.isPlayerCanBeInvited then
                self.uiElemsBinder.inputTips.text = i18NStr.act_refer_tips_new
            end
        end

    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.enjoyBtn, self.OnClickEnjoyBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.fuzhiButton, self.OnClickFuzhiButton)
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.beInvitedBtn, self.OnClickBeInvitedBtn)
    Event.AddSelfListener(self, NetEvt.inviteSubmit, self.RefershView)
    Event.AddSelfListener(self, NetEvt.inviteReceiveAward, self.RefershView)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:SortTask(task_list_data)
    table.sort(task_list_data,function(a,b)
        local progress_a = self:GetSortTaskValue(a)
        local progress_b = self:GetSortTaskValue(b)
        return progress_a > progress_b
    end)
    return task_list_data
end

--取得任务排序权重
---@param data TaskProgressData
function M:GetSortTaskValue(data)
    local value = -data.id
    if data.status == EnumDefine.TaskStatus.Finish then
        value = value + 10000
    end
    if data.status == EnumDefine.TaskStatus.Received then
        value = value - 10000
    end
    return value
end

function M:OnClickEnjoyBtn()
    --如果玩家达到资格
    if self.isPlayerCanBeInvited then

    else
        UIHelper.ShowView(UIViewDef.ActivityInviteShare)
    end
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.ActivityInviteRule)
end

function M:OnClickFuzhiButton()
    if self.isPlayerCanBeInvited then
        CommonHelper.ShowTips(i18NStr.act_refer_tips_getcode)
        return
    else
        local content = self.inviteActivityData.inviteCode
        csharp.NativeBridge.CopyTextToClipboard(content)
        CommonHelper.ShowTips(i18NStr.COPY_LINK_SUCCESS)
    end
end

function M:OnClickBeInvitedBtn()
    if not self.inviteActivityData.isOlder and self.isShowNewPlayer then
        CommonHelper.ShowTips(i18NStr.act_refer_tips_match)
        return
    end

    if self.inviteActivityData.inviterUserId ~= 0 then
        CommonHelper.ShowTips(i18NStr.act_refer_tips_claimed)
        return
    elseif not self.isPlayerCanBeInvited then
        CommonHelper.ShowTips(i18NStr.act_refer_tips_new)
        return
    end
    if self.uiElemsBinder.inputField.text == "" then
        CommonHelper.ShowTips(i18NStr.act_refer_tips_null)
        return
    end
    self.activityModel:inviteSubmit(self.uiElemsBinder.inputField.text,true)
end


function M:OnInitTaskItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    elemsBinder.receiveTxt.text = i18NStr.TASK_STATUS_RECEIVE
    elemsBinder.receivedTxt.text = i18NStr.TASK_STATUS_RECEIVED
    elemsBinder.notGetText.text = i18NStr.act_refer_notcomplted
    UITools.AddSelfClickHandleSafe(self, elemsBinder.receiveBtn.gameObject, self.OnClickReceiveBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.receivedBtn.gameObject, self.OnClickReceivedBtn, item_info)
    return item_info
end

function M:OnClickReceiveBtn(go,item_info)
    ---@type TaskProgressData
    local data = item_info.data
    self.activityModel:inviteReceiveAward(data.id)
    --CommonHelper.GameFlowLog("activity_furinkazan_tasks_receive")
end

function M:OnClickReceivedBtn(item_info)
    CommonHelper.ShowTips(i18NStr.TASK_STATUS_RECEIVED)
end

---@param itemData TaskProgressData
function M:OnUpdateTaskItem(item_info, itemData, data_idx)
    local elemsBinder = item_info.elemsBinder
    ---@type TaskProgressData
    local data = itemData
    elemsBinder.taskTxt.text = i18NStr[string.format("task_%s_%s", data.action,data.awardTimes)]
    elemsBinder.progressTxt.text = string.format("%s/%s", data.times, data.awardTimes)
    local txt_color, progressImgStr,bgStr,iconBgStr
    if data.status == EnumDefine.TaskStatus.Finish then
        elemsBinder.receiveBtn.gameObject:SetActive(true)
        elemsBinder.notGetBtn.gameObject:SetActive(false)
        elemsBinder.receivedBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[2]
        progressImgStr = "center_item1_image"
        bgStr = "center_item1_image2"
        iconBgStr = "center_item1_frame"
    elseif data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.receivedBtn.gameObject:SetActive(true)
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        elemsBinder.notGetBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
        progressImgStr = "center_item2_image"
        bgStr = "center_item2_image2"
        iconBgStr = "center_item1_frame2"
    else
        elemsBinder.notGetBtn.gameObject:SetActive(true)
        elemsBinder.receivedBtn.gameObject:SetActive(false)
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
        progressImgStr = "center_item2_image"
        bgStr = "center_item2_image2"
        iconBgStr = "center_item1_frame2"
    end
    elemsBinder.taskTxt.color = txt_color
    elemsBinder.progessImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityInvite", progressImgStr)
    elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityInvite", bgStr)
    for index,itemGo in pairs(elemsBinder.itemList) do
        local rewardData = data.award[index]
        local itemBinder = CommonHelper.GetUIElemBinder(itemGo)
        local cfg_item = Configuration.item_config[rewardData.itemId]
        if nil ~= cfg_item then
            itemBinder.icon.sprite = UIHelper.LoadItemIcon(cfg_item, rewardData.count, self.uiResLoaderCmptCache)
            itemBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityInvite", iconBgStr)
            itemBinder.numTxt.text = rewardData.count
            itemBinder.icon:SetNativeSize()
            UITools.RemoveSelfClickHandle(self, itemGo)
            UITools.AddSelfClickHandle(self, itemGo, self.OnClickAward, rewardData)
        end
    end
end

function M:OnClickAward(go, data)
    local category = data.category
    if category == nil or category == EnumDefine.Category.Item then
        local postion = go.transform.position
        postion.y = postion.y - 0.09
        UIHelper.ShowView(UIViewDef.ItemTips, data, postion)
    end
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
