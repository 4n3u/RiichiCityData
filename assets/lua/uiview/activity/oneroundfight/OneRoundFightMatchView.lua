local UIViewBase = require "Modules/UIView/UIViewBase"
local PlayerCmp  = require "UIView/Matching/PlayerCmp"
local AnimCmp    = require "UIView/Matching/AnimCmp"
local TimerTable = require "Common/TimerTable"

local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.matchStatus:SetActive(true)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.statusBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.matchStatus)
    self.oneRoundFightModel = GameModules.ModelMgr:GetModel(EModelType.OneRoundFightModel)
    self.animCmp = AnimCmp.new(uiElemsBinder.animator,uiElemsBinder.vsAnimator,uiElemsBinder.vSRoot,self)
    self.playerCmps = {} 
    for idx,go in pairs(uiElemsBinder.players or {}) do
        local playerCmp = PlayerCmp.new(go,self.uiResLoaderCmptCache,idx,self)
        self.playerCmps[idx] = playerCmp
        playerCmp:SetActive(false)
    end
    self.settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
    self.timerTable = nil
end

--[[
    is_recv_enter_room是否在进入界面前一句收到进入房间消息
]]
function M:OnShow(office_match_info, is_from_first_match, is_recv_enter_room)

    if is_from_first_match == nil then
        is_from_first_match = true
    end
    if is_recv_enter_room == nil then
        is_recv_enter_room = false
    end
    self.office_match_info = office_match_info
    self.is_from_first_match = is_from_first_match
    self.is_recv_enter_room = is_recv_enter_room
    self.elapse_time = 0
    self.statusBinder.matchingTxt.text =  DateUtil.FormatTime2HMS(self.elapse_time)
    self.count_down_timer = Timer.New(self.OnCountDownTimer, 1, -1, true, self)
    self.count_down_timer:Start()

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
    --刷新显示个数
    local player_count = self.office_match_info.rule.playerCount
    if player_count == 3 then
        uiElemsBinder.playersRtf.transform.localPosition = Vector3.New(211,0,0)
    end
    for idx = 1,player_count do
        local cmp = self.playerCmps[idx]
        cmp:SetActive(true)
    end

    for idx = 2, self.office_match_info.rule.playerCount do
        self.playerCmps[idx]:SetEmpyDisplay(true)
    end
    local data = GameModules.ModelMgr:GetModel(EModelType.Broadcast):GetOfficeMatchingChangeData()
    if data ~= nil then
        self:UpdateMatchingData(data)
    else
        --模拟自己的
        local data = {}
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local my_user_id = playerModel:GetUserID()
        local user_data = playerModel:GetHomeUserBaseData(self.office_match_info.rule.playerCount)
        data.userList = {
            [1] = {
                userID = my_user_id,
                roleID = user_data.roleID,
                skinID = user_data.skinID,
                model = user_data.model,
                stageLevel = user_data.stageLevel,
                gameLevel = playerModel:GetLeisureRankType(EnumDefine.LeisureGameModeType.OneRoundFight),
                nickname = user_data.nickname,
                titleID = user_data.titleID,
                userTag = user_data.userTag,
                gameplay = EnumDefine.LeisureGameModeType.OneRoundFight,
            },
        }
        data.userList[1].skinID = CommonHelper.TrySetSubWaySkinId(data.userList[1].userID,data.userList[1].skinID)
        self:UpdateMatchingData(data)
    end

    self.is_change_to_game = false
    self.is_play_cloase = false
    if self.is_recv_enter_room then
        --等0.5s UI动画播放完成
        if self.wait_start_anim_timer ~= nil then
            self.wait_start_anim_timer:Stop()
            self.wait_start_anim_timer = nil
        end
        self.animCmp:PlayEnterAnim()
        for k,cmp in pairs(self.playerCmps or {}) do
            cmp:PlayEnterAnim()
        end
        self.wait_start_anim_timer = Timer.New(function()
            self:OnS2CCMDEnterRoom()
        end, 2.5, 1, true)
        self.wait_start_anim_timer:Start()
    else
        --播放动画
        self.animCmp:PlayWaitAnim()
        for k,cmp in pairs(self.playerCmps or {}) do
            cmp:PlayWaitAnim()
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local statusBinder = self.statusBinder
    UITools.AddSelfClickHandle(self, statusBinder.closeBtn, self.OnCloseSelf)
    Event.AddSelfListener(self, NetEvt.cmd_one_game_matching_change, self.OnCMDOfficialMatchingChange)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnS2CCMDEnterRoom)
    Event.AddSelfListener(self, NetEvt.oneGameCancel, self.OnOneGameCancel)
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.wait_start_anim_timer ~= nil then
        self.wait_start_anim_timer:Stop()
        self.wait_start_anim_timer = nil
    end
    if self.count_down_timer ~= nil then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
    GameModules.ModelMgr:GetModel(EModelType.Broadcast):ClearOfficeMatchingChangeData()
    if self.is_official_match_cancle then
        self.is_official_match_cancle = nil
    else
        if not self.is_change_to_game  and GameModules.ProceMgr.readyProce ~= EProceStateType.Login then
            self.is_change_to_game = true
            GameModules.ProceMgr:ChangeProce(EProceStateType.NormalRoom)
        end
    end
    self.is_play_cloase = false
end

--界面销毁
function M:OnDestroy()
    self.animCmp:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnCloseSelf()
    local data = GameModules.ModelMgr:GetModel(EModelType.Broadcast):GetOfficeMatchingChangeData()
    self.oneRoundFightModel:oneGameCancel(data.matchID,data.configID)
end

function M:OnCountDownTimer()
    self.elapse_time = self.elapse_time + 1
    self.statusBinder.matchingTxt.text =  DateUtil.FormatTime2HMS(self.elapse_time)
end

function M:UpdateMatchingData(data)
    local uiElemsBinder = self.uiElemsBinder
    local player_count = self.office_match_info.rule.playerCount
    local userList = data.userList
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    local other_idx = 1
    if userList ~= nil then
        for _, player_data in ipairs(userList) do
            local idx = 1
            if player_data.userID ~= my_user_id then
                other_idx = other_idx + 1
                idx = other_idx
            end
            local player_cmp = self.playerCmps[idx]
            player_cmp:SetEmpyDisplay(false)
            player_cmp:SetMyFrameBg(my_user_id == player_data.userID)
            player_cmp:SetRolePoster(player_data.userID,player_data.roleID,player_data.skinID,player_data.model)
            local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,player_data)
            player_cmp:SetNickName(show_nick_name,player_data.userTag)
            local isLeisure = CommonHelper.IsLeisureGamePlay(player_data.gameplay)
            local level = isLeisure and player_data.gameLevel or player_data.stageLevel
            player_cmp:SetRank(level,player_count,nil,player_data.gameplay)
            player_cmp:SetSkinLevel(player_data.skinID)
            player_cmp:SetCaptain(player_data.isMedal)
            player_cmp:SetTitle(player_data.titleID)
        end

        for i = other_idx + 1, player_count do
            local player_cmp = self.playerCmps[i]
            player_cmp:SetEmpyDisplay(true)
        end

        if #userList > 1 or not self.is_from_first_match then
            self.statusBinder.closeBtn:SetActive(false)
        else
            self.statusBinder.closeBtn:SetActive(true)
        end

        if #userList >= player_count then
            --匹配满了
            if self.count_down_timer ~= nil then
                self.count_down_timer:Stop()
                self.count_down_timer = nil
            end
            self.statusBinder.matchingTimeTxt.text = i18NStr.TOURNAMENT_OFFICE_MATCH_SUCCESS
        end
    else
        self.statusBinder.closeBtn:SetActive(self.is_from_first_match)
    end
end

function M:CloseWithAnim()
    local player_count = self.office_match_info.rule.playerCount
    if not self.is_play_cloase then
        self.is_play_cloase = true
        for k,cmp in pairs(self.playerCmps or {} ) do
            cmp:PlayExitAnim()
        end
        self.animCmp:PlayExitAnim()
        self:DelayClose(1)
    end
end

function M:OnCMDOfficialMatchingChange(data)
    self:UpdateMatchingData(data)
end

function M:OnS2CCMDEnterRoom()
    self:CloseWithAnim()
end

function M:OnOneGameCancel(data, req_data)
    self.is_official_match_cancle = true
    self:Close()
end

function M:OnLoginBack()
    self.is_official_match_cancle = true
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    local statusBinder = self.statusBinder
    statusBinder.matchingTimeTxt.text = i18NStr.TOURNAMENT_OFFICE_MATCHING_NAME
end

return M
