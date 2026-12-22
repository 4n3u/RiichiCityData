--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/12/7 10:39:01
    Comment: 圣诞活动剧情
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
    [1] = {
        {name = "ACT_XMAS_STORY_NAME_1", content = "ACT_XMAS_STORY_CONTENT_1_1", mask_1 = true, mask_2 = false},
        {name = "ACT_XMAS_STORY_NAME_2", content = "ACT_XMAS_STORY_CONTENT_1_2", mask_1 = false, mask_2 = true},
        {name = "ACT_XMAS_STORY_NAME_1", content = "ACT_XMAS_STORY_CONTENT_1_3", mask_1 = true, mask_2 = false},
        {name = "ACT_XMAS_STORY_NAME_2", content = "ACT_XMAS_STORY_CONTENT_1_4", mask_1 = false, mask_2 = true},
        {name = "ACT_XMAS_STORY_NAME_1", content = "ACT_XMAS_STORY_CONTENT_1_5", mask_1 = true, mask_2 = false},
        {name = "ACT_XMAS_STORY_NAME_2", content = "ACT_XMAS_STORY_CONTENT_1_6", mask_1 = false, mask_2 = true},
    },
    [2] = {
        {name = "ACT_XMAS_STORY_NAME_2", content = "ACT_XMAS_STORY_CONTENT_2_4", mask_1 = false, mask_2 = true},
        {name = "ACT_XMAS_STORY_NAME_2", content = "ACT_XMAS_STORY_CONTENT_2_5", mask_1 = false, mask_2 = true},
        {name = "ACT_XMAS_STORY_NAME_2", content = "ACT_XMAS_STORY_CONTENT_2_6", mask_1 = false, mask_2 = true},
        {name = "ACT_XMAS_STORY_NAME_2", content = "ACT_XMAS_STORY_CONTENT_2_7", mmask_1 = false, mask_2 = true},
    }
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.storyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.storyPanel)
end

--[[
    1:开局
    2:通关
]]
function M:OnShow(activity_data, story_id)
    self.story_id = story_id
    --self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    self.story_cfg_item = story_config[story_id]
    self.cur_play_idx = 1
    self:UpdateContent()
    local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
    self.christmasModel = christmasModel
    --换成礼物房
    if story_id == 2 then
        self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityChristmas, "christmas22_img_main02")
    end
    self.uiElemsBinder.nameTxt.text = i18NStr.ACT_XMAS_STORY_NAME_1
end

--订阅事件
function M:OnInitEvent()
    local storyBinder = self.storyBinder
    UITools.AddSelfClickHandle(self, storyBinder.eventMask, self.OnClickStoryMask)

    Event.AddSelfListener(self, NetEvt.xmasTriggerStory, self.OnxmasTriggerStory)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickStoryMask()
    self.cur_play_idx = self.cur_play_idx + 1
    if self.cur_play_idx > #self.story_cfg_item then
        self.christmasModel:xmasTriggerStory(self.activity_data.activityId, self.story_id)
    else
        self:UpdateContent()
    end
end

function M:ShowStoryContent(content_key)
    local storyBinder = self.storyBinder
    --storyBinder.storyContent.text = i18NStr[content_key]
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
    self.play_story_cor = coroutine.start(self.PrintStoryContent, self, i18NStr[content_key])
end

--打字机效果
function M:PrintStoryContent(content)
    local tb = {}
    for char in string.gmatch(content,"[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb,char)
    end
    self.can_play_next = false
    local str = ""
    for k,v in pairs(tb) do
        str = str..v
        self.storyBinder.storyContent.text = str
        coroutine.wait(0.01)
    end
    self.can_play_next = true
end

function M:UpdateContent()
    local story_cfg_item = self.story_cfg_item
    local item = story_cfg_item[self.cur_play_idx]
    local storyBinder = self.storyBinder
    --storyBinder.storyContent.text = i18NStr[item.content]
    storyBinder.roleName.text = i18NStr[item.name]
    self.uiElemsBinder.mask_1:SetActive(not item.mask_1)
    self.uiElemsBinder.mask_2:SetActive(not item.mask_2)
    self:ShowStoryContent(item.content)
end

function M:OnxmasTriggerStory()
    self.christmasModel:xmasMainPageInfo(self.activity_data.activityId)
    self:Close()
    UIHelper.ShowView(UIViewDef.ActivityChristmasMain, self.activity_data, true)
    if self.story_id == 2 then
        UIHelper.HideView(UIViewDef.ActivityChristmasBattle)
    end
end

return M
