local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local lockedLvCondition = {2,3,4,5,99}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    self.recordItemBinders = {}
    for i,recordGo in pairs(self.uiElemsBinder.recordList) do
        self.recordItemBinders[i] = CommonHelper.GetUIElemBinder(recordGo)
    end
    --self.emoji_list_view = SimpleListView.new(uiElemsBinder.emojiRoot, uiElemsBinder.emojiItem, self.OnInitEmojiItem, self.OnUpdateEmojiItem, self)
end

function M:OnShow(role_info)
    self.timerTable = TimerTable.new()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.playerModel = playerModel
    self.role_info = role_info
    self:UpdateRecordInfo()
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.CheckRoleDangAn)
end

function M:OnRefresh(role_info)
    self.role_info = role_info
    self:UpdateRecordInfo()
end

function M:UpdateRecordInfo()
    local role_cfg = Configuration.role_config[self.role_info.roleID]
    local isDisable = role_cfg.isOpenArchives == 0
    if isDisable then
        self.uiElemsBinder.empty:SetActive(true)
        self.uiElemsBinder.scrollViewGo:SetActive(false)
        return
    else
        self.uiElemsBinder.empty:SetActive(false)
        self.uiElemsBinder.scrollViewGo:SetActive(true)
    end
    local cur_level,need_exp,remain_exp = self.playerModel:GetFeelLvData(self.role_info.cultivateStatus,self.role_info.FeelValue,self.role_info.oathValue)
    self.cur_level = cur_level
    self.remain_exp = remain_exp
    for i=1,5 do
        local isLocked = self:GetCurRecordIsLocked(i)
        local recordItemBinder = self.recordItemBinders[i]
        self.recordItemBinders[i].recordClickGo:SetActive(true)
        recordItemBinder.lockGo:SetActive(isLocked)
        FunctionUtil.SetCanvasGroupAlpha(recordItemBinder.canvasGroup,isLocked and 0.4 or 1)
--[[
        local isShowRed = self.playerModel:GetRoleNurturanceRed(EnumDefine.NurturanceRedStatus.Record,self.role_info.roleID * 100 + i)
        recordItemBinder.recordReddot:SetActive(isShowRed)
]]

        local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.HallRoleEnter,self.role_info.roleID,RedEnumDefine.RedName.RoleInfo,RedEnumDefine.RedName.RoleInfoRecord,i})
        self:RegisterRed(redPath,recordItemBinder.recordReddot)
    end
end

function M:GetCurRecordIsLocked(index)
    if self.role_info.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken then
        return false
    end
    local lockedLv = lockedLvCondition[index]
    local isLocked = self.cur_level < lockedLv
    if isLocked and self.remain_exp == 0 and self.cur_level == 5 then
        --已经觉醒的状态
        isLocked = false
    end
    return isLocked
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, NetEvt.getSkinInfo, self.OnGetSkinInfo)
    --UITools.AddSelfClickHandle(self, self.uiElemsBinder.emojiHelpTips, self.OnEmojiTips)
    for index,binder in pairs(self.recordItemBinders) do
        UITools.AddSelfClickHandle(self, binder.recordClickGo, function()
            self:OnRecordClick(index)
        end)
    end
    Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.UpdateRecordInfo)
end

function M:OnRecordClick(index)
    local isLocked = self:GetCurRecordIsLocked(index)
    if isLocked then
        self.recordItemBinders[index].lockAnimator:Play("Lock_anim1",0,0)
        SoundManager.Play("role_charging_lock", SoundType.UI)
        CommonHelper.ShowTips(i18NStr.ACT_TALENT_NOT_UNLOCK)
    else
        local isPlayAnimation = self.playerModel:GetRoleNurturanceRed(EnumDefine.NurturanceRedStatus.Record,self.role_info.roleID *100 + index)
        UIHelper.ShowView(UIViewDef.RoleRecordCheck, isPlayAnimation,self.role_info,index)
        self.playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.Record,self.role_info.roleID * 100 + index)

        local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.HallRoleEnter,self.role_info.roleID,RedEnumDefine.RedName.RoleInfo,RedEnumDefine.RedName.RoleInfoRecord,index})
        self.redTreeModel:TryClearRedByName(redPath)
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
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M