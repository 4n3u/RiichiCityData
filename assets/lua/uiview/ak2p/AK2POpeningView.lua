local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(isOpening)
    if isOpening then
        CommonHelper.GameFlowLog("activity_ak_story_begin_display")
    else
        CommonHelper.GameFlowLog("activity_ak_story_end_display")
    end

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.openingTitle:SetActive(isOpening)
    uiElemsBinder.endingTitle:SetActive(not isOpening)
    SoundManager.Play("ak2p_opening", SoundType.UIBg)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
end

function M:OnClickClose()
    self:Close()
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