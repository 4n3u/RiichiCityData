--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/6/2 18:58:01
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
    uiElemsBinder.content.text = self:DealEmptyStr(content)
end

function M:DealEmptyStr(content)
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        return content
    end
    content = string.gsub(content, " ", " ")
    return content
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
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

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.STAR_LIVE_GAME_RULE
end



return M
