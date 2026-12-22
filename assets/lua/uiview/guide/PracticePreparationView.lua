local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type RedDotModel
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)

    self.mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)

    local uiElemsBinder = self.uiElemsBinder
    self.task1ListView = SimpleListView.new(uiElemsBinder.task1ListView, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.task2ListView = SimpleListView.new(uiElemsBinder.task2ListView, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnInitTaskItem(itemInfo, params, index)
    local elemsBinder = itemInfo.elemsBinder

    UITools.AddSelfClickHandleSafe(self, elemsBinder.goButton, self.OnTaskGoButtonClick, itemInfo)
end

function M:OnTaskGoButtonClick(go, itemInfo)
    local data = itemInfo.data

    local isJump, isCloseSelf = CommonHelper.ActivityTaskJump(data.action)
    if isCloseSelf then
        self:Close()
    end
end

function M:OnUpdateTaskItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    local isDone = data.status == EnumDefine.TaskStatus.Finish

    elemsBinder.goButton:SetActive(not isDone)
    elemsBinder.isDone:SetActive(isDone)

    elemsBinder.taskText.text = i18NStr["rank_preparation_task_" .. data.id]
    elemsBinder.progressText.text = string.format("%s<color=#797672>/%s</color>", data.times, data.awardTimes)
    elemsBinder.progressSlider.value = data.times / data.awardTimes
end

function M:OnShow(data)
    if self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.PracticePreparationDone)
    and self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.PracticePreparationDoneGuide) then
        self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.PracticePreparationDoneGuide})
        self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.PracticePreparationDoneGuide,false)
        GameModules.ModelMgr:GetModel(EModelType.Guide):StartSpecialGuide(3008)
    end

    if self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.PracticePreparation) then
        self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.PracticePreparation})
        self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.PracticePreparation,false)
        Event.Brocast(InternalEvt.refresh_practice_preparation_btn)
    end

    self.mahjongStudyModel:mjPracticePreparation()
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.notShowText, self.OnClickNotShowText)

    Event.AddSelfListener(self, NetEvt.mjPracticePreparation, self.OnMJPracticePreparation)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickNotShowText()
    CommonHelper.ShowConfirm(i18NStr.rank_preparation_cancel_popup, function()

        self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.NewbieRank, EnumDefine.RedPointEnum.NewbieMahjongStudyTask})
        self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.NewbieRank,false)
        self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.NewbieMahjongStudyTask,false)

        Event.Brocast(InternalEvt.refresh_practice_preparation_btn)
        self:Close()
    end)
end

function M:OnMJPracticePreparation(data)
    local task1 = {}
    local task2 = {}
    local isDoneAll = true
    for i,v in ipairs(data) do
        if v.type == 1 then
            table.insert(task1, v)
        else
            table.insert(task2, v)
        end

        if v.status ~= EnumDefine.TaskStatus.Finish then
            isDoneAll = false
        end
    end
    self.uiElemsBinder.notShowText:SetActive(not isDoneAll)
    self.uiElemsBinder.notClearAll:SetActive(not isDoneAll)
    self.uiElemsBinder.clearAll:SetActive(isDoneAll)
    self.task1ListView:UpdateListData(task1)
    self.task2ListView:UpdateListData(task2)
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