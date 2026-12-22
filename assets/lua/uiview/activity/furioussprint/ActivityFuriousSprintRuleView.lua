--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        :
    Comment:
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
end

function M:OnShow()

end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:DealEmptyStr(content)

    if LocalizationUtil.GetLanguage() == LanguageType.English then
        return content
    end
    content = string.gsub(content, " ", " ")
    return content
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.lanList[3].text = DateUtil.TransLocalTimeByStr(i18NStr.act_speed_rerun_rule_01)
    uiElemsBinder.lanList[15].text = DateUtil.TransLocalTimeByStr(i18NStr.act_speed_rerun_rule_13)
end

return M
