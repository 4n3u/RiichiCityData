--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/24 15:50:16
    Comment: 播放视频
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

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(video_res_name, call_back, overtime)
    --self.timerTable = TimerTable.new()
    local videoclip = GameModules.ResMgr:LoadVideoClip(EResType.Videos, video_res_name)
    if videoclip == nil then
        logError(" videoclip is nil %s", video_res_name)
    end
    local elemsBinder = self.uiElemsBinder
    elemsBinder.videoPlayer.prepareCompleted = elemsBinder.videoPlayer.prepareCompleted + function()
        elemsBinder.cGImage.texture = elemsBinder.videoPlayer.texture
        self.play_timer = Timer.New(function()
            -- body
            self.play_timer = nil
            self:OnPlayEnd()
        end, elemsBinder.videoPlayer.length, 1, false)
        self.play_timer:Start()
    end
    elemsBinder.videoPlayer.clip = videoclip
    --uiElemBinder.cGImage.texture = uiElemBinder.videoPlayer.texture
    self.call_back = call_back
    if overtime ~= nil then
        self.overtime_timer = Timer.New(function()
            self.overtime_timer = nil
            self:OnPlayEnd()
        end, overtime, 1, false)
        self.overtime_timer:Start()
    end
    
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
    if self.overtime_timer ~= nil then
        self.overtime_timer:Stop()
        self.overtime_timer = nil
    end
    if self.play_timer ~= nil then
        self.play_timer:Stop()
        self.play_timer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnPlayEnd()
    if self.call_back ~= nil then
        self.call_back()
    end
end

return M
