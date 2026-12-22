--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/6/26 10:28:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local get_time_hours = function(timestamp)
    if timestamp == nil then
        return "null"
    end
    return os.date("%H:%M", timestamp)
end

local get_time_desc = function(timestamp)
    return os.date("%Y/%m/%d", timestamp)
end

function M:ctor()
end

function M:OnInit(viewGo)
    self.tag_temp_go = nil
    self.cruiseShipModel = GameModules.ModelMgr:GetModel(EModelType.CruiseShipModel)
    self.content_temp_go = nil
    self.parent_container = nil
    self.activity_data = nil
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    local uiElemsBinder = self.uiElemsBinder
    self.tag_temp_go = uiElemsBinder.tag
    self.content_temp_go = uiElemsBinder.content
    self.parent_container = uiElemsBinder.contentRtf
    local configs = self:GetCfg()
    self:GenContentByConfig(configs)
end


function M:GetCfg()


    local task_data = self.cruiseShipModel:GetTaskData()
    if task_data == nil then
        return
    end
    --更新更新时间显示
    local time_str = get_time_hours(task_data.taskFlushAt)
    local update_time = time_str
    local time_close = get_time_desc(self.activity_data.receiveEndTime)
    local time_end = get_time_desc(self.activity_data.endTime)
        
    local configs = {
        {
            type = 1,
            content = "act_goldship_rule_00"
        },
        {
            type = 2,
            content = "act_goldship_rule_01",
            time = true,
        },
        {
            type = 2,
            content = "act_goldship_rule_02",
            time = true,
        },
        {
            type = 1,
            content = "act_goldship_rule_10"
        },
        {
            type = 2,
            content = "act_goldship_rule_11"
        },
        {
            type = 2,
            content = "act_goldship_rule_12"
        },
        {
            type = 2,
            content = "act_goldship_rule_13"
        },
        {
            type = 1,
            content = "act_goldship_rule_20"
        },
        {
            type = 2,
            content = "act_goldship_rule_21"
        },
        {
            type = 2,
            content = "act_goldship_rule_22"
        },
        {
            type = 2,
            content = "act_goldship_rule_23"
        },
        {
            type = 2,
            content = "act_goldship_rule_24"
        },
        {
            type = 2,
            content = "act_goldship_rule_25"
        },
        {
            type = 2,
            content = "act_goldship_rule_26"
        },
        {
            type = 1,
            content= "act_goldship_rule_30"
        },
        {
            type = 2,
            content = "act_goldship_rule_31"
        },
        {
            type = 2,
            content = "act_goldship_rule_32",
            time = true,
        },
        {
            type = 1,
            content= "act_goldship_rule_40"
        },
        {
            type = 2,
            content= "act_goldship_rule_41"
        },
        {
            type = 2,
            content= "act_goldship_rule_42"
        },
        {
            type = 2,
            content= "act_goldship_rule_43"
        },
        {
            type = 2,
            content= "act_goldship_rule_44"
        },
        {
            type = 2,
            content= "act_goldship_rule_45"
        },
        {
            type = 2,
            content= "act_goldship_rule_46"
        },
        {
            type = 1,
            content= "act_goldship_rule_50"
        },
        {
            type = 2,
            content= "act_goldship_rule_51"
        },
        {
            type = 2,
            content= "act_goldship_rule_52"
        },
     }
    return configs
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
----------------------------------------------------------------------

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:GenContentByConfig(configs)
    for _,v in pairs(configs or {}) do
        local temp_go = v.type == 1 and  self.tag_temp_go or self.content_temp_go
        local go = FunctionUtil.newObject(temp_go,self.parent_container)
        local ele = CommonHelper.GetUIElemBinder(go)
        if v.format then
            ele.content.text = DateUtil.TransLocalTimeByStr(string.format(i18NStr[v.content],v.format))
        elseif v.time then
            ele.content.text = DateUtil.TransLocalTimeByStr(i18NStr[v.content])
        else
            ele.content.text = i18NStr[v.content]
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.act_goldship_rule_title
end

return M
