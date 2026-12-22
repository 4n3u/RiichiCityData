--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRLinkageNewButtleViewBinder
---@field mask UnityEngine.GameObject

function M:OnBindVariable()
    ---@type DRLinkageNewButtleViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

local buttleIdMap = {
    [10064] = 1,
    [10065] = 2,
    [10066] = 3,
    [10067] = 4,
    [10068] = 5,
    [10069] = 6,
}

local buttleStoryIdMap = {
    [10066] = "story_800516",
    [10067] = "story_800517",
    [10068] = "story_800518",
    [10069] = "story_800519",
}

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type DRLinkageModel
    self.DRLinkageModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
end

function M:OnShow(buttleId,back_handler)
    self.timerTable = TimerTable.new()
    SoundManager.PlayBgMusic(EnumDefine.SoundName.DylinkageBgm)
    self.back_handler = back_handler
    self.buttleId = buttleId
    self:OnRefershView()
    self.DRLinkageModel:drBackRoomInfo()
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnRefershView()
    self.timerTable:Append(function()
        SoundManager.Play("dr_yandanget", SoundType.UIBg)
    end,0.08,1)

    local chaperId = buttleIdMap[self.buttleId]
    for i,go in pairs(self.uiElemsBinder.buttleList) do
        go:SetActive(i == chaperId)
    end
end

function M:OnClickClose()
    if self.buttleId == 10064 then
        self.buttleId = 10065
        self:OnRefershView()
        self.uiElemsBinder.panelAnimator:Play("DRLinkageNewButtlePanel_open",0,0)
    else
        self:Close()
    end
end

function M:OnClose()
    --self:PlayStory()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.back_handler then
        self.back_handler()
    end
end

function M:PlayStory()
    if self.buttleId and buttleStoryIdMap[self.buttleId] then
        local storyName = buttleStoryIdMap[self.buttleId]
        if storyName then
            CommonHelper.PlayStoryByFileName(storyName,function()
                --4.重新打开界面
                --self.uiElemsBinder.animator:Play("打开动效", 0, 0)
            end,true)
        end
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
