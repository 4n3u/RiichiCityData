--[[
    通用的爆奖组件
]]
local ExplosionHandler = require "Modules/Explosion/ExplosionHandler"
local ExplodeHandler = require "Modules/Explosion/ExplodeHandler"
local EVfxGoldSrcType = EnumDefine.EVfxGoldSrcType
local GameModules = GameModules
local ECtrlType = ECtrlType
local EModelType = EModelType
local EnumDefine = EnumDefine
local Configuration = Configuration
local CommonHelper = CommonHelper

--自己和他人的 跳动金币缩放值
local self_jump_txt_scale = Vector3(0.45, 0.45, 0.45)
local other_jump_txt_scale = Vector3(0.36, 0.36, 0.36)

local gen_id = 0
local src_increase_obj

local function GetID()
    gen_id = gen_id + 1
    return gen_id
end

local M = class()

function M:Init(owner)
    self.owner = owner
    self.explosion_tab = {}
    self.exploder_tab = {}
    --自动增长的id
    gen_id = 0
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.ON_FISH_NET_VICTIM, self.OnFishNetVictim)
    Event.AddSelfListener(self, InternalEvt.ON_EXPLOSION_PAOPAO, self.OnExplosionPaoPao)
    Event.AddSelfListener(self, InternalEvt.ON_FISH_NET_EFFECT_COIN, self.OnPlayFishNetEffectCoin)
    Event.AddSelfListener(self, InternalEvt.ON_PLAY_EFFECT_COIN, self.OnPlayEffectCoin)
    Event.AddSelfListener(self, InternalEvt.ON_EXPLOSION_PLATE, self.OnExplosionPlate)
    Event.AddSelfListener(self, InternalEvt.ON_PLAY_EFFECT_DIAMOND, self.OnPlayEffectDiamond)

end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
    for _, handler in pairs(self.explosion_tab) do
        handler:Destroy()
    end
    self.explosion_tab = nil

    for _, handler in pairs(self.exploder_tab) do
        handler:Destroy()
    end
    self.exploder_tab = nil

    src_increase_obj = nil

    ExplosionHandler.Clear()
end

--[[
    觉醒动画播放完成后的回调
]]
local function OnExplodeCallBack(self, id)
    -- body
    local handler = self.exploder_tab[id]
    if handler ~= nil then
        self.exploder_tab[id] = nil
    else
        logError("OnExplodeCallBack handler is nil")
    end
    --把扣除的金币还回去
    CommonHelper.RemoveVfxGold(handler.vfxGoldID)
    Event.Brocast(InternalEvt.UPDATE_PLAYER_SHOW_MENEY, handler.uid, true)
end

local function OnExplosionCallBack(self, id)
    -- body
    local handler = self.explosion_tab[id]
    if handler ~= nil then
        self.explosion_tab[id] = nil
    else
        logError("OnExplosionCallBack handler is nil")
    end
    --把扣除的金币还回去
    CommonHelper.RemoveVfxGold(handler.data.vfxGoldID)
    --logWarn("OnExplosionCallBack total_num = %s", handler.data.total_num)
    Event.Brocast(InternalEvt.UPDATE_PLAYER_SHOW_MENEY, handler.data.uid, true)
end

--公用参数
local function InitCommonParams(data)
end

--[[
    大奖动画需要参数
    data.reward_type, data.total_num
]]
local function InitRewardType(data, RewardType)
    data.reward_type = RewardType
    --延迟展示时间, 需要等鱼死亡表现完成后
    data.reward_delay_time = 1.5
end

--[[
    底盘动画需要的参数
    data.plate_effect_path, data.plate_effect_name, data.seat, data.plate_sprite_bundle, data.plate_sprite_name, data.total_num, data.plate_image_size, data.crit_num
    prop_id:显示道具图片(魂石炸鱼的时候会显示道具图片)
]]
local function InitPlateReward(data, turrent, fish_cfg_item, prop_id)
    local cannon_config_item = turrent:GetCannonCfg()
    if cannon_config_item == nil then
        logError("InitPlateReward cannon_config_item is nil ")
        return
    end
    data.plate_effect_path = "Effect"
    local plate_effect_name = "E2D_plate_star"

    --todo:波塞冬炮台特殊处理。
    -- local cannon_id = cannon_config_item.Id
    -- if cannon_id == nil then
    --     logError("cannon_id is nil cannon_config_item = %s", TableUtil.ToString(cannon_config_item))
    --     cannon_id = 0
    -- end
    -- if cannon_id >= 36 and cannon_id <= 43 then
    --     if cannon_config_item.star_level <= 3 then
    --         plate_effect_name = "explosion_plate_sanchajibaojiangxiao"
    --     elseif cannon_config_item.star_level <= 5 then
    --         plate_effect_name = "explosion_plate_sanchajibaojiangda"
    --     else
    --         logError(
    --             "bosaidong effect err? id = %s, star_level = %s",
    --             cannon_config_item.id,
    --             cannon_config_item.star_level
    --         )
    --     end
    -- end
    data.plate_effect_name = plate_effect_name

    local sprite_bundle
    local sprite_name
    if prop_id then
        sprite_name = "prop" .. prop_id
        sprite_bundle = EResType.Icon_Item
    else
        sprite_name = "ui_fish_" .. fish_cfg_item.id
        sprite_bundle = EResType.Icon_Fish
    end
    data.plate_sprite_bundle = sprite_bundle
    data.plate_sprite_name = sprite_name

    --todo: 魂石道具需要固定的大小?
    if prop_id then
        data.plate_image_size = Vector3(200, 200)
    end

    data.plate_reward = 1
    --延迟展示时间, 需要等鱼死亡表现完成后
    data.plate_delay_time = 1.5
end

--[[
    金币跳动动画需要的参数
    data.jump_txt_name, data.jump_txt_str, data.jump_txt_color, data.src_pos, data.show_baoji, data.jump_txt_scale_vec3, data.jump_txt_move_y
]]
local function InitJumpTxt(data, is_self)
    data.jump_txt_name = is_self and "effect_coin_text" or "effect_coin_textsliver"
    if is_self and data.show_baoji then
        data.jump_txt_color = Color(1, 54 / 255, 27 / 255, 1)
    else
        data.jump_txt_color = Color.white
    end

    data.jump_txt_scale_vec3 = is_self and self_jump_txt_scale or other_jump_txt_scale
    --data.jump_txt_move_y = data.src_pos.y + 0.13
    data.jump_txt_move_y = data.src_pos_2d.y + 0.13
    data.jump_txt_str = data.total_num
    --todo: 机械风暴爆奖处理
    -- if is_self and is_machinestorm then
    --     data.jump_txt_str = total_num .. "x" + cray_time
    -- end
end

--[[
    金币跳动动画
]]
local function InitCoinEffect(data, is_self, game_type, coinCount)
    --比赛用的是星星
    data.coin_eff_path = "Effect"
    if game_type == EFishingGameType.Match then
        data.coin_eff = "effect_coin_star"
    elseif game_type == EFishingGameType.SoulStoneRoom then
        data.coin_eff = is_self and "effect_coin_energy" or "effect_coin_energy_yin"
    else
        data.coin_eff = is_self and "effect_coin_gold" or "effect_coin_sliver" --effect_coin_gold
    end
    data.coin_count = coinCount

    --做最大金币量限制
    if data.coin_count > 8 then
        data.coin_count = 8
    end
end

--[[
    金币增加动画
]]
local function InitIncreaseTxt(data, is_self, src_pos)
    data.increase_txt_str = "+" .. data.total_num
    data.text_src_pos = src_pos
    data.increase_txt_move_y = 0.04
    data.is_increase_txt = is_self
end

--[[
    
]]
function M:OnFishNetVictim(fish_net, victim, fish_u3d)
    local id = GetID()
    local gameTable = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local my_info = gameTable:GetSelfInfo()
    local chair_id = gameTable:GetChairIdByUid(fish_net.uid)
    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    local tmpLocalChairID = tmpGameTableCtrl:ChairID2LocalID(chair_id)
    local cfg_item = Configuration.fish_show[fish_u3d.fishID]
    local battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)

    local turrent = battleCtrl:GetTurretByUID(fish_net.uid)
    if turrent == nil then
        logError("OnFishNetVictim turrent is nil")
        return
    end
    local is_self = my_info.uid == fish_net.uid
    local increase_num = victim.score * fish_net.factor
    local total_num = increase_num + (fish_net.add_gold or 0)

    --觉醒动画处理
    if fish_u3d.hasExplodeEffect then
        local handler = ExplodeHandler.new(self, id)
        self.exploder_tab[id] = handler
         --增加临时金币(显示上先扣除)
        local tmpVfxGoldID = CommonHelper.AddVfxGold(fish_net.uid, EVfxGoldSrcType.Explode, total_num)
        handler.vfxGoldID = tmpVfxGoldID
        handler.total_num = total_num
        handler.uid = fish_net.uid
        handler.seat = tmpLocalChairID
        handler:Play(fish_net, victim, fish_u3d, cfg_item, OnExplodeCallBack)
        return
    end

    --没有获得金币/魂石能量
    if total_num <= 0 then
        logWarn("total_num = %s", total_num)
        return
    end

    local data = {}
    --公用的参数
    data.chair_id = chair_id
    data.seat = tmpLocalChairID
    data.uid = fish_net.uid
    -- fish_show_config.lua配置了baoji,就显示小鱼暴击效果

    if cfg_item.baoji == 1 then
        local crit_gold = victim.crit_gold or 0
        data.crit_gold = crit_gold
    end
    data.show_baoji = data.crit_gold ~= nil and data.crit_gold > 0
    
    data.total_num = total_num
    data.src_pos = fish_u3d:GetPosition()
    data.src_pos_2d = battleCtrl:Pos3DTo2D(data.src_pos)
    --玩家金币栏所在的位置
    data.dst_pos = battleCtrl:GetLocalChairUIPos(tmpLocalChairID, EnumDefine.EChairUIPosType.CoinIcon)
    --logWarn("cfg_item.RewardType  = %s", cfg_item.RewardType )
    if cfg_item.RewardType ~= 0 and is_self then
        InitRewardType(data, cfg_item.RewardType)
    end

    if cfg_item.plateReward == 1 then
        InitPlateReward(data, turrent, cfg_item, nil)
    end

    if cfg_item.RewardType == 0 then
        InitJumpTxt(data, is_self)
        InitCoinEffect(data, is_self, self.owner.game_type, cfg_item.coinCount)
    end

    --钻石
    -- data.coin_eff_path = "Effect/libao_eff"
    -- data.coin_eff = "effect_Diamond"

    --金币增加
    if is_self then
        local tmpUIPos = battleCtrl:GetLocalChairUIPos(tmpLocalChairID, EnumDefine.EChairUIPosType.AddCoinText)

        if not tmpUIPos then
            logError("BattleCtrl:GetLocalChairUIPos Is nil! localChairID-> %s, type-> %s", tmpLocalChairID, EnumDefine.EChairUIPosType.AddCoinText)
            return
        end

        InitIncreaseTxt(data, is_self, tmpUIPos)
    end

    --增加临时金币(显示上先扣除)
    local tmpVfxGoldID = CommonHelper.AddVfxGold(data.uid, EVfxGoldSrcType.Explosion, total_num)
    data.vfxGoldID = tmpVfxGoldID

    local handler = ExplosionHandler.new(self, id)
    self.explosion_tab[id] = handler
    if cfg_item.RewardType ~= 0 and is_self then
        --爆大奖动画
        --只需要有一个延迟时间
        if data.plate_delay_time ~= nil then
            data.plate_delay_time = nil
        end
        handler:PlayBigAwardEff(data, OnExplosionCallBack)
    elseif cfg_item.plateReward ~= 0 then
        --只需要有一个延迟时间
        -- if data.reward_delay_time ~= nil then
        --     data.reward_delay_time = nil
        -- end
        handler:PlayPlateEff(data, OnExplosionCallBack)
    else
        --普通动画
        handler:PlayTxtAndCoinEff(data, OnExplosionCallBack)
    end
end

--[[
    单独的金币动画
    dst_pos:目标位置， 默认是玩家位置
    cb_fun: 外部可以传入简单的回调处理todo
]]
function M:OnPlayEffectCoin(uid, quantity, src_pos, dst_pos, cb_fun)
    local gameTable = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local my_info = gameTable:GetSelfInfo()
    local chair_id = gameTable:GetChairIdByUid(uid)
    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    local tmpLocalChairID = tmpGameTableCtrl:ChairID2LocalID(chair_id)
    local battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)

    local turrent = battleCtrl:GetTurretByUID(uid)
    if turrent == nil then
        logError("OnPlayEffectCoin OnFishNetVictim turrent is nil")
        return
    end

    local is_self = my_info.uid == uid

    local data = {}
    --公用的参数
    data.chair_id = chair_id
    data.seat = tmpLocalChairID
    data.uid = uid
    data.src_pos = src_pos
    data.src_pos_2d = battleCtrl:Pos3DTo2D(data.src_pos)
    --玩家金币栏所在的位置
    if dst_pos ~= nil then
        data.dst_pos = dst_pos
    else
        data.dst_pos = battleCtrl:GetLocalChairUIPos(tmpLocalChairID, EnumDefine.EChairUIPosType.CoinIcon)
    end

    InitJumpTxt(data, is_self)
    InitCoinEffect(data, is_self, self.owner.game_type, quantity)

    local id = GetID()
    local handler = ExplosionHandler.new(self, id)
    self.explosion_tab[id] = handler

    --普通动画
    handler:PlayTxtAndCoinEff(
        data,
        function()
            self.explosion_tab[id] = nil
            if cb_fun ~= nil then
                cb_fun()
            end
        end
    )
end

function M:OnPlayFishNetEffectCoin(fish_net, victim, fish_u3d, dst_pos, cb_fun)
    local cfg_item = Configuration.fish_show[fish_u3d.fishID]
    local src_pos = fish_u3d:GetPosition()
    self:OnPlayEffectCoin(fish_net.uid, cfg_item.coinCount, src_pos, dst_pos, cb_fun)
end

--[[
    钻石掉落动画
    dst_pos:目标位置， 默认是玩家位置
    cb_fun: 外部可以传入简单的回调处理todo
]]
function M:OnPlayEffectDiamond(uid, quantity, src_pos, dst_pos, cb_fun)
    local gameTable = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local my_info = gameTable:GetSelfInfo()
    local chair_id = gameTable:GetChairIdByUid(uid)
    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    local tmpLocalChairID = tmpGameTableCtrl:ChairID2LocalID(chair_id)
    local battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)

    local turrent = battleCtrl:GetTurretByUID(uid)
    if turrent == nil then
        logError("OnPlayEffectDiamond turrent is nil")
        return
    end

    local is_self = my_info.uid == uid

    local data = {}
    --公用的参数
    data.chair_id = chair_id
    data.seat = tmpLocalChairID
    data.uid = uid
    data.src_pos = src_pos
    data.src_pos_2d = battleCtrl:Pos3DTo2D(data.src_pos)
    --玩家金币栏所在的位置
    if dst_pos ~= nil then
        data.dst_pos = dst_pos
    else
        data.dst_pos = battleCtrl:GetLocalChairUIPos(tmpLocalChairID, EnumDefine.EChairUIPosType.CoinIcon)
    end

    InitJumpTxt(data, is_self)
    InitCoinEffect(data, is_self, self.owner.game_type, quantity)

    data.coin_eff_path = "Effect"
    data.coin_eff = "effect_Diamond"
    --InitCoinEffect(data, is_self, self.owner.game_type, cfg_item)

    local id = GetID()
    local handler = ExplosionHandler.new(self, id)
    self.explosion_tab[id] = handler

    --普通动画
    handler:PlayTxtAndCoinEff(
        data,
        function()
            self.explosion_tab[id] = nil
            if cb_fun ~= nil then
                cb_fun()
            end
        end
    )
end

--[[
    泡泡鱼爆奖处理
    fish_u3d: 鱼王 fish_u3d
    award_delay_time:爆奖延迟时间（需要等鱼死亡表现完成后）
]]
function M:OnExplosionPaoPao(fish_net, fish_u3d, award_delay_time)
    if fish_net.fishes == nil or fish_u3d == nil then
        return
    end

    local gameTable = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local my_info = gameTable:GetSelfInfo()
    local chair_id = gameTable:GetChairIdByUid(fish_net.uid)
    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    local tmpLocalChairID = tmpGameTableCtrl:ChairID2LocalID(chair_id)
    local cfg_item = Configuration.fish_show[fish_u3d.fishID]
    local battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    local fishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)

    local turrent = battleCtrl:GetTurretByUID(fish_net.uid)
    if turrent == nil then
        logError("OnExplosionPaoPao turrent is nil")
        return
    end

    local is_self = my_info.uid == fish_net.uid
    local total_num = LuaUtil.GetFishNetGoldCount(fish_net)
    local data = {}
    --公用的参数
    data.chair_id = chair_id
    data.seat = tmpLocalChairID
    data.uid = fish_net.uid
    --data.src_pos = fish_u3d:GetDeadPos()

    data.show_baoji = false
    local increase_num = total_num
    --没有获得金币/魂石能量
    if total_num <= 0 then
        logWarn("total_num = %s", total_num)
        return
    end

    data.total_num = total_num

    InitPlateReward(data, turrent, cfg_item, nil)
    data.plate_delay_time = data.plate_delay_time + award_delay_time

    --金币增加
    if is_self then
        local tmpUIPos = battleCtrl:GetLocalChairUIPos(tmpLocalChairID, EnumDefine.EChairUIPosType.AddCoinText)

        if not tmpUIPos then
            logError("BattleCtrl:GetLocalChairUIPos Is nil! localChairID-> %s, type-> %s", tmpLocalChairID, EnumDefine.EChairUIPosType.AddCoinText)
            return
        end

        InitIncreaseTxt(data, is_self, tmpUIPos)
    end

    --增加临时金币(显示上先扣除)
    local tmpVfxGoldID = CommonHelper.AddVfxGold(data.uid, EVfxGoldSrcType.Explosion, total_num)
    data.vfxGoldID = tmpVfxGoldID

    local id = GetID()
    local handler = ExplosionHandler.new(self, id)
    self.explosion_tab[id] = handler
    handler:PlayPlateEff(data, OnExplosionCallBack)
end

--播放爆奖动画 从播放底盘爆奖开始
function M:OnExplosionPlate(uid, fish_id, total_num, award_delay_time, prop_id)
    local gameTable = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local my_info = gameTable:GetSelfInfo()
    local chair_id = gameTable:GetChairIdByUid(uid)
    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    local tmpLocalChairID = tmpGameTableCtrl:ChairID2LocalID(chair_id)
    

    local battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    local fishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)

    local turrent = battleCtrl:GetTurretByUID(uid)
    if turrent == nil then
        logError("OnExplosionPlate turrent is nil")
        return
    end

    local is_self = my_info.uid == uid
    local data = {}
    --公用的参数
    data.chair_id = chair_id
    data.seat = tmpLocalChairID
    data.uid = uid
    --data.src_pos = fish_u3d:GetDeadPos()

    data.show_baoji = false
    local increase_num = total_num
    --没有获得金币/魂石能量
    if total_num <= 0 then
        logWarn("total_num = %s", total_num)
        return
    end

    data.total_num = total_num

    if fish_id == nil then
        InitPlateReward(data, turrent, nil, prop_id)
    else
        local fish_show_cfg_item = Configuration.fish_show[fish_id]
        InitPlateReward(data, turrent, fish_show_cfg_item, nil)
    end
    
    data.plate_delay_time = data.plate_delay_time + award_delay_time

    --金币增加
    if is_self then
        local tmpUIPos = battleCtrl:GetLocalChairUIPos(tmpLocalChairID, EnumDefine.EChairUIPosType.AddCoinText)

        if not tmpUIPos then
            logError("BattleCtrl:GetLocalChairUIPos Is nil! localChairID-> %s, type-> %s", tmpLocalChairID, EnumDefine.EChairUIPosType.AddCoinText)
            return
        end

        InitIncreaseTxt(data, is_self, tmpUIPos)
    end

    --增加临时金币(显示上先扣除)
    local tmpVfxGoldID = CommonHelper.AddVfxGold(data.uid, EVfxGoldSrcType.Explosion, total_num)
    data.vfxGoldID = tmpVfxGoldID

    local id = GetID()
    local handler = ExplosionHandler.new(self, id)
    self.explosion_tab[id] = handler
    handler:PlayPlateEff(data, OnExplosionCallBack)
end

return M
