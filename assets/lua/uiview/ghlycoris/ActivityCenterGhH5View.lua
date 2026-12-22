local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type GHLycorisModel
    self.ghModel = GameModules.ModelMgr:GetModel(EModelType.GHLycorisModel)

    self.isGetAward = false
end

function M:OnShow(data)
    CommonHelper.GameFlowLog("activity_gh_test_display")

    self.isGetAward = false
    local questionsActivity = not FunctionUtil.IsLuaNil(data.questionsActivity) and data.questionsActivity[1]
    if questionsActivity and questionsActivity.isAward then
        self.isGetAward = true
    end

    self:UpdateTips()
end

function M:UpdateTips()
    if self.isGetAward then
        self.uiElemsBinder.text1.text =i18NStr.act_gh_h5_des2
    else
        self.uiElemsBinder.text1.text = i18NStr.act_gh_h5_des1
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.goButton, self.OnGoButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.rewardIcon, self.OnRewardIconClick)

    Event.AddSelfListener(self, InternalEvt.webShareMarkJump, self.OnWebShareMarkJump)
end

function M:OnGoButtonClick()
    self.ghModel:webShareMarkJump()
end

function M:OnRewardIconClick()
    CommonHelper.ShowItemTips(self.uiElemsBinder.rewardIcon, 14276, EnumDefine.Category.Item)
end

function M:OnWebShareMarkJump(token)
    CommonHelper.OpenURL(token)
    CommonHelper.GameFlowLog("activity_gh_test_gamein_click")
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

    self.uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_gh_h5_time)
    self:UpdateTips()
end

return M