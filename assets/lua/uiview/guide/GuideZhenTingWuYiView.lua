local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

-- Tips类型对应的日麻术语馆配置id
local MahjongGlossaryJumpConf = {
    [1] = 4,
    [2] = 2,
    [3] = 2,
}

local TipsTypeLogConf = {
    [1] = {
        show = "retention_newuser_guide_furiten_popup_display",
        ok = "retention_newuser_guide_furiten_popup_ok",
    },
    [2] = {
        show = "retention_newuser_guide_noyaku_popup_display",
        ok = "retention_newuser_guide_noyaku_popup_ok",
    },
    [3] = {
        show = "retention_newuser_guide_noyaku&furiten_popup_display",
        ok = "retention_newuser_guide_noyaku&furiten_popup_ok",
    },
}

local TipsConf = {
    [1] = {
        novice = "retention_guide_1",
        old = "retention_guide_1",
    },
    [2] = {
        novice = "retention_guide_2",
        old = "retention_guide_4",
    },
    [3] = {
        novice = "retention_guide_3",
        old = "retention_guide_5",
    },
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.tipsType = nil
    self.logConf = nil
end

function M:OnShow(tipsType)
    self.tipsType = tipsType
    self.logConf = TipsTypeLogConf[tipsType]
    self.uiElemsBinder.tipsText.text = self:GetTips(tipsType)
    if self.logConf then
        CommonHelper.GameFlowLog(self.logConf.show)
    end
end

function M:GetTips(tipsType)
    local config = TipsConf[tipsType]
    local key = self:IsOldPlayer() and config.old or config.novice
    return i18NStr[key]
end

function M:IsOldPlayer()
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local stageLevel = playerModel:GetMaxStageLevel()
    return stageLevel > 10
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.okBtn, self.OnOkBtnClose)
end

function M:OnClickClose()
    self:Close()
end

function M:OnOkBtnClose()
    if self.logConf then
        CommonHelper.GameFlowLog(self.logConf.ok)
    end
    self:Close()
    UIHelper.ShowView(UIViewDef.MahjongGlossary, MahjongGlossaryJumpConf[self.tipsType])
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