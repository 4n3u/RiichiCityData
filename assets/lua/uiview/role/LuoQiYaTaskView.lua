local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"
local TaskStatus     = EnumDefine.TaskStatus

local SKIN_ID = 1006602

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.task_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.role_id = nil
    self.model = 0
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.goodsBg,self.OnClickGoods,item_info)

    --[[self.uiElemsBinder.eventHelper.onIntArgEvent = function(value)
        if value == 0 then
            self:OnEffectPlayEnd()
        else
            self.ViewGo:SetActive(false)
        end
    end]]
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local task_status = data.status
    local is_done = task_status == TaskStatus.Finish or task_status == TaskStatus.Received
    local task_key = string.format("task_%s_%s",data.action,data.awardTimes)
    local task_name = i18NStr[task_key]
    elemsBinder.taskName.text = task_name
    elemsBinder.progressSlider.value = data.times / data.awardTimes > 0 and math.max(data.times / data.awardTimes,0.05) or 0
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
    if data.action == 70003 then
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
    local id = 10107
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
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
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.getBtn,self.OnClickGet)

    Event.AddSelfListener(self, NetEvt.roleTask, self.OnRoleTask)
    Event.AddSelfListener(self, NetEvt.roleTaskAward, self.OnRoleTaskAward)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnRoleTask(data)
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
    uiElemsBinder.totalProgressSlider.value = (finish_count * 25) / 100
    uiElemsBinder.totalProgressText.text = string.format("%s/%s",finish_count * 25,100)
    uiElemsBinder.lock:SetActive(data.status == EnumDefine.RoleTaskStatus.Lock)
    uiElemsBinder.totalProgress:SetActive(not can_rec)

    uiElemsBinder.getBtn:SetActive(can_rec)
    --[[if can_rec and finish_count == 4 then
        self.playerModel:roleTaskAward(self.role_id)
    end]]
end

function M:OnClickGet()
    self.playerModel:roleTaskAward(self.role_id)
end

function M:OnRoleTaskAward()
    --穿戴这个皮肤
    self.playerModel:updateRoleInfo(self.role_id,SKIN_ID,self.model)
    self.playerModel:clearRedDot(EnumDefine.NurturanceRedStatus.RoleSpecialTask,self.role_id)
    -- 获得皮肤动画
    UIHelper.ShowView(UIViewDef.RoleAwakeAnimator, self.role_id,nil,SKIN_ID,self.model,function ()
        self:Close()
        self.playerModel:getSkinInfo(self.role_id)
        UIHelper.ShowView(UIViewDef.DragonUnLockTip,i18NStr.ROLE_Rukia_TASK_FINISH_TIPS)
    end)
    --[[
    self.uiElemsBinder.vfxRoot:SetActive(true)
    SoundManager.Play("task_effect_1004102", SoundType.UIBg)]]
end

function M:OnEffectPlayEnd()
    self.uiElemsBinder.center:SetActive(false)
    self.uiElemsBinder.mask:SetActive(false)
    --穿戴这个皮肤
    self.playerModel:updateRoleInfo(self.role_id,SKIN_ID,self.model)
    self.playerModel:clearRedDot(EnumDefine.NurturanceRedStatus.RoleSpecialTask,self.role_id)
    -- 获得皮肤动画
    UIHelper.ShowView(UIViewDef.RoleAwakeAnimator, self.role_id,nil,SKIN_ID,self.model,function ()
        self:Close()
        self.playerModel:getSkinInfo(self.role_id)
        UIHelper.ShowView(UIViewDef.DragonUnLockTip,i18NStr.ROLE_Rukia_TASK_FINISH_TIPS)
    end)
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M