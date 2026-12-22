local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type DALLycorisModel
    self.dalModel = GameModules.ModelMgr:GetModel(EModelType.DALLycorisModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.isGetAward = false
end

function M:OnShow(data)
    CommonHelper.GameFlowLog("activity_dal_test_display")

    self.isGetAward = false
    local questionsActivity = not FunctionUtil.IsLuaNil(data.questionsActivity) and data.questionsActivity[1]
    if questionsActivity and questionsActivity.isAward then
        self.isGetAward = true
    end

    self:UpdateTips()

    local activity_data =  self.activityModel:GetActivityData(EnumDefine.ActivityType.DALLycorisH5)
    if activity_data and activity_data.redPoint then
        self.uiElemsBinder.jumpRed:SetActive(true)
    else
        self.uiElemsBinder.jumpRed:SetActive(false)
    end
end

function M:UpdateTips()
    if self.isGetAward then
        self.uiElemsBinder.rewardDesc.text = i18NStr.act_dal_h5_des2
    else
        self.uiElemsBinder.rewardDesc.text = i18NStr.act_dal_h5_des1
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.goButton, self.OnGoButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.rewardIcon.gameObject, self.OnRewardIconClick)

    Event.AddSelfListener(self, InternalEvt.webShareMarkJump, self.OnWebShareMarkJump)
end

function M:OnGoButtonClick()
    self.dalModel:webShareMarkJump()
    local activity_data =  self.activityModel:GetActivityData(EnumDefine.ActivityType.DALLycorisH5)
    if activity_data and activity_data.redPoint then
        self.uiElemsBinder.jumpRed:SetActive(false)
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        activityModel:activityList()
    end
end

function M:OnRewardIconClick()
    CommonHelper.ShowItemTips(self.uiElemsBinder.rewardIcon, 14318, EnumDefine.Category.Item)
end

function M:OnWebShareMarkJump(token)
    CommonHelper.OpenURL(token)
    CommonHelper.GameFlowLog("activity_dal_test_gamein_click")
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

    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_dal_h5_time)
    self:UpdateTips()
end

return M