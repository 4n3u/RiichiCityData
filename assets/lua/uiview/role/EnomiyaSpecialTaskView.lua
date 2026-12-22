--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/6/26 10:28:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local TaskStatus = EnumDefine.TaskStatus

function M:ctor()

    
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.task_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.role_id = nil
    self.model = 0
end

function M:OnShow(role_id)
    self.role_id = role_id
    self.playerModel:roleTask(role_id)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self,uiElemsBinder.getBtn,self.OnClickGet)
    Event.AddSelfListener(self, NetEvt.roleTask, self.OnRoleTask)
    Event.AddSelfListener(self, NetEvt.roleTaskAward, self.OnRoleTaskAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()

end
----------------------------------------------------------------------
function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local task_status = data.status
    local is_done = task_status == TaskStatus.Finish or task_status == TaskStatus.Received
    local color_format = is_done and "<color=#164188>%s/%s</color>" or "<color=#2e4664>%s/%s</color>"
    local color_format2 = is_done and "<color=#164188>%s</color>" or "<color=#2e4664>%s</color>"
    local task_key = string.format("task_%s_%s",data.action,data.awardTimes)
    local task_name = i18NStr[task_key]
    elemsBinder.taskName.text = string.format(color_format2,task_name)
    elemsBinder.slider.value = data.times / data.awardTimes > 0 and math.max(data.times / data.awardTimes,0.05) or 0
    elemsBinder.progressTxt.text = string.format(color_format,math.min(data.times,data.awardTimes),data.awardTimes)
    elemsBinder.received:SetActive(is_done)
    elemsBinder.jumpBtn:SetActive(not is_done)
    elemsBinder.bg1:SetActive(not is_done)
    elemsBinder.bg2:SetActive(is_done)
end

function M:OnClickTaskJump(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    if data.action == 10003 then
        self:Close()
         local role_view = UIHelper.FindView(UIViewDef.Role)
        if UIHelper.IsViewShow(UIViewDef.RoleSkin) then
            UIHelper.HideView(UIViewDef.RoleSkin)
        end
        if role_view then
            role_view:OnRoleGrowBtn()
        end
    else
        UIHelper.ShowView(UIViewDef.Matching,false,4)
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickGet()
    self.playerModel:roleTaskAward(self.role_id)
end

function M:OnRoleTask(data,req_data)
    if data == nil or data.tasks == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    self.task_list_view:UpdateListData(data.tasks)
    uiElemsBinder.locked:SetActive(data.status == EnumDefine.RoleTaskStatus.Lock)
    local can_rec = data.status == EnumDefine.RoleTaskStatus.Finish and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray
    uiElemsBinder.getBtn:SetState(can_rec)
end

function M:OnRoleTaskAward()
    --穿戴这个皮肤
    self.playerModel:updateRoleInfo(self.role_id,1001602,0)
    self.playerModel:clearRedDot(EnumDefine.NurturanceRedStatus.RoleSpecialTask,self.role_id)
    -- 获得皮肤动画
    UIHelper.ShowView(UIViewDef.RoleAwakeAnimator, self.role_id,nil,1001602,self.model,function ()
        self:Close()
        self.playerModel:getSkinInfo(self.role_id)
    end)
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.getTipTxt.text = i18NStr.CHARACTER_TASK_MIO_TIPS_COMPLETE
    uiElemsBinder.lockTxt.text = i18NStr.CHARACTER_TASK_MIO_TIPS_AWAKEN
    uiElemsBinder.getTxt.text = i18NStr.CHARACTER_TASK_MIO_BTN_OBTAIN
    --任务列表
    local ele = CommonHelper.GetUIElemBinder(uiElemsBinder.taskItem)
    ele.jumpText.text = i18NStr.TASK_JUMP_TO
end

return M
