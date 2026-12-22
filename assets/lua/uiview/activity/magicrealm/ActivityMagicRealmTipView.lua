--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/17 12:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local tip_config_hall = {
    {
        type = 1,
        key = "act_xmas2023_help_time"
    },
    {
        type = 2,
        key = "act_xmas2023_help_time_01",
        fortime = true
    },
    {
        type = 1,
        key = "act_xmas2023_help_exp",
        fortime = true,
    },
    {
        type = 2,
        key = "act_xmas2023_help_exp_01"
    },
    {
        type = 1,
        key = "act_xmas2023_help_title_1"
    },
    {
        type = 2,
        key = "act_xmas2023_help_ct_1",
        fortime = true
    },
    {
        type = 1,
        key = "act_xmas2023_help_title_2"
    },
    {
        type = 2,
        key = "act_xmas2023_help_ct_2",
        fortime = true
    },
    {
        type = 1,
        key = "act_xmas2023_help_title_3"
    },
    {
        type = 2,
        key = "act_xmas2023_help_ct_3"
    },
}

local tip_config_task = {
    {
        type = 1,
        key = "act_xmas2023_help_title_1"
    },
    {
        type = 2,
        key = "act_xmas2023_help_ct_1",
        fortime = true
    },
}


local tip_config_game = {
    {
        type = 1,
        key = "act_xmas2023_help_title_3"
    },
    {
        type = 2,
        key = "act_xmas2023_help_ct_3",
        fortime = true
    },
}


local tip_config_pocket = {
    {
        type = 1,
        key = "act_xmas2023_help_title_2",
        
    },
    {
        type = 2,
        key = "act_xmas2023_help_ct_2",
        fortime = true
    },
}

function M:ctor()
end

function M:OnInit(viewGo)
    
end

function M:OnShow(tip_type)

    local uiElemsBinder = self.uiElemsBinder
    local show_cfg = tip_config_hall
    if tip_type == 2 then
        show_cfg = tip_config_task
    elseif tip_type == 3 then
        show_cfg = tip_config_pocket
    elseif tip_type == 4 then
        show_cfg = tip_config_game
    end
    --生成tips
    local need_space = false
    for k,v in pairs(show_cfg or {}) do
        if v.type == 1 then       
            if need_space then
               need_space = false
               FunctionUtil.newObject(uiElemsBinder.space,  uiElemsBinder.contentRtf)
            end
            need_space = true
            --生成title
            local titleGo = FunctionUtil.newObject(uiElemsBinder.title.gameObject,  uiElemsBinder.contentRtf)
            titleGo:GetComponent("Text").text = self:DealEmptyStr(i18NStr[v.key])
        elseif v.type == 2 then --時間
            local descGo = FunctionUtil.newObject(uiElemsBinder.timeDesc,  uiElemsBinder.contentRtf)
            local ele = CommonHelper.GetUIElemBinder(descGo)
            if v.fortime then
                ele.timeDesTxt.text = self:DealEmptyStr(DateUtil.TransLocalTimeByStr(i18NStr[v.key]))
            else
                ele.timeDesTxt.text = self:DealEmptyStr(i18NStr[v.key])
            end
        elseif v.type == 3 then
            local contentGo = FunctionUtil.newObject(uiElemsBinder.content.gameObject,  uiElemsBinder.contentRtf)
            local cmp = contentGo:GetComponent("Text")
            if v.fortime then
                cmp.text = self:DealEmptyStr(DateUtil.TransLocalTimeByStr(i18NStr[v.key]))
            else
                cmp.text = self:DealEmptyStr(i18NStr[v.key])
            end
        end
    end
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
    uiElemsBinder.winTitle.text = i18NStr.act_xmas2023_help_title
end

return M
