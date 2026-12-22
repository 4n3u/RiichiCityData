--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
   
end

function M:OnShow(content)
    local uiElemsBinder = self.uiElemsBinder
    local show_content = DateUtil.TransLocalTimeByStr(content or "") 
    uiElemsBinder.content.text = self:DealEmptyStr(show_content)
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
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

function M:DealEmptyStr(content)
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        return content
    end
    content = string.gsub(content, " ", " ")
    return content
end

---------------------------------------------------------------------

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.act_lycoris_help_title
end

return M
