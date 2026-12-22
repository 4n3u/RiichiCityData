--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/01/02 10:28:42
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
    self.show_get_role_cor = nil
    self.model = 0
end

function M:OnShow(role_id,model)
    self.model = model
    self.role_id = role_id
    self.playerModel:roleTask(role_id)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.getBtn,self.OnClickGet)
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
    if self.show_get_role_cor ~= nil then
        coroutine.stop(self.show_get_role_cor)
    end
end
----------------------------------------------------------------------
function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.goodsBg.gameObject,self.OnClickGoods,item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local task_status = data.status
    local is_done = task_status == TaskStatus.Finish or task_status == TaskStatus.Received
    local task_key = string.format("task_%s_%s",data.action,data.awardTimes)
    local task_name = i18NStr[task_key]
    elemsBinder.taskName.text = task_name
    elemsBinder.fill.fillAmount = data.times / data.awardTimes > 0 and math.max(data.times / data.awardTimes,0.05) or 0
    elemsBinder.progressTxt.text = string.format("%s/%s",math.min(data.times,data.awardTimes),data.awardTimes)
    elemsBinder.received:SetActive(is_done)
    elemsBinder.jumpBtn:SetActive(not is_done)
    elemsBinder.goodsBg.gameObject:SetActive(not is_done)
end

function M:OnClickTaskJump(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    if data.action == 20003 then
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

function M:OnClickGoods(go,item_info)
    local id = 10050
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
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
    local finish_count = 0
    for k,v in pairs(data.tasks or {}) do
        if v.status == TaskStatus.Finish or v.status == TaskStatus.Received then
            finish_count = finish_count + 1
        end
    end
    local can_rec = data.status == EnumDefine.RoleTaskStatus.Finish
    self.task_list_view:UpdateListData(data.tasks)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.fill.fillAmount = (finish_count * 25) / 100
    uiElemsBinder.progressTxt.text = string.format("%s/%s",finish_count * 25,100)
    uiElemsBinder.locked:SetActive(data.status == EnumDefine.RoleTaskStatus.Lock)
    uiElemsBinder.getBtn:SetActive(can_rec)
    uiElemsBinder.progress:SetActive(not can_rec)
end

function M:OnRoleTaskAward()
    --穿戴这个皮肤
    self.playerModel:updateRoleInfo(self.role_id,1002403,self.model)
    self.playerModel:clearRedDot(EnumDefine.NurturanceRedStatus.RoleSpecialTask,self.role_id)
    -- 获得皮肤动画
    UIHelper.ShowView(UIViewDef.RoleAwakeAnimator, self.role_id,nil,1002403,self.model,function ()
        self:Close()
        self.playerModel:getSkinInfo(self.role_id)
        UIHelper.ShowView(UIViewDef.DragonUnLockTip,i18NStr.ROLE_YUZO_RECOVERY_GET)
    end)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.getTipTxt.text = i18NStr.ROLE_YUZO_TASK_TIPS
    uiElemsBinder.getTipTxt.supportRichText = true
    uiElemsBinder.getTxt.text = i18NStr.ROLE_YUZO_RECOVERY
    if uiElemsBinder.lockedTxt then
        uiElemsBinder.lockedTxt.text = i18NStr.ROLE_YUZO_TASK_LOCK
    end
end

return M
