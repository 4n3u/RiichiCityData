--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/12/7 10:55:44
    Comment: 剧情信封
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

local story_config = {
    {content = "ACT_XMAS_STORY_CONTENT_2_1"},
    {content = "ACT_XMAS_STORY_CONTENT_2_2"},
    {content = "ACT_XMAS_STORY_CONTENT_2_3"},
}

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.letterBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.letterPanel)
    self.storyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.storyPanel)
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.letterPanel:SetActive(false)
    uiElemsBinder.storyPanel:SetActive(true)
    self.story_id = 2
    --显示展示对话
    self.cur_play_idx = 1
    self:UpdateContent()
end

--订阅事件
function M:OnInitEvent()
    local letterBinder = self.letterBinder
    UITools.AddSelfClickHandle(self, letterBinder.eventMask, self.OnClickLetterMask)
    UITools.AddSelfClickHandle(self, letterBinder.letterClose, self.OnClickLetterClose)

    local storyBinder = self.storyBinder
    UITools.AddSelfClickHandle(self, storyBinder.eventMask, self.OnClickStoryMask)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickLetterMask()
    if self.is_letter_open then
        self:Close()
        UIHelper.HideView(UIViewDef.ActivityChallengeBattle)
        UIHelper.ShowView(UIViewDef.ActivityChristmasStory, self.activity_data, 2)
        --local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
        --christmasModel:xmasTriggerStory(self.activity_data.activityId, self.story_id)
    end
end

function M:OnClickStoryMask()
    self.cur_play_idx = self.cur_play_idx + 1
    if self.cur_play_idx > #story_config then
        --显示信封
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.letterPanel:SetActive(true)
        uiElemsBinder.storyPanel:SetActive(false)

        local letterBinder = self.letterBinder
        letterBinder.letterClose:SetActive(true)
        letterBinder.letterOpen:SetActive(false)
    else
        self:UpdateContent()
    end
end

function M:OnClickLetterClose()
    local letterBinder = self.letterBinder
    letterBinder.letterClose:SetActive(false)
    letterBinder.letterOpen:SetActive(true)
    self.is_letter_open = true
end

function M:UpdateContent()
    local story_cfg_item = story_config
    local item = story_cfg_item[self.cur_play_idx]
    local storyBinder = self.storyBinder
    storyBinder.storyContent.text = i18NStr[item.content]
    storyBinder.roleName.text = i18NStr[item.name]
end

function M:UpdateLanguage()
    local letterBinder = self.letterBinder
    letterBinder.contentTxt.text = i18NStr.ACT_CHRISTMAS_LETTER
    letterBinder.signTxt.text = i18NStr.ACT_CHRISTMAS_LETTER_SIGN
    --LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
