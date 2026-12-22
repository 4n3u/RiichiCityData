--[[
    触发自动播放音效组件
    1、当4001-4004和2001同时触发时，4001-4004不允许加入队列播放，2001允许，加入后没有其他语音，则随机播放2001_1/2001_2
    2、当队列中存在语音时，只有2001可以加入队列，加入后固定播放2001_1
    3、场上有其他玩家立直时，自己立直只会播放2001_1
    4、当队列中存在4005时，所有语音都不允许加入队列播放
]]
local M = class()
local TimerTable = require "Common/TimerTable"
local TingType = {
    SanBeiMan = 7,
    BeiMan    = 8,
}

function M:Init(owner)
    self.componentOwner = owner
    self.timerTable = TimerTable.new()
    self.delay_play_list = {}
    self.delay_timers = {}
    self.last_play_clips = {}
    LuaUtil.UpdateRandomSeed()
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.show_all_last, self.OnShowAllLast)
    Event.AddSelfListener(self, InternalEvt.on_game_start, self.OnGameStart)
    Event.AddSelfListener(self, InternalEvt.show_action_draw_card, self.OnShowActionDrawCard)
    Event.AddSelfListener(self, InternalEvt.show_action_outcard, self.OnShowActionOutCard)
    Event.AddSelfListener(self, InternalEvt.on_out_card, self.OnOutCard)
    Event.AddSelfListener(self, InternalEvt.action_lizhi_brc, self.OnLiZhiBrc)
    Event.AddSelfListener(self, InternalEvt.disable_auto_sound, self.OnDisableAutoSound)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
    self:ReleaseDelayList()
    self.componentOwner = nil
end

function M:ReleaseDelayList()
    self.delay_play_list = {}
    for k,v in pairs(self.delay_timers or {}) do
        v:Stop()
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.delay_timers = {}
end

function M:IsOhterLiZhi(my_chair_id)
    local gameTable = self.componentOwner.gameTable
    local is_other_lizhi = false
    for _, p in ipairs(gameTable.playerChairList) do
        if _ ~= my_chair_id then
            if p:GetIsLiZhi() then
                is_other_lizhi = true
                break
            end
        end
    end
    return is_other_lizhi
end

function M:IsShunFlag(flag, check_flag)
    if check_flag == flag + 1 or check_flag == flag - 1 then
        return true
    else
        return false
    end
end

--[[
    进入ALL LAST时，播放all last特效时触发，一次游戏最多只会出现一次，每个玩家听到的都是自己人物对应的音效
]]
function M:OnShowAllLast()
    -- local role_id = GameModules.ModelMgr:GetModel(EModelType.Player):GetCurRoleID()
    -- if role_id == 0 then
    --     role_id = 10001
    -- end
    local gameTable = self.componentOwner.gameTable
    local look_chair_id = gameTable:GetLookChairID()
    local look_player_data = self.componentOwner:GetPlayerDataByChairID(look_chair_id)
    local role_id = look_player_data.user.role_id
    local skin_id = look_player_data.user.skin_id
    local model = look_player_data.user.model
    local voiceModel = look_player_data.user.voice_model
    self:TryPlayRoleSoundOrWaitPlay(look_chair_id,role_id,skin_id,model, 4010, SoundType.RoleAuto,nil,voiceModel)
    --终局第一位时
    --self.componentOwner.startData
    --startData.user_info_list
    -- local gameTable = self.componentOwner.gameTable
    -- local look_chair_id = gameTable:GetLookChairID()
    -- local chair_id_to_scores = gameTable.chair_id_to_scores
    -- local base_score = chair_id_to_scores[look_chair_id]
    -- local is_first = true
    -- for _, score in ipairs(chair_id_to_scores) do
    --     if _ ~= look_chair_id then
    --         if score >= base_score then
    --             is_first = false
    --             break
    --         end
    --     end
    -- end
    -- if is_first then
    --     SoundManager.PlayWithRole(role_id, 4010, SoundType.RoleAuto)
    -- end
end

function M:OnGameStart()
    self.keep_up_lizhi = {}
    self.lizhi_new_card = {}
    --连续出相同的牌
    self.continue_out_cards = {
        [1] = {},
        [2] = {},
        [3] = {},
        [4] = {}
    }
    --连续出字牌
    self.continue_zi_pai = {}
    --拆牌
    self.break_card = {}
    --役满
    self.yi_man_tips = {}

    self.chair_out_cards = {
        [1] = {},
        [2] = {},
        [3] = {},
        [4] = {}
    }
    --倍满提示
    self.bei_man_tips = {}

    --连续出相同牌的数量
    self.continue_out_card_num = 0
    self.continue_zi_pai_num = 0
    self.last_out_flag = nil
    self.is_disable_sound = false
    self.is_li_zhi_tag = false
    self.delay_play_list = {}
    for k,v in pairs(self.delay_timers or {}) do
        v:Stop()
    end
    self.delay_timers = {}
end

function M:OnShowActionDrawCard(player, card, is_gang_incard)

end

function M:OnShowActionOutCard(player, card, data, is_li_zhi_tag)
    
    local gameTable = self.componentOwner.gameTable
    local look_chair_id = gameTable:GetLookChairID()
    local my_chair_id = player:GetChairID()
    local my_player_data = self.componentOwner:GetPlayerDataByChairID(my_chair_id)
    local role_id = my_player_data.user.role_id
    local skin_id = my_player_data.user.skin_id
    local model = my_player_data.user.model
    local voiceModel = my_player_data.user.voice_model
    local real_flag = card:GetRealFlag()
    local out_cards = self.chair_out_cards[my_chair_id]
    table.insert(out_cards, real_flag)

    if data.is_li_zhi then
        --如果是立直的话，后面的都不需要继续触发了
        return
    end

    --连续切了6张字牌触发
    if real_flag >= 0x31 then
        local out_cards_len = #out_cards
        if out_cards_len >= 6 then
            local is_all_zi = true
            for i = 1, 6 do
                if out_cards[out_cards_len - i + 1] < 0x31 then
                    is_all_zi = false
                    break
                end
            end
            if is_all_zi then
                if not self.is_disable_sound then
                    --随机概率为5%
                    if self:GetRandomPercent(20) then
                        self:TryPlayRoleSoundOrWaitPlay(my_chair_id,role_id,skin_id,model, 4002, SoundType.RoleAuto,nil,voiceModel)
                    end
                end
            end
        end
    end
    
    --去掉这个逻辑
    -- --接着打的3张牌都是这个牌加1或者减1的牌
    -- if real_flag < 0x31 and math.random(1, 100) >= 50 then
    --     --检测最后三张牌
    --     local out_cards_len = #out_cards
    --     if out_cards_len >= 3 then
    --         local first_flag = out_cards[out_cards_len - 2]
    --         local scend_flag = out_cards[out_cards_len - 1]
    --         local third_flag = out_cards[out_cards_len]
    --         if self:IsShunFlag(first_flag, scend_flag) and self:IsShunFlag(first_flag, third_flag) then
    --             if not self.is_disable_sound then
    --                 SoundManager.PlayWithRole(role_id, 4008, SoundType.RoleAuto)
    --             end
    --         end
    --     end
    -- end

    --连续打出3张相同牌触发
    local continue_out_card = self.continue_out_cards[my_chair_id]
    if not continue_out_card[real_flag] then
        local out_cards_len = #out_cards
        if out_cards_len >= 3 then
            local is_all_same = true
            for i = 1, 3 do
                if real_flag ~= out_cards[out_cards_len - i + 1] then
                    is_all_same = false
                    break
                end
            end
            if is_all_same then
                continue_out_card[real_flag] = true
                if not self.is_disable_sound then
                    self:TryPlayRoleSoundOrWaitPlay(my_chair_id,role_id,skin_id,model, 4001, SoundType.RoleAuto,nil,voiceModel)
                end
            end
        end
    end

    --别人立直后，打出生张牌触发播放
    --只触发一次
    if not self.lizhi_new_card[my_chair_id] then
        --判断是否是生张
        if gameTable:IsNewCard(card) and self:IsOhterLiZhi(my_chair_id) then
            self.lizhi_new_card[my_chair_id] = true
            if not self.is_disable_sound then
                --概率10%
                if self:GetRandomPercent(10) then
                    self:TryPlayRoleSoundOrWaitPlay(my_chair_id,role_id,skin_id,model, 4004, SoundType.RoleAuto,nil,voiceModel)
                end
            end
        end
    end

    --打出宝牌触发
    if gameTable:IsBaoPai(card:GetFlag()) and not is_li_zhi_tag then
        if not self.is_disable_sound and math.random(1, 100) >= 50 then
            --概率10%
            if self:GetRandomPercent(40) then
                self:TryPlayRoleSoundOrWaitPlay(my_chair_id,role_id,skin_id,model, 4003, SoundType.RoleAuto,nil,voiceModel)
            end
        end
    end

    self.is_li_zhi_tag = is_li_zhi_tag
    self.last_out_flag = real_flag
end


function M:OnOutCard(cur_chair_id,card,action_data,out_card,_)

    if self.is_li_zhi_tag then
        self.is_li_zhi_tag = false
        return 
    end

    local gameTable = self.componentOwner.gameTable
    local look_chair_id = gameTable:GetLookChairID()
    local player = gameTable:GetPlayer(cur_chair_id)
    local my_chair_id = player:GetChairID()
    local my_player_data = self.componentOwner:GetPlayerDataByChairID(my_chair_id)
    local role_id = my_player_data.user.role_id
    local skin_id = my_player_data.user.skin_id
    local model = my_player_data.user.model
    local voiceModel = my_player_data.user.voice_model

    if my_chair_id == look_chair_id then

        local check_beiman = true
        --役满听牌触发播放
        if self.yi_man_tips[my_chair_id] then
            --换听后重播
            if not player:GetTingList() then
                self.yi_man_tips[my_chair_id] = false
            end
        else
            local ting_list = player:GetTingList()
            if ting_list ~= nil then
                for _, info in ipairs(ting_list) do
                    if info.is_yi_man then
                        self.yi_man_tips[my_chair_id] = true
                        if not self.is_disable_sound then
                            check_beiman = false
                            self:TryPlayRoleSoundOrWaitPlay(my_chair_id,role_id,skin_id,model, 4007, SoundType.RoleAuto,nil,voiceModel)
                            break
                        end
                    end
                end
            end
        end

         --倍满/三倍满听牌触发播放
        if check_beiman then
            if self.bei_man_tips[my_chair_id] then
                if not player:GetTingList() then
                    self.bei_man_tips[my_chair_id] = false
                end
            else
                local ting_list = player:GetTingList()
                if ting_list ~= nil then
                    for _, info in ipairs(ting_list) do
                        if info.ting_type == TingType.BeiMan or info.ting_type == TingType.SanBeiMan then
                            self.bei_man_tips[my_chair_id] = true
                            if not self.is_disable_sound then
                                self:TryPlayRoleSoundOrWaitPlay(my_chair_id,role_id,skin_id,model, 4006, SoundType.RoleAuto,nil,voiceModel)
                                break
                            end
                        end
                    end
                end
            end
        end
    end
end

function M:OnLiZhiBrc(data, player)
    --local role_id = GameModules.ModelMgr:GetModel(EModelType.Player):GetCurRoleID()
    local gameTable = self.componentOwner.gameTable
    --别人立直后，进行追立触发播放
    local look_chair_id = gameTable:GetLookChairID()
    local my_chair_id = player:GetChairID()
    if player:GetChairID() ~= look_chair_id then
        return
    end
    local my_player_data = self.componentOwner:GetPlayerDataByChairID(my_chair_id)
    local role_id = my_player_data.user.role_id
    local skin_id = my_player_data.user.skin_id
    local model = my_player_data.user.model
    local voiceModel = my_player_data.user.voice_model
    --只播放一次
    if self.keep_up_lizhi[my_chair_id] then
        return
    end

    local is_other_lizhi = self:IsOhterLiZhi(my_chair_id)
    if is_other_lizhi then
        self.keep_up_lizhi[my_chair_id] = true
        if not self.is_disable_sound then
            self:TryPlayRoleSoundOrWaitPlay(my_chair_id,role_id,skin_id,model, 4005, SoundType.RoleAuto,nil,voiceModel)
        end
    end
end


function M:TryPlaySound(my_chair_id)
    if self.delay_play_list[my_chair_id] == nil then
        return
    end
    local cur_item = self.delay_play_list[my_chair_id][1]
    if cur_item == nil then
        self:StopDelayTimer(my_chair_id)
        return
    end
    table.remove(self.delay_play_list[my_chair_id],1)
    local time = 0
    if cur_item.act then
        local act = cur_item.act
        local _,audioClip = SoundManager.PlayRoleAct(act.role_id,act.skin_id, act.model,act.action, act.data,act.is_big_hu,act.voiceModel,act.forced_lizhi_style_1,act.special_effect_id)
        self.last_play_clips[my_chair_id] = {length = audioClip.length,time = UnityEngine.Time.time}
        time = audioClip.length

    else
        local _,audioClip = SoundManager.PlayWithRole(cur_item.role_id,cur_item.skin_id,cur_item.model, cur_item.sound_name, cur_item.sound_type,cur_item._,cur_item.voiceModel)
        self.last_play_clips[my_chair_id] = {length = audioClip.length,time = UnityEngine.Time.time}
        time = audioClip.length
    end
    if time > 0 then
        self.delay_timers[my_chair_id] = self.timerTable:Append(function ()
            self:TryPlaySound(my_chair_id)
        end,time,1)
    end
end

--很邪门的办法
function M:TryPlayRoleSoundOrWaitPlay(my_chair_id,role_id,skin_id,model,sound_name,sound_type,_,voiceModel)

    --队列是否存在4005,存在就不要再加入了
    if self.delay_play_list then
        for k,v in pairs(self.delay_play_list[my_chair_id] or {}) do
            if v.sound_name == 4005 then
                return
            end
        end 
    end


    log("the sound_name is %s",sound_name)
    local item = {my_chair_id = my_chair_id,role_id = role_id,skin_id = skin_id,model = model,sound_name = sound_name,sound_type = sound_type,_ = _,voiceModel = voiceModel}
    if self.delay_play_list[my_chair_id] == nil then
        self.delay_play_list[my_chair_id] = {}
    end
    table.insert(self.delay_play_list[my_chair_id],item)
    local has_playing = self:CheckHasPlayingAudio(my_chair_id)
    if not has_playing then
        self:TryPlaySound(my_chair_id)
    end
end

function M:StopDelayTimer(key)
    if self.delay_timers[key] then
        self.delay_timers[key]:Stop()
        self.delay_timers[key] = nil
    end
end

function M:OnDisableAutoSound(is_disable)
    self.is_disable_sound = is_disable
end

function M:GetSuchDelayPlaySoundByChairId(id,sound)
    if self.delay_play_list and  self.delay_play_list[id] then
        for k,v in pairs(self.delay_play_list[id]) do
            if v.sound_name == sound then
                return true
            end
        end
    end
    return false
end

function M:PushDelayPlayItem(chair_id,item)
    if self.delay_play_list[chair_id] == nil then
        self.delay_play_list[chair_id] = {}
    end
    table.insert(self.delay_play_list[chair_id],item)
end

function M:PushLastClip(chair_id,audioClip)
    self.last_play_clips[chair_id] = {length = audioClip.length,time = UnityEngine.Time.time}
    self:StopDelayTimer(chair_id)
    self.delay_timers[chair_id] = self.timerTable:Append(function ()
      self:TryPlaySound(chair_id)
    end,audioClip.length,1)

end

function M:CheckHasPlayingAudio(chair_id)
    
    local clip = self.last_play_clips[chair_id]
    if clip == nil then
        return false
    else
        return clip.length - (UnityEngine.Time.time  - clip.time) > 0
    end
end

--获取概率 %
function M:GetRandomPercent(percent)
    local random_index = math.random(1,100)
    if random_index <= percent then
        return true
    end
    return false
end

return M