local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
    --self.IsDestoryOnClose = false
end

function M:OnInit(go)
    local uiElemBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemBinder.mask, self.OnClickMask)
    UITools.AddSelfClickHandle(self, uiElemBinder.closeBtnGo, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemBinder.lBtnGo, self.OnClickLeftBtn)
    UITools.AddSelfClickHandle(self, uiElemBinder.rBtnGo, self.OnClickRightBtn)
end

function M:OnInitEvent()
end

function M:OnShow(content, lBtnCB, rBtnCB, lBtnName, rBtnName, isShowClose, title)
    local uiElemBinder = self.uiElemsBinder

    if content ~= nil then
        uiElemBinder.contentText.text = content
    end

    self.isShowClose = isShowClose
    uiElemBinder.lBtnText.text = lBtnName or i18NStr.COMMON_NAME_NO
    uiElemBinder.rBtnText.text = rBtnName or i18NStr.COMMON_NAME_YES
    uiElemBinder.lBtnGo:SetActive(lBtnCB ~= nil)
    uiElemBinder.rBtnGo:SetActive(rBtnCB ~= nil)
    uiElemBinder.closeBtnGo:SetActive(isShowClose)
    self.leftBtnCB = lBtnCB
    self.rightBtnCB = rBtnCB
    if title ~= nil then
        uiElemBinder.titleTxt.text = title
    end
    if lBtnCB == nil and rBtnCB == nil then
        uiElemBinder.scrollViewRect.sizeDelta = Vector2.New(1106,622)
    else
        uiElemBinder.scrollViewRect.sizeDelta = Vector2.New(1106,473.7)
    end
end

function M:OnClose()
    self.leftBtnCB = nil
    self.rightBtnCB = nil
end

function M:OnUnInitEvent()
end

function M:OnDestroy()
    UITools.RemoveSelfClickHandle(self)
end


function M:OnClickLeftBtn(go)
    local tmpCallback = self.leftBtnCB

    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)

    if tmpCallback then
        tmpCallback()
    end
end

function M:OnClickRightBtn(go)
    local tmpCallback = self.rightBtnCB

    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)

    if tmpCallback then
        tmpCallback()
    end
end

function M:OnClickMask()

    if self.isShowClose then
        self.uiElemsBinder.animator:Play("close_common")
        self:DelayClose(GameParam.NormalPopDelayTime)
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    local uiElemBinder = self.uiElemsBinder
    uiElemBinder.titleTxt.text = i18NStr.PROMPT_TITLE
    --uiElemBinder.lBtnText.text = i18NStr.COMMON_NAME_NO
    --uiElemBinder.rBtnText.text = i18NStr.COMMON_NAME_YES
end

return M
