local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type OVModel
    self.ovModel = GameModules.ModelMgr:GetModel(EModelType.OVModel)

    self.isGetAward = false
end

function M:OnShow(data)
    CommonHelper.GameFlowLog("activity_ov_test_icon_click")

    self.isGetAward = false
    local questionsActivity = not FunctionUtil.IsLuaNil(data.questionsActivity) and data.questionsActivity[1]
    if questionsActivity and questionsActivity.isAward then
        self.isGetAward = true
    end

    self.uiElemsBinder.redDot:SetActive(data.redPoint)

    self:UpdateTips()
end

function M:UpdateTips()
    self.uiElemsBinder.tipsText.text = self.isGetAward and i18NStr.act_ov_h5_des2 or i18NStr.act_ov_h5_des1
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.goButton, self.OnGoButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.rewardIcon, self.OnRewardIconClick)

    Event.AddSelfListener(self, InternalEvt.webShareMarkJump, self.OnWebShareMarkJump)
end

function M:OnGoButtonClick()
    self.ovModel:webShareMarkJump()
end

function M:OnRewardIconClick()
    CommonHelper.ShowItemTips(self.uiElemsBinder.rewardIcon, 14247, EnumDefine.Category.Item)
end

function M:OnWebShareMarkJump(token)
    CommonHelper.OpenURL(token)
    CommonHelper.GameFlowLog("activity_ov_test_gamein_click")
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self.uiElemsBinder.redDot:SetActive(false)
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

    self.uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_ov_h5_time)
    self:UpdateTips()
end

return M