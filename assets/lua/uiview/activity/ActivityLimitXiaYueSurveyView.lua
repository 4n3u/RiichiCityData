--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/8/8 18:54:54
    Comment: 问卷调查活动界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local txt_normal_color = Color.New(170 / 255, 170 / 255, 208 / 255)
local txt_select_color = Color.New(70 / 255, 118 / 255, 1)
local cache_vec2 = Vector2.New(0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    self.timerTable = TimerTable.new()
    self.survey_data = {}
    local uiElemsBinder = self.uiElemsBinder
    if activity_data.is_finish then
        uiElemsBinder.supportBtn.gameObject:SetActive(false)
        uiElemsBinder.oppositionBtn.gameObject:SetActive(false)
        uiElemsBinder.result:SetActive(true)
    else
        uiElemsBinder.supportBtn.gameObject:SetActive(true)
        uiElemsBinder.oppositionBtn.gameObject:SetActive(true)
        uiElemsBinder.result:SetActive(false)
    end
    self.curVote = 0;
   --local startDate = DateUtil.FormatUnixTime2Date(self.activity_data.startTime);
    --local endDate   = DateUtil.FormatUnixTime2Date(self.activity_data.endTime);
    --local timeDesc = "%s/%s/%s - %s/%s/%s %s:%s (UTC+8)";
   -- self.uiElemsBinder.time.text = string.format(timeDesc,startDate.year,startDate.month,startDate.day,endDate.year,endDate.month,endDate.day,endDate.hour,endDate.minute);
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.supportBtn, self.OnClickOk)
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.oppositionBtn, self.OnClickNo)
    Event.AddSelfListener(self, NetEvt.surveySubmit, self.OnSubmitSurvey)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.activity_data.is_finish then
        --在刷新一下活动列表
        GameModules.ModelMgr:GetModel(EModelType.Activity):activityList()
    end
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end


function M:OnClickOk()
    UIHelper.ShowView(UIViewDef.CommonPopupConfirm,i18NStr.ACT_7TH_FEEDBACK_POPUP_TITLE,i18NStr.ACT_7TH_FEEDBACK_POPUP_CONTENT1,i18NStr.COMMON_NAME_OK,function ( ... )
        self:OnClickSubmit(1);
    end)
end

function M:OnClickNo()
    UIHelper.ShowView(UIViewDef.CommonPopupConfirm,i18NStr.ACT_7TH_FEEDBACK_POPUP_TITLE,i18NStr.ACT_7TH_FEEDBACK_POPUP_CONTENT2,i18NStr.COMMON_NAME_OK,function ( ... )
        self:OnClickSubmit(0);
    end)
end

function M:OnClickSubmit(value)
    --提交
    local answers = {}
    answers[1] = {
        id = 1,
        text = "",
        choices = {value},
    }
    self.curVote = value;
    GameModules.ModelMgr:GetModel(EModelType.Activity):surveySubmit(self.activity_data.activityId, answers)
end


function M:OnSubmitSurvey(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.supportBtn.gameObject:SetActive(false)
    uiElemsBinder.oppositionBtn.gameObject:SetActive(false)
    uiElemsBinder.result:SetActive(true)
    if self.curVote == 1 then
        self.uiElemsBinder.stateDesc.text = i18NStr.ACT_7TH_FEEDBACK_RESULT1;
    else
        self.uiElemsBinder.stateDesc.text = i18NStr.ACT_7TH_FEEDBACK_RESULT2;
    end
    local award = self.activity_data.award
    if award ~= nil and #award > 0 then
        CommonHelper.ShowReward(award)
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
