--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/12/5 11:15:25
    Comment: 圣诞节 答题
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
local normal_color = Color.New(125 / 255, 130 / 255, 141 / 255)
local select_color = Color.New(231 / 255,81 / 255,35 / 255)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    local option_binders = {}
    self.option_binders = option_binders
    for i = 1, 3 do
        local optionGo = UIHelper.GetChildObj(uiElemsBinder.content, uiElemsBinder.answerNode, i)
        local optionBinder = CommonHelper.GetUIElemBinder(optionGo)
        UITools.AddSelfClickHandle(self, optionGo, self.OnClickOption, i)
        option_binders[i] = optionBinder
        optionBinder.select:SetActive(false)
        optionBinder.normal:SetActive(true)
        optionBinder.name_txt.color = normal_color
    end
end

--[[
    0 require int           question; // 问答-题目编号 从 1开始
    1 require vector<Award> award;    // 答对题目的奖励
]]
function M:OnShow(activity_data, data, step_info, finish_cb)
    self.activity_data = activity_data
    self.data = data
    self.finish_cb = finish_cb
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.AC_CHRISTMAS_QA
    uiElemsBinder.questionTxt.text = i18NStr["AC_CHRISTMAS_QUESTION_" .. data.question]
    for i = 1, 3 do
        local optionBinder = self.option_binders[i]
        optionBinder.name_txt.text = i18NStr["AC_CHRISTMAS_ANSWER_" .. data.question .. "_" .. i]
        optionBinder.name_txt.color = normal_color
    end
    --uiElemsBinder.
    --self.timerTable = TimerTable.new()
    self.cur_select_idx = 0
    local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
    self.christmasModel = christmasModel
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.xmasAnswer, self.OnxmasAnswer)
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

function M:OnClickOption(go, i)
    self.cur_select_idx = i
    for idx = 1, 3 do
        local optionBinder = self.option_binders[idx]
        optionBinder.select:SetActive(idx == i)
        optionBinder.normal:SetActive(idx ~= i)
        if idx == i then
            optionBinder.name_txt.color = select_color
        else
            optionBinder.name_txt.color = normal_color
        end
    end
    self.christmasModel:xmasAnswer(self.activity_data.activityId, i)
end

--[[
    data; // 是否答题成功
]]
function M:OnxmasAnswer(data, req_data)
    local award
    if data then
        award = self.data.award
        --CommonHelper.ShowReward(award)
        --CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_QA_RIGHT)
    else
        --CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_QA_ERROR)
    end
    if self.finish_cb ~= nil then
        self.finish_cb(award)
    end
    self:Close()
end

return M
