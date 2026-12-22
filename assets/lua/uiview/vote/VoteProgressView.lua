--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/3/30 12:22:56
    Comment: 投票進度和結果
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
    local uiElemsBinder = self.uiElemsBinder
    self.player_binders = {}
    for _, playerGo in ipairs(uiElemsBinder.players) do
        local binder = CommonHelper.GetUIElemBinder(playerGo)
        self.player_binders[_] = binder
        binder.select:SetActive(false)
        binder.unSelect:SetActive(false)
    end
end

function M:OnShow(data)
    UIHelper.HideView(UIViewDef.Vote)
    UIHelper.HideView(UIViewDef.VoteConfirm)
    local uiElemsBinder = self.uiElemsBinder
    --self.timerTable = TimerTable.new()
    self.count_time = data.LeftTime
    if self.count_down_timer ~= nil then
        self.count_down_timer:Stop()
    end
    self.count_down_timer = Timer.New(self.OnCountDownTimer, 1, self.count_time, false, self)
    self.count_down_timer:Start()
    uiElemsBinder.countDown.text = self.count_time

    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local player_count = #game.room_data.players
    self.player_count = player_count
    if player_count == 3 then
        uiElemsBinder.players[4]:SetActive(false)
        local ele = CommonHelper.GetUIElemBinder(uiElemsBinder.players[3])
        ele.connect:SetActive(false)
    end

    if player_count == 2 then
        uiElemsBinder.players[4]:SetActive(false)
        local ele3 = CommonHelper.GetUIElemBinder(uiElemsBinder.players[3])
        ele3.connect:SetActive(false)
        uiElemsBinder.players[3]:SetActive(false)
        local ele2 = CommonHelper.GetUIElemBinder(uiElemsBinder.players[2])
        ele2.connect:SetActive(false)
    end
    self:UpdateStatus(data)
end

function M:OnRefresh(data)
    self.count_time = data.LeftTime
    self:UpdateStatus(data)
end

function M:UpdateStatus(data)
    self.vote_data = data
    local uiElemsBinder = self.uiElemsBinder
    self.is_result_end = false
    for i = 1,self.player_count do
        local state = data.VoteResults[i]
        if state == nil then
            self.player_binders[i].unSelect:SetActive(false)
            self.player_binders[i].select:SetActive(false)
        elseif state == 1 then
            self.player_binders[i].unSelect:SetActive(true)
        elseif state == 0 then
            self.player_binders[i].select:SetActive(true)
        end
    end

    if data.VoteStatus == 1 then
        --通过
        uiElemsBinder.countDown.gameObject:SetActive(false)
        uiElemsBinder.seconds.gameObject:SetActive(false)
        uiElemsBinder.tipsTxt.gameObject:SetActive(false)
        uiElemsBinder.resultRoot:SetActive(true)
        uiElemsBinder.resultTxt.text = ""
        self.is_result_end  = true
        Event.Brocast(InternalEvt.on_game_result_vote_show)
        --3S后结算弹窗
        if self.close_timer ~= nil then
            self.close_timer:Stop()
        end
        self.close_timer = Timer.New(self.OnCloseTimer, 3, 1, false, self)
        self.close_timer:Start()
    end

    if data.VoteStatus == 2 then
        --未通过
        uiElemsBinder.countDown.gameObject:SetActive(false)
        uiElemsBinder.seconds.gameObject:SetActive(false)
        uiElemsBinder.tipsTxt.gameObject:SetActive(false)
        uiElemsBinder.resultRoot:SetActive(true)
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        local player_data = game:GetPlayerData(data.DisagreeUser)
        local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,player_data.user)
        uiElemsBinder.resultTxt.text = string.format(i18NStr.VOTE_REFUSE_TIPS,show_nick_name)
        --3S后结算弹窗
        if self.close_timer ~= nil then
            self.close_timer:Stop()
        end
        self.close_timer = Timer.New(self.OnCloseTimer, 3, 1, false, self)
        self.close_timer:Start()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.confirmBtn, self.OnClickConfirm)
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.count_down_timer ~= nil then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
    if self.close_timer ~= nil then
        self.close_timer:Stop()
        self.close_timer = nil
    end
    if self.is_result_end then
        --显示流局
        UIHelper.ShowView(UIViewDef.GameResultVote)
    end
    self.vote_data = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnCountDownTimer()
    self.count_time = self.count_time - 1
    if self.count_time < 0 then
        self.count_time = 0
    end
    self.uiElemsBinder.countDown.text = self.count_time
end

function M:OnCloseTimer()
    self:Close()
end

function M:OnClickConfirm()
    self:Close()
end

function M:OnClickClose()
    --只是收起的操作
    --local uiElemsBinder = self.uiElemsBinder
    -- if self.vote_data.AgreeNum >= self.player_count or self.vote_data.DisagreeUser ~= 0 then
    -- end
    -- uiElemsBinder.mask:SetActive(false)
    -- uiElemsBinder.offset.localPosition = Vector3.New(100000, 0, 0)
    self:PutAway(true)
end

function M:PutAway(b)
    local uiElemsBinder = self.uiElemsBinder
    if b then
        uiElemsBinder.mask:SetActive(false)
        uiElemsBinder.offset.localPosition = Vector3.New(100000, 0, 0)
    else
        uiElemsBinder.mask:SetActive(true)
        uiElemsBinder.offset.localPosition = Vector3.New(0, 0, 0)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
