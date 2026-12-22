--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/7/30 14:57:32
    Comment: 匹配成功界面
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

local seat_type_to_panel_name = {
    [EMjSeatType.MST_OWNER] = EnumDefine.ShowRolePanel.MatchingResultLeft,
    [EMjSeatType.MST_LATTER] = EnumDefine.ShowRolePanel.MatchingResultBottom,
    [EMjSeatType.MST_OPPOSITE] = EnumDefine.ShowRolePanel.MatchingResultRight,
    [EMjSeatType.MST_FORMER] = EnumDefine.ShowRolePanel.MatchingResultTop
}

local seat_type_to_3panel_name = {
    [EMjSeatType.MST_OWNER] = EnumDefine.ShowRolePanel.MatchingResultLeft,
    [EMjSeatType.MST_LATTER] = EnumDefine.ShowRolePanel.MatchingResultBottom,
    [EMjSeatType.MST_OPPOSITE] = EnumDefine.ShowRolePanel.MatchingResultTop,
    [EMjSeatType.MST_FORMER] = EnumDefine.ShowRolePanel.MatchingResultTop
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(enter_room_data)
    --self.timerTable = TimerTable.new()
    if self.count_down_timer ~= nil then
        self.count_down_timer:Stop()
    end

    self.count_down_timer = Timer.New(self.OnCountDownTimer, 2.5, 1, false, self)
    self.count_down_timer:Start()
    local uiElemsBinder = self.uiElemsBinder
    self.look_chair_id = 1

    
    local is_guide =CommonHelper.IsInGuide()
    if is_guide then
        self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Guide):GetGuideUserId()
    else
        self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    end

    for _, player_data in ipairs(enter_room_data.players) do
        if self.my_user_id == player_data.user.user_id then
            self.look_chair_id = player_data.position_at + 1
            break
        end
    end
    local player_count = enter_room_data.options.player_count
    local seat_2_panel_name = seat_type_to_panel_name
    if player_count == 3 then
        seat_2_panel_name = seat_type_to_3panel_name
    end
    local idx_num = 1
    for _, player_data in ipairs(enter_room_data.players) do   
        local seatType = GameHelper.ChairIDToPosIdx(self.look_chair_id, player_data.position_at + 1, player_count)
        local idx = seatType
        if player_count == 3 then
            seatType = EMjSeatType.MST_OWNER
            idx = 1
            if player_data.position_at + 1 ~= self.look_chair_id then
                idx = idx_num + 1
                idx_num = idx_num + 1
                seatType = idx
            end
        end
        local panel_name = seat_2_panel_name[seatType]
        UIHelper.LoadRoleImg(player_data.user.role_id, player_data.user.skin_id,player_data.user.model, self.uiResLoaderCmptCache, uiElemsBinder.roleImgs[idx], panel_name)
        --uiElemsBinder.roleNames[idx].text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,player_data.user,player_data.identity)
        local playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,player_data.user,player_data.identity)
        UIHelper.SetCommNameTagShow(uiElemsBinder.roleNamesGo[idx],self.uiResLoaderCmptCache,playerName,player_data.user.user_tag,EnumDefine.NameTagLayoutType.Mid)
        uiElemsBinder.stageImgs[idx].sprite = self.uiResLoaderCmptCache:LoadRankedIcon(player_data.user.stage_level, player_count)
    end

    self.enter_room_data = enter_room_data
    SoundManager.Play(EnumDefine.SoundName.MatchSuccess,  SoundType.UIBg)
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
    if self.count_down_timer ~= nil then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnCountDownTimer()

    local enter_room_data = self.enter_room_data
    local options = enter_room_data.options
    local is_office_match = (options.game_play == EnumDefine.GamePlayType.Match and options.match_type == EnumDefine.MatchType.Full)
    local sound_type = nil
    local is_first_round = true  --是否是第一场
    local is_promotion = false    --是否晋级
    local is_final = false        --是否决赛
  
    if is_office_match then
        local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
        local over_data = matchModel:GetTempRoomOverData()
        if over_data and options.classify_id == over_data.officialID then
            local cur_stage = over_data.matchStage
            if over_data.status ~= EnumDefine.OfficialSign.Deal then
                cur_stage = cur_stage - 1
            end
            local cur_progress = cur_stage / over_data.stageNum
            local final_progress = 1 / over_data.stageNum * (over_data.stageNum - 1)

            if cur_progress >= final_progress then
                is_final = true
            elseif cur_progress > 0 then
                is_promotion = true
            end
        end

        if is_final then
            sound_type = EMjActionType.ActionOfficalFinal
        elseif is_promotion  then
            sound_type = nil
        elseif is_first_round then
            sound_type = EMjActionType.ActionOfficalEnter
        end
        SoundManager.PlayRandomOfficalInterestingSound(sound_type)
    end

    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    if CommonHelper.IsDisplayGrac() then
        uiElemsBinder.gracRoot:SetActive(false)
    else
        uiElemsBinder.gracRoot:SetActive(false)
    end
end


return M
