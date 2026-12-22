local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"

local M = class(UIViewBase)

local tab_clolors = {
    [1] = Color.New(72 / 255, 23 /255, 45 / 255),
    [2] = Color.New(24 / 255, 64 / 255, 97 / 255),
}

local guideConfig = {
    [1] = 3004,
    [2] = 3005,
}

function M:ctor()
end

function M:GetBtnNames()
    return { i18NStr.guide_first_rankmatch_choice1, i18NStr.guide_first_rankmatch_choice2, i18NStr.guide_first_rankmatch_choice3 }
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    self.grayMat = self.uiElemsBinder.grayImg.material

    self.btns = MultiToggleComp.new(self.uiElemsBinder.btns, 0, tab_clolors, self.OnSelectChange, self)
    self.btns:UpdateName(self:GetBtnNames())

    self:UpdateBtnState()
end

function M:OnSelectChange(index)
    self:UpdateBtnState()
end

function M:UpdateBtnState()
    local isGray = self.btns.select_idx <= 0
    self.uiElemsBinder.okBtnImg.material = isGray and self.grayMat or nil
    self.uiElemsBinder.oKBtnText.material = isGray and self.grayMat or nil
end

function M:OnShow(data)
    CommonHelper.GameFlowLog("guide_rank_a_popup")
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.okBtn, self.OnOKBtnClick)
end

function M:OnOKBtnClick()
    local selectIdx = self.btns.select_idx

    if selectIdx <= 0 then
        return
    end

    local guideId = guideConfig[selectIdx]
    if guideId then
        GameModules.ModelMgr:GetModel(EModelType.Guide):StartSpecialGuide(guideId)
    end
    CommonHelper.GameFlowLog("guide_rank_a_choose", selectIdx)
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

    self.btns:UpdateName(self:GetBtnNames())
end

return M