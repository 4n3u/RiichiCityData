--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/08/19 18:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

local rule_main = {
    {
        title = "act_kakegurui_event_rule_text_01"
    },
    {
        content = "act_kakegurui_event_rule_text_02",
        format_time = true,
    },
    {
        content = "act_kakegurui_event_rule_text_03"
    },
    {
        title = "act_kakegurui_event_rule_text_11"
    },
    {
        content = "act_kakegurui_event_rule_text_12"
    },
}


function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.title_tmp_go = uiElemsBinder.headerTmp
    self.content_tmp_go = uiElemsBinder.contentTmp
    self.container = uiElemsBinder.content
end

function M:OnShow(rule_type)
    self:RefreshDisplay(rule_main)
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

function M:RefreshDisplay(rules)
    for k,v in pairs(rules or {}) do
        if v.title then
            local go = self:GetOrCreateTitle()
            local ele = CommonHelper.GetUIElemBinder(go)
            if v.format_time then
                ele.title.text = DateUtil.TransLocalTimeByStr(i18NStr[v.title])
            else
                ele.title.text = i18NStr[v.title] 
            end
        end

        if v.content then
            local go = self:GetOrCreateContent()
            local ele = CommonHelper.GetUIElemBinder(go)
            if v.format_time then
                ele.content.text =  DateUtil.TransLocalTimeByStr(i18NStr[v.content])
            else
                ele.content.text = i18NStr[v.content]
            end
           
        end
    end
end

function M:GetOrCreateTitle()
    local uiElemsBinder = self.uiElemsBinder
    local aim_go = FunctionUtil.newObject(self.title_tmp_go, self.container)
    return aim_go
end


function M:GetOrCreateContent()
    local uiElemsBinder = self.uiElemsBinder
    local aim_go = FunctionUtil.newObject(self.content_tmp_go, self.container)
    return aim_go
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    CommonHelper.GameFlowLog("activity_sg_cpm_rule_close")
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.titleTxt.text = i18NStr.act_kakegurui_event_rule_title
end

return M