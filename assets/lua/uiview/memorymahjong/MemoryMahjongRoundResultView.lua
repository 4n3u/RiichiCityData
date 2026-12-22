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
---@class MemoryMahjongRoundResultViewBinder
---@field mask UnityEngine.GameObject
---@field sureBtn UnityEngine.GameObject
---@field rankItem1 UnityEngine.GameObject
---@field rankItem2 UnityEngine.GameObject
---@field roundText UnityEngine.UI.Text
---@field sureText UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type MemoryMahjongRoundResultViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type MemoryMahjongModel
    self.memoryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
    ---@type NormalGameModel
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.rankItemBinders = {
        CommonHelper.GetUIElemBinder(self.uiElemsBinder.rankItem1),
        CommonHelper.GetUIElemBinder(self.uiElemsBinder.rankItem2),
    }
end

function M:OnShow(data)
    SoundManager.Play("se_event_KD_mg_spark", SoundType.UI)
    self.data = data
    self.timerTable = TimerTable.new()
    self.countDown = 5
    self.uiElemsBinder.sureBtn:SetActive(true)
    self.uiElemsBinder.waitText.text = ""
    -- 打开后 1 秒内点击确认无效，避免玩家上一步的连点误触直接跳过结算。
    self.canClickSure = false
    self.timerTable:Append(function()
        self.canClickSure = true
    end, 1, 1)
    self.timerTable:Append(function()
        self:OnClickSure()
    end, 8, 1)
    self:Refresh()
    self.countDownTimer = self.timerTable:Append(self.OnCountDown, 1, self.countDown, self)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.sureBtn, self.OnClickReady)
    Event.AddSelfListener(self, NetEvt.cmd_memory_sub_round_start, self.OnSubRoundStart)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    Event.Brocast(InternalEvt.memoryMahjongRoundResultClosed)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnSubRoundStart()
    self:OnClickSure()
end

function M:Refresh()
    local roundIndex = self.data and (self.data.sub_round_index or self.data.round_index or 0) or 0
    self.uiElemsBinder.roundText.text = string.format(i18NStr.act_kakegurui_event_mg_game_result_title,string.format("%s/3", roundIndex + 1))
    self.uiElemsBinder.sureText.text = string.format("%s (%ss)", i18NStr.COMMON_NAME_OK, self.countDown)
    self:RefreshRankItems()
end

function M:RefreshRankItems()
    local rankList = self:BuildRankList()
    for idx, binder in ipairs(self.rankItemBinders or {}) do
        local rankData = rankList[idx]
        if rankData then
            self:RefreshRankItem(binder, rankData)
        end
    end
end

function M:BuildRankList()
    local list = {}
    for userId, totalScore in pairs(self.data and self.data.total_by_user or {}) do
        table.insert(list, {
            user_id = tonumber(userId) or userId,
            total_score = totalScore or 0,
        })
    end
    table.sort(list, function(a, b)
        if a.total_score ~= b.total_score then
            return a.total_score > b.total_score
        end
        return tostring(a.user_id) < tostring(b.user_id)
    end)
    return list
end

function M:RefreshRankItem(binder, rankData)
    local roomPlayer = self.memoryModel:GetEnterRoomPlayer(rankData.user_id)
    local user = roomPlayer and roomPlayer.user
    if user == nil then
        binder.roleName.text = tostring(rankData.user_id)
        binder.roleSorce.text = tostring(rankData.total_score)
        return
    end

    binder.roleHead.sprite = UIHelper.LoadHeadSimple(user.role_id, user.skin_id, user.model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(user.profile_frame_id, binder.roleAvatar)

    binder.roleName.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game, user, roomPlayer.identity)
    binder.roleSorce.text = tostring(rankData.total_score)
end

function M:OnCountDown()
    self.countDown = self.countDown - 1
    if self.countDown <= 0 then
        self:OnReady()
    else
        self:Refresh()
    end
end

function M:OnReady()
    -- 小局分数确认后通知服务端客户端已准备好进入下一小局或下一阶段。
    if self.normalGameModel then
        self.normalGameModel:ReqUserPrepare()
    end
end

function M:OnClickReady()
    if not self.canClickSure then
        return
    end
    if self.memoryModel:HasFinalResult() then
        -- 最后一小局：终局数据已经提前下发，服务端房间已结束不会再有反馈，
        -- 不用通知服务端、也不用等对方，直接关闭小局结算，关闭后由 Game 触发终局结算。
        self.uiElemsBinder.sureBtn:SetActive(false)
        self:OnClickSure()
        return
    end
    self:OnReady()
    self.uiElemsBinder.sureBtn:SetActive(false)
    self.uiElemsBinder.waitText.text = i18NStr.act_kakegurui_event_mg_game_result_wait
end

function M:OnClickSure()
    self.uiElemsBinder.animator:Play("MemoryMahjongRoundReadyPanel_Chu")
    self:DelayClose(0.3)
end

return M
