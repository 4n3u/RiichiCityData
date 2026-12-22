--[[
    Copyright(c) HappyWoods
    Creator: tyler.zeng
    Date   : 2024/09/05 15: 42: 32
    Comment: 匹配成功界面
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local PlayerCmp  = require "UIView/Matching/PlayerCmp"
local AnimCmp    = require "UIView/Matching/AnimCmp"
local TimerTable = require "Common/TimerTable"
local KJGameConst = require "UIView/KJGame/KJGameConst"

local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.matchStatus:SetActive(false)
    self.settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.playerCmps = {} 
    for idx,go in pairs(uiElemsBinder.players or {}) do
        local playerCmp = PlayerCmp.new(go,self.uiResLoaderCmptCache,idx,self)
        self.playerCmps[idx] = playerCmp
        playerCmp:SetActive(false)
    end
    self.animCmp = AnimCmp.new(uiElemsBinder.animator,uiElemsBinder.vsAnimator,uiElemsBinder.vSRoot,self)
    self.count_down_timer = nil
    self.look_chair_id    = 1
    self.my_user_id       = nil
    self.enter_room_data  = nil
    self.timerTable = nil
    self.callback =  nil
    self.delay_time = 2.5
end

function M:OnShow(enter_room_data,time,callback)
    self.enter_room_data = enter_room_data
    self.delay_time = time or self.delay_time
    self.callback = callback
    local uiElemsBinder = self.uiElemsBinder
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function ()
        uiElemsBinder.root:SetActive(true)
        self.animCmp:Init()
        self:InitInfo()
    end,0,1)
end

function M:InitInfo()
    
    local uiElemsBinder = self.uiElemsBinder
    local enter_room_data = self.enter_room_data
    self:StopCountDownTimer()
    self.count_down_timer = Timer.New(self.OnCountDownTimer, self.delay_time, 1, false, self)
    self.count_down_timer:Start()    
    local is_guide = CommonHelper.IsInGuide()
    if is_guide then
        self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Guide):GetGuideUserId()
    else
        self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    end


    --确定视角
    for _, player_data in ipairs(enter_room_data.players) do
        if self.my_user_id == player_data.user.user_id then
            self.look_chair_id = player_data.position_at + 1
            break
        end
    end

    --刷新显示个数
    local player_count = enter_room_data.options.player_count

    --layout失效，动画如此，通关偏移居中！！
    if player_count == 3 then
        uiElemsBinder.playersRtf.transform.localPosition = Vector3.New(211,0,0)
    elseif player_count == 2 then
 
        uiElemsBinder.playersRtf.transform.localPosition = Vector3.New(430,0,0)
    end


    -- 刷新信息。逃杀 CPU 的显示名与牌桌使用相同的多语言映射。
    local isPurgatory = enter_room_data.options.game_play == EnumDefine.GamePlayType.Purgatory
    for idx,player_data in ipairs(enter_room_data.players or {} ) do
        local tempData = TableUtil.DeepCopy(player_data)
        --强制隐藏圣诞老人
        if tempData.user.user_tag and tempData.user.user_tag == 4 then
            tempData.user.user_tag = 0
        end
        local cmp = self.playerCmps[idx]
        -- 2人段位读4人
        local rankPlayerCnt = player_count == 2 and 4 or player_count
        -- 十七步不显示段位 休闲场改版，现在要显示了
        --[[if self.enter_room_data.options.game_mode == EnumDefine.GameModeType.Seventeen then
            tempData.user.stage_level = 0
        end]]
        local displayName
        if isPurgatory then
            local nameKey = KJGameConst.RobotNameKey[tempData.purgatory_robot_type]
            displayName = nameKey and i18NStr[nameKey]
        end
        cmp:SetDisplayData(tempData, rankPlayerCnt, displayName)
        cmp:SetMyFrameBg(self.my_user_id == tempData.user.user_id)
    end
    
    for idx = 1,player_count do
        local playerCmp = self.playerCmps[idx]
        playerCmp:SetActive(true)
    end

    self.animCmp:PlayEnterAnim()
    for k,cmp in pairs(self.playerCmps or {}) do
        cmp:PlayEnterAnim()
    end
end

--订阅事件
function M:OnInitEvent()

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
   self:StopCountDownTimer()
   if self.callback then
     self.callback()
   end
end

--界面销毁
function M:OnDestroy()
    self.animCmp:Destroy()
    for k,cmp in pairs(self.playerCmps or {}) do
        cmp:Destroy()
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:StopCountDownTimer()
    if self.count_down_timer ~= nil then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:OnCountDownTimer()

    local enter_room_data = self.enter_room_data
    local options = enter_room_data.options
    local is_office_match = (options.game_play == EnumDefine.GamePlayType.Match and options.match_type == EnumDefine.MatchType.Full)
    local sound_type = nil
    local is_first_round = true   --是否是第一场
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

end

return M
