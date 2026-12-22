--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/12/6 15:09:55
    Comment: 规则介绍
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local get_time_desc = function(timestamp)
    return os.date("%Y/%m/%d  %H:%M", timestamp)
end

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(activity_data, rule_type)
    self.activity_data = activity_data
    --self.timerTable = TimerTable.new()
    local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
    local data = christmasModel:GetFukaseCoinGainConfig()
    self.rule_type = rule_type
    if rule_type == EnumDefine.xmasRuleType.Main then
        if data ~= nil then
            self:OnXmasFukaseCoinGainConfig(data)
        else
            christmasModel:xmasFukaseCoinGainConfig(self.activity_data.activityId)
        end
        self.uiElemsBinder.title.text = i18NStr.AC_CHRISTMAS_RULE_TITLE
    elseif rule_type == EnumDefine.xmasRuleType.Task then
        self.uiElemsBinder.title.text = i18NStr.AC_CHRISTMAS_RULE_TASK_TITLE
        self.uiElemsBinder.content.text = string.format(i18NStr.AC_CHRISTMAS_RULE_TASK, get_time_desc(activity_data.startTime), get_time_desc(activity_data.endTime))
    elseif rule_type == EnumDefine.xmasRuleType.Shop then
        self.uiElemsBinder.title.text = i18NStr.AC_CHRISTMAS_RULE_SHOP_TITLE
        self.uiElemsBinder.content.text = string.format(i18NStr.AC_CHRISTMAS_RULE_SHOP, get_time_desc(activity_data.startTime), get_time_desc(activity_data.receiveEndTime))
    elseif rule_type == EnumDefine.xmasRuleType.Action then
        self.uiElemsBinder.title.text = i18NStr.AC_CHRISTMAS_RULE_ACTION_TITLE
        self.uiElemsBinder.content.text = string.format(i18NStr.AC_CHRISTMAS_RULE_ACTION, get_time_desc(activity_data.startTime), get_time_desc(activity_data.receiveEndTime))
    end
    
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.xmasFukaseCoinGainConfig, self.OnXmasFukaseCoinGainConfig)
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

function M:OnClickClose()
    self:Close()
end



--[[
    0 require int                   playerCount; // 段位战人数
    1 require commontars::RoundType round;       // 东风，半庄
    2 require int                   rank;        // 排名
    3 require int                   count;       // 数量
]]
function M:OnXmasFukaseCoinGainConfig(data, req_data)
    if self.rule_type ~= EnumDefine.xmasRuleType.Main then
        return
    end
    local activity_data = self.activity_data
    local params = {}
    params[1] = get_time_desc(activity_data.startTime)
    params[2] = get_time_desc(activity_data.endTime)
    params[3] = get_time_desc(activity_data.receiveStartTime)
    params[4] = get_time_desc(activity_data.receiveEndTime)
    for _, info in ipairs(data) do
        local offset = 5
        if info.playerCount == 3 then
            offset = 13
        end
        local idx = (info.rank - 1) * 2 + info.round - 1 + offset
        params[idx] = info.count
    end
    local tips = LuaUtil.StringFormat2(i18NStr.AC_CHRISTMAS_RULE_TIPS, params)
    self.uiElemsBinder.content.text = tips
end

return M
