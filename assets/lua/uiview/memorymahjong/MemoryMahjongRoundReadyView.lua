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
---@class MemoryMahjongRoundReadyViewBinder
---@field mask UnityEngine.GameObject
---@field readyImg UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type MemoryMahjongRoundReadyViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type NormalGameModel
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(data)
    -- 每次这个面板显示（不管是第 1、2 还是第 3 小局）都立刻播放小局开始音效，跟局数无关。
    SoundManager.Play("se_event_KD_mg_start", SoundType.UI)
    -- 缓存本次小局开始的数据，关闭时带给 memoryMahjongRoundReadyClosed 事件，
    -- 让 MemoryMahjongGameView 用它刷新局数文本（切局数音效由 RefreshRoundIndexText 按动画名判断）。
    self.roundData = data
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function()
        self.uiElemsBinder.animator:Play("MemoryMahjongRoomSettingPanel_Chu")
        self:DelayClose(GameParam.NormalPopDelayTime)
    end, 1.5, 1)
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
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    -- 小局开始提示结束后通知服务端客户端已准备好进入本小局操作阶段。
    if self.normalGameModel then
        self.normalGameModel:ReqUserPrepare()
    end
    -- 提示关闭后才通知刷新局数文本/播放对局开始或切换局数的音效，保证"先播对局开始提示，
    -- 再播切局数动效"的顺序；重连不会走这个界面，直接在别处按最新局数显示，不受影响。
    Event.Brocast(InternalEvt.memoryMahjongRoundReadyClosed, self.roundData)
    self.roundData = nil
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
