--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/8/23 16:09:28
    Comment: 房间内 观战主UI
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
--繼承ReplayView 基本控件都是一樣，只是佈局不同
local ReplayView = require "UIView/Replay/ReplayView"
local M = class(ReplayView)

function M:ctor()
end

function M:OnInit(viewGo)
    self.super.OnInit(self, viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(select_chair_id, record_idx, event_idx)
    --self.timerTable = TimerTable.new()
    self.limit_event_idx = event_idx
    self.limit_record_idx = record_idx
    self.super.OnShow(self)
    
end

function M:InitGameData()

    local cur_room_data = self.cur_room_data
    self.gameIdx = self.limit_record_idx
    self.gameCount = #cur_room_data.handRecord
    self.roundIdx = 1
    local replayModel = self.replayModel
    self.is_watching = true

    local game_list = cur_room_data.handRecord
    if self.limit_record_idx < self.gameCount then
        --限制当前能查看的记录
        self.gameCount = self.limit_record_idx
        game_list = {}
        for _, record_data in ipairs(cur_room_data.handRecord) do
            if _ <= self.limit_record_idx then
                table.insert(game_list, record_data)
            else
                break
            end
        end
    end
    self.gameListView:UpdateListData(game_list)
    --self:GoToRecordIdx()
    self.cur_event_pos = cur_room_data.handRecord[self.gameIdx].handEventRecord[self.limit_event_idx].eventPos

    local cur_round_data = self:GetCurRoundData(self.gameIdx, replayModel:GetLookChairID())
    self.cur_round_data = cur_round_data
    self.roundTotal = #cur_round_data.round_list
    self.roundListView:UpdateListData(cur_round_data.round_list)
    self.cur_round_list = cur_round_data.round_list
    for _, round_data in ipairs(self.cur_round_list) do
        if round_data.eventPos <= self.cur_event_pos then
            self.roundIdx = _
        else
            break
        end
    end
    --Event.Brocast(NetEvt.s2c_cmd_game_start, cur_round_data.game_start_data)
    log("game_start_data = %s", TableUtil.ToString(cur_round_data.game_start_data))
    --self.gameReplay:S2CGameStart(cur_round_data.game_start_data)
    --Event.Brocast(InternalEvt.replay_change_record_idx, self.record_idx, self.select_chair_id)
    -- if self.uiElemsBinder.contentRootTrans.rect.height <= 530 then
    --     self.uiElemsBinder.arrowDown:SetActive(false)
    -- else
    --     self.uiElemsBinder.arrowDown:SetActive(true)
    -- end
end

function M:IsGameDataPlaying(game_end_data, game_idx)
    if game_end_data == nil then
        return true
    end
    local total =  self.gameListView:GetDataCount()
    if total == game_idx then
        return true
    end
    return false
end

--订阅事件
function M:OnInitEvent()
    self.super.OnInitEvent(self)
    -- csharp.UIUtility.AddScrollValueChange(self.uiElemsBinder.gameScroll.gameObject, function()
    --     if self.uiElemsBinder.contentRootTrans.rect.height <= 530 then
    --         self.uiElemsBinder.arrowDown:SetActive(false)
    --     else
    --         self.uiElemsBinder.arrowDown:SetActive(self.uiElemsBinder.gameScroll.verticalNormalizedPosition > 0.001)
    --     end
    -- end)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
    self.super.OnUnInitEvent(self)
end

function M:OnClose()
    self.super.OnClose(self)
end

--界面销毁
function M:OnDestroy()
    self.super.OnDestroy(self)
end

return M
