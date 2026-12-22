--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/6/11 16:21:03
    Comment: 游戏流局界面
]]
local TimerTable    = require "Common/TimerTable"
local BleedTingCard = require "UIView/Room/Result/BleedTingCard"
local UIViewBase    = require "Modules/UIView/UIViewBase"
local M             = class(UIViewBase)

local end_type_to_sprite_name = {
    [EMjGameEndType.PurgatoryHuEnd] = "gameroom_text_huangpailiuju",
    [EMjGameEndType.PurgatoryAllKnock] = "gameroom_text_huangpailiuju",
    [EMjGameEndType.HuanPai] = "gameroom_text_huangpailiuju",
    [EMjGameEndType.JiuZhongJiuPai] = "gameroom_text_jiuzhongjiupai",
    [EMjGameEndType.SanJiaHuLe] = "gameroom_text_sanjiahele",
    [EMjGameEndType.SiFengLianDa] = "gameroom_text_sifenglianda",
    [EMjGameEndType.SiGangSanLe] = "gameroom_text_sigangsanle",
    [EMjGameEndType.SiJiaLiZhi] = "gameroom_text_sijializhi",
    [EMjGameEndType.SanFengLianDa] = "gameroom_text_sanfenglianda",
    [EMjGameEndType.SanJiaLiZhi] = "gameroom_text_sanjializhi",
    [EMjGameEndType.HuangCheat] = "gameroom_text_huangpailiuju",
    [EMjGameEndType.AK2PNoTing] = "gameroom_text_weitingliuju",
    [EMjGameEndType.BleedSomeBobyAndLiuJu] = "gameroom_text_huangpailiuju",
    [EMjGameEndType.BleedAllKonck] = "gameroom_text_huangpailiuju"
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.animator:Update(0)
    self.idx_to_player_info = {}
    self.game_end_data = nil
    if CommonHelper.IsWatchingWindow() then
        self:SetUILayer(UILAYER.MIDLE)
    else
        self:SetUILayer(UIViewDef.GameResultLiuJu.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
    ---@type NormalGameModel
    self.gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
end

-- 荒牌时按完整 win_info 展示听牌列表。
---@param game_end_data CMDGameEnd
---@param room_data table
function M:OnShow(game_end_data, room_data)
    self.curGamePlay = room_data.options.game_play
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    self.is_replay = game.game_type == EGameType.Replay
    self.is_watching = GameModules.ModelMgr:GetModel(EModelType.Replay):GetIsWatching()
    self.game_end_data = game_end_data
    self.card_bg_id = self.gameModel:GetMyShowIdByItemTypeData(room_data,EnumDefine.ItemType.CardBack)
    self.card_face_id = self.gameModel:GetMyShowIdByItemTypeData(room_data,EnumDefine.ItemType.CardFace)
    --self.timerTable = TimerTable.new()
    if self.is_replay and not self.is_watching then

        self.uiElemsBinder.countDownTxt.text = string.format("%s", i18NStr.COMMON_NAME_OK)
    else
        if room_data.options.game_play == EnumDefine.GamePlayType.BleedMahjong then
            self.count_down = 3
        else
            self.count_down = 7
        end

        self.timerTable:Append(self.OnCountDownTimer, 1, self.count_down, self)
        self:OnCountDownTimer()
    end

    local is_look_player_ting = false
    local uiElemsBinder = self.uiElemsBinder

    if room_data.options.game_play == EnumDefine.GamePlayType.BleedMahjong then
        if game_end_data.bleeding_show_huang_card then
            SoundManager.Play(EnumDefine.SoundName.LiuJu, SoundType.UIBg)
            uiElemsBinder.title:SetActive(true)
            uiElemsBinder.resultImg.sprite = LocalizationUtil.GetLanSprite(end_type_to_sprite_name[game_end_data.end_type], EnumDefine.AtlasName.RoomResultLiuJu, self.uiResLoaderCmptCache)
            uiElemsBinder.resultImg:SetNativeSize()
        else
            uiElemsBinder.title:SetActive(false)
        end
    else
        SoundManager.Play(EnumDefine.SoundName.LiuJu, SoundType.UIBg)
        uiElemsBinder.title:SetActive(true)
        uiElemsBinder.resultImg.sprite = LocalizationUtil.GetLanSprite(end_type_to_sprite_name[game_end_data.end_type], EnumDefine.AtlasName.RoomResultLiuJu, self.uiResLoaderCmptCache)
        uiElemsBinder.resultImg:SetNativeSize()
    end


    local look_player_data
    for _, player in ipairs(room_data.players) do
        if player.position_at + 1 == game_end_data.look_chair_id then
            look_player_data = player
            break
        end
    end

    --座位对应角色信息
    for _, player_data in ipairs(room_data.players) do
        local idx = GameHelper.ChairIDToPosIdx(game_end_data.look_chair_id, player_data.position_at + 1,room_data.options.player_count)
        self.idx_to_player_info[idx] = player_data
    end


    for seat, playerNode in ipairs(uiElemsBinder.playerNodes) do
        local cur_ting_list

        for _, win in pairs(game_end_data.win_info) do
            local player = GameHelper.GetPlayerData(room_data.players, win.user_id)
            --local curSeat = GameHelper.ChairIDToSeatType(game_end_data.look_chair_id, player.position_at + 1, room_data.options.player_count)
            local curSeat = GameHelper.ChairIDToPosIdx(game_end_data.look_chair_id, player.position_at + 1, room_data.options.player_count)
            if curSeat == seat then
                cur_ting_list = win.ting_card_list
                if cur_ting_list ~= nil and game_end_data.look_chair_id == (player.position_at + 1) then
                    is_look_player_ting = true
                end
                break
            end
        end

        if cur_ting_list == nil then
            --清一色试炼有错听
            local is_cuo_ting = self:GetIsCuoTing(seat)
            if is_cuo_ting then
                playerNode:SetActive(true)
                local elemsBinder = CommonHelper.GetUIElemBinder(playerNode)
                elemsBinder.tingTxt:SetActive(false)
                elemsBinder.tingSmallBg.gameObject:SetActive(false)
                elemsBinder.tingBg.gameObject:SetActive(false)
                elemsBinder.cuoTing.gameObject:SetActive(true)
            else
                playerNode:SetActive(false)
            end
        else
            local elemsBinder = CommonHelper.GetUIElemBinder(playerNode)
            if room_data.options.game_play == EnumDefine.GamePlayType.BleedMahjong or room_data.options.game_mode == EnumDefine.GameModeType.Hidden  then
                local tingCard = BleedTingCard.new(elemsBinder.bleedTingNode,self.uiResLoaderCmptCache,self,self.card_bg_id,self.card_face_id)
                tingCard:SetActive(true)
                tingCard:SetTingList(cur_ting_list)
            else
                --5个以内用大的布局，大于5个用小的布局。
                --小的小与等于7个用一行显示，8个用2行显示每行4个，9个用2行上面5个下面4个，以此类推。
                elemsBinder.tingTxt:SetActive(true)
                elemsBinder.cuoTing.gameObject:SetActive(false)
                local ting_count = #cur_ting_list
                local rootTrans = elemsBinder.tingBg
                local cardTemplate = elemsBinder.card
                
                if ting_count > 5 then
                    elemsBinder.tingSmallBg.gameObject:SetActive(true)
                    elemsBinder.tingBg.gameObject:SetActive(false)

                    rootTrans = elemsBinder.tingSmallBg
                    cardTemplate = elemsBinder.smallCard
                    if ting_count <= 7 then
                        elemsBinder.smallLayout.constraintCount = 7
                    else
                        local constraintCount = math.floor(ting_count / 2)
                        if ting_count % 2 ~= 0 then
                            constraintCount = constraintCount + 1
                        end
                        elemsBinder.smallLayout.constraintCount = constraintCount
                    end
                else
                    elemsBinder.tingSmallBg.gameObject:SetActive(false)
                    elemsBinder.tingBg.gameObject:SetActive(true)
                end
                
                for _, card in ipairs(cur_ting_list) do
                    local cardGo = UIHelper.GetChildObj(rootTrans, cardTemplate, _)
                    UIHelper.ShowCardFlag(cardGo, card, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
                end
                UIHelper.HideLeftObj(rootTrans, #cur_ting_list)
            end
        end
    end
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type NormalGameModel
    local NormalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local role_id,skin_id,model = NormalGameModel:GetCurPlayerInfo(playerModel:GetUserID())
    if role_id == nil then
        skin_id = playerModel:GetUseSkinID()
        role_id = playerModel:GetCurRoleID()
        model = playerModel:GetUseModel()
    end

    if look_player_data ~= nil then
        role_id = look_player_data.user.role_id
        skin_id = look_player_data.user.skin_id
        model = look_player_data.user.model
    end
    if game_end_data.end_type == EMjGameEndType.JiuZhongJiuPai then
        local lastEndPlayer = game.gameTable.lastEndPlayer
        if lastEndPlayer ~= nil then
            local chair_id = lastEndPlayer:GetChairID()
            for _, player in pairs(room_data.players) do
                if player.position_at + 1 == chair_id then
                    role_id = player.user.role_id
                    skin_id = player.user.skin_id
                    model = player.user.model
                    break
                end
            end
        end
    elseif game_end_data.end_type == EMjGameEndType.AK2PNoTing then
        uiElemsBinder.tingNode:SetActive(false)
    end
    

    local bg_effect_play_time = 0.5

    self.timerTable:Append(function()
        SoundManager.PlayLiuJu(role_id,skin_id,model, game_end_data.end_type, is_look_player_ting)
    end,bg_effect_play_time,1)

end

function M:GetIsCuoTing(idx)
  
    local p_data = self.idx_to_player_info[idx]
    if p_data then
        local check_user_id = p_data.user.user_id
        for k,v in pairs(self.game_end_data.cheat_info_list or {}) do
            if v.user_id == check_user_id then
                return v.type == EMjGameCheatType.NoTing  
            end
        end
    end
    return false
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.okBtn, self.OnClickOkBtn)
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
    if self.curGamePlay == EnumDefine.GamePlayType.Purgatory then
        Event.Brocast(InternalEvt.on_purgatory_draw_result_close, self.game_end_data.end_type)
    else
        Event.Brocast(InternalEvt.on_game_result_liuju_close,self.game_end_data.end_type)
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnCountDownTimer()
    self.count_down = self.count_down - 1
    if self.count_down <= 0 then
        if not (self.is_replay and not self.is_watching) then
            self:Close()
        end
    else
        self.uiElemsBinder.countDownTxt.text = string.format("%s  <color=#ffffff>(%s)</color>", i18NStr.COMMON_NAME_OK, self.count_down)
    end
end

function M:OnClickOkBtn()
    self:Close()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
