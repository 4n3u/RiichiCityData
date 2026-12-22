--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/4/4 16:48:36
    Comment: 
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

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.achievementModel = GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
end

function M:OnShow(titleDatas)
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.animator.gameObject:SetActive(false)
    local ids = titleDatas or {}
    local maxNum = #ids
    for i,titleId in pairs(ids) do
        self.timerTable:Append(function()
            self.uiElemsBinder.animator.gameObject:SetActive(false)
            CommonHelper.LoadTitle(self.uiElemsBinder.titleImg, titleId, self.uiResLoaderCmptCache)
            self.uiElemsBinder.animator:Update(0)
            self.uiElemsBinder.animator.gameObject:SetActive(true)
            if i == maxNum then
                self.timerTable:Append(function()
                    self.achievementModel:TryPopAchNotice()
                    self:Close()
                end,4.1,1)
            end
        end,4.1*(i - 1),1)
    end
    SoundManager.Play(EnumDefine.SoundName.Reward, SoundType.UIBg, false)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.title_display_obtain
end

return M
