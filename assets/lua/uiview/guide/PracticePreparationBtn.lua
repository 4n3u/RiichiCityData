local M = class()

InternalEvt.refresh_practice_preparation_btn = "refresh_practice_preparation_btn"

function M:ctor(go)
    self.itemGo = go
    self.uiElemsBinder = CommonHelper.GetUIElemBinder(go)

    self:OnUnInitEvent()
    self:OnInitEvent()

    self:OnInit()
end

function M:OnInit()
    ---@type RedDotModel
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)

    self.mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
end

function M:Refresh()

    -- local hasTask = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.NewbieMahjongStudyTask)
    -- local isDone = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.PracticePreparationDone)
    -- local doneGuide = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.PracticePreparationDoneGuide)
    -- local isShowBtn = hasTask and doneGuide
    -- self.itemGo:SetActive(isShowBtn)

    -- if isShowBtn then
    --     self.uiElemsBinder.done:SetActive(isDone)
    --     self.uiElemsBinder.progress:SetActive(false)
    --     if not isDone then
    --         self.mahjongStudyModel:mjPracticePreparation()
    --     end

    --     local isShowRedDot = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.PracticePreparation)
    --     self.uiElemsBinder.redDot:SetActive(isShowRedDot)
    -- end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.itemGo, self.OnClick)

    Event.AddSelfListener(self, NetEvt.mjPracticePreparation, self.OnMJPracticePreparation)
    Event.AddSelfListener(self, InternalEvt.refresh_practice_preparation_btn, self.OnRefreshPracticePreparationBtn)
end

function M:OnMJPracticePreparation(data)
    self.uiElemsBinder.progress:SetActive(true)

    local doneCnt = 0
    for i, v in ipairs(data) do
        if v.status == EnumDefine.TaskStatus.Finish then
            doneCnt = doneCnt + 1
        end
    end

    self.uiElemsBinder.progressTxt.text = string.format("%s/%s", doneCnt, #data)
end

function M:OnRefreshPracticePreparationBtn()
    self:Refresh()
end

function M:OnClick()
    UIHelper.ShowView(UIViewDef.PracticePreparation)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Destroy()
    self:OnUnInitEvent()
end

return M