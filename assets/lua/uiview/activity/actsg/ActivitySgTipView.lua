--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/08/06 18:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

function M:ctor()

end


local rule_main = {
    {
        title = "sg_activity_rule_002"
    },
    {
        content = "sg_activity_rule_003",
        format_time = true,
    },
    {
        content = "sg_activity_rule_004"
    },
    {
        title = "sg_activity_rule_101"
    },
    {
        content = "sg_activity_rule_102"
    },
    {
        content = "sg_activity_rule_103"
    },
    {
        content = "sg_activity_rule_104"
    },
    {
        title = "sg_activity_rule_201"
    },
    {
        content = "sg_activity_rule_202"
    },
    {
        title = "sg_activity_rule_301"
    },
    {
        content = "sg_activity_rule_302"
    },
}

local rule_walk = {
    {
        title = "sg_activity_rule_201"
    },
    {
        content = "sg_activity_rule_202"
    },
}

local rule_game = {
    {
        title = "sg_activity_rule_301"
    },
    {
        content = "sg_activity_rule_302"
    },
}

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.title_tmp_go = uiElemsBinder.tagTmp
    self.content_tmp_go = uiElemsBinder.contentTmp
    self.container = uiElemsBinder.content
end

function M:OnShow(rule_type)
    if rule_type == 1 then
        self:RefreshDisplay(rule_main)
    elseif rule_type == 2 then
        self:RefreshDisplay(rule_walk)
    else
        self:RefreshDisplay(rule_game)
    end
    CommonHelper.GameFlowLog("activity_sg_cpm_rule_display")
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
                ele.content.text = DateUtil.TransLocalTimeByStr(i18NStr[v.title])
            else
                ele.content.text = i18NStr[v.title] 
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
    uiElemsBinder.title.text = i18NStr.sg_activity_rule_001
end

return M