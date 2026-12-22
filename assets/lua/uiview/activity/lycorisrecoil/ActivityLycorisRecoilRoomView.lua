--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/4/29 13:00:13
    Comment: 房间主界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
local SpriteLoader = require "Modules/Resource/SpriteLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local pos_desc = {
    [1] ="Inning_pic_start_dong",
    [2] ="Inning_pic_start_dong",
    [3] ="Inning_pic_start_dong",
    [4] ="Inning_pic_start_dong",
    [5] ="Inning_pic_start_nan",
    [6] ="Inning_pic_start_nan",
    [7] ="Inning_pic_start_nan",
    [8] ="Inning_pic_start_nan",
    [9] ="Inning_pic_start_xi",
    [10] ="Inning_pic_start_xi",
    [11] ="Inning_pic_start_xi",
    [12] ="Inning_pic_start_xi",
    [13] ="Inning_pic_start_bei",
    [14] ="Inning_pic_start_bei",
    [15] ="Inning_pic_start_bei",
    [16] ="Inning_pic_start_bei",
}
--local Json = require "cjson";
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --加载桌子关效
    self.mjTable_light_id = GameModules.EffectMgr:PlayEffect(EResType.Effect, "e2d_mjtable_light", EffectType.UI_FISHCOMBAT)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.lycorisRecoilModel = GameModules.ModelMgr:GetModel(EModelType.LycorisRecoilModel)
    self.act_timer = nil
    self.pass_time = 0
    if CommonHelper.IsWatchingWindow() then
        self:SetUILayer(UILAYER.MIDLE)
    else
        self:SetUILayer(UIViewDef.Room.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
end

function M:OnInitChildView()
    local tmpParentTrans = self.uiElemsBinder.childViewRootTrans
    self:CreateChildView(
        tmpParentTrans,
        UISubViewDef.RoomPlayersInfo,
        self.uiElemsBinder.roomPlayersInfoViewGo
    )
end

--[[
]]
function M:OnShow(enter_room_data, is_replay)
    self.timerTable = TimerTable.new()
    self.is_replay = is_replay
    self.is_guide = CommonHelper.IsInGuide()

    self:ShowAllChildView(enter_room_data, is_replay)
    self:UpdateNetQuality()
    
    UIHelper.ShowView(UIViewDef.PlayerOper, is_replay, enter_room_data)
    local options = enter_room_data.options
    self.room_data = enter_room_data

    self.uiElemsBinder.settingBtn:SetActive(self.is_guide == false)
    self.uiElemsBinder.ruleBtn:SetActive(self.is_guide == false)
    self.uiElemsBinder.gmBtnGo.gameObject:SetActive(AppInfo.GM)
    self:UpdateLanguage()

    --韩语半grac
    if CommonHelper.IsDisplayGrac() and not enter_room_data.is_reconnect then
        self.uiElemsBinder.gracRoot:SetActive(false)
        local duration = 5
        if is_replay then
            duration = 3
        end
        self.timerTable:Append(function()
            self.uiElemsBinder.gracRoot:SetActive(false)
        end, duration, 1)
    else
        self.uiElemsBinder.gracRoot:SetActive(false)
    end

    --经过的时间
    self.pass_time = CommonHelper.GetCurrSrvTime() - enter_room_data.start_time 
    self:StartPassTimer()

    --是否是第一次进入
    if self.lycorisRecoilModel:GetIsFirstEnterRoom() then 
        UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilGameTip)
        self.lycorisRecoilModel:SetIsEnterRoomDone()
    end

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitBtn, self.OnClickExitBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.settingBtn, self.OnClickSetting)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)


    UITools.AddSelfClickHandle(self, uiElemsBinder.gmBtnGo, self.OnClickGM)
    Event.AddSelfListener(self, InternalEvt.UPDATE_NET_QUALITY, self.UpdateNetQuality)
    Event.AddSelfListener(self, InternalEvt.on_game_final_click_exit, self.OnGameFinalClickExit)
    Event.AddSelfListener(self, InternalEvt.on_game_start, self.OnGameStart)
    Event.AddSelfListener(self, InternalEvt.on_show_tips_game_end, self.OnShowTipsGameEnd)
    --接受好友邀请
    Event.AddSelfListener(self, InternalEvt.inviteAccept, self.OnInviteAccept)

    Event.AddSelfListener(self, InternalEvt.ON_CHANGE_TILE_WG, self.OnChangeTileWG)
    Event.AddSelfListener(self, InternalEvt.window_exit_room, self.OnClickExitBtn)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnCMDEnterRoom)

    Event.AddSelfListener(self, NetEvt.cmd_room_end, self.OnCMDRoomEnd)
end


--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.mjTable_light_id ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.mjTable_light_id)
        self.mjTable_light_id = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopActTimer()
    self:StopTipsEndTimer()
end

--界面销毁
function M:OnDestroy()

end

function M:StopActTimer()
    if self.act_timer then
        self.act_timer:Stop()
        self.act_timer = nil
    end
end

function M:StartPassTimer()
    self:StopActTimer()
    self.act_timer = self.timerTable:Append(function()
        self.pass_time = self.pass_time + 1
        self.uiElemsBinder.passTime.text = DateUtil.FormatTime2HMS(self.pass_time)
    end,1,-1)
end

function M:OnClickExitBtn()

    local tip = string.format("%s\n%s",i18NStr.act_lycoris_game_tip_006,i18NStr.act_lycoris_game_tip_007)
    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilConfirm,tip,function ()
        GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqExitRoom()
    end,function ()

    end,nil)
end

function M:OnInviteAccept(roomNum)
    local viewDef = UIViewDef.FriendRoomReady
    local viewParams = roomNum
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, viewDef, viewParams)
end

function M:OnChangeTileWG()
    local is_show_wg = GameParam.ShowMjTileWG
    for idx, card in ipairs(self.uiElemsBinder.baoList or {}) do
        local ele = CommonHelper.GetUIElemBinder(card)
        if ele and ele.cardWG and (ele.cardFlag.gameObject.activeSelf or ele.cardWG.sprite.name == "white") then
            ele.cardWG.gameObject:SetActive(is_show_wg)
        end
    end
end

function M:OnCMDEnterRoom( data )
    self.timerTable:Append(function()
        self:UpdateGrandPrixTurn();
    end, 0.1, 1)
end

function M:OnCMDRoomEnd()

    self.timerTable:Append(function()
        self:StopActTimer()
    end,1,1) 
end

function M:OnGameFinalClickExit(room_end_data)
    local roll_aim = nil
    local options = self.room_data.options
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, nil, nil , nil, function()
        if options.game_play == EnumDefine.GamePlayType.TwoPlay then
            local activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.LycorisRecoil)
            if activity_data then
                UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilMain,activity_data,true)
            end
        end
    end,roll_aim)
end

function M:OnClickSetting()
    if CommonHelper.IsInGuide() then
        return
    end
    UIHelper.ShowView(UIViewDef.GameSet)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilGameTip)
end

function M:UpdateNetQuality()
    local pingModel = GameModules.ModelMgr:GetModel(EModelType.Ping)
    local quality = pingModel:GetNetQuality()
    self.uiElemsBinder.netImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Room, "common_icon_signal_"..quality)
end

function M:OnGameStart(data)
    self.game_starat_data = data
    self:OnCMDEnterRoom();
end


function M:StopTipsEndTimer()
    if self.tips_end_timer ~= nil then
        self.tips_end_timer:Stop()
        self.tips_end_timer = nil
    end
end

function M:OnClickGM()
    UIHelper.ShowView(UIViewDef.GM)
end

function M:OnShowTipsGameEnd()
    self:StopTipsEndTimer()
    self.uiElemsBinder.tips_end_img.sprite = LocalizationUtil.GetLanSprite("gameroom_text_5min", EnumDefine.AtlasName.Room, self.uiResLoaderCmptCache)
    self.uiElemsBinder.tips_end_img:SetNativeSize()
    self.uiElemsBinder.tips_end_img.gameObject:SetActive(true)
    self.uiElemsBinder.tips_end_light.sprite = LocalizationUtil.GetLanSprite("gameroom_text_5min", EnumDefine.AtlasName.Room, self.uiResLoaderCmptCache)
    self.uiElemsBinder.tips_end_light:SetNativeSize()
    self.tips_end_timer = Timer.New(function()
        self.tips_end_timer = nil
        self.uiElemsBinder.tips_end_img.gameObject:SetActive(false)
    end, 3, 1, false)

    self.tips_end_timer:Start()
end

function M:UpdateGrandPrixTurn( ... )
    if self.room_data.options.match_type == EnumDefine.MatchType.GrandPrix then
        local gameTable = GameModules.ProceMgr:GetCurrProce():GetGame();
        if gameTable ~= nil then
            local player = gameTable:GetLookPlayer();
            if player ~= nil then
                local data = gameTable:GetPlayerDataByChairID(player.chair_id);
                if data ~= nil then
                    if data.official_match_stage == self.room_data.options.official_stage_num then
                        self.uiElemsBinder.gameNameTxt.text = i18NStr.GRAND_PRIX_SCHEDULE_STATE_3;
                    elseif data.official_match_stage == self.room_data.options.official_stage_num - 1 then
                        self.uiElemsBinder.gameNameTxt.text = i18NStr.GRAND_PRIX_SCHEDULE_STATE_2;
                    else
                        self.uiElemsBinder.gameNameTxt.text = string.format(i18NStr.GRAND_PRIX_SCHEDULE_STATE_1,data.official_match_stage);
                    end
                end
            end
        end
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    if not self.IsShow then
        return
    end
    local options = self.room_data.options
end

return M
