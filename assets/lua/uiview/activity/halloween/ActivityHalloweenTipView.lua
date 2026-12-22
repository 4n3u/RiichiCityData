--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/10/19 12:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local tip_config = {
    {
        type = 1,
        key = "ACT_SWEET_RULE_01"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_02",
        fortime = true
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_03",
        fortime = true,
    },
    {
        type = 1,
        key = "ACT_SWEET_RULE_11"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_12"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_13"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_14"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_15"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_16"
    },
    {
        type = 1,
        key = "ACT_SWEET_RULE_21"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_22"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_23"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_24"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_25"
    },
    {
        type = 1,
        key = "ACT_SWEET_RULE_31"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_32"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_33"
    },
    {
        type = 1,
        key = "ACT_SWEET_RULE_41"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_42"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_43",
        fortime = true
    },
    {
        type = 1,
        key = "ACT_SWEET_RULE_51"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_52"
    },
    {
        type = 1,
        key = "ACT_SWEET_RULE_61"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_62"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_63"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_64"
    },
    {
        type = 1,
        key = "ACT_SWEET_RULE_71"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_72"
    },
    {
        type = 2,
        key = "ACT_SWEET_RULE_73"
    },
}


function M:ctor()
end

function M:OnInit(viewGo)
    
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    --生成tips
    local need_space = false
    for k,v in pairs(tip_config or {}) do
        if v.type == 1 then       
            if need_space then
               need_space = false
               FunctionUtil.newObject(uiElemsBinder.spaceTemp,  uiElemsBinder.content)
            end
            need_space = true
            --生成title
            local titleGo = FunctionUtil.newObject(uiElemsBinder.titleTemp,  uiElemsBinder.content)
            titleGo:GetComponent("Text").text = self:DealEmptyStr(i18NStr[v.key])
        elseif v.type == 2 then
            local descGo = FunctionUtil.newObject(uiElemsBinder.contentTemp,  uiElemsBinder.content)
            if v.fortime then
                descGo:GetComponent("Text").text = self:DealEmptyStr(DateUtil.TransLocalTimeByStr(i18NStr[v.key]))
            else
                descGo:GetComponent("Text").text = self:DealEmptyStr(i18NStr[v.key])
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
    uiElemsBinder.title.text = i18NStr.ACT_SWEET_RULE_TITLE
end
return M
