--[[
    一些操作表现的组件
]]
local CoroutineTable = require "Common.CoroutineTable"
local TimerTable = require "Common.TimerTable"
local HandInfo = require "ProceStates.Game.Components.HandInfo"
local StickAction = require("ProceStates/Game/Stick/StickAction")
local HuEffectAction = require("ProceStates/Game/HuEffect/HuEffectAction")
local HuEffectScene = require("ProceStates/Game/HuEffect/HuEffectScene")
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local Ease = csharp.Ease
local LuaDataBinderComp = csharp.LuaDataBinderComp
local EGameCmptType = require "ProceStates/Game/EGameCmptType"
local PurgatoryTableHelper = require "ProceStates/Game/PurgatoryTableHelper"
local Card = require "ProceStates/Game/Unit/Card"

local outcard_anim_names = {
    --"outcard_direct",
    "outcard_putdown",  --1
    "outcard_merge", -- 2
    --"outcard_pick",
    --"outcard_push",
    "outcard_lizhi", -- 3
    "outcard_lizhi2",-- 4
    "outcard_middle_finger", -- 5
    "outcard_lizhi_feipai",
}

local ShadowPos = 
{
    None = 0,
    Front = 1,
    Back = 2,
    Bottom = 3
}

local outcard_anim_times = {
    1,
    1,
    1,
    1, 
}

local lizhi_effect_angle_y = {
    [1] = 0,
    [2] = -90,
    [3] = -180,
    [4] = 90
}

local chair_id_to_rotate_aix = 
{
    [1] = Vector3.New(1, 0, 0),
    [2] = Vector3.New(0, 0, 1),
    [3] = Vector3.New(1, 0, 0),
    [4] = Vector3.New(0, 0, 1),
}

local chair_id_to_rotate_angle = 
{
    [1] = -90,
    [2] = -90,
    [3] = -90,
    [4] = -90,
}

local EffectDisplayModel = {
    Normal = 1,                 --正常
    CardFly = 2,                --飞牌
    CenterBoom = 3,             --中心爆炸
    CameraEffect = 4,           --包含相机爆炸
    CardFlyAndCenterBoom = 5 ,  --飞牌且中心爆炸
}

--[[
    outcard_pos = 
        {
            [1] = Vector3.New(-0.06414224, 0.1514964, -2.189497), --outcard_direct
            [2] = Vector3.New(0.02747987, 0.1514964, -2.189497), --outcard_merge
            --[3] = Vector3.New(-0.06539886, 0.05964792, -3.357296), --outcard_pick
            [3] = Vector3.New(-0.07466698, 0.05445974, -1.910959), --outcard_push
            [4] = Vector3.New(0.08585395, -0.01875217, -2.21923), --outcard_lizhi
            
        },
]]

function M:Init(owner)
    self.componentOwner = owner
    self.gameTable = owner:GetGameTable()
    self.cor_tab = CoroutineTable.new()
    self.timerTable = TimerTable.new()
    self.is_replay = self.componentOwner.game_type == EGameType.Replay
    self.hand_id_to_info = {}
    self.using_clone_tiles = {}
    self.using_clone_anim_tiles = {}
    --飞牌立直特效（挂在临时牌下），go -> res_name
    self.feipai_lizhi_effects = {}

    --一些中间状态
    self.chair_id_to_player_status = 
    {
        [1] = {},
        [2] = {},
        [3] = {},
        [4] = {},
    }
    --预加载手资源
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local enter_room_data = normalGameModel:GetEnterRoomData()
    if enter_room_data ~= nil then
        for _, player_info in ipairs(enter_room_data.players) do
            local role_id = player_info.user.role_id
            self:GetHandInfoByRoleID(player_info.user)
        end
    end
    self.normalGameModel = normalGameModel
    self.is_playing_bleed_hu = false
    self.wait_play_bleed_game_end = false
    ---@type boolean
    self.is_playing_purgatory_hu = false
    ---@type string|nil
    self.purgatoryResultStage = nil
    ---@type boolean
    self.purgatoryFinalShown = false
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.on_game_start, self.OnGameStart)
    Event.AddSelfListener(self, InternalEvt.show_dice_anim, self.OnDiceAnim)
    Event.AddSelfListener(self, InternalEvt.show_action_peng, self.OnShowActionPeng)
    Event.AddSelfListener(self, InternalEvt.show_action_chi, self.OnShowActionChi)

    Event.AddSelfListener(self, InternalEvt.show_action_angang, self.OnShowActionAnGang)
    Event.AddSelfListener(self, InternalEvt.show_action_minggang, self.OnShowActionMingGang)
    Event.AddSelfListener(self, InternalEvt.show_action_bugang, self.OnShowActionBuGang)
    Event.AddSelfListener(self, InternalEvt.show_action_pull_north, self.OnShowActionPullNorth)
    Event.AddSelfListener(self, InternalEvt.show_action_bu_hua, self.OnShowActionBuHua)
    Event.AddSelfListener(self, InternalEvt.show_action_qiang_hua_hu, self.OnShowActionQiangHuaHu)
    Event.AddSelfListener(self, InternalEvt.show_action_pull_you, self.OnShowActionPullYou)


    Event.AddSelfListener(self, InternalEvt.show_action_zimo, self.OnActionZiMo)
    Event.AddSelfListener(self, InternalEvt.show_action_chihu, self.OnActionChiHu)
    Event.AddSelfListener(self, InternalEvt.show_action_game_end, self.OnShowActionGameEnd)

    Event.AddSelfListener(self, InternalEvt.action_gang_bao_pai_brc, self.OnActionGagnBaoPaiBrc)

    Event.AddSelfListener(self, InternalEvt.show_action_draw_card, self.OnShowActionDrawCard)
    Event.AddSelfListener(self, InternalEvt.show_action_outcard, self.OnShowActionOutCard)
    Event.AddSelfListener(self, InternalEvt.action_lizhi_brc, self.OnLiZhiBrc)
    Event.AddSelfListener(self, InternalEvt.create_lizhibang, self.OnCreateLiZhiBang)
    Event.AddSelfListener(self, InternalEvt.show_action_kai_li_zhi, self.OnShowActionKaiLiZhi)

    Event.AddSelfListener(self, InternalEvt.show_game_end, self.OnShowGameEnd)
    Event.AddSelfListener(self, InternalEvt.on_game_result_single_close, self.OnGameResultSingleClose)
    Event.AddSelfListener(self, InternalEvt.on_game_result_directive_effect_close, self.OnGameResultDirectiveEffectClose)

    Event.AddSelfListener(self, InternalEvt.show_room_end, self.OnShowRoomEnd)
    Event.AddSelfListener(self, InternalEvt.on_game_result_score_close, self.OnGameResultScoreClose)
    Event.AddSelfListener(self, InternalEvt.on_game_result_liuju_close, self.OnGameResultLiuiJuClose)

    Event.AddSelfListener(self, InternalEvt.show_oper_tips_in_mjtile, self.OnShowOperTipsInMjTile)

    Event.AddSelfListener(self, InternalEvt.on_game_result_vote_show, self.OnGameResultVoteShow)
    Event.AddSelfListener(self, InternalEvt.on_game_result_vote_close, self.OnGameResultVoteClose)
    Event.AddSelfListener(self,InternalEvt.on_bleed_exchange_card_ready,self.OnBleedExchangeCardReady)
    Event.AddSelfListener(self,InternalEvt.on_bleed_exchange_card_complate,self.OnBleedExchangeCardComplate)
    
    --牌谱（回到牌桌内）
    Event.AddSelfListener(self, InternalEvt.back_log_table, self.OnBackLogTable)
    Event.AddSelfListener(self, InternalEvt.end_play_yiman, self.OnYiManPlayEnd)
    Event.AddSelfListener(self, InternalEvt.play_yimaneffect_by_event, self.OnYiManPlayByEvent)
    Event.AddSelfListener(self,InternalEvt.on_bleed_hu_display,self.OnBleedHuDisplay)
    Event.AddSelfListener(self, InternalEvt.on_purgatory_hu_display, self.OnPurgatoryHuDisplay)

    Event.AddSelfListener(self, InternalEvt.on_purgatory_table_result_close, self.OnPurgatoryTableResultClose)
    Event.AddSelfListener(self, InternalEvt.on_purgatory_draw_result_close, self.OnPurgatoryDrawResultClose)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
    self.player_hupai = nil;
    self.hupai_player = nil;
    self.componentOwner = nil
    if self.stickAction then
        self.stickAction:Release()
    end

    if self.cor_tab ~= nil then
        self.cor_tab:Clear()
        self.cor_tab = nil
    end

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:DestroLiZhiBang()
    self:RemoveHuEffectAction()
end

function M:ClearHuEffectGoCache()
    self.hu_effect_go = nil
    self.hu_effect_name = nil
end

--创建胡牌特效的特殊表现脚本（没有配脚本的特效，这里的钩子全是空操作）
function M:CreateHuEffectAction(effect_id, ctx)
    self:RemoveHuEffectAction()
    ctx = ctx or {}
    ctx.scene = ctx.scene or HuEffectScene.GameNormal
    ctx.component = self
    ctx.componentOwner = self.componentOwner
    ctx.timerTable = self.timerTable
    self.hu_effect_action = HuEffectAction.new(effect_id, ctx)
    self.hu_effect_action:OnCreated()
    return self.hu_effect_action
end

--传了 action 就只回收这一个（一炮多响等情况下，避免误回收别人刚创建的那个）
function M:RemoveHuEffectAction(action)
    if action ~= nil and action ~= self.hu_effect_action then
        action:Release()
        return
    end
    if self.hu_effect_action then
        self.hu_effect_action:Release()
        self.hu_effect_action = nil
    end
end

function M:Reset()
    self.player_hupai = nil;
    self.hupai_player = nil;
    if self.cor_tab ~= nil then
        self.cor_tab:Clear()
        self.cor_tab = CoroutineTable.new()
    end
    --协程停掉之后再回收，脚本的 OnInterrupt 里能安全还原现场
    self:RemoveHuEffectAction()

    --由于胡牌特效强制hu_effect_name+5秒后销毁，牌谱中5秒内切换场次会timerTable提前清除，导致胡牌特效没有清除，这里额外检测下清除胡牌特效
    if self.hu_effect_go then
        GameModules.EffectMgr:DestroyEffectByGo(self.hu_effect_go, self.hu_effect_name)
        self:ClearHuEffectGoCache()
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
    end
    for _, hand_info in pairs(self.hand_id_to_info) do
        hand_info:Reset()
    end

    --出牌协程被中断时飞牌立直特效还挂在临时牌下，先回收，避免跟着牌进对象池
    for effectGo, _ in pairs(self.feipai_lizhi_effects) do
        self:DestroyFeipaiLizhiEffect(effectGo)
    end
    for _, tileGo in pairs(self.using_clone_tiles) do
        --飞牌立直的临时牌可能还在tween中
        tileGo.transform:DOKill()
        self:DestroyMjTile(tileGo)
    end
    for _, tileGo in pairs(self.using_clone_anim_tiles) do
        self:DestroyAnimMjTile(tileGo)
    end

    if self.ak2PGuessSuccessCard then
        self.ak2PGuessSuccessCard:Release()
        self.ak2PGuessSuccessCard = nil
    end

    self.chair_id_to_player_status = 
    {
        [1] = {},
        [2] = {},
        [3] = {},
        [4] = {},
    }
    self.playing_aciton_type = nil
end

--[[
    根据牌的位置给手动画加上偏移值
     if chair_id == 1 then
                cache_vec3.x = cache_vec3.x + (hu_card_pos.x * scale) + offset_x
                cache_vec3.z = cache_vec3.z - (hu_card_pos.z * scale) + offset_z
            elseif chair_id == 2 then
                cache_vec3.z = cache_vec3.z + (hu_card_pos.x * scale) + offset_x
                cache_vec3.x = cache_vec3.x + (hu_card_pos.z * scale) - offset_z
            elseif chair_id == 3 then
                cache_vec3.x = cache_vec3.x - (hu_card_pos.x * scale) - offset_x
                cache_vec3.z = cache_vec3.z + (hu_card_pos.z * scale) - offset_z
            else
                cache_vec3.z = cache_vec3.z - (hu_card_pos.x * scale) - offset_x
                cache_vec3.x = cache_vec3.x - (hu_card_pos.z * scale) + offset_z
            end
]]

function M:AddHandAnimPos(chair_id, src_pos, add_pos, scale, offset_x, offset_z)
    if offset_x == nil then
        offset_x = 0
    end
    if offset_z == nil then
        offset_z = 0
    end
    local look_chair_id = self.gameTable:GetLookChairID()
    local anim_idx = GameHelper.ChairIDToPosIdx(look_chair_id, chair_id, self.componentOwner:GetPlayerCount())
    if anim_idx == 1 then
        src_pos.x = src_pos.x + add_pos.x * scale + offset_x
        src_pos.z = src_pos.z - add_pos.z * scale + offset_z
    elseif anim_idx == 2 then
        src_pos.z = src_pos.z + add_pos.x * scale + offset_x
        src_pos.x = src_pos.x + add_pos.z * scale - offset_z
    elseif anim_idx == 3 then
        src_pos.x = src_pos.x - add_pos.x * scale - offset_x
        src_pos.z = src_pos.z + add_pos.z * scale - offset_z
    else
        src_pos.z = src_pos.z - add_pos.x * scale - offset_x
        src_pos.x = src_pos.x - add_pos.z * scale + offset_z
    end
end

function M:DestroLiZhiBang()
    if self.lizhibang_tab ~= nil then
        for _, info in pairs(self.lizhibang_tab) do
            local isNeedBack = CommonHelper.IsLizhiBangAnimatorNeedBack(info.name)
            if isNeedBack then
                local animator = info.obj:GetComponentInChildren(typeof(UnityEngine.Animator))
                if animator then
                    animator:Play("lizhibang_needback",0,0)
                end
            end
            self:DestroyRoomObj(info.obj, info.name)
        end
        self.lizhibang_tab = nil
    end
end

function M:GetAllLizhiBang()
    return self.lizhibang_tab
end


--[[
    做动画表现的麻将子都是单独拷贝一份出来，把原来的麻将子隐藏
]]

local mjTilePoolName = "CloneMjTile"
function M:GetMjTile()
    local mjTileResName = GameParam.MjTileResName
    local pool = csharp.ObjPoolMgr:GetPool(mjTilePoolName)
    if pool == nil then
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, mjTileResName)
        pool = csharp.ObjPoolMgr:CreatePool(mjTilePoolName, 100, prefab)
    end
    local tileGo = csharp.ObjPoolMgr:Get(mjTilePoolName)
    self.using_clone_tiles[tileGo] = tileGo
    return tileGo
end

function M:DestroyMjTile(effectGo)
    self.using_clone_tiles[effectGo] = nil
    local pool = csharp.ObjPoolMgr:GetPool(mjTilePoolName)
    if pool ~= nil then
        csharp.ObjPoolMgr:Release(mjTilePoolName, effectGo)
    else
        csharp.GameObject.Destroy(effectGo)
    end
end

function M:DestroyFeipaiLizhiEffect(effectGo)
    local res_name = effectGo and self.feipai_lizhi_effects[effectGo]
    if res_name == nil then
        return
    end
    self.feipai_lizhi_effects[effectGo] = nil
    if FunctionUtil.IsNil(effectGo) then
        return
    end
    effectGo.transform.parent = nil
    GameModules.EffectMgr:DestroyEffectByGo(effectGo, res_name)
end

local flag_to_small_tex = GameHelper.GetSamllTexCfg()
function M:ShowTileFlag(cardGo, flag, mjTileNode)
    local dataBinder = LuaDataBinderComp.GetOrAdd(cardGo)
    if flag == 0 or flag == GameHelper.GetBaiFlag() then
        --白板不需要贴图
        dataBinder.textureCmp.gameObject:SetActive(false)
        dataBinder.smallTextureCmp.gameObject:SetActive(false)
    else
        if flag_to_small_tex[flag] then
            dataBinder.textureCmp.gameObject:SetActive(false)
            dataBinder.smallTextureCmp.gameObject:SetActive(true)
            dataBinder.smallTextureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
        else
            dataBinder.textureCmp.gameObject:SetActive(true)
            dataBinder.smallTextureCmp.gameObject:SetActive(false)
            dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
        end
    end

    for i = 0, 2 do
        dataBinder.shadows[i]:SetActive(false)
    end
    GameHelper.UpdateCardColor(dataBinder, EMjColorType.None, flag)
    if flag ~= 0 and GameParam.ShowMjTileWG and (not GameHelper.IsHuaCard(flag)) and (not GameHelper.IsYouCard(flag)) then
        dataBinder.titleTexWG.gameObject:SetActive(true)
        dataBinder.titleTexWG:SetTexSpriteName(GameHelper.GetTexWGNameByFlag(flag))
    else
        dataBinder.titleTexWG.gameObject:SetActive(false)
    end

    --local dataBinder = LuaDataBinderComp.GetOrAdd(cardGo)
    GameHelper.ChangeToLockView(dataBinder, mjTileNode == EMjTileNode.LockNode)
    GameHelper.UpdateCardNode(dataBinder, mjTileNode)
end

local lock_tile_tex_scale = Vector3.New(0.8333333, 1, 0.8333333)
function M:ShowAnimTileFlag(cardGo, flag, mjTileNode)
    local dataBinder = LuaDataBinderComp.GetOrAdd(cardGo)
    if flag == 0 or flag == GameHelper.GetBaiFlag() then
        --白板不需要贴图
        dataBinder.textureCmp.gameObject:SetActive(false)
        dataBinder.textureCmp.transform.localScale = lock_tile_tex_scale
    else
        dataBinder.textureCmp.gameObject:SetActive(true)
        dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
        dataBinder.textureCmp.transform.localScale = lock_tile_tex_scale
    end
    if flag ~= 0 and GameParam.ShowMjTileWG and (not GameHelper.IsHuaCard(flag)) and (not GameHelper.IsYouCard(flag)) then
        dataBinder.titleTexWG.gameObject:SetActive(true)
        dataBinder.titleTexWG:SetTexSpriteName(GameHelper.GetTexWGNameByFlag(flag))
    else
        dataBinder.titleTexWG.gameObject:SetActive(false)
    end
    if mjTileNode == EMjTileNode.LockNode then
        dataBinder.meshRender.sharedMaterial = dataBinder.mats[0]
        csharp.Util.SetLayer(dataBinder.gameObject, EMjLayer.LockMjTile)
    else
        dataBinder.meshRender.sharedMaterial = dataBinder.mats[1]
        csharp.Util.SetLayer(dataBinder.gameObject, EMjLayer.MjTile)
    end
    return dataBinder
end

function M:ShowMjShadow(cardGo, shadow_pos)
    local dataBinder = LuaDataBinderComp.GetOrAdd(cardGo)
    for i = 0, 2 do
        dataBinder.shadows[i]:SetActive(false)
    end
    if shadow_pos ~= ShadowPos.None then
        dataBinder.shadows[shadow_pos - 1]:SetActive(true)
    end
end

--[[
    摸牌的麻将子 因为需要渐变动画， 使用单独的资源，支持渐变的材质
]]

local animMjTilePoolName = "CloneMjTile"
function M:GetAnimMjTile()
    local animMjTileResName =  GameParam.MjTileResName
    local pool = csharp.ObjPoolMgr:GetPool(animMjTilePoolName)
    if pool == nil then
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, animMjTileResName)
        pool = csharp.ObjPoolMgr:CreatePool(animMjTilePoolName, 100, prefab)
    end
    local tileGo = csharp.ObjPoolMgr:Get(animMjTilePoolName)
    self.using_clone_anim_tiles[tileGo] = tileGo
    return tileGo
end

function M:DestroyAnimMjTile(effectGo)
    self.using_clone_anim_tiles[effectGo] = nil
    local pool = csharp.ObjPoolMgr:GetPool(animMjTilePoolName)
    if pool ~= nil then
        csharp.ObjPoolMgr:Release(animMjTilePoolName, effectGo)
    else
        csharp.GameObject.Destroy(effectGo)
    end
end

function M:GetRoomObj(resName)
    local pool = csharp.ObjPoolMgr:GetPool(resName)
    if pool == nil then
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, resName)
        pool = csharp.ObjPoolMgr:CreatePool(resName, 4, prefab)
    end

    local go = csharp.ObjPoolMgr:Get(resName)
    if go then
       local animator = go:GetComponentInChildren(typeof(UnityEngine.Animator))
        if animator then
            FunctionUtil.SetKeepAnimatorStateOnDisable(animator,true)
        end
    end
    return go
end

function M:DestroyRoomObj(effectGo, resName)
    local pool = csharp.ObjPoolMgr:GetPool(resName)
    if pool ~= nil then
        csharp.ObjPoolMgr:Release(resName, effectGo)
    else
        csharp.GameObject.Destroy(effectGo)
    end
end

function M:GetHandInfoByRoleID(user_data)
    local role_id = user_data.role_id;
    local skin_id = user_data.skin_id;
    local skin_config = Configuration.role_skin_config[skin_id]
    local specify_hand_id
    if user_data.hand_id and user_data.hand_id > 0 then
        local hand_item_cfg = Configuration.item_config[user_data.hand_id]
        if hand_item_cfg then
            specify_hand_id = hand_item_cfg.hand_id
        end
    end
    local role_cfg_item = Configuration.role_config[role_id]
    local hand_id = EnumDefine.HandID.WoMan
    if specify_hand_id and specify_hand_id > 1 then --默认手配置会配1 那就走原逻辑
        hand_id = specify_hand_id
    else
        if role_cfg_item ~= nil then
            hand_id = role_cfg_item.hand_id
        end
        if skin_config ~= nil and skin_config.hand_id > 0 then
            hand_id = skin_config.hand_id;
        end
        if hand_id == EnumDefine.HandID.JiXie_MiXiao and user_data.voice_model == 0 and skin_id ~= 1005702 then
            hand_id = EnumDefine.HandID.WoMan;
        end
        --if role_id == 10014 and skin_id == 1001405 then
        --    hand_id = EnumDefine.HandID.YuanDaoXue
        --end
        --if skin_id == 1004102 then
        --    hand_id = EnumDefine.HandID.TengYuanPurple
        --end
    end
    local hand_info = self.hand_id_to_info[hand_id]
    if hand_info == nil then
       hand_info = HandInfo.new()
       hand_info:Load(hand_id, self.componentOwner:GetPlayerCount())
       local room_data = self.componentOwner:GetEnterRoomData()
       hand_info:SetGamePlay(room_data.options.game_play)
       self.hand_id_to_info[hand_id] = hand_info
    end
    return hand_info
end

function M:GetHandInfo(player)
    local player_data = self.componentOwner:GetPlayerDataByChairID(player:GetChairID())
    local role_id = player_data.user.role_id
    return self:GetHandInfoByRoleID(player_data.user)
end

--[[
    disable_anim:禁止一些 吃、碰、杠、摸牌、出牌的动作和特效
    胡牌，流局不用禁止（断线重连或者牌谱里面始终都会播放）
]]
function M:DisableAnim(disable_anim)
    self.disable_anim = disable_anim
end

--[[
    控制 吃碰杠胡等的滑屏幕特效、必杀技特效, 友人房可设置
]]
function M:DisableEffect(disable_effect)
    self.disable_effect = disable_effect
end

--[[
    手的的动作
]]
function M:DisableHand(disable_hand)
    self.disable_hand = disable_hand
end

function M:OnGameStart()
   self:DestroLiZhiBang()
   self:Reset()
end

function M:PlayActionAudio(chair_id, action, is_show_chi_hu, data,is_big_hu)
    local look_chair_id = self.gameTable:GetLookChairID()
    local player_data = self.componentOwner:GetPlayerDataByChairID(chair_id)
    local role_id = player_data.user.role_id
    local skin_id = player_data.user.skin_id
    local model = player_data.user.model
    local voiceModel = player_data.user.voice_model
    local special_effect_id = player_data.user.special_effect_id

    if action == EMjActionType.ActionPullYou then
        SoundManager.PlayWithPathByRole("youyou","se_uumahjang_yumi",SoundType.RoleAct,role_id,skin_id,model)
        return
    end

    if is_show_chi_hu then
        SoundManager.PlayRoleAct(role_id,skin_id, model,EMjActionType.ActionChiHu,nil,is_big_hu,voiceModel,nil,special_effect_id)
    else
        local autoCmp = self.componentOwner:GetComponent(EGameCmptType.AutoSound)
        --场上有其他玩家立直时，自己立直只会播放2001_1
        local forced_lizhi_style_1 = false
        if autoCmp and chair_id == look_chair_id and action == EMjActionType.ActionLiZhi then
            local has_playing = autoCmp:CheckHasPlayingAudio(look_chair_id)
            if has_playing then
                forced_lizhi_style_1 = true
            end
            --如果有玩家立直过就只播1
            if not forced_lizhi_style_1 then  
                for _, p in ipairs(self.gameTable.playerChairList) do
                    if _ ~= look_chair_id then
                        if p:GetIsLiZhi() then
                            forced_lizhi_style_1 = true
                            break
                        end
                    end
                end
            end

            log("立直动作1。。。。start")
            -- 当队列中存在4005时，所有语音都不允许加入队列播放
            if autoCmp:GetSuchDelayPlaySoundByChairId(look_chair_id,4005) then
                return
            end
            log("立直动作2。。。。start")
            --现在是否有音效在播放，有的话，放在列表内
            if has_playing then
                local item = {}
                item.act = {
                    role_id = role_id,
                    skin_id = skin_id,
                    model = model,
                    action = action,
                    data = data,
                    is_big_hu = is_big_hu,
                    voiceModel = voiceModel,
                    forced_lizhi_style_1 = forced_lizhi_style_1,
                    special_effect_id = special_effect_id
                }
                autoCmp:PushDelayPlayItem(look_chair_id,item)
            else
               local _,audioClip = SoundManager.PlayRoleAct(role_id,skin_id, model,action, data,is_big_hu,voiceModel,forced_lizhi_style_1,special_effect_id)
               autoCmp:PushLastClip(look_chair_id,audioClip)
            end
            return
        end
        SoundManager.PlayRoleAct(role_id,skin_id, model,action, data,is_big_hu,voiceModel,forced_lizhi_style_1,special_effect_id)
    end
end

--[[
    共用的附露动画，吃、碰、杠
]]
function M:ShowActionCor(action, player, cards, actionCard)

    local room_data = self.componentOwner:GetEnterRoomData()
    local chair_id = player:GetChairID()
    self:PlayActionAudio(chair_id, action)
    if not self.disable_effect then
        Event.Brocast(InternalEvt.show_room_anim, action, chair_id, self.gameTable:GetLookChairID(), self.componentOwner:GetPlayerDataByChairID(chair_id))
        coroutine.wait(0.5)
    end

    if self.disable_hand then
        return
    end
    local cur_game_play = room_data.options.game_play
    local cur_game_mode = room_data.options.game_mode
    self.playing_aciton_type = action
    local hand_info = self:GetHandInfo(player)
    local anim_info = hand_info:GetAnimPosInfo(chair_id, self.gameTable:GetLookChairID())

    local peng_anim_info = hand_info:GetHandAnimInfo(cur_game_mode == EnumDefine.GameModeType.TaiWan)
    local peng_pos = anim_info.peng_pos
   
    if  cur_game_mode == EnumDefine.GameModeType.TaiWan then
        peng_pos = anim_info.tw_peng_pos
        if hand_info.hand_id == EnumDefine.HandID.UR_CUIXIAOLIN then
            peng_anim_info.root.transform.localScale = Vector3.New(-1,1,1)
        else
            peng_anim_info.root.transform.localScale = Vector3.New(1,1,-1)
        end
    else
        peng_anim_info.root.transform.localScale = Vector3.New(1,1,1)
    end
    cache_vec3:Set(peng_pos.x, peng_pos.y, peng_pos.z)
    local hand_scale_info = hand_info:GetTiteNodeScale()
    local peng_animator = peng_anim_info.animator
    local peng_second_animator = peng_anim_info.second_animator
    local hand_node = peng_anim_info.hand_obj
    local peng_node = peng_anim_info.node

    if cur_game_mode == EnumDefine.GameModeType.TaiWan then
        local orgin_scale = peng_node.localScale
        peng_node.localScale = Vector3(-orgin_scale.x,orgin_scale.y,orgin_scale.z)
    end

    peng_node.parent.localScale = Vector3(hand_scale_info.public_scale/hand_scale_info.default_scale,hand_scale_info.public_scale/hand_scale_info.default_scale,hand_scale_info.public_scale/hand_scale_info.default_scale)

    local mid_pos
    local mid_world_pos
    if #cards == 1 then
        --补杠
        local mid_card = cards[1]
        mid_pos = mid_card:GetPos()
        mid_world_pos = mid_card:GetWorldPos()

    elseif #cards == 3 or action == EMjActionType.ActionBuGang then

        local mid_card = cards[2]
        mid_pos = mid_card:GetPos()
        mid_world_pos = mid_card:GetWorldPos()
       
    else
        --4个
        local mid_card1 = cards[2]
        local mid_card2 = cards[3]
        local pos1 = mid_card1:GetPos()
        local pos2 = mid_card2:GetPos()
        local world_pos1 = mid_card1:GetWorldPos()
        local world_pos2 = mid_card2:GetWorldPos()
        mid_pos = Vector3.New(pos1.x + ((pos2.x - pos1.x) / 2), pos1.y + pos1.y + ((pos2.y - pos1.y) / 2), pos1.z + ((pos2.z - pos1.z) / 2))
        mid_world_pos = Vector3.New(world_pos1.x + ((world_pos2.x - world_pos1.x) / 2), world_pos1.y + ((world_pos2.y - world_pos1.y) / 2), world_pos1.z + ((world_pos2.z - world_pos1.z) / 2))
    end

    self:AddHandAnimPos(chair_id, cache_vec3, mid_pos, GameParam.MjDiscardScale)
    hand_node.transform.localPosition = cache_vec3
    hand_node.transform.localEulerAngles = anim_info.rot

    local clone_cards = {}
    for _, card in ipairs(cards) do
        local cardGo = self:GetMjTile()
        self:ShowTileFlag(cardGo, card:GetFlag(), EMjTileNode.Discard)
        cardGo.transform.parent = peng_node
        local src_pos = card:GetPos()

        if #cards == 1 and cur_game_mode == EnumDefine.GameModeType.TaiWan and action == EMjActionType.ActionBuGang then
            cardGo.transform.localPosition = cache_vec3:Set(src_pos.x - mid_pos.x, mid_pos.y, src_pos.z - mid_pos.z)
        else
            cardGo.transform.localPosition = cache_vec3:Set(src_pos.x - mid_pos.x, src_pos.y - mid_pos.y, src_pos.z - mid_pos.z)
        end

        cardGo.transform.localEulerAngles = card.cardTrans.localEulerAngles
        cardGo.transform.localScale = cache_vec3:Set(1, 1, 1)
        table.insert(clone_cards, cardGo)
        --显示阴影      
        local dataBinder = LuaDataBinderComp.GetOrAdd(cardGo)
        local shadow_idx = card.shadow_idx
        if shadow_idx ~= nil and shadow_idx > 0 then
            dataBinder.shadows[shadow_idx - 1]:SetActive(true)
        else
            logWarn("ShowActionCor shadow_idx error %s", shadow_idx)
        end
    end

    hand_node.gameObject:SetActive(true)
    peng_animator:Play("hand_peng")
    if peng_second_animator then
        peng_second_animator:Play("hand_peng")
        peng_second_animator:Update(0)
    end
    peng_animator:Update(0)

    SoundManager.Play(EnumDefine.SoundName.GameChiPengGang, SoundType.GameAct)

    --特效
    coroutine.wait(0.2)
    --装饰品鸣牌特效 2026.5.26
    ---@type BagpackModel
    local enter_room_data = self.componentOwner:GetEnterRoomData()
    local mingpai_eff_id = self.normalGameModel:GetMyShowIdByItemTypeData(enter_room_data,EnumDefine.ItemType.MingpaiEff)
    local _,mingpaiResName2 = CommonHelper.GetCurMingpaiEffResName(mingpai_eff_id)
    local effect_go = GameModules.EffectMgr:GetEffect(mingpaiResName2)
    effect_go.transform.position = cache_vec3:Set(mid_world_pos.x, 0, mid_world_pos.z)
    effect_go.transform.eulerAngles = actionCard.cardTrans.parent.eulerAngles
    local effTime = CommonHelper.GetCurMingpaiEffPlayTime(mingpai_eff_id) or 0.4
    coroutine.wait(effTime)
    GameModules.EffectMgr:DestroyEffectByGo(effect_go, mingpaiResName2)

    for _, card in ipairs(cards) do
        card:ShowCard(true)
    end
    for _, cardGo in ipairs(clone_cards) do
        self:DestroyMjTile(cardGo)
    end
    hand_node.gameObject:SetActive(false)

    hand_info:CacheHandAnimInfo(peng_anim_info)
    self.playing_aciton_type = nil
end

function M:DiceAnimCor(chair_id, player)
    SoundManager.Play(EnumDefine.SoundName.GameStartDice, SoundType.Extension)
    local hand_info = self:GetHandInfo(player)
    local look_chair_id = self.gameTable:GetLookChairID()
    local anim_info = hand_info:PlayDiceAnim(chair_id, look_chair_id)
    coroutine.wait(1)
    hand_info:HideDiceAnim(anim_info)
end

function M:OnDiceAnim(chair_id, player)
    if self.disable_anim then
        return
    end
   self.cor_tab:AppendFun(self.DiceAnimCor, self, chair_id, player)
end

function M:OnShowActionPeng(player, cards, pengCard)
    if self.disable_anim then
        return
    end
    if not self.disable_hand then
        for _, card in ipairs(cards) do
            card:ShowCard(false)
        end
    end
    self.cor_tab:AppendFun(self.ShowActionCor, self, EMjActionType.ActionPeng, player, cards, pengCard)
end

function M:OnShowActionChi(player, cards, actionType, chiCard)
    
    if self.disable_anim then
        return
    end
    if not self.disable_hand then
        for _, card in ipairs(cards) do
            card:ShowCard(false)
        end
    end
    self.cor_tab:AppendFun(self.ShowActionCor, self, actionType, player, cards, chiCard)
end


function M:OnShowActionAnGang(player, cards)
    
    if self.disable_anim then
        return
    end
    --自动杠的时候 需要等摸牌动画播放结束后再播放杠的动作
    if not self.disable_hand then
        for _, card in ipairs(cards) do
            card:ShowCard(false)
        end
    end

    self.cor_tab:AppendFun(self.ShowActionCor, self, EMjActionType.ActionAnGang, player, cards, cards[2])
end

function M:OnShowActionMingGang(player, cards)
    
    if self.disable_anim then
        return
    end

    if not self.disable_hand then
        for _, card in ipairs(cards) do
            card:ShowCard(false)
        end
    end
    self.cor_tab:AppendFun(self.ShowActionCor, self, EMjActionType.ActionMingGang, player, cards, cards[2])
end

function M:OnShowActionBuGang(player, cards, bugangCard)
    if self.disable_anim then
        return
    end

    if not self.disable_hand then
        for _, card in ipairs(cards) do
            card:ShowCard(false)
        end
    end
    self.cor_tab:AppendFun(self.ShowActionCor, self, EMjActionType.ActionBuGang, player, cards, bugangCard)
end

--[[
    拔北动作
]]
function M:ShowActionPullNorthCor(player, cards)
    local chair_id = player:GetChairID()
    while(self.chair_id_to_player_status[chair_id].is_pull_north) do
        coroutine.wait(0.1)
    end
    self.chair_id_to_player_status[chair_id].is_pull_north = true
    local chair_id = player:GetChairID()
    self:PlayActionAudio(chair_id, EMjActionType.ActionPullNorth)

    if not self.disable_effect then
        Event.Brocast(InternalEvt.show_room_anim, EMjActionType.ActionPullNorth, chair_id, self.gameTable:GetLookChairID(), self.componentOwner:GetPlayerDataByChairID(chair_id))
        coroutine.wait(0.3)
    end
    if self.disable_hand then
        self.chair_id_to_player_status[chair_id].is_pull_north = false
        return
    end
    local card = cards[1]
    --hand_bobei
    local cardGo = self:GetMjTile()
    local cardTrans = cardGo.transform
    self:ShowTileFlag(cardGo, card:GetFlag(), EMjTileNode.Discard)
    local cardDataBinder = LuaDataBinderComp.GetOrAdd(cardGo)
    if card.is_moqie_tips then
        GameHelper.UpdateCardColor(cardDataBinder, GameParam.MoQieColorTypeUse, card:GetFlag())
    end

    local pos = card.pos
    local src_local_angles = card.cardTrans.localEulerAngles


    local hand_info = self:GetHandInfo(player)
    local hand_scale_info = hand_info:GetTiteNodeScale()
    local pos_info = hand_info:GetAnimPosInfo(chair_id, self.gameTable:GetLookChairID())

    local animName = "hand_bobei"
    local hand_anim_info = hand_info:GetHandAnimInfo()
    local out_card_animtor = hand_anim_info.animator
    local out_card_second_animator = hand_anim_info.second_animator

    local hand_node = hand_anim_info.hand_obj
    hand_info:SetPullNorthHand(hand_anim_info)
    hand_anim_info.node.parent.localScale = Vector3(hand_scale_info.pullnorth_scale/hand_scale_info.default_scale,hand_scale_info.pullnorth_scale/hand_scale_info.default_scale,hand_scale_info.pullnorth_scale/hand_scale_info.default_scale)

    FunctionUtil.setParent(cardTrans, hand_anim_info.node)
   
    cardTrans.localScale = cache_vec3:Set(1, 1, 1)
    cardTrans.localPosition = cache_vec3:Set(0, 0, 0)
    cardTrans.localEulerAngles = src_local_angles
    hand_node.gameObject:SetActive(true)

    local localPos = pos_info.pullnorth_pos
    cache_vec3:Set(localPos.x, localPos.y, localPos.z)
    self:AddHandAnimPos(chair_id, cache_vec3, pos, GameParam.MjDiscardScale)
    local anim_root = hand_node.transform
    anim_root.localEulerAngles = pos_info.rot
    anim_root.localPosition = cache_vec3
    out_card_animtor:Play(animName)
    if out_card_second_animator ~= nil then
        out_card_second_animator:Play(animName)
        out_card_second_animator:Update(0)
    end


    out_card_animtor:Update(0)
    
    local t = 0.7
    local cur_anim_state_info = out_card_animtor:GetCurrentAnimatorStateInfo(0)
    if cur_anim_state_info ~= nil then
        t = cur_anim_state_info.length
    end

    local wait_t = 0.5
    cardDataBinder.shadows[1]:SetActive(true)
    local sound_wait_t = 0.2
    coroutine.wait(sound_wait_t)
    SoundManager.Play(EnumDefine.SoundName.GameOutCard, SoundType.GameAct)
    coroutine.wait(wait_t - sound_wait_t)
    
    coroutine.wait(t - wait_t)
    anim_root.gameObject:SetActive(false)
    hand_info:CacheHandAnimInfo(hand_anim_info)
    card:ShowCard(true)
    self:DestroyMjTile(cardGo)
    self.chair_id_to_player_status[chair_id].is_pull_north = false
end

function M:OnShowActionPullNorth(player, cards)
    if self.disable_anim then
        return
    end
    if not self.disable_hand then
        for _, card in ipairs(cards) do
            card:ShowCard(false)
        end
    end
    self.cor_tab:AppendFun(self.ShowActionPullNorthCor, self, player, cards)
end

--补花动作
function M:OnShowActionBuHuaCor(player, cards)
    log("执行补花动作")

    local chair_id = player:GetChairID()
    while(self.chair_id_to_player_status[chair_id].is_bu_hua) do
        coroutine.wait(0.1)
    end
    self.chair_id_to_player_status[chair_id].is_bu_hua = true
    local chair_id = player:GetChairID()
    -- self:PlayActionAudio(chair_id, EMjActionType.ActionPullNorth)

    if not self.disable_effect then
        Event.Brocast(InternalEvt.show_room_anim, EMjActionType.ActionBuHua, chair_id, self.gameTable:GetLookChairID(), self.componentOwner:GetPlayerDataByChairID(chair_id))
        coroutine.wait(0.3)
    end
    if self.disable_hand then
        self.chair_id_to_player_status[chair_id].is_bu_hua = false
        return
    end

    local mid_pos
    local mid_world_pos

    local mid_card = cards[1]
    mid_pos = mid_card:GetPos()
    mid_world_pos = mid_card:GetWorldPos()

    local hand_info = self:GetHandInfo(player)
    local hand_scale_info = hand_info:GetTiteNodeScale()
    local pos_info = hand_info:GetAnimPosInfo(chair_id, self.gameTable:GetLookChairID())

    local animName = "hand_bobei"
    local hand_anim_info = hand_info:GetHandAnimInfo()
    local out_card_animtor = hand_anim_info.animator
    local out_card_second_animator = hand_anim_info.second_animator

    local hand_node = hand_anim_info.hand_obj
    hand_info:SetPullNorthHand(hand_anim_info)
    hand_anim_info.node.parent.localScale = Vector3(-hand_scale_info.pullnorth_scale/hand_scale_info.default_scale,hand_scale_info.pullnorth_scale/hand_scale_info.default_scale,hand_scale_info.pullnorth_scale/hand_scale_info.default_scale)

    local bu_hua_node = hand_anim_info.node
    local orgin_scale = bu_hua_node.localScale
    if hand_info:IsPandaHand() then
        bu_hua_node.localScale = Vector3(orgin_scale.x,orgin_scale.y,orgin_scale.z)
    else
        bu_hua_node.localScale = Vector3(-orgin_scale.x,orgin_scale.y,-orgin_scale.z)
    end
        
    local clone_cards = {}

    for _,card in ipairs(cards) do
        local cardGo = self:GetMjTile()
        self:ShowTileFlag(cardGo,card:GetFlag(),EMjTileNode.Discard)
        cardGo.transform.parent = bu_hua_node
        local src_pos = card:GetPos()
        cardGo.transform.localPosition = cache_vec3:Set(src_pos.x - mid_pos.x, src_pos.y - mid_pos.y, src_pos.z - mid_pos.z)
        cardGo.transform.localEulerAngles = card.cardTrans.localEulerAngles
        cardGo.transform.localScale = cache_vec3:Set(1, 1, 1)
        table.insert(clone_cards, cardGo)

        --显示阴影
        local dataBinder = LuaDataBinderComp.GetOrAdd(cardGo)
        local shadow_idx = card.shadow_idx
        if shadow_idx ~= nil and shadow_idx > 0 then
            dataBinder.shadows[shadow_idx - 1]:SetActive(true)
        else
            logWarn("ShowActionCor shadow_idx error %s", shadow_idx)
        end
        GameHelper.UpdateCardColor(dataBinder, GameParam.MoQieColorTypeUse, card:GetFlag())
    end

    hand_node.gameObject:SetActive(true)
    local localPos = pos_info.pullhua_pos


    cache_vec3:Set(localPos.x, localPos.y, localPos.z)
    self:AddHandAnimPos(chair_id, cache_vec3, mid_pos, GameParam.MjDiscardScale)
    local anim_root = hand_node.transform
    anim_root.localEulerAngles = pos_info.rot
    anim_root.localPosition = cache_vec3
    local lc_scale = anim_root.localScale
    if hand_info:IsPandaHand() then
        lc_scale.z = -lc_scale.z
    else
        
        lc_scale.x = -lc_scale.x
    end
    anim_root.localScale = lc_scale
    out_card_animtor:Play(animName)
    if out_card_second_animator ~= nil then
        out_card_second_animator:Play(animName)
        out_card_second_animator:Update(0)
    end
    out_card_animtor:Update(0)
    
    local t = 0.7
    local cur_anim_state_info = out_card_animtor:GetCurrentAnimatorStateInfo(0)
    if cur_anim_state_info ~= nil then
        t = cur_anim_state_info.length
    end

    local wait_t = 0.5
    local sound_wait_t = 0.2
    coroutine.wait(sound_wait_t)
    SoundManager.Play(EnumDefine.SoundName.GameOutCard, SoundType.GameAct)
    coroutine.wait(wait_t - sound_wait_t)
    coroutine.wait(t - wait_t)
    for k,card in ipairs(cards) do
        card:ShowCard(true)
    end
    for k,cardGo in ipairs(clone_cards) do
        self:DestroyMjTile(cardGo)
    end
    anim_root.gameObject:SetActive(false)
    hand_info:CacheHandAnimInfo(hand_anim_info)
    self.chair_id_to_player_status[chair_id].is_bu_hua = false
end

--拔悠动作
function M:OnShowActionPullYouCor(player,cards)


    local chair_id = player:GetChairID()
    while(self.chair_id_to_player_status[chair_id].is_pull_you) do
        coroutine.wait(0.1)
    end
    self.chair_id_to_player_status[chair_id].is_pull_you = true
    local chair_id = player:GetChairID()
    self:PlayActionAudio(chair_id, EMjActionType.ActionPullYou)

    if not self.disable_effect then
        Event.Brocast(InternalEvt.show_room_anim, EMjActionType.ActionPullYou, chair_id, self.gameTable:GetLookChairID(), self.componentOwner:GetPlayerDataByChairID(chair_id))
        coroutine.wait(0.3)
    end
    if self.disable_hand then
        self.chair_id_to_player_status[chair_id].is_pull_you = false
        return
    end
    local card = cards[1]
    --hand_bobei
    local cardGo = self:GetMjTile()
    local cardTrans = cardGo.transform
    self:ShowTileFlag(cardGo, card:GetFlag(), EMjTileNode.Discard)
    local cardDataBinder = LuaDataBinderComp.GetOrAdd(cardGo)
    if card.is_moqie_tips then
        GameHelper.UpdateCardColor(cardDataBinder, GameParam.MoQieColorTypeUse, card:GetFlag())
    end

    local pos = card.pos
    local src_local_angles = card.cardTrans.localEulerAngles


    local hand_info = self:GetHandInfo(player)
    local hand_scale_info = hand_info:GetTiteNodeScale()
    local pos_info = hand_info:GetAnimPosInfo(chair_id, self.gameTable:GetLookChairID())

    local animName = "hand_bobei"
    local hand_anim_info = hand_info:GetHandAnimInfo()
    local out_card_animtor = hand_anim_info.animator
    local out_card_second_animator = hand_anim_info.second_animator

    local hand_node = hand_anim_info.hand_obj
    hand_info:SetPullNorthHand(hand_anim_info)
    hand_anim_info.node.parent.localScale = Vector3(hand_scale_info.pullnorth_scale/hand_scale_info.default_scale,hand_scale_info.pullnorth_scale/hand_scale_info.default_scale,hand_scale_info.pullnorth_scale/hand_scale_info.default_scale)

    FunctionUtil.setParent(cardTrans, hand_anim_info.node)
   
    cardTrans.localScale = cache_vec3:Set(1, 1, 1)
    cardTrans.localPosition = cache_vec3:Set(0, 0, 0)
    cardTrans.localEulerAngles = src_local_angles
    hand_node.gameObject:SetActive(true)

    local localPos = pos_info.pullnorth_pos
    cache_vec3:Set(localPos.x, localPos.y, localPos.z)
    self:AddHandAnimPos(chair_id, cache_vec3, pos, GameParam.MjDiscardScale)
    local anim_root = hand_node.transform
    anim_root.localEulerAngles = pos_info.rot
    anim_root.localPosition = cache_vec3
    out_card_animtor:Play(animName)
    if out_card_second_animator ~= nil then
        out_card_second_animator:Play(animName)
        out_card_second_animator:Update(0)
    end


    out_card_animtor:Update(0)
    
    local t = 0.7
    local cur_anim_state_info = out_card_animtor:GetCurrentAnimatorStateInfo(0)
    if cur_anim_state_info ~= nil then
        t = cur_anim_state_info.length
    end

    local wait_t = 0.5
    cardDataBinder.shadows[1]:SetActive(true)
    local sound_wait_t = 0.2
    coroutine.wait(sound_wait_t)
    SoundManager.Play(EnumDefine.SoundName.GameOutCard, SoundType.GameAct)
    coroutine.wait(wait_t - sound_wait_t)
    
    coroutine.wait(t - wait_t)
    anim_root.gameObject:SetActive(false)
    hand_info:CacheHandAnimInfo(hand_anim_info)
    card:ShowCard(true)
    self:DestroyMjTile(cardGo)
    self.chair_id_to_player_status[chair_id].is_pull_you = false


end

function M:OnShowActionQiangHuaHu(player)

    log("抢花胡")
end

function M:OnShowActionBuHua(player,cards)
    
    if self.disable_anim then
        return
    end

    if not self.disable_hand then
        for _,card in ipairs(cards) do
            card:ShowCard(false)
        end
    end
    self.cor_tab:AppendFun(self.OnShowActionBuHuaCor,self,player,cards)
end

--拔悠
function M:OnShowActionPullYou(player,cards)

    if self.disable_anim then
        return
    end

    if not self.disable_hand then
        for _,card in ipairs(cards) do
           card:ShowCard(false)
        end
    end
    self.cor_tab:AppendFun(self.OnShowActionPullYouCor,self,player,cards)
end

--[[
    移动到private节点，只有lookPrivateNode的牌才需要移动
]]
function M:MoveToPrivateNode(player, action)
    local privateNode = player:GetSrcPrivateNode()
    local hand_count = #player.privateList
    if player.is_kai_lizhi then
        local except_card
        if action == EMjActionType.ActionZiMo then
            except_card = player.privateList[hand_count]
        end
        player:PushHandCard(false, except_card)
    end

    --需要将牌放到private节点
    for _, card in ipairs(player.privateList) do
        if action == EMjActionType.ActionZiMo and _ == hand_count then
        else
            local pos = card.cardTrans.localPosition
            card:ChangeToLockView(false)
            card:SetParent(privateNode)
            card:SetPos(pos)
            card:UpdateCardNode(EMjTileNode.Private)
        end
    end
end

function M:ChangeCardToPrivate(card, privateNode)
    local pos = card.cardTrans.localPosition
    card:ChangeToLockView(false)
    card:SetParent(privateNode)
    card:SetPos(pos)
    card:UpdateCardNode(EMjTileNode.Private)
end

--推倒牌
function M:PushHandCardsCor(player, action, is_big_hu, isDisableHand)
    --牌谱或者观战可能手牌是摊开状态了
    if player.isShareHands and not player.isLook then
        return
    end

    if player.is_kai_lizhi then
        return
    end

    local room_data = self.componentOwner:GetEnterRoomData()
    local game_mode = room_data.options.game_mode

    local privateList
    if game_mode == EnumDefine.GameModeType.Seventeen then
        privateList = player.privateListSeventeen
        -- 处理掉出牌后的理牌
        player.timerTable:StopAll()
        cache_vec3:Set(9999, 0, 0)
        for _, card in ipairs(player.privateList) do
            card:KillTweens()
            card.moveing = false
            card:SetPos(cache_vec3)
        end
        if player.isLook then
            Event.Brocast(InternalEvt.update_seventeen_hand_cards_page_btn, true)
        end
    else
        privateList = player.privateList
    end

    local lookPlayer = self.gameTable:GetLookPlayer()
    if lookPlayer == player then
        self:MoveToPrivateNode(player, action)
    end

    if action == nil then
        player:RevertLastDrawCardSpace();
    end

    if self.disable_hand or isDisableHand then
        local offset_z = GameParam.PrivatePositionHorZ
        local offset_y = GameParam.PrivatePostionHorY
        local rotX = 90
        local rotY = 0
        local rotZ = 0
        for _, card in ipairs(privateList) do
            card:SetLocalAngles(cache_vec3:Set(rotX, rotY, rotZ))
            local pos = card:GetPos()
            card.cardTrans.localPosition = cache_vec3:Set(pos.x , offset_y, offset_z)
            card:ShowShadowBack()
        end
        if not isDisableHand then
            SoundManager.Play(EnumDefine.SoundName.GamePushNoHands, SoundType.Extension)
        end
        return
    end

    --观战状态下会显示
    if player.isShareHands then
        local hand_count = #privateList
        for _, card in ipairs(privateList) do
            if action == EMjActionType.ActionZiMo and _ == hand_count and not self.disable_anim then
            else
                local pos = card:GetPos()
                card.cardTrans.localPosition = cache_vec3:Set(pos.x, 0, 0)
                card.cardTrans.localEulerAngles = cache_vec3:Set(0, 0, 0)
            end
        end
    end

    coroutine.wait(0.3)
    local hand_info = self:GetHandInfo(player)
    local chair_id = player:GetChairID()
    local pos_info = hand_info:GetAnimPosInfo(chair_id, self.gameTable:GetLookChairID())
    local hand_scale_info = hand_info:GetTiteNodeScale()
    local pushcard_anim_info = hand_info:GetHandAnimInfo(true)
    hand_info:SetToMainCamera(pushcard_anim_info)
    local _scale = hand_scale_info.private_scale
    if lookPlayer == player then
        _scale = hand_scale_info.private_scale_look_player
    end

    --左手
    local pushcard_node = pushcard_anim_info.node
    pushcard_node.parent.localScale = Vector3(_scale/hand_scale_info.default_scale,_scale/hand_scale_info.default_scale,_scale/hand_scale_info.default_scale)
    local pushcard_animator = pushcard_anim_info.animator
    local pushcard_second_animator = pushcard_anim_info.second_animator

    local is_tai_wan = false
    local hand_node = pushcard_anim_info.hand_obj
    local room_data = self.componentOwner:GetEnterRoomData()
    hand_node.transform.localPosition = pos_info.pushcard_pos
    if room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then 
        local origin_pos = Vector3.New(pos_info.pushcard_pos.x,pos_info.pushcard_pos.y,pos_info.pushcard_pos.z)
        
        local firstPos = privateList[1]:GetPos()
        local scale = 1
        if action == EMjActionType.ActionZiMo then
            scale = _scale/hand_scale_info.private_scale
        else
            scale = _scale;
        end
        self:AddHandAnimPos(chair_id, origin_pos, firstPos, scale)
        is_tai_wan = true
        hand_node.transform.localPosition = origin_pos
    end

    hand_node.transform.localEulerAngles = pos_info.rot
    --左手需要翻转
    hand_info:SetPushCardLeftHand(pushcard_anim_info)
    hand_node.gameObject:SetActive(true)

    pushcard_animator:Play("hand_pushcard")
    if pushcard_second_animator then
        pushcard_second_animator:Play("hand_pushcard")
        pushcard_second_animator:Update(0)
    end
    pushcard_animator:Update(0)

    --右手
    local pushcard_right_anim_info = hand_info:GetHandAnimInfo()
    hand_info:SetToMainCamera(pushcard_right_anim_info)
    local pushcard_right_animator = pushcard_right_anim_info.animator
    local pushcard_right_second_animator = pushcard_right_anim_info.second_animator
    local right_hand_node = pushcard_right_anim_info.hand_obj
    cache_vec3:Set(pos_info.pushcard_right_pos.x, pos_info.pushcard_right_pos.y, pos_info.pushcard_right_pos.z)
    local lastCardPos = privateList[#privateList]:GetPos()
    if action == EMjActionType.ActionZiMo and #privateList > 1 then
        lastCardPos = privateList[#privateList-1]:GetPos()
    end
    --if #privateList <= 2 and #privateList > 0 and action == EMjActionType.ActionZiMo then
    --    lastCardPos = privateList[1]:GetPos()
    --end
    local scale = 1
    if action == EMjActionType.ActionZiMo then
        scale = _scale--/hand_scale_info.private_scale
    else
        scale = _scale;
    end

    self:AddHandAnimPos(chair_id, cache_vec3, lastCardPos, scale)
    right_hand_node.transform.localPosition = cache_vec3;
    right_hand_node.transform.localEulerAngles = pos_info.rot
    right_hand_node.gameObject:SetActive(true)
    pushcard_right_animator:Play("hand_pushcard")
    if pushcard_right_second_animator then
        pushcard_right_second_animator:Play("hand_pushcard")
        pushcard_right_second_animator:Update(0)
    end
    pushcard_right_animator:Update(0)

    local hand_count = #privateList
    for _, card in ipairs(privateList) do
        if action == EMjActionType.ActionZiMo and _ == hand_count and not self.disable_anim then
            --自摸最后一张牌不用推到了
        else
            local pos = card:GetPos()
            card.cardTrans.parent = pushcard_node
            if not is_tai_wan then
                card.cardTrans.localPosition = pos
            end
            card.cardTrans.localEulerAngles = cache_vec3:Set(0, 0, 0)
            card.cardTrans.localScale = cache_vec3:Set(1, 1, 1)
        end
    end

    --coroutine.wait(0.0)
    SoundManager.Play(EnumDefine.SoundName.GamePushHands, SoundType.Extension)

    coroutine.wait(0.5)
    --顯示陰影
    for _, card in ipairs(privateList) do
        if action == EMjActionType.ActionZiMo and _ == hand_count and not self.disable_anim then
            --自摸最后一张牌不用推到了
        else
            card:ShowShadowBack()
        end
    end

    coroutine.wait(0.8)

    local privateNode = player:GetSrcPrivateNode()
    for _, card in ipairs(privateList) do
        if action == EMjActionType.ActionZiMo and _ == hand_count and not self.disable_anim then
            --自摸最后一张牌不用推到了
        else
            local worldPos = card.cardTrans.position
            card.cardTrans.parent = privateNode
            card.cardTrans.position = worldPos
        end
    end

    hand_info:ResetAnimInfo(pushcard_anim_info)
    hand_node:SetActive(false)
    right_hand_node:SetActive(false)
    hand_info:CacheHandAnimInfo(pushcard_anim_info)
    hand_info:CacheHandAnimInfo(pushcard_right_anim_info)
end


function M:OnShowHuActionCor2(player,action,is_big_hu)
    coroutine.wait(0.3)
    self:PlayActionAudio(player:GetChairID(), action, self.game_end_data.is_show_chi_hu,nil,is_big_hu)
    if not self.disable_effect then
        Event.Brocast(InternalEvt.show_room_anim, action, player:GetChairID(), self.gameTable:GetLookChairID(), self.componentOwner:GetPlayerDataByChairID(player:GetChairID()), self.game_end_data.is_show_chi_hu)
    end
end

--play_params:播放参数
function M:OnShowHuActionCor(player, action, is_big_hu,play_params, isYiMan)

    self.hupai_player = player;
    self.player_hupai = nil;
    if not self.disable_anim and play_params.play_effect then
        -- local player_data = self.componentOwner:GetPlayerDataByChairID(player:GetChairID())
        local special_effect_id = play_params.effect_id
        local hu_effect_name = play_params.effect_res
        local eff_audio_name = play_params.effect_audio
        local hu_effect_time = play_params.hu_effect_time
        if action == EMjActionType.ActionChiHu then
            --吃胡为先播放特效，再推开手牌
        
            local huCard = player.huCard
            if huCard == nil then
                huCard = self.gameTable.lastOutCard
            end
            self.player_hupai = huCard;
            local offset_y = 0
            local hu_parent = huCard.cardTrans.parent
            local hu_card_world_pos = huCard:GetWorldPos()
            huCard.cardTrans.position = cache_vec3:Set(hu_card_world_pos.x, hu_card_world_pos.y + offset_y, hu_card_world_pos.z)

            if isYiMan then
                self:PlayYiManEffect(huCard)
            else
                local cameraEffect = self.componentOwner:GetComponent(EGameCmptType.CameraEffect)
                local hu_effect_go = GameModules.EffectMgr:GetEffect(hu_effect_name, special_effect_id)
                local hu_card_world_pos = huCard:GetWorldPos()
                hu_effect_go.transform.position = hu_card_world_pos
                local camera_effect_ele = nil
                local camera_effect_go = nil
                local ex_foucs_hu_card_go = nil
                if special_effect_id == 16026 then
                     camera_effect_go = GameModules.EffectMgr:GetEffect("HuEffectCamera")
                    local ele = CommonHelper.GetUIElemBinder(camera_effect_go)
                    ele.aniamtor:Play("Camera_Hu_GHlinkage_FX")
                    camera_effect_ele = ele
                    cameraEffect:PlayAnimation("Camera_Hu_GHlinkage_FX")
                    local effect_ele = CommonHelper.GetUIElemBinder(hu_effect_go)
                    effect_ele.eventTrigger.luaFunc = function(event_idx)
                        if event_idx == 1 then
                            self.componentOwner.mjTableGo:SetActive(false)
                            self.componentOwner.elemsBinder.table_middle:SetActive(false)
                        end
                        if event_idx == 2 then
                            self.componentOwner.mjTableGo:SetActive(true)
                            self.componentOwner.elemsBinder.table_middle:SetActive(true)
                        end
                    end
                    ex_foucs_hu_card_go = effect_ele.majChngFX
                elseif special_effect_id == 16030 then
                    local effect_ele = CommonHelper.GetUIElemBinder(hu_effect_go)
                    local ele = CommonHelper.GetUIElemBinder(effect_ele.huEffectCamera)
                    ele.aniamtor:Play("anim_ltt_hp_Fengmingjiutian_FH_HB_00")
                    camera_effect_ele = ele
                    cameraEffect:PlayAnimation("anim_ltt_hp_Fengmingjiutian_FH_HB_MinCame")
                    --[[
                    effect_ele.eventTrigger.luaFunc = function(event_idx)
                        if event_idx == 1 then
                            self.componentOwner.mjTableGo:SetActive(false)
                            self.componentOwner.elemsBinder.table_middle:SetActive(false)
                        end
                        if event_idx == 2 then
                            self.componentOwner.mjTableGo:SetActive(true)
                            self.componentOwner.elemsBinder.table_middle:SetActive(true)
                        end
                    end]]
                    ex_foucs_hu_card_go = effect_ele.majChngFX
                end

                if special_effect_id == 16029 then ---321.4 -221.01
                    local ele = CommonHelper.GetUIElemBinder(hu_effect_go)
                    ele.spineRoot.transform.localPosition = Vector3.New(-4,0.7999794,-540)
                    self.timerTable:Append(function ()
                     
                        ele.spineRoot.transform:DOMove(Vector3.New(0,0.1691699,0),0.5)
                    end,1.2,1)
                end

                --有特殊表现脚本的特效，特殊逻辑写在脚本里，这里只调钩子
                local hu_effect_action = self:CreateHuEffectAction(special_effect_id, {
                    effect_go     = hu_effect_go,
                    card_go       = huCard.cardGo,
                    hu_card       = huCard,
                    world_pos     = hu_card_world_pos,
                    camera_effect = cameraEffect,
                    action        = action,
                    player        = player,
                    is_big_hu     = is_big_hu,  --满贯以上（和大胡判定同口径）
                })
                --播放特效音效
                if not hu_effect_action:OnPlayAudio() then
                    SoundManager.Play(eff_audio_name, SoundType.GameAct)
                end
                --不同的特效，有不同的操作方式
                local cur_doisplay_model = self:MakeEffectDisplay(special_effect_id,hu_effect_go,huCard.cardGo,huCard)
                if ex_foucs_hu_card_go then
                    ex_foucs_hu_card_go.transform.position = hu_card_world_pos
                end
                self.hu_effect_go = hu_effect_go
                self.hu_effect_name = hu_effect_name
                coroutine.wait(hu_effect_time)
                if camera_effect_ele then
                    cameraEffect:PlayAnimation("MainCamera_Default")
                    if camera_effect_go then
                        GameModules.EffectMgr:DestroyEffectByGo(camera_effect_go, "HuEffectCamera")   
                    end
                end
                hu_effect_action:OnFinish()
                self:RemoveHuEffectAction(hu_effect_action)

                self.timerTable:Append(function()
                    if cur_doisplay_model == EffectDisplayModel.CardFlyAndCenterBoom then
                        huCard.cardTrans.parent = hu_parent
                        huCard.cardTrans.position = hu_card_world_pos
                    end
                    GameModules.EffectMgr:DestroyEffectByGo(hu_effect_go, hu_effect_name)
                    self:ClearHuEffectGoCache()
                end, 5 + hu_effect_time, 1)

                self.timerTable:Append(function()
                    huCard.cardTrans.position = hu_card_world_pos
                end, 0.7, 1)

                self:PushHandCardsCor(player, action, is_big_hu)
            end

        elseif action == EMjActionType.ActionBaXianGuoHai then
            
            local huCard = player:GetLastHuaCard()
            local hu_parent = huCard.cardTrans.parent
            local hu_effect_go = GameModules.EffectMgr:GetEffect(hu_effect_name, special_effect_id)
            local hu_card_world_pos = huCard:GetWorldPos()
            hu_effect_go.transform.position = hu_card_world_pos
            local cameraEffect = self.componentOwner:GetComponent(EGameCmptType.CameraEffect)
            local camera_effect_go = nil
            local camera_effect_ele = nil
            local ex_foucs_hu_card_go = nil
            if special_effect_id == 16026 then
                camera_effect_go = GameModules.EffectMgr:GetEffect("HuEffectCamera")
                local ele = CommonHelper.GetUIElemBinder(camera_effect_go)
                ele.aniamtor:Play("Camera_Hu_GHlinkage_FX")
                camera_effect_ele = ele
                cameraEffect:PlayAnimation("Camera_Hu_GHlinkage_FX")

                local effect_ele = CommonHelper.GetUIElemBinder(hu_effect_go)
                effect_ele.eventTrigger.luaFunc = function(event_idx)
                    if event_idx == 1 then
                        self.componentOwner.mjTableGo:SetActive(false)
                        self.componentOwner.elemsBinder.table_middle:SetActive(false)
                    end
                    if event_idx == 2 then
                        self.componentOwner.mjTableGo:SetActive(true)
                        self.componentOwner.elemsBinder.table_middle:SetActive(true)
                    end
                end
                ex_foucs_hu_card_go = effect_ele.majChngFX
            elseif special_effect_id == 16030 then
                local effect_ele = CommonHelper.GetUIElemBinder(hu_effect_go)
                local ele = CommonHelper.GetUIElemBinder(effect_ele.huEffectCamera)
                ele.aniamtor:Play("anim_ltt_hp_Fengmingjiutian_FH_HB_00")
                camera_effect_ele = ele
                cameraEffect:PlayAnimation("anim_ltt_hp_Fengmingjiutian_FH_HB_MinCame")
                --[[
                effect_ele.eventTrigger.luaFunc = function(event_idx)
                    if event_idx == 1 then
                        self.componentOwner.mjTableGo:SetActive(false)
                        self.componentOwner.elemsBinder.table_middle:SetActive(false)
                    end
                    if event_idx == 2 then
                        self.componentOwner.mjTableGo:SetActive(true)
                        self.componentOwner.elemsBinder.table_middle:SetActive(true)
                    end
                end]]
                ex_foucs_hu_card_go = effect_ele.majChngFX
            end

            if special_effect_id == 16029 then ---321.4 -221.01
                local ele = CommonHelper.GetUIElemBinder(hu_effect_go)
                ele.spineRoot.transform.localPosition = Vector3.New(-4,0.7999794,-540)
                self.timerTable:Append(function ()
                 
                    ele.spineRoot.transform:DOMove(Vector3.New(0,0.1691699,0),0.5)
                end,1.2,1)
            end

            --有特殊表现脚本的特效，特殊逻辑写在脚本里，这里只调钩子
            local hu_effect_action = self:CreateHuEffectAction(special_effect_id, {
                effect_go     = hu_effect_go,
                card_go       = huCard.cardGo,
                hu_card       = huCard,
                world_pos     = hu_card_world_pos,
                camera_effect = cameraEffect,
                action        = action,
                player        = player,
                is_big_hu     = is_big_hu,  --满贯以上（和大胡判定同口径）
            })
            --播放特效音效
            if not hu_effect_action:OnPlayAudio() then
                SoundManager.Play(eff_audio_name, SoundType.GameAct)
            end
            --不同的特效，有不同的操作方式
            local cur_doisplay_model = self:MakeEffectDisplay(special_effect_id,hu_effect_go,huCard.cardGo,huCard)

            if ex_foucs_hu_card_go then
                ex_foucs_hu_card_go.transform.position = hu_card_world_pos
            end
            self.hu_effect_go = hu_effect_go
            self.hu_effect_name = hu_effect_name
            coroutine.wait(hu_effect_time)
            if camera_effect_ele then
                cameraEffect:PlayAnimation("MainCamera_Default")
                if camera_effect_go then
                    GameModules.EffectMgr:DestroyEffectByGo(camera_effect_go, "HuEffectCamera")
                end
           
            end
            hu_effect_action:OnFinish()
            self:RemoveHuEffectAction(hu_effect_action)
            self.timerTable:Append(function()
                if cur_doisplay_model == EffectDisplayModel.CardFlyAndCenterBoom then
                    huCard.cardTrans.parent = hu_parent
                    huCard.cardTrans.position = hu_card_world_pos
                end
                GameModules.EffectMgr:DestroyEffectByGo(hu_effect_go, hu_effect_name)
                self:ClearHuEffectGoCache()
            end, 5 + hu_effect_time, 1)

            self.timerTable:Append(function()
                huCard.cardTrans.position = hu_card_world_pos
            end, 0.7, 1)
            
        elseif action == EMjActionType.ActionQiQiang then
            local cameraEffect = self.componentOwner:GetComponent(EGameCmptType.CameraEffect)
            local huCard = player.huCard
            local hu_effect_go = GameModules.EffectMgr:GetEffect(hu_effect_name, special_effect_id)
            local hu_card_world_pos = huCard:GetWorldPos()
            hu_effect_go.transform.position = hu_card_world_pos
            local hu_parent = huCard.cardTrans.parent
            local camera_effect_go = nil
            local camera_effect_ele = nil
            local ex_foucs_hu_card_go = nil
            if special_effect_id == 16026 then
                camera_effect_go = GameModules.EffectMgr:GetEffect("HuEffectCamera")
                local ele = CommonHelper.GetUIElemBinder(camera_effect_go)
                ele.aniamtor:Play("Camera_Hu_GHlinkage_FX")
                camera_effect_ele = ele
                cameraEffect:PlayAnimation("Camera_Hu_GHlinkage_FX")

                local effect_ele = CommonHelper.GetUIElemBinder(hu_effect_go)
                effect_ele.eventTrigger.luaFunc = function(event_idx)
                    if event_idx == 1 then
                        self.componentOwner.mjTableGo:SetActive(false)
                        self.componentOwner.elemsBinder.table_middle:SetActive(false)
                    end
                    if event_idx == 2 then
                        self.componentOwner.mjTableGo:SetActive(true)
                        self.componentOwner.elemsBinder.table_middle:SetActive(true)
                    end
                end
                ex_foucs_hu_card_go = effect_ele.majChngFX
            elseif special_effect_id == 16030 then
                local effect_ele = CommonHelper.GetUIElemBinder(hu_effect_go)
                local ele = CommonHelper.GetUIElemBinder(effect_ele.huEffectCamera)
                ele.aniamtor:Play("anim_ltt_hp_Fengmingjiutian_FH_HB_00")
                camera_effect_ele = ele
                cameraEffect:PlayAnimation("anim_ltt_hp_Fengmingjiutian_FH_HB_MinCame")
                --[[
                effect_ele.eventTrigger.luaFunc = function(event_idx)
                    if event_idx == 1 then
                        self.componentOwner.mjTableGo:SetActive(false)
                        self.componentOwner.elemsBinder.table_middle:SetActive(false)
                    end
                    if event_idx == 2 then
                        self.componentOwner.mjTableGo:SetActive(true)
                        self.componentOwner.elemsBinder.table_middle:SetActive(true)
                    end
                end]]
                ex_foucs_hu_card_go = effect_ele.majChngFX
            end

            if special_effect_id == 16029 then ---321.4 -221.01
                local ele = CommonHelper.GetUIElemBinder(hu_effect_go)
                ele.spineRoot.transform.localPosition = Vector3.New(-4,0.7999794,-540)
                self.timerTable:Append(function ()
                 
                    ele.spineRoot.transform:DOMove(Vector3.New(0,0.1691699,0),0.5)
                end,1.2,1)
            end
            self.hu_effect_go = hu_effect_go
            self.hu_effect_name = hu_effect_name
            --有特殊表现脚本的特效，特殊逻辑写在脚本里，这里只调钩子
            local hu_effect_action = self:CreateHuEffectAction(special_effect_id, {
                effect_go     = hu_effect_go,
                card_go       = huCard.cardGo,
                hu_card       = huCard,
                world_pos     = hu_card_world_pos,
                camera_effect = cameraEffect,
                action        = action,
                player        = player,
                is_big_hu     = is_big_hu,  --满贯以上（和大胡判定同口径）
            })
            --播放特效音效
            if not hu_effect_action:OnPlayAudio() then
                SoundManager.Play(eff_audio_name, SoundType.GameAct)
            end
            --不同的特效，有不同的操作方式
            local cur_doisplay_model = self:MakeEffectDisplay(special_effect_id,hu_effect_go,huCard.cardGo,huCard)

            if ex_foucs_hu_card_go then
                ex_foucs_hu_card_go.transform.position = hu_card_world_pos
            end

            coroutine.wait(hu_effect_time)
            if camera_effect_ele then
                cameraEffect:PlayAnimation("MainCamera_Default")
                if camera_effect_go then
                    GameModules.EffectMgr:DestroyEffectByGo(camera_effect_go, "HuEffectCamera")
                end
              
            end
            hu_effect_action:OnFinish()
            self:RemoveHuEffectAction(hu_effect_action)
            self.timerTable:Append(function()
                if cur_doisplay_model == EffectDisplayModel.CardFlyAndCenterBoom then
                    huCard.cardTrans.parent = hu_parent
                    huCard.cardTrans.position = hu_card_world_pos
                end
                GameModules.EffectMgr:DestroyEffectByGo(hu_effect_go, hu_effect_name)
                self:ClearHuEffectGoCache()
            end, 5 + hu_effect_time, 1)

            self.timerTable:Append(function()
                huCard.cardTrans.position = hu_card_world_pos
            end, 0.7, 1)
        else
            --自摸
            local lookPlayer = self.gameTable:GetLookPlayer()
            if lookPlayer == player and not player.is_kai_lizhi then
                self:MoveToPrivateNode(player, action)
            end

            --自摸为先把胡的牌放下(需要手动作) ,推开手牌，在播放特效
            local huCard = player.huCard
            if huCard == nil then
                huCard = player.privateList[#player.privateList]
            end
            self.player_hupai = huCard;
            local offset_x = GameParam.MjCardW
            local offset_z = GameParam.MjCardH / 4
            offset_x = 0
            offset_z = 0
            local hu_card_pos = huCard:GetPos()
            huCard.cardTrans.parent = player:GetSrcPrivateNode()
            huCard.cardTrans.localEulerAngles = cache_vec3:Set(0, 0, 0)
            huCard:SetPos(cache_vec3:Set(hu_card_pos.x + offset_x, hu_card_pos.y + offset_z, hu_card_pos.z))
            local hu_card_world_pos = huCard.cardTrans.position
            self:ChangeCardToPrivate(huCard, player:GetSrcPrivateNode())
            huCard:ShowShadow(false)
            local hand_info = self:GetHandInfo(player)
            local chair_id = player:GetChairID()
            local zimo_animator
            local second_animator
            local hand_node
            local cardGo = huCard.cardGo
            local hu_parent = cardGo.transform.parent
            local is_add_wait = false
            if not self.disable_hand then
                local pos_info = hand_info:GetAnimPosInfo(chair_id, self.gameTable:GetLookChairID())
                local anim_info = hand_info:GetHandAnimInfo()
                zimo_animator = anim_info.animator
                second_animator = anim_info.second_animator
                hand_node = anim_info.hand_obj
                local zimo_node = anim_info.node
                zimo_node.parent.localScale = Vector3(1,1,1)
                hand_node.transform.localEulerAngles = pos_info.rot
                local zimo_pos = pos_info.zimo_pos
                cache_vec3:Set(zimo_pos.x, zimo_pos.y, zimo_pos.z)

                local scale = GameParam.MjDiscardScale
                self:AddHandAnimPos(chair_id, cache_vec3, hu_card_pos, scale, offset_x, offset_z)
                hand_node.transform.localPosition = cache_vec3

                cardGo.transform.parent = zimo_node
                cardGo.transform.localPosition = cache_vec3:Set(0, 0, 0)
                cardGo.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
                hand_node.gameObject:SetActive(true)
                zimo_animator:Play("hand_zimo",0,0)
                if second_animator then
                    second_animator:Play("hand_zimo",0,0)
                    second_animator:Update(0)
                end
                zimo_animator:Update(0)
                coroutine.wait(0.417)   --另外的时间放在了 is_add_wait 内 0.3 
                is_add_wait = true
            else
                huCard:SetLocalAngles(cache_vec3:Set(90, 0, 0))
            end
            SoundManager.Play(EnumDefine.SoundName.HuZiMo, SoundType.GameAct)
            
            if is_add_wait then
                coroutine.wait(0.2)
                cardGo.transform.parent = hu_parent
                hand_node.gameObject:SetActive(false)
            end
            --等0.3s 间隔拍牌音效和胡牌音效
            coroutine.wait(0.3)
            huCard:ShowShadowBack()

            if isYiMan then
                self:PlayYiManEffect(huCard)
            else
                self.cor_tab:AppendFun(function()
                    self:PushHandCardsCor(player, action, is_big_hu)
                end)

                if not self.disable_hand then
                    coroutine.wait(0.5)
                end

                local hu_effect_go = GameModules.EffectMgr:GetEffect(hu_effect_name, special_effect_id)
                hu_effect_go.transform.position = cardGo.transform.position--hu_card_world_pos--huCard:GetWorldPos()
                local cur_doisplay_model = self:MakeEffectDisplay(special_effect_id,hu_effect_go,cardGo,huCard)
                local cameraEffect = self.componentOwner:GetComponent(EGameCmptType.CameraEffect)
                local camera_effect_ele = nil
                local camera_effect_go = nil
                local ex_foucs_hu_card_go = nil
                if special_effect_id == 16026 then
                    camera_effect_go = GameModules.EffectMgr:GetEffect("HuEffectCamera")
                    local ele = CommonHelper.GetUIElemBinder(camera_effect_go)
                    ele.aniamtor:Play("Camera_Hu_GHlinkage_FX")
                    camera_effect_ele = ele
                    cameraEffect:PlayAnimation("Camera_Hu_GHlinkage_FX")
                    local effect_ele = CommonHelper.GetUIElemBinder(hu_effect_go)
                    effect_ele.eventTrigger.luaFunc = function(event_idx)
                        if event_idx == 1 then
                            self.componentOwner.mjTableGo:SetActive(false)
                            self.componentOwner.elemsBinder.table_middle:SetActive(false)
                        end
                        if event_idx == 2 then
                            self.componentOwner.mjTableGo:SetActive(true)
                            self.componentOwner.elemsBinder.table_middle:SetActive(true)
                        end
                    end
                    effect_ele.majChngFX.transform.position = cardGo.transform.position
                elseif special_effect_id == 16030 then
                    local effect_ele = CommonHelper.GetUIElemBinder(hu_effect_go)
                    local ele = CommonHelper.GetUIElemBinder(effect_ele.huEffectCamera)
                    ele.aniamtor:Play("anim_ltt_hp_Fengmingjiutian_FH_HB_00")
                    camera_effect_ele = ele
                    cameraEffect:PlayAnimation("anim_ltt_hp_Fengmingjiutian_FH_HB_MinCame")
                    --[[
                    effect_ele.eventTrigger.luaFunc = function(event_idx)
                        if event_idx == 1 then
                            self.componentOwner.mjTableGo:SetActive(false)
                            self.componentOwner.elemsBinder.table_middle:SetActive(false)
                        end
                        if event_idx == 2 then
                            self.componentOwner.mjTableGo:SetActive(true)
                            self.componentOwner.elemsBinder.table_middle:SetActive(true)
                        end
                    end]]
                    effect_ele.majChngFX.transform.position = cardGo.transform.position
                end

                
                if special_effect_id == 16029 then ---321.4 -221.01
                    local ele = CommonHelper.GetUIElemBinder(hu_effect_go)
                    ele.spineRoot.transform.localPosition = Vector3.New(-4,0.7999794,-540)
                    self.timerTable:Append(function ()
                        ele.spineRoot.transform:DOMove(Vector3.New(0,0.1691699,0),0.5)
                    end,1.2,1)
                end
                self.hu_effect_go = hu_effect_go
                self.hu_effect_name = hu_effect_name
                --有特殊表现脚本的特效，特殊逻辑写在脚本里，这里只调钩子
                local hu_effect_action = self:CreateHuEffectAction(special_effect_id, {
                    effect_go     = hu_effect_go,
                    card_go       = cardGo,
                    hu_card       = huCard,
                    world_pos     = hu_card_world_pos,
                    camera_effect = cameraEffect,
                    action        = action,
                    player        = player,
                    is_big_hu     = is_big_hu,  --满贯以上（和大胡判定同口径）
                })
                if not hu_effect_action:OnPlayAudio() then
                    SoundManager.Play(eff_audio_name, SoundType.GameAct)
                end
                coroutine.wait(hu_effect_time)
                if camera_effect_ele then
                    if camera_effect_go then
                        GameModules.EffectMgr:DestroyEffectByGo(camera_effect_go, "HuEffectCamera")
                    end
                
                    cameraEffect:PlayAnimation("MainCamera_Default")
                end
                hu_effect_action:OnFinish()
                self:RemoveHuEffectAction(hu_effect_action)

                self.timerTable:Append(function()
                    if hand_node ~= nil then
                        hand_node.gameObject:SetActive(false)
                    end
                    if cardGo ~= nil then
                        cardGo.transform.parent = player:GetSrcPrivateNode()
                    end
                    if cur_doisplay_model == EffectDisplayModel.CardFlyAndCenterBoom and cardGo then
                        cardGo.transform.parent = hu_parent
                        cardGo.transform.position = hu_card_world_pos
                    end
                    GameModules.EffectMgr:DestroyEffectByGo(hu_effect_go, hu_effect_name)
                    self:ClearHuEffectGoCache()
                end, 5 + hu_effect_time, 1)
            end
        end
    elseif not self.disable_anim and play_params.play_effect == false then --只有推牌
        if not isYiMan then
            coroutine.wait(play_params.aim_effect_play_done_time)
            self:PushHandCardsCor(player, action, is_big_hu)
        end
    else
        self:PushHandCardsCor(player, action, is_big_hu)
    end
end

function M:OnYiManPlayByEvent()
    print("OnYiManPlayByEvent ", self.player_hupai);
    if  self.player_hupai then
        local cameraEffect = self.componentOwner:GetComponent(EGameCmptType.CameraEffect)
        cameraEffect:PlayYiManEffect(self.player_hupai)
    end
end

function M:PlayYiManEffect(huCard)
    self.timerTable:Append(function()
        local cameraEffect = self.componentOwner:GetComponent(EGameCmptType.CameraEffect)
        cameraEffect:PlayYiManEffect(huCard)
    end, 0, 1)
end

function M:MakeLiZhiEffectDisplay(effect_id,effectGo,cardGo,card)
    local ef_sound_name = nil
    local effect_config =  GameModules.EffectMgr:GetEffectConfig(effect_id)
    if effect_config == nil then
        return
    end

     --这个立直特效有两种表现形式，随机
    if effect_id == 17018 then
        local ele = CommonHelper.GetUIElemBinder(effectGo)
        if ele then
            local val = math.random()
            if val <= 0.5 then
                ele.liZhi_POP_FX:SetActive(true)
                ele.animator1:Update(0)
                ef_sound_name = "se_lizhi_17018_2"
            else
                ele.liZhi_PIPI_FX:SetActive(true)
                ele.animator2:Update(0)
                ef_sound_name ="se_lizhi_17018_1"
            end
        end
    end

    if effect_config.model == EffectDisplayModel.CenterBoom then
        local pos = effect_config.boom_pos
        local ele = CommonHelper.GetUIElemBinder(effectGo)
        if effect_config.boom_go and effect_config.boom_go ~= "" and ele[effect_config.boom_go] then
            local transform = ele[effect_config.boom_go].transform
            transform.position = cache_vec3:Set(pos.x,pos.y,pos.z)
            transform.eulerAngles = cache_vec3:Set(0,0,0)
        end
    end
    return ef_sound_name
end

function M:MakeEffectDisplay(effect_id,effectGo,cardGo,huCard)
    local effect_config =  GameModules.EffectMgr:GetEffectConfig(effect_id)
    if effect_config == nil then
        return 
    end
    if effect_config.model == EffectDisplayModel.CenterBoom then
        local pos = effect_config.boom_pos
        local ele = CommonHelper.GetUIElemBinder(effectGo)
        if effect_config.boom_go and effect_config.boom_go ~= "" and ele[effect_config.boom_go] then
            ele[effect_config.boom_go].transform.position = cache_vec3:Set(pos.x,pos.y,pos.z)
        end

        if effect_config.fouse_card and effect_config.fouse_card ~= "" then
            local follow_go = ele[effect_config.fouse_card]
            if follow_go then
                follow_go.transform.position = cardGo.transform.position
            end
        end

        if effect_config.card_go and effect_config.card_go ~= "" then
            local card_go = ele[effect_config.card_go]
            local dataBinder = LuaDataBinderComp.GetOrAdd(card_go)

            local flag = huCard.flag

            if flag == 0 or GameHelper.IsBaiBan(flag) then
                dataBinder.textureCmp.gameObject:SetActive(false)
            else
                local huCardDataBinder = LuaDataBinderComp.GetOrAdd(cardGo)
                dataBinder.texMeshRender.sharedMaterial = huCardDataBinder.texMeshRender.sharedMaterial
                dataBinder.textureCmp.texInfoName = huCardDataBinder.textureCmp.texInfoName

                dataBinder.textureCmp.gameObject:SetActive(true)
                dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
            end
        end

    elseif effect_config.model == EffectDisplayModel.CardFlyAndCenterBoom then
        local pos = effect_config.boom_pos
        local flynode = effect_config.flynode
        local ele = CommonHelper.GetUIElemBinder(effectGo)
        if ele then
            local fly_trans = (flynode and flynode ~= "") and ele[flynode] or nil
            if fly_trans then
                cardGo.transform.parent = fly_trans
                cardGo.transform.localPosition = Vector3.New(0,0,0)
            end
            if ele.boom and pos.x then
                ele.boom.transform.position = cache_vec3:Set(pos.x,pos.y,pos.z)
            end
        end
    end 

    return effect_config.model
end

--胡牌统一放到game_end中处理
function M:OnActionZiMo(player)
    self.game_end_data = nil
end

function M:OnActionChiHu(player)
    self.game_end_data = nil
end

function M:OnShowActionGameEnd(player)
    --不用处理了，直接在GameEnd消息里面统一处理推牌
end

function M:OnActionGagnBaoPaiBrc(data)
    
end

function M:DoActionDrawCard(player, card)
    card:ShowCard(false)
    card:SetIsDrawCardAnim(true)
    local cardGo = self:GetMjTile()
    local cardTrans = cardGo.transform
    local mjTileNode = EMjTileNode.Private
    if card.is_lock_view then
        mjTileNode = EMjTileNode.LockNode
    end
    local dataBinder = self:ShowTileFlag(cardGo, card:GetFlag(), mjTileNode)
    --显示阴影
    if not card.is_lock_view then
        if card.cardTrans.localEulerAngles.x <= 0 and (not player.is_kai_lizhi) then
            card:ShowShadow(true,ShadowPos.Bottom)
        else
            card:ShowShadow(true,ShadowPos.Back)
        end
    end

    cardTrans.parent = card.cardTrans.parent
    cardTrans.localEulerAngles = card.cardTrans.localEulerAngles
    cardTrans.localScale = card.cardTrans.localScale
    

    local src_pos = card:GetPos()
    local move_t = 0.1

    if card.is_lock_view then
        move_t = 0.3
        cache_vec3:Set(src_pos.x, GameParam.MjCardH, src_pos.z)
        cardTrans.localPosition = cache_vec3
        --摸牌动画
        cache_vec3:Set(src_pos.x, src_pos.y, src_pos.z)
        cardTrans:DOLocalMove(cache_vec3, move_t)
    else
        cache_vec3:Set(src_pos.x, 0, -GameParam.MjCardH / 8)
        cardTrans.localPosition = cache_vec3
        --摸牌动画
        cache_vec3:Set(src_pos.x, 0, 0)
        cardTrans:DOLocalMove(cache_vec3, move_t)
    end

    self.timerTable:Append(function()
        cardTrans.parent = nil
        csharp.Util.SetLayer(cardGo, EMjLayer.MjTile)
        self:ShowMjShadow(cardGo, ShadowPos.None)
        self:DestroyMjTile(cardGo)
        if not card.cardGo.activeSelf and not card:IsOutCardAnim() then
            card:ShowCard(true)
        end
        card:SetIsDrawCardAnim(false)
    end, move_t, 1)
end

function M:OnShowActionDrawCard(player, card, is_gang_incard)
    if self.disable_anim then
        return
    end

    --杠牌后的摸牌需要延迟一些，等杠动作播放完成
    if is_gang_incard and self.playing_aciton_type ~= nil then
        card:ShowCard(false)
        self.timerTable:Append(function()
            --card:ShowCard(true)
            self:DoActionDrawCard(player, card)
        end, GameParam.GangInCardDelay, 1)
    else
        self:DoActionDrawCard(player, card)
    end
    
    --cardTrans:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, 0), 0.3)
end

function M:PlayLizhiBgmCor(audio_name)
    coroutine.wait(1)
    local is_game_start = self.componentOwner:IsCMDGameStart()
    if not SoundManager.IsPlayBgMusic(audio_name) and is_game_start ~= false then
        SoundManager.PlayBgMusic(audio_name)
    end
end

function M:ShowOutCardCor(player, card, data, is_li_zhi_tag)

    local chair_id = player:GetChairID()
    while(self.chair_id_to_player_status[chair_id].is_pull_north) do
        coroutine.wait(0.1)
    end

    --立直，
    if data.is_li_zhi then

        --outCard Lizhi----
        local player_data = self.componentOwner:GetPlayerDataByChairID(player:GetChairID())
        local audio_name = EnumDefine.SoundName.BGGameLiZhi
        if player_data.user.riichi_music_id then
            audio_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.LZBGM,player_data.user.riichi_music_id)
        end
        self:PlayActionAudio(player:GetChairID(), EMjActionType.ActionLiZhi, nil, data)
        if not self.disable_effect then
            Event.Brocast(InternalEvt.show_room_anim, EMjActionType.ActionLiZhi, chair_id, self.gameTable:GetLookChairID(), self.componentOwner:GetPlayerDataByChairID(chair_id),nil,data)
        end
        self.cor_tab:AppendFun(self.PlayLizhiBgmCor, self, audio_name)
    end

    -- 台麻，宣告听，立直播放立直bgm
    if data.is_xuan_gao_ting then
        local player_data = self.componentOwner:GetPlayerDataByChairID(player:GetChairID())
        local audio_name = EnumDefine.SoundName.BGGameLiZhi
        if player_data.user.riichi_music_id then
            audio_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.LZBGM,player_data.user.riichi_music_id)
        end
        self:PlayActionAudio(player:GetChairID(), EMjActionType.ActionXuanGaoTing, nil, data)
        if not self.disable_effect then
            Event.Brocast(InternalEvt.show_room_anim, EMjActionType.ActionXuanGaoTing, chair_id, self.gameTable:GetLookChairID(), self.componentOwner:GetPlayerDataByChairID(chair_id),nil,data)
        end
        self.cor_tab:AppendFun(self.PlayLizhiBgmCor, self, audio_name)
    end

    if data.is_ak_xuan_gao_ting then
        self:PlayActionAudio(player:GetChairID(), EMjActionType.ActionAKXuanGaoTing, nil, data)
        if not self.disable_effect then
            Event.Brocast(InternalEvt.show_room_anim, EMjActionType.ActionAKXuanGaoTing, chair_id, self.gameTable:GetLookChairID(), self.componentOwner:GetPlayerDataByChairID(chair_id),nil,data)
        end
    end


    if data.is_uno_xuan_gao_ting then

        local player_data = self.componentOwner:GetPlayerDataByChairID(player:GetChairID())
        local audio_name = EnumDefine.SoundName.BGGameLiZhi
        if player_data.user.riichi_music_id then
            audio_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.LZBGM,player_data.user.riichi_music_id)
        end
 
        self:PlayActionAudio(player:GetChairID(), EMjActionType.ActionYouYouXuanGaoTing, nil, data)
        if not self.disable_effect then
            Event.Brocast(InternalEvt.show_room_anim, EMjActionType.ActionYouYouXuanGaoTing, chair_id, self.gameTable:GetLookChairID(), self.componentOwner:GetPlayerDataByChairID(chair_id),nil,data)
        end
        self.cor_tab:AppendFun(self.PlayLizhiBgmCor, self, audio_name)
    end

    local cardGo = self:GetMjTile()
    local cardTrans = cardGo.transform
    self:ShowTileFlag(cardGo, card:GetFlag(), EMjTileNode.Discard)
    local cardDataBinder = LuaDataBinderComp.GetOrAdd(cardGo)
    if card.is_moqie_tips then
        GameHelper.UpdateCardColor(cardDataBinder, GameParam.MoQieColorTypeUse, card:GetFlag())
    end

    local pos = card.pos
    local src_local_angles = card.cardTrans.localEulerAngles
    local hand_info = self:GetHandInfo(player)
    local pos_info = hand_info:GetAnimPosInfo(chair_id, self.gameTable:GetLookChairID())

    local animName
    local out_card_animtor
    local out_card_second_animator
    local animIdx = 1
    local lizhi_effect_name = nil
    local lizhi_eff_audio_name = nil
    local lizhi_eff_time = 0.8
    local isFeipaiLizhi
    --打横的是立直宣言牌
    if data.is_li_zhi or card:GetIsLiZhi() or is_li_zhi_tag then
        --立直动作由于装备的立直特效决定
        local player_data = self.componentOwner:GetPlayerDataByChairID(player:GetChairID())
        local lizhi_eff_id = player_data.user.riichi_effect_id
        --TODO 测试飞牌特效
        --lizhi_eff_id = 17024
        local lizhi_aim_type = GameModules.EffectMgr:GetLiZhiEffectHandAimTypeById(lizhi_eff_id)
        lizhi_eff_audio_name = GameModules.EffectMgr:GetEffectAudioById(lizhi_eff_id)
        lizhi_eff_time = GameModules.EffectMgr:GetEffectTimeById(lizhi_eff_id)
        --飞牌立直：特效挂在牌上随牌飞
        isFeipaiLizhi = GameModules.EffectMgr:IsFeipaiLizhi(lizhi_eff_id)
        if isFeipaiLizhi then
            animIdx = 6
        else
            animIdx = lizhi_aim_type == 2 and 4 or 3
        end
        if lizhi_eff_id and lizhi_eff_id ~= 17001 then
            local lizhi_cfg = Configuration.item_config[lizhi_eff_id]
            lizhi_effect_name = CommonHelper.GetResNameByItemConfig(lizhi_cfg)
        end

    elseif data.is_xuan_gao_ting then
        local player_data = self.componentOwner:GetPlayerDataByChairID(player:GetChairID())
        local lizhi_eff_id = player_data.user.riichi_effect_id
        local lizhi_aim_type = GameModules.EffectMgr:GetLiZhiEffectHandAimTypeById(lizhi_eff_id)
        lizhi_eff_audio_name = GameModules.EffectMgr:GetEffectAudioById(lizhi_eff_id)
        lizhi_eff_time = GameModules.EffectMgr:GetEffectTimeById(lizhi_eff_id)
        animIdx = lizhi_aim_type == 2 and 4 or 3
        if lizhi_eff_id and lizhi_eff_id ~= 17001 then
            local lizhi_cfg = Configuration.item_config[lizhi_eff_id]
            if lizhi_cfg and lizhi_cfg.res_name then
                lizhi_effect_name = lizhi_cfg.res_name
            end
        end
    else
        local animWeights = {20,60,100}
        local r = math.random(0, 100)
        if hand_info:IsPandaHand() then
            animWeights = {40,100}
            r = math.random(0, 100)
        end
        if r <= animWeights[1] then
            animIdx = 1
        elseif  r <= animWeights[2] then
            animIdx = 2
        else
            animIdx = 5
        end
    end

    animName = outcard_anim_names[animIdx]

    local hand_anim_info = hand_info:GetHandAnimInfo()
    local hand_scale_info = hand_info:GetTiteNodeScale()
    hand_anim_info.node.parent.localScale = Vector3(hand_scale_info.outcard_scale/hand_scale_info.default_scale,hand_scale_info.outcard_scale/hand_scale_info.default_scale,hand_scale_info.outcard_scale/hand_scale_info.default_scale)

    if animIdx == 3 or animIdx == 4 then
        hand_info:SetLizhiOutCard(hand_anim_info)
    end
    out_card_animtor = hand_anim_info.animator
    out_card_second_animator = hand_anim_info.second_animator
    local hand_node = hand_anim_info.hand_obj

    FunctionUtil.setParent(cardTrans, hand_anim_info.node)
   
    cardTrans.localScale = cache_vec3:Set(1, 1, 1)
    cardTrans.localPosition = cache_vec3:Set(0, 0, 0)
    if data.is_li_zhi or is_li_zhi_tag then
        local angle_z = 0
        local command_game_data = GameHelper.GetCommandGameInfo(data)
        if command_game_data and command_game_data.is_card_flipped then
            angle_z = 180
        end      
        if animIdx == 3 or animIdx == 6 then
            cardTrans.localEulerAngles = cache_vec3:Set(0, 0, angle_z)
        else
            cardTrans.localEulerAngles = cache_vec3:Set(0, 180, angle_z)
        end

    elseif data.is_xuan_gao_ting then
        if animIdx == 3 then
            --滑
            cardTrans.localEulerAngles = cache_vec3:Set(0, -90, 0)
        else
            --拍
            cardTrans.localEulerAngles = cache_vec3:Set(0, 90, 0)
        end
    else
        --其他情况会加一些随机旋转,显得不整齐一些
        cardTrans.localEulerAngles = src_local_angles
    end

    hand_node.gameObject:SetActive(true)

    local localPos
    local room_data = self.componentOwner:GetEnterRoomData()
    local outcard_pos_list
    if room_data.options.game_mode == EnumDefine.GameModeType.AK2P then
        outcard_pos_list = pos_info.ak2p_outcard_pos
    else
        outcard_pos_list = pos_info.outcard_pos
    end
    if isFeipaiLizhi then
        --飞牌立直：手固定在写死的世界坐标（玩家视角左边），不随出牌位置变化，牌由程序控制飞到立直牌位置
        --配置的是本家视角的坐标，其他座位绕桌子中心（世界原点）按座位旋转
        local hand_world_pos = GameModules.EffectMgr:GetFeipaiHandWorldPos(hand_info.hand_id, hand_info:IsPandaHand())
        local pos_idx = GameHelper.ChairIDToPosIdx(self.gameTable:GetLookChairID(), chair_id, self.componentOwner:GetPlayerCount())
        --注意：tolua 的 Quaternion * Vector3 会走 __eq 报错，直接用 MulVec3
        local seat_world_pos = Quaternion.Euler(0, lizhi_effect_angle_y[pos_idx] or 0, 0):MulVec3(Vector3.New(hand_world_pos.x, hand_world_pos.y, hand_world_pos.z))
        local hand_parent = hand_node.transform.parent
        localPos = hand_parent and hand_parent:InverseTransformPoint(seat_world_pos) or seat_world_pos
        cache_vec3:Set(localPos.x, localPos.y, localPos.z)
        cardGo:SetActive(false)
    else
        localPos = outcard_pos_list[animIdx]
        cache_vec3:Set(localPos.x, localPos.y, localPos.z)
        self:AddHandAnimPos(chair_id, cache_vec3, pos, GameParam.MjDiscardScale)
    end
    local anim_root = hand_node.transform
    anim_root.localEulerAngles = pos_info.rot

    anim_root.localPosition = cache_vec3
    --飞牌立直：播放手动画前先建好特效对象池，避免首次在牌出现时同步加载卡顿，导致手动画和牌飞行跳帧不同步
    if isFeipaiLizhi and lizhi_effect_name and lizhi_effect_name ~= "" then
        GameModules.EffectMgr:CacheEffect(lizhi_effect_name)
    end
    --指定从头播放：手被中断回收后可能还停在同一状态，Play(name)不会重新播放
    out_card_animtor:Play(animName, 0, 0)
    if out_card_second_animator then
        out_card_second_animator:Play(animName, 0, 0)
        out_card_second_animator:Update(0)
    end
    out_card_animtor:Update(0)
    
    local t = outcard_anim_times[animIdx]
    local cur_anim_state_info = out_card_animtor:GetCurrentAnimatorStateInfo(0)
    if cur_anim_state_info ~= nil then
        t = cur_anim_state_info.length
    end

    local wait_t = 0.5
    cardDataBinder.shadows[1]:SetActive(true)
    local sound_wait_t = 0.4
    --飞牌立直：delay 秒激活麻将子（不动）；delay+effect_delay 秒激活特效（挂在麻将子下）并开始从手node位置沿桌面弧线飞到立直牌位置
    local feipaiEffectGo = nil
    local feipai_effect_t = 0
    if isFeipaiLizhi then
        local on_card_show = function()
            local fly_start_pos = hand_anim_info.node.position
            local target_trans = card.cardTrans
            FunctionUtil.setParent(cardTrans, target_trans.parent)
            cardTrans.localScale = target_trans.localScale
            cardTrans.localEulerAngles = target_trans.localEulerAngles
            cardGo:SetActive(true)
            local target_pos = card:GetPos()
            GameModules.EffectMgr:PlayFeipaiCardFly(cardTrans, fly_start_pos, Vector3.New(target_pos.x, target_pos.y, target_pos.z))
        end
        local on_effect_show = function()
            if lizhi_effect_name and lizhi_effect_name ~= "" then
                feipaiEffectGo = GameModules.EffectMgr:GetEffect(lizhi_effect_name)
                self.feipai_lizhi_effects[feipaiEffectGo] = lizhi_effect_name
                GameModules.EffectMgr:AttachFeipaiLizhiEffect(feipaiEffectGo, cardTrans)
                SoundManager.Play(lizhi_eff_audio_name, SoundType.GameAct)
            end
        end
        feipai_effect_t = GameModules.EffectMgr:RunFeipaiLizhiTimeline(sound_wait_t, on_card_show, on_effect_show)
    else
        coroutine.wait(sound_wait_t)
    end
    SoundManager.Play(EnumDefine.SoundName.GameOutCard, SoundType.GameAct)
    coroutine.wait(wait_t - sound_wait_t)

    if self.gameTable.isShowArrowTips then
        self.gameTable.arrowTips.gameObject:SetActive(true)
    end

    --立直特效
    local liZhiEffectGo = nil
    if isFeipaiLizhi then
        --特效播完立即回收，立直时长从特效开始播放算起
        if feipaiEffectGo ~= nil then
            local played_t = wait_t - feipai_effect_t
            local eff_play_t = math.min(GameModules.EffectMgr.FeipaiLizhi.len, lizhi_eff_time)
            coroutine.wait(eff_play_t - played_t)
            self:DestroyFeipaiLizhiEffect(feipaiEffectGo)
            coroutine.wait(lizhi_eff_time - math.max(eff_play_t, played_t))
            wait_t = feipai_effect_t + lizhi_eff_time
        end
    elseif lizhi_effect_name and lizhi_effect_name ~= "" then
        liZhiEffectGo = GameModules.EffectMgr:GetEffect(lizhi_effect_name)
        liZhiEffectGo.transform.position = card:GetWorldPos()
        local look_chair_id = self.gameTable:GetLookChairID()
        local pos_idx = GameHelper.ChairIDToPosIdx(look_chair_id, chair_id, self.componentOwner:GetPlayerCount())
        local player_data = self.componentOwner:GetPlayerDataByChairID(player:GetChairID())
        local lizhi_eff_id = player_data.user.riichi_effect_id
        local isFixedAngle = GameModules.EffectMgr:GetLiZhiEffectIsFixedAngle(lizhi_eff_id)
        local enlerPos = isFixedAngle and 0 or lizhi_effect_angle_y[pos_idx]
        local euler_angle = cache_vec3:Set(0,enlerPos,0)
        liZhiEffectGo.transform.localEulerAngles = euler_angle
        local ef_name = self:MakeLiZhiEffectDisplay(lizhi_eff_id,liZhiEffectGo,card.cardGo,card)

        if lizhi_eff_id == 17018 and ef_name then
            lizhi_eff_audio_name = ef_name
        end

        SoundManager.Play(lizhi_eff_audio_name, SoundType.GameAct)
        coroutine.wait(lizhi_eff_time)
        wait_t = wait_t + lizhi_eff_time
    end

    coroutine.wait(t - wait_t)
    anim_root.gameObject:SetActive(false)
    hand_info:CacheHandAnimInfo(hand_anim_info)
    card:ShowCard(true)
    card:SetIsOutCardAnim(false)
    if isFeipaiLizhi then
        cardTrans:DOKill()
    end
    self:DestroyMjTile(cardGo)

    if liZhiEffectGo ~= nil then
        GameModules.EffectMgr:DestroyEffectByGo(liZhiEffectGo, lizhi_effect_name)
    end

    self.is_playing_out_card = false
    if data.is_li_zhi then
        self.chair_id_to_player_status[chair_id].is_li_zhi_out_card = false
    end
    self.chair_id_to_player_status[chair_id].is_out_card = false
    self.is_playing_li_zhi_out_card = false
    if self.gameTable.isShowTileTips then
        local mingpaiResName1,mingpaiResName2 = CommonHelper.GetCurMingpaiEffResName()
        if mingpaiResName1 == nil or mingpaiResName1 == "" then
            self.gameTable.cardTips.gameObject:SetActive(true)
        end

        --尝试播放鸣牌特效
        --[[local mingpaiResName1,mingpaiResName2 = CommonHelper.GetCurMingpaiEffResName()
        if mingpaiResName1 then
            local lastActionPlayer = self.gameTable:GetLastActionPlayer()
            if lastActionPlayer then
                self.lastActionCard = lastActionPlayer:GetLastOutCard()
                self.lastActionCard:PlayMingpaiEffect(mingpaiResName1)
            end
        end]]
    end
end

function M:OnShowActionOutCard(player, card, data, is_li_zhi_tag)
    if self.disable_anim or self.disable_hand  then
        if data.is_li_zhi or data.is_xuan_gao_ting then
            local player_data = self.componentOwner:GetPlayerDataByChairID(player:GetChairID())
            if not self.componentOwner:GetIsDisableBGM() then
                local audio_name = EnumDefine.SoundName.BGGameLiZhi
                if player_data.user.riichi_music_id then
                    audio_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.LZBGM,player_data.user.riichi_music_id)
                end
                if not SoundManager.IsPlayBgMusic(audio_name) then
                    SoundManager.PlayBgMusic(audio_name)
                end
            end
        end
        SoundManager.StopAudioByName(EnumDefine.SoundName.GameOutCard);
        SoundManager.Play(EnumDefine.SoundName.GameOutCard, SoundType.GameAct)
        return
    end
    --card:KillTweens()
    card:ShowCard(false)
    card:SetIsOutCardAnim(true)
    --先隐藏，等牌出完后在显示
    if self.gameTable.isShowArrowTips then
        self.gameTable.arrowTips.gameObject:SetActive(false)
        --self.gameTable.cardTips.gameObject:SetActive(false)
    end
    local chair_id = player:GetChairID()
    self.is_playing_out_card = true
    if data.is_li_zhi or is_li_zhi_tag then
        self.chair_id_to_player_status[chair_id].is_li_zhi_out_card = true
    end
    self.chair_id_to_player_status[chair_id].is_out_card = true
    self.cor_tab:AppendFun(self.ShowOutCardCor, self, player, card, data, is_li_zhi_tag)
end

function M:OnShowOperTipsInMjTile(is_show)
    if is_show then
        if self.is_playing_out_card then
            self.gameTable.cardTips.gameObject:SetActive(false)
        end
        -- self.timerTable:Append(function()
        --     if self.gameTable.isShowTileTips then
        --         self.gameTable.cardTips.gameObject:SetActive(true)
        --     end
        -- end, 0.5, 1)
    end
    
end

function M:CreateLiZhiBang(player)
    if self.lizhibang_tab == nil then
        self.lizhibang_tab = {}
    end
    local player_data = self.componentOwner:GetPlayerDataByChairID(player:GetChairID())
    local chair_id = player:GetChairID()
    local riichi_stick_id = player_data.user.riichi_stick_id
    if riichi_stick_id == nil then
        logError("riichi_stick_id is nil")
        riichi_stick_id = 13001
    end
    local lizhibang_resname = CommonHelper.GetRealResNameOnRoom(EnumDefine.ItemType.RiichiStick,riichi_stick_id);
    local liZhiGo = self:GetRoomObj(lizhibang_resname)
    table.insert(self.lizhibang_tab, {name = lizhibang_resname, obj = liZhiGo,chair_id = chair_id})
    local hand_info = self:GetHandInfo(player)
    local pos_info = hand_info:GetAnimPosInfo(chair_id, self.gameTable:GetLookChairID())
    liZhiGo.transform.parent = nil
    liZhiGo.transform.position = pos_info.lizhibang_pos
    liZhiGo.transform.localEulerAngles = pos_info.lizhibang_rot

    local riichi_stick_cfg = Configuration.stick_config[riichi_stick_id]
    if riichi_stick_cfg then
        if self.stickAction then
            self.stickAction:Release()
            self.stickAction = nil
        end
        self.stickAction = StickAction.new(riichi_stick_id,liZhiGo)
        self.stickAction:InitSpecialLizhi()
    end

    if riichi_stick_id == 13056 then
        log("the lizhi id ")
    end
    
    return liZhiGo, hand_info, pos_info
end

function M:ShowLiZhiCor(player, data)
    local chair_id = player:GetChairID()
    --coroutine.wait(0.5)
    -- while(self.chair_id_to_player_status[chair_id].is_play_) do
    --     coroutine.wait(0.1)
    -- end
    --放置立直棒
    local liZhiGo, hand_info, pos_info = self:CreateLiZhiBang(player)
    self:PlaySpecialLiZhiAudio(player,liZhiGo)
    if not self.disable_anim then
        local anim_info = hand_info:GetHandAnimInfo()
        hand_info:SetLiZhiHand(anim_info)
        local push_lizhibang_animator = anim_info.animator
        local push_lizhibang_second_animator = anim_info.second_animator
        local hand_node = anim_info.hand_obj
        hand_node:SetActive(true)
        hand_node.transform.localPosition = pos_info.push_lizhibang_pos
        hand_node.transform.localEulerAngles = pos_info.rot
        FunctionUtil.setParent(liZhiGo, anim_info.lizhiNode)
        liZhiGo.transform.localPosition = cache_vec3:Set(0, 0, 0)
        push_lizhibang_animator:Play("hand_push_lizhibang")
        if push_lizhibang_second_animator then
            push_lizhibang_second_animator:Play("hand_push_lizhibang")
            push_lizhibang_second_animator:Update(0)
        end
        push_lizhibang_animator:Update(0)
        coroutine.wait(1)
        liZhiGo.transform.parent = nil
        hand_node:SetActive(false)
        hand_info:CacheHandAnimInfo(anim_info)
    end
    liZhiGo.transform.parent = nil
    liZhiGo.transform.position = pos_info.lizhibang_pos
    liZhiGo.transform.localEulerAngles = pos_info.lizhibang_rot
end

function M:OnLiZhiBrc(data, player)
    if self.disable_anim or self.disable_hand then
        local liZhiGo, hand_info, pos_info = self:CreateLiZhiBang(player)
        self:PlaySpecialLiZhiAudio(player,liZhiGo)
        return
    end
    self.cor_tab:AppendFun(self.ShowLiZhiCor, self, player, data)
end

function M:PlaySpecialLiZhiAudio(player,liZhiGo)
    local player_data = self.componentOwner:GetPlayerDataByChairID(player:GetChairID())
    local riichi_stick_id = player_data.user.riichi_stick_id

    self.stickAction = StickAction.new(riichi_stick_id,liZhiGo)
    self.stickAction:PlayLizhiAudio()
    --[[
    if riichi_stick_id == 13049 then
        --如果上一步是后退，那么不需要重新播放音效
        local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
        if liZhiGo then
            local animator = liZhiGo:GetComponentInChildren(typeof(UnityEngine.Animator))
            if animator then
                local isBack = replayModel:GetLastReplayBack()
                if isBack then
                    animator:Play("lizhibang_dahuoji",0,0)
                    animator:Update(1)
                else
                    SoundManager.Play(EnumDefine.SoundName.DaHuoJiOpen, SoundType.UI)
                    self.timerTable:Append(function()
                        animator:Play("lizhibang_dahuoji",0,0)
                        --FunctionUtil.SetKeepAnimatorStateOnDisable(animator,true)
                    end,0.1,1)
                end
            end
        end
    end]]
end

--[[
    用户断线重连恢复
]]
function M:OnCreateLiZhiBang(player)
    local chair_id = player:GetChairID()
    local hand_info = self:GetHandInfo(player)
    local pos_info = hand_info:GetAnimPosInfo(chair_id, self.gameTable:GetLookChairID())
    local player_data = self.componentOwner:GetPlayerDataByChairID(player:GetChairID())
    local riichi_stick_id = player_data.user.riichi_stick_id
    if riichi_stick_id == nil then
        logError("riichi_stick_id is nil")
        riichi_stick_id = 13001
    end
    local lizhibang_resname = CommonHelper.GetRealResNameOnRoom(EnumDefine.ItemType.RiichiStick,riichi_stick_id);
    local liZhiGo = self:GetRoomObj(lizhibang_resname)
    if self.lizhibang_tab == nil then
        self.lizhibang_tab = {}
    end
    table.insert(self.lizhibang_tab, {name = lizhibang_resname, obj = liZhiGo,chair_id = chair_id})
    liZhiGo.transform.parent = nil
    liZhiGo.transform.position = pos_info.lizhibang_pos
    liZhiGo.transform.localEulerAngles = pos_info.lizhibang_rot
end

function M:OnShowActionKaiLiZhi(player, data)
    -- local lookPlayer = self.gameTable:GetLookPlayer()
    -- if player == lookPlayer then
    --     self:MoveToPrivateNode(player, EMjActionType.ActionKaiLiZhi)
    -- end
end

function M:GetBigHuTime(user_id,perload)
    
    local time = 2.5
    local isMiss = false
    local room_data = self.componentOwner:GetEnterRoomData()
    local show_player_data = nil
    if room_data then
        for _, player_data in ipairs(room_data.players) do
            if user_id == player_data.user.user_id then
                show_player_data = player_data
                break
            end
        end
    end
    --
    if show_player_data then
        local user = show_player_data.user
        if user then
            local _,big_hu_time,_isMiss = UIHelper.GetSkillViewDef(user.role_id,user.skin_id,user.model)
            isMiss = _isMiss
            if big_hu_time then
                time = big_hu_time
            end
        end
    end
    if isMiss then
        time = 0.3
    end
    return time
end

function M:IsYiMan(info)
    
    local room_data = self.componentOwner:GetEnterRoomData()
    local cal_num = GameParam.YiManNum
    if room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then
        return false
    end

    CommonHelper.SortFanList(info.fang_info)
    if info.fang_info[1] then
        local fang_type = info.fang_info[1].fang_type
        local conf = Configuration.yiman_anim_config[fang_type]
        return conf ~= nil and info.all_fang_num >= GameParam.YiManNum
    end
    return false
end

function M:OnShowAK2PGuessSuccess(player)
    coroutine.wait(2)
    UIHelper.HideView(UIViewDef.AK2PGuessResult)

    local room_data = self.componentOwner:GetEnterRoomData()
    for _, player_info in ipairs(room_data.players) do
        if player:GetChairID() ~= player_info.position_at + 1 then
            local attackPlayer = self.componentOwner:GetPlayerByUserID(player_info.user.user_id)
            self.cor_tab:AppendFun(self.AK2PGuessSuccessCor, self, attackPlayer, player)
            break
        end
    end
end

function M:AK2PGuessSuccessCor(attackPlayer, guessPlayer)
    -- 1、守方盖牌
    -- 2、守方砸牌
    -- 3、守方和牌特效 + 攻方推牌

    -- 把攻方的牌放到牌桌上
    local lookPlayer = self.gameTable:GetLookPlayer()
    if lookPlayer == attackPlayer and not attackPlayer.is_kai_lizhi then
        self:MoveToPrivateNode(attackPlayer)
    end

    -- 守方盖牌
    if lookPlayer == guessPlayer then
        -- 自己是守方时得去掉牌的置灰
        guessPlayer:SetPrivateDisable(false)
    end
    self:CoverHandCardsCor(guessPlayer, true)

    -- 守方砸牌
    local huCard = Card.new()
    self.ak2PGuessSuccessCard = huCard
    local flag = self.game_end_data.guess_success_card
    huCard:Init(0)
    if flag ~= 0 then
        huCard:ChangeFlag(flag)
        if self.gameTable:IsBaoPai(flag) then
            huCard:ShowBaoPaiLight()
            self.gameTable:SyncBaoPaiLight()
        end
    end

    local offset_z, offset_y = guessPlayer:GetPrivateOffsetZ()
    local rotX, rotY, rotZ = guessPlayer:GetPrivateRot()
    huCard:SetParent(guessPlayer.privateNode)

    local privateCount = #guessPlayer.privateList
    local posX = guessPlayer:GetCurPrivatePos() + GameParam.DrawOffsetDis
    cache_vec3:Set(posX, offset_y, offset_z)
    huCard:SetPos(cache_vec3,true)
    cache_vec3.y = 0
    huCard:UpdatePos(cache_vec3)
    huCard:SetLocalAngles(cache_vec3:Set(rotX, rotY, rotZ))
    huCard:SetIndexOfSet(privateCount + 1)
    huCard:UpdateCardNode(EMjTileNode.Private)

    local offset_x = GameParam.MjCardW
    local offset_z = GameParam.MjCardH / 4
    offset_x = 0
    offset_z = 0
    local hu_card_pos = huCard:GetPos()
    huCard.cardTrans.parent = guessPlayer:GetSrcPrivateNode()
    huCard.cardTrans.localEulerAngles = cache_vec3:Set(0, 0, 0)
    huCard:SetPos(cache_vec3:Set(hu_card_pos.x + offset_x, hu_card_pos.y + offset_z, hu_card_pos.z))
    local hu_card_world_pos = huCard.cardTrans.position
    self:ChangeCardToPrivate(huCard, guessPlayer:GetSrcPrivateNode())
    huCard:ShowShadow(false)
    local hand_info = self:GetHandInfo(guessPlayer)
    local chair_id = guessPlayer:GetChairID()
    local zimo_animator
    local second_animator
    local hand_node
    local cardGo = huCard.cardGo
    local hu_parent = cardGo.transform.parent
    local is_add_wait = false
    if not self.disable_hand then
        local pos_info = hand_info:GetAnimPosInfo(chair_id, self.gameTable:GetLookChairID())
        local anim_info = hand_info:GetHandAnimInfo()
        zimo_animator = anim_info.animator
        second_animator = anim_info.second_animator
        hand_node = anim_info.hand_obj
        local zimo_node = anim_info.node
        zimo_node.parent.localScale = Vector3(1,1,1)
        hand_node.transform.localEulerAngles = pos_info.rot
        local zimo_pos = pos_info.zimo_pos
        cache_vec3:Set(zimo_pos.x, zimo_pos.y, zimo_pos.z)

        local scale = GameParam.MjDiscardScale
        self:AddHandAnimPos(chair_id, cache_vec3, hu_card_pos, scale, offset_x, offset_z)
        hand_node.transform.localPosition = cache_vec3

        cardGo.transform.parent = zimo_node
        cardGo.transform.localPosition = cache_vec3:Set(0, 0, 0)
        cardGo.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
        hand_node.gameObject:SetActive(true)
        zimo_animator:Play("hand_zimo",0,0)
        if second_animator then
            second_animator:Play("hand_zimo",0,0)
            second_animator:Update(0)
        end
        zimo_animator:Update(0)
        coroutine.wait(0.417)   --另外的时间放在了 is_add_wait 内 0.3
        is_add_wait = true
    else
        huCard:SetLocalAngles(cache_vec3:Set(90, 0, 0))
    end
    SoundManager.Play(EnumDefine.SoundName.HuZiMo, SoundType.GameAct)

    if is_add_wait then
        coroutine.wait(0.2)
        cardGo.transform.parent = hu_parent
        hand_node.gameObject:SetActive(false)
    end

    local player_data = self.componentOwner:GetPlayerDataByChairID(guessPlayer:GetChairID())
    local special_effect_id = player_data.user.special_effect_id

    if special_effect_id == nil then
        special_effect_id = 16001
    end

    local effect_cfg_item = Configuration.item_config[special_effect_id]
    local hu_effect_name = "e3d_mjtile_gun_hard"
    if effect_cfg_item ~= nil then
        hu_effect_name =  CommonHelper.GetResNameByItemConfig(effect_cfg_item)
    end
    local eff_audio_name = GameModules.EffectMgr:GetEffectAudioById(special_effect_id)
    local hu_eff_t = GameModules.EffectMgr:GetEffectTimeById(special_effect_id)

    --胡牌特效时间
    local hu_anim_t = 0
    if self.disable_anim then
        hu_anim_t = 0
    else
        if not self.disable_hand then
            hu_anim_t = 0.6
        end
        hu_anim_t = hu_anim_t + hu_eff_t + 0.2
    end

    --推牌动作时间
    local push_hand_t = 0
    if hu_anim_t >= 2 then
        push_hand_t = 1.3
    else
        push_hand_t = 1.8
    end

    -- 攻方推牌
    self.cor_tab:AppendFun(function()
        -- 如果不是自己，得把手牌赋值上去
        if not attackPlayer.isLook then
            local win_info = self.game_end_data.win_info[1]

            local hasBaoPai = false
            for i, card in ipairs(attackPlayer.privateList) do
                local cardFlag = win_info.user_cards[i]
                if cardFlag ~= 0 then
                    card:ChangeFlag(cardFlag)
                    if self.gameTable:IsBaoPai(cardFlag) then
                        card:ShowBaoPaiLight()
                        hasBaoPai = true
                    end
                end
            end

            if hasBaoPai then
                self.gameTable:SyncBaoPaiLight()
            end
        end
        self:PushHandCardsCor(attackPlayer)
    end)

    local hu_effect_go = GameModules.EffectMgr:GetEffect(hu_effect_name, special_effect_id)
    hu_effect_go.transform.position = cardGo.transform.position
    local cur_doisplay_model = self:MakeEffectDisplay(special_effect_id,hu_effect_go,huCard.cardGo,huCard)

    SoundManager.Play(eff_audio_name, SoundType.GameAct)
    coroutine.wait(hu_eff_t)

    self.timerTable:Append(function()
        GameModules.EffectMgr:DestroyEffectByGo(hu_effect_go, hu_effect_name)
        huCard:Release()
        self.ak2PGuessSuccessCard = nil
    end, 5 + hu_eff_t, 1)

    coroutine.wait(1)

    local room_data = self.componentOwner:GetEnterRoomData()
    local start_data = self.componentOwner:GetGameStartData()
    -- 结算界面
    self.timerTable:Append(function()
        Event.Brocast(InternalEvt.on_end_guess_mahjong, true)
        UIHelper.ShowView(UIViewDef.GameResultSingle, self.game_end_data, room_data, start_data)
    end,0,1)
end

function M:ShowGameEndCor()
    Event.Brocast(InternalEvt.cur_game_end)

    --step1.如果存在大牌，显示大牌特效（满贯以上为大胡）
    local room_data = self.componentOwner:GetEnterRoomData()
    local cal_num = GameParam.YiManNum
    if room_data.options.game_mode == EnumDefine.GameModeType.TaiWan then
        cal_num = GameParam.YiManTaiNum
    end


    local is_all_kai_lizhi = true
    for _, info in ipairs(self.game_end_data.win_info) do
        local base_a = info.all_fu *  (2 ^ (info.all_fang_num + 2))
        if info.bash_points ~= nil then
            base_a = info.bash_points
        end
        local is_big_hu = base_a >= GameParam.ManGuanNum or info.all_fang_num >= cal_num 
        info.is_big_hu = is_big_hu
    end

    -- step1. 播放胡UI动效
    for _, info in ipairs(self.game_end_data.win_info) do
        local player = self.componentOwner:GetPlayerByUserID(info.user_id)
        local action = player:GetLastAction()
        if action == nil or (action ~= EMjActionType.ChiHu and action ~= EMjActionType.ZiMo) then
            if self.game_end_data.end_type == EMjGameEndType.ChiHu then
                action = EMjActionType.ActionChiHu
            elseif self.game_end_data.end_type == EMjGameEndType.BaXianGuoHaiEnd then
                action = EMjActionType.ActionZiMo
            elseif self.game_end_data.end_type == EMjGameEndType.BaXianGuoHaiAndZiMoEnd then
                action = EMjActionType.ActionZiMo
                
            elseif self.game_end_data.end_type == EMjGameEndType.QiQiangYiEnd then
                action = EMjActionType.ActionChiHu
            elseif self.game_end_data.end_type == EMjGameEndType.QiQiangYiAndChiHuEnd then
                action = EMjActionType.ActionChiHu
            elseif self.game_end_data.end_type == EMjGameEndType.QiQiangYiAndZiMoEnd then
                action = EMjActionType.ActionZiMo
            elseif self.game_end_data.end_type == EMjGameEndType.AK2PGuessSuccess then
                -- AK二人麻将玩法的猜牌成功结算单独处理
                self.cor_tab:AppendFun(self.OnShowAK2PGuessSuccess, self, player)
                return
            else
                action = EMjActionType.ActionZiMo
            end
        end
        self.cor_tab:AppendFun(self.OnShowHuActionCor2, self, player, action,info.is_big_hu)
    end

    if (self.game_end_data.end_type == EMjGameEndType.QiQiangYiAndZiMoEnd or self.game_end_data.end_type == EMjGameEndType.QiQiangYiAndChiHuEnd) and self.is_replay  then
        --牌谱要补一个摸牌操作，后端没进牌谱，！！！！！！！！！！！！！！！！！！！！！
        for _, info in ipairs(self.game_end_data.win_info) do
            if info.user_id then
                local player = self.componentOwner:GetPlayerByUserID(info.user_id)
                local chair_id = player:GetChairID()
                local card = self.gameTable:Draw(chair_id,player.zimoNetCardFlag)
                player.huCard = card
                info.hu_card = player.zimoNetCardFlag
                if self.game_end_data.end_type == EMjGameEndType.QiQiangYiAndChiHuEnd then
                   local _,cardGo = self.gameTable:GetLastBuHuaCardFlag()
                    player.huCard = cardGo
                end
            end
        end
    end

    if not self.disable_effect then
        coroutine.wait(1.3)
    end

    -- step2. 播放大胡UI动效(带人物)
    for _, info in ipairs(self.game_end_data.win_info) do
        ---大牌特效
        if not self.disable_anim then
            --大胡特效
           if not self.disable_effect then
                if info.is_big_hu then
                    Event.Brocast(InternalEvt.show_big_hu_anim, info.user_id,info)
                    local big_hu_t = self:GetBigHuTime(info.user_id)
                    coroutine.wait(big_hu_t)
                end
           end
        end
    end

    --一炮多响，只播最后一个人的胡牌（big）动效
    local play_effect_infos = {}
    local play_aim_hu_idx = #self.game_end_data.win_info
    local yiManInfos = {}
    local isReconnect = GameModules.ModelMgr:GetModel(EModelType.NormalGame):IsReconnect()
    local normalGameModel= GameModules.ModelMgr:GetModel(EModelType.NormalGame)

    for idx, info in ipairs(self.game_end_data.win_info) do
        local is_big_hu = info.is_big_hu
        local player = self.componentOwner:GetPlayerByUserID(info.user_id)
        local action = player:GetLastAction()
        local isYiMan = self:IsYiMan(info) and not isReconnect and not self.disable_effect and not self.disable_anim

        if isYiMan then
            table.insert(yiManInfos, info)
            normalGameModel:SetYiManPlayerInRound(info)
        end

        if action == nil or (action ~= EMjActionType.ChiHu and action ~= EMjActionType.ZiMo) then
            if self.game_end_data.end_type == EMjGameEndType.ChiHu then
                action = EMjActionType.ActionChiHu
            elseif self.game_end_data.end_type == EMjGameEndType.BaXianGuoHaiEnd then
                action = EMjActionType.ActionBaXianGuoHai
            elseif self.game_end_data.end_type == EMjGameEndType.QiQiangYiAndChiHuEnd then
                action = EMjActionType.ActionChiHu 
            elseif self.game_end_data.end_type == EMjGameEndType.QiQiangYiEnd then
                action = EMjActionType.ActionQiQiang
            else
                action = EMjActionType.ActionZiMo
            end
        end
        if not player.is_kai_lizhi then
            is_all_kai_lizhi = false
        end
        --UI动画时间
        local player_data = self.componentOwner:GetPlayerDataByChairID(player:GetChairID())
        local special_effect_id = player_data.user.special_effect_id
        -- special_effect_id = 16026
        if special_effect_id == nil then
            special_effect_id = 16001
        end
        
        local effect_cfg_item = Configuration.item_config[special_effect_id]
        local hu_effect_name = "e3d_mjtile_gun_hard"
        if effect_cfg_item ~= nil then
            hu_effect_name =  CommonHelper.GetResNameByItemConfig(effect_cfg_item)
        end
        local eff_audio_name = GameModules.EffectMgr:GetEffectAudioById(special_effect_id)
        local hu_eff_t = GameModules.EffectMgr:GetEffectTimeById(special_effect_id)

        --胡牌特效时间
        local hu_anim_t = 0
        if self.disable_anim then
            hu_anim_t = 0
        else
            if action == EMjActionType.ActionChiHu then
                hu_anim_t = hu_eff_t + 0.5
            else
                if not self.disable_hand then
                    hu_anim_t = 0.6
                end
                hu_anim_t = hu_anim_t + hu_eff_t + 0.2
            end
        end

        --推牌动作时间
        local push_hand_t = 0
        if (player.isShareHands and not player.isLook) or player.is_kai_lizhi then
            push_hand_t = 0
        else
            if hu_anim_t >= 2 then
                push_hand_t = 1.3
            else
                push_hand_t = 1.8
            end
        end
        local cost_t

        if isYiMan then
            cost_t = Configuration.const_config.YiMan_CineTime.float_value
            if action ~= EMjActionType.ActionChiHu then
                if not self.disable_hand then
                    cost_t = cost_t + 1
                else
                    cost_t = cost_t + 0.3
                end
            end
        else
            cost_t = push_hand_t + hu_anim_t
        end

        --当个特效的时长
        local effect_cor_item = {
            player = player,
            action = action,
            is_big_hu = is_big_hu,
            play_params = {
                play_effect = false,                     --是否要播放胡牌特效
                hu_effect_time = hu_eff_t,               --胡牌动画时间
                ins_cost_time = cost_t,                  --整个协程的时间
                aim_effect_play_done_time = hu_eff_t,    --等待胡牌动画播放完的时间，待赋值
                effect_id = special_effect_id,           --胡牌特效id
                effect_res = hu_effect_name,             --胡牌资源
                effect_audio  = eff_audio_name,           --胡牌音效资源
                isYiMan = isYiMan,                       --是否满役
            },
        }
        if is_big_hu then
            play_aim_hu_idx = idx
        end
        table.insert(play_effect_infos,effect_cor_item)
    end

    --step3 播放特效，推牌等动作(这里要倒过来)
    local aim_item = play_effect_infos[play_aim_hu_idx]
    aim_item.play_params.play_effect = true

    local hasYiMan = #yiManInfos > 0

    local process_cost_time = 0 
    for idx = #play_effect_infos,1,-1 do
        local item = play_effect_infos[idx]
        item.play_params.aim_effect_play_done_time = aim_item.play_params.aim_effect_play_done_time

        -- 和牌隐藏所有的手
        local hand_info = self:GetHandInfo(item.player)
        if not self.disable_hand then
            local anim_info = hand_info:GetHandAnimInfo()
            anim_info.hand_obj.gameObject:SetActive(false)
        end

        self.cor_tab:AppendFun(self.OnShowHuActionCor, self, item.player, item.action, item.is_big_hu,item.play_params, hasYiMan)
        if hasYiMan then
            if item.play_params.isYiMan then
                process_cost_time = item.play_params.ins_cost_time
            end
        else
            if item.play_params.play_effect then
                process_cost_time = item.play_params.ins_cost_time
            end
        end
    end

    if hasYiMan then
        UIHelper.ShowView(UIViewDef.YiMan, yiManInfos, self.game_end_data.end_type)
    end

    --step4 等待特效播放，推牌等动作完成
    if process_cost_time > 0 then
       coroutine.wait(process_cost_time)
    end

    -- 役满动画
    if hasYiMan then
        for idx = #play_effect_infos,1,-1 do
            local item = play_effect_infos[idx]
            self:PushHandCardsCor(item.player, item.action, item.is_big_hu, true)
        end

        Event.Brocast(InternalEvt.start_play_yiman)
    else
        self:OnYiManPlayEnd()
    end
end

function M:OnYiManPlayEnd()
    --step5.显示结算界面
    local room_data = self.componentOwner:GetEnterRoomData()
    local start_data = self.componentOwner:GetGameStartData()
    local command_game_info = GameHelper.GetCommandGameInfo(self.game_end_data) or {}
    local effect_fang = command_game_info.affect_fang_cards
    local be_directive_eff = effect_fang and #effect_fang > 0
    if be_directive_eff then
        --是否受指令卡的影响
        self.timerTable:Append(function ()
            local look_chair_id = self.gameTable:GetLookChairID()
            UIHelper.ShowView(UIViewDef.GameResultDirectiveEffect,EnumDefine.DirectiveEffectType.NormalFan,self.game_end_data,room_data,look_chair_id,effect_fang)
        end,0,1)
    else
        self.timerTable:Append(function()
            UIHelper.ShowView(UIViewDef.GameResultSingle, self.game_end_data, room_data, start_data)
        end,0,1)
    end
end

function M:ShowLiuJuManGuanCor()
    --大胡特效
    for _, info in ipairs(self.game_end_data.win_info) do
        if info.is_liujumanguan then
            if not self.disable_anim then
                Event.Brocast(InternalEvt.show_big_hu_anim, info.user_id,info)
                local big_hu_t = self:GetBigHuTime(info.user_id,true)
                coroutine.wait(big_hu_t)
            end
        end
    end
    
    --step2.显示结算界面
    local room_data = self.componentOwner:GetEnterRoomData()
    local start_data = self.componentOwner:GetGameStartData()
    self.timerTable:Append(function()
        UIHelper.ShowView(UIViewDef.GameResultSingle, self.game_end_data, room_data, start_data)
    end,0,1)  
end

--[[
    盖下手牌
]]
function M:CoverHandCardsCor(player, isNoSound)
    local lookPlayer = self.gameTable:GetLookPlayer()
    if lookPlayer == player then
        self:MoveToPrivateNode(player)
    else
        --牌谱或者观战可能手牌是摊开状态了
        if player.isShareHands then
            return
        end
    end
    if not isNoSound then
        SoundManager.Play(EnumDefine.SoundName.GamePushHands, SoundType.Extension)
    end
    local chairId = player:GetChairID()
    local axis = chair_id_to_rotate_aix[chairId]
    local rotateAngle = chair_id_to_rotate_angle[chairId]
    local cover_t = 0.2
    for _, card in ipairs(player.privateList) do
        --牌谱或者观战可能手牌是摊开状态了
        if player.isShareHands then
            card.cardTrans.localEulerAngles = cache_vec3:Set(0, 0, 0)
            local card_pos = card:GetPos()
            card.cardTrans.localPosition = cache_vec3:Set(card_pos.x, 0, 0)
        end
        local local_pos = card.cardTrans.localPosition
        card.cardTrans:DOLocalRotate(cache_vec3:Set(rotateAngle, 0, 0), cover_t)
        card.cardTrans:DOLocalMove(cache_vec3:Set(local_pos.x, -GameParam.PrivatePostionHorY, GameParam.PrivatePositionHorZ), cover_t)
        --清理下牌的一些标记颜色
        card:ClearColors()
    end
    coroutine.wait(cover_t / 2)
    for _, card in ipairs(player.privateList) do
        card:ShowShadow(false)
    end
    coroutine.wait(cover_t / 2)
    for _, card in ipairs(player.privateList) do
        card:ShowShadowFront()
    end
end

function M:IsInOutCard()
    for _, status in pairs(self.chair_id_to_player_status) do
        if status.is_out_card then
            return true
        end
    end
    return false
end

local un_cover_hand_type = {
    [EMjGameEndType.SiFengLianDa] = true,
    [EMjGameEndType.SanFengLianDa] = true,
    [EMjGameEndType.SiGangSanLe] = true,
}


function M:PrivateListChangeFlag(player, user_cards)
    local room_data = self.componentOwner:GetEnterRoomData()
    local game_mode = room_data.options.game_mode
    local privateList = game_mode == EnumDefine.GameModeType.Seventeen and player.privateListSeventeen or player.privateList

    for _, flag in ipairs(user_cards) do
        if privateList[_] then
            privateList[_]:ChangeFlag(flag)
        end
    end
end

-- 数值 0 本身没有收付方向，和牌时按本次广播的身份决定显示 +0、-0 或隐藏。
local function getPurgatoryScoreText(profit, huInfo)
    if profit.point_profit ~= 0 then
        return string.format("%+d", profit.point_profit)
    end
    if not huInfo then
        return nil
    end
    for _, winner in ipairs(huInfo.hu_users) do
        if winner.user_id == profit.user_id then
            return "+0"
        end
    end
    if huInfo.hu_type == 0 then
        return profit.user_id == huInfo.chong_user_id and "-0" or nil
    end
    -- 自摸由尚未击飞的其他玩家支付。无人击飞时 out_list 可能为 JSON null。
    local outList = huInfo.out_list
    if type(outList) ~= "table" or TableUtil.IndexOf(outList, profit.user_id) == -1 then
        return "-0"
    end
end

-- 桌面总分与头像血条共用 UpdateScore，使用本次广播的绝对点数。
function M:UpdatePurgatoryTableScores(profits)
    for _, profit in ipairs(profits or {}) do
        local player = self.componentOwner:GetPlayerData(profit.user_id)
        self.gameTable:UpdateScore(player.position_at + 1, profit.user_point)
    end
end

-- 按当前视角排好座位，一炮多响也只打开一次。
---@param profits UserProfit[]
---@param huInfo CMDPurgatoryHuInfoBrc|nil 仅逐次和牌传入，终局按实际分差展示
function M:ShowPurgatoryCurrencySettlement(profits, huInfo)
    self:UpdatePurgatoryTableScores(profits)
    local room = self.componentOwner:GetEnterRoomData()
    local lookChairId = self.gameTable:GetLookChairID()
    local scoreTextBySeat = {}
    for _, profit in ipairs(profits or {}) do
        local scoreText = getPurgatoryScoreText(profit, huInfo)
        if scoreText then
            local player = self.componentOwner:GetPlayerData(profit.user_id)
            local seat = GameHelper.ChairIDToPosIdx(lookChairId, player.position_at + 1, room.options.player_count)
            scoreTextBySeat[seat] = scoreText
        end
    end
    if next(scoreTextBySeat) then
        UIHelper.ShowView(UIViewDef.KJGameCurrencySettlement, scoreTextBySeat)
    end
end

-- 逃杀结算独立消费 21/22/7，不伪造血流结束类型或消息字段。
---@param data CMDGameEnd
function M:PurgatoryGameEndCor(data)
    while self:IsInOutCard() or self.is_playing_purgatory_hu do
        coroutine.wait(0.1)
    end
    local showHuangCard = data.purgatory_show_huang_card or data.end_type == EMjGameEndType.HuanPai
    local shown = {}
    local wins = type(data.purgatory_win_info_list) == "table" and data.purgatory_win_info_list or {}
    for _, info in ipairs(wins) do
        if PurgatoryTableHelper.HasHuResult(info) and type(info.user_cards) == "table" then
            local playerData = self.componentOwner:GetPlayerData(info.user_id)
            local player = self.gameTable:GetPlayer(playerData.position_at + 1)
            if not player.isShowHandCard then
                local sortedCards = TableUtil.CloneTable(info.user_cards)
                GameHelper.SortHands(sortedCards)
                self:PrivateListChangeFlag(player, sortedCards)
            end
            self:PushHandCardsCor(player)
            shown[info.user_id] = true
        end
    end
    if (data.end_type == EMjGameEndType.HuanPai or data.end_type == EMjGameEndType.PurgatoryHuEnd)
        and type(data.win_info) == "table" then
        for _, info in ipairs(data.win_info) do
            local tingCards = info.ting_card_list
            if not shown[info.user_id] and type(tingCards) == "table" and #tingCards > 0 then
                local playerData = self.componentOwner:GetPlayerData(info.user_id)
                local player = playerData and self.gameTable:GetPlayer(playerData.position_at + 1)
                local handCards = info.user_cards
                if player and (player.isShowHandCard or (type(handCards) == "table" and #handCards > 0)) then
                    if not player.isShowHandCard then
                        local sortedCards = TableUtil.CloneTable(handCards)
                        GameHelper.SortHands(sortedCards)
                        self:PrivateListChangeFlag(player, sortedCards)
                    end
                    self:PushHandCardsCor(player)
                    shown[info.user_id] = true
                end
            end
        end
    end
    for _, playerData in ipairs(self.componentOwner:GetEnterRoomData().players) do
        if not shown[playerData.user.user_id] then
            self:CoverHandCardsCor(self.gameTable:GetPlayer(playerData.position_at + 1))
        end
    end
    if showHuangCard then
        self.purgatoryResultStage = "draw"
        UIHelper.ShowView(UIViewDef.GameResultLiuJu, data, self.componentOwner:GetEnterRoomData())
    else
        self:PurgatoryEndScoreCor(data.user_profit)
    end
end

-- 终局飘分和桌面点数一起刷新，再进入胡牌汇总。
function M:PurgatoryEndScoreCor(profits)
    self:ShowPurgatoryCurrencySettlement(profits)
    coroutine.wait(2)
    self:ShowPurgatoryRoundSummary()
end

-- 复用现有轮流报番预设，仅由逃杀真实字段提供数据。
function M:ShowPurgatoryRoundSummary()
    local wins = self.game_end_data.purgatory_win_info_list
    local hasHu = false
    if type(wins) == "table" then
        for _, info in ipairs(wins) do
            if PurgatoryTableHelper.HasHuResult(info) then
                hasHu = true
                break
            end
        end
    end
    if hasHu then
        self.purgatoryResultStage = "summary"
        UIHelper.ShowView(UIViewDef.KJGameTableResult, self.game_end_data, self.componentOwner:GetEnterRoomData(), self.componentOwner:GetGameStartData())
    else
        self:FinishPurgatoryGameEnd()
    end
end

-- 汇总结束后等待房间终局快照；不向 tables 发送下一轮准备。
function M:FinishPurgatoryGameEnd()
    self.purgatoryResultStage = "finished"
    self.is_show_game_end_over = true
    if self.room_end_data and not self.purgatoryFinalShown then
        self.purgatoryFinalShown = true
        UIHelper.ShowView(UIViewDef.GameResultFinal, self.room_end_data, self.componentOwner:GetEnterRoomData(), self.componentOwner:GetGameStartData())
    end
end

--血流玩法流程不一致
function M:BleedGameEndCor()
    --等待牌出完
    while self:IsInOutCard() do
        coroutine.wait(0.1)
    end
      
    --有听牌的需要先展示手牌
    local game_end_data = self.game_end_data
    local is_jiuzhongjiupai = game_end_data.end_type == EMjGameEndType.JiuZhongJiuPai
    local is_sanjiahule = game_end_data.end_type == EMjGameEndType.SanJiaHuLe
    local has_ting_pai = false
    if game_end_data.win_info ~= nil and #game_end_data.win_info > 0 then
        for _, info in ipairs(game_end_data.win_info) do
           if info.ting_card_list ~= nil and #info.ting_card_list > 0 then
            has_ting_pai = true
            break
           end
        end
    end
   if game_end_data.end_type == EMjGameEndType.BleedAllKonck then
      --全部击飞
      has_ting_pai = false
   end
 
    if has_ting_pai then
        if game_end_data.win_info ~= nil and #game_end_data.win_info > 0 then
            --有人听牌
            local push_players = {}
            --先把听牌的牌给摊开
            for _, info in ipairs(game_end_data.win_info) do
                local playerData = self.componentOwner:GetPlayerData(info.user_id)
                local player = self.gameTable:GetPlayer(playerData.position_at + 1)
                local is_ting = info.ting_card_list ~= nil and #info.ting_card_list > 0
                local is_liujumanguan = false 
                if game_end_data.end_type == EMjGameEndType.HuanPai then
                    if info.fang_info ~= nil then
                        for _, fan in ipairs(info.fang_info) do
                            if fan.fang_type == EMjFangType.fangTypeLiuJuManGuan then
                                is_liujumanguan = true
                                info.is_liujumanguan = true
                                break
                            end
                        end
                    end
                end
    
                if is_liujumanguan then
                    self.is_liujumanguan = true
                end
    
                if is_ting and  is_liujumanguan then
                    if not player.isShowHandCard then
                        self:PrivateListChangeFlag(player, info.user_cards)
                    end
                    self.cor_tab:AppendFun(self.PushHandCardsCor, self, player)
                    push_players[info.user_id] = true
                elseif is_ting or is_jiuzhongjiupai then
                    push_players[info.user_id] = true
                    if is_jiuzhongjiupai then
                        if player.isActionEnd then
                            self.cor_tab:AppendFun(self.PushHandCardsCor, self, player, nil, nil)
                        end
                    else
                        if not player.isShowHandCard and not player.is_kai_lizhi then
                            self:PrivateListChangeFlag(player, info.user_cards)
                        end
                        self.cor_tab:AppendFun(self.PushHandCardsCor, self, player, nil, nil)
                    end
                end
            end
    
            --糊过牌的人手牌摊牌，如果已经听牌的忽略
            if game_end_data.bleeding_win_info_list ~= nil and #game_end_data.bleeding_win_info_list > 0 then
                for _, info in ipairs(game_end_data.bleeding_win_info_list) do
                    if not push_players[info.user_id] then
                        local playerData = self.componentOwner:GetPlayerData(info.user_id)
                        push_players[info.user_id] = true
                        local player = self.gameTable:GetPlayer(playerData.position_at + 1)
                        if not player.isShowHandCard then
                            local user_cards =  info.user_cards
                            GameHelper.SortHands(user_cards)
                            self:PrivateListChangeFlag(player, user_cards)
                        end
                        self.cor_tab:AppendFun(self.PushHandCardsCor, self, player)
                    end
                end
            end
            coroutine.wait(0.2)
            --慌牌流局，剩余的人盖住手牌
            local room_data = self.componentOwner:GetEnterRoomData()
            for k,v in pairs(room_data.players or {}) do
                if not push_players[v.user.user_id] then
                    local player = self.gameTable:GetPlayer(v.position_at + 1)
                    self.cor_tab:AppendFun(self.CoverHandCardsCor, self, player)
                end
            end
        end
        
        coroutine.wait(2)
        --显示为流局
        UIHelper.ShowView(UIViewDef.GameResultLiuJu, self.game_end_data, self.componentOwner:GetEnterRoomData(), self.componentOwner:GetGameStartData())
    else
       local push_players = {}
        --糊过牌的人手牌摊牌，如果已经听牌的忽略
       if game_end_data.bleeding_win_info_list ~= nil and #game_end_data.bleeding_win_info_list > 0 then
            for _, info in ipairs(game_end_data.bleeding_win_info_list) do
                if not push_players[info.user_id] then
                    local playerData = self.componentOwner:GetPlayerData(info.user_id)
                    push_players[info.user_id] = true
                    local player = self.gameTable:GetPlayer(playerData.position_at + 1)
                    if not player.isShowHandCard then
                        local user_cards =  info.user_cards
                        GameHelper.SortHands(user_cards)
                        self:PrivateListChangeFlag(player,user_cards)
                    end
                    self.cor_tab:AppendFun(self.PushHandCardsCor, self, player)
                end
            end
        end
        coroutine.wait(0.2)
        local room_data = self.componentOwner:GetEnterRoomData()
        for k,v in pairs(room_data.players or {}) do
           if not push_players[v.user.user_id] then
               local player = self.gameTable:GetPlayer(v.position_at + 1)
               self.cor_tab:AppendFun(self.CoverHandCardsCor, self, player)
           end
        end
        coroutine.wait(2)
        if self.game_end_data.end_type == EMjGameEndType.BleedAllKonck then--PC
             local enter_room_data = self.componentOwner:GetEnterRoomData()
             local game_start_data =  self.componentOwner:GetGameStartData()
             UIHelper.ShowView(UIViewDef.BleedResultSingle,game_end_data,enter_room_data,game_start_data)
        else
            UIHelper.ShowView(UIViewDef.GameResultLiuJu, self.game_end_data, self.componentOwner:GetEnterRoomData(), self.componentOwner:GetGameStartData())
        end
    end       
end


function M:ShowTingPaiCor()
    --等待牌出完
    while self:IsInOutCard() do
        coroutine.wait(0.1)
    end
    --有听牌的需要先展示手牌
    --local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local game_end_data = self.game_end_data
    local is_jiuzhongjiupai = game_end_data.end_type == EMjGameEndType.JiuZhongJiuPai
    local is_sanjiahule = game_end_data.end_type == EMjGameEndType.SanJiaHuLe

    if game_end_data.win_info ~= nil and #game_end_data.win_info > 0 then
        for _, info in ipairs(game_end_data.win_info) do
            local playerData = self.componentOwner:GetPlayerData(info.user_id)
            local player = self.gameTable:GetPlayer(playerData.position_at + 1)
            local is_ting = info.ting_card_list ~= nil and #info.ting_card_list > 0
            local is_liujumanguan = false 
            if game_end_data.end_type == EMjGameEndType.HuanPai then
                if info.fang_info ~= nil then
                    for _, fan in ipairs(info.fang_info) do
                        if fan.fang_type == EMjFangType.fangTypeLiuJuManGuan then
                            is_liujumanguan = true
                            info.is_liujumanguan = true
                            break
                        end
                    end
                end
            end

            if is_liujumanguan then
                self.is_liujumanguan = true
            end

            if is_ting and  is_liujumanguan then
                if not player.isShowHandCard then
                    self:PrivateListChangeFlag(player, info.user_cards)
                end
            
                self.cor_tab:AppendFun(self.PushHandCardsCor, self, player)
            elseif is_ting or is_jiuzhongjiupai then
                if is_jiuzhongjiupai then
                    --九种就牌已经在ActionEndGame里面处理同步手牌了
                    if player.isActionEnd then
                        self.cor_tab:AppendFun(self.PushHandCardsCor, self, player, nil, nil)
                    else
                         --把手牌倒下(九种九牌其他玩家不需要盖牌)
                        --self.cor_tab:AppendFun(self.CoverHandCardsCor, self, player)
                    end
                else
                    if not player.isShowHandCard and not player.is_kai_lizhi then
                        self:PrivateListChangeFlag(player, info.user_cards)
                    end
                    self.cor_tab:AppendFun(self.PushHandCardsCor, self, player, nil, nil)
                end
            else
                --把手牌倒下
                local end_type = game_end_data.end_type
                if not un_cover_hand_type[end_type] then
                    self.cor_tab:AppendFun(self.CoverHandCardsCor, self, player)
                end
            end
        end

        --慌牌流局，剩余的人盖住手牌
        self.cor_tab:AppendFun(function()
            coroutine.wait(0.5)
            if game_end_data.end_type == EMjGameEndType.HuanPai then
                for _, player in ipairs(self.gameTable.playerChairList) do
                    local is_ting
                    for __, info in ipairs(game_end_data.win_info) do
                        local playerData = self.componentOwner:GetPlayerData(info.user_id)
                        if (playerData.position_at + 1) == player:GetChairID() then
                            is_ting = true
                        end
                    end
                    if not is_ting then
                        self.cor_tab:AppendFun(self.CoverHandCardsCor, self, player)
                    end
                end
            end
        end)
        
    else
        for _, player in ipairs(self.gameTable.playerChairList) do
            if is_jiuzhongjiupai then
                --九种就牌已经在ActionEndGame里面处理同步手牌了
                if player.isActionEnd then
                    self.cor_tab:AppendFun(self.PushHandCardsCor, self, player, nil, nil)
                else
                     --把手牌倒下
                    --self.cor_tab:AppendFun(self.CoverHandCardsCor, self, player)
                end
            elseif is_sanjiahule then
                if player.lastAction == EMjActionType.ActionChiHu then
                    self.cor_tab:AppendFun(self.PushHandCardsCor, self, player, nil, nil)
                else
                    --self.cor_tab:AppendFun(self.CoverHandCardsCor, self, player)
                end
            elseif game_end_data.end_type == EMjGameEndType.SiJiaLiZhi or game_end_data.end_type == EMjGameEndType.SanJiaLiZhi then
                --展示手牌
                self.cor_tab:AppendFun(self.PushHandCardsCor, self, player, nil, nil)
            else
                --把手牌倒下
                local end_type = game_end_data.end_type
                if not un_cover_hand_type[end_type] then
                    self.cor_tab:AppendFun(self.CoverHandCardsCor, self, player)
                end
            end
        end
    end
    coroutine.wait(1)
    --显示为流局
    UIHelper.ShowView(UIViewDef.GameResultLiuJu, self.game_end_data, self.componentOwner:GetEnterRoomData(), self.componentOwner:GetGameStartData())
end

function M:ShowCheatCor(user_id)
    --推牌
    local playerData = self.componentOwner:GetPlayerData(user_id)
    local player = self.gameTable:GetPlayer(playerData.position_at + 1)
    local action = player:GetLastAction()
    if action == EMjActionType.ActionChiHu then
        self.cor_tab:AppendFun(self.PushHandCardsCor, self, player)
        coroutine.wait(1.6)
    elseif action == EMjActionType.ActionZiMo then
        local lookPlayer = self.gameTable:GetLookPlayer()
        if lookPlayer == player and not player.is_kai_lizhi then
            self:MoveToPrivateNode(player, action)
        end
        --自摸为先把胡的牌放下(需要手动作) ,推开手牌，在播放特效
        local huCard = player.huCard
        if huCard == nil then
            huCard = player.privateList[#player.privateList]
        end
        local offset_x = GameParam.MjCardW
        local offset_z = GameParam.MjCardH / 4
        offset_x = 0
        offset_z = 0
        local hu_card_pos = huCard:GetPos()
        huCard.cardTrans.parent = player:GetSrcPrivateNode()
        huCard.cardTrans.localEulerAngles = cache_vec3:Set(0, 0, 0)

        huCard:SetPos(cache_vec3:Set(hu_card_pos.x + offset_x, hu_card_pos.y + offset_z, hu_card_pos.z))
        local hu_card_world_pos = huCard.cardTrans.position
        self:ChangeCardToPrivate(huCard, player:GetSrcPrivateNode())
        huCard:ShowShadow(false)
        local hand_info = self:GetHandInfo(player)
        local chair_id = player:GetChairID()
        local zimo_animator
        local zimo_second_animator;
        local cardGo = huCard.cardGo
        local hu_parent = cardGo.transform.parent
        local is_add_wait = false
        local pos_info = hand_info:GetAnimPosInfo(chair_id, self.gameTable:GetLookChairID())
        local anim_info = hand_info:GetHandAnimInfo()
        zimo_animator = anim_info.animator
        zimo_second_animator = anim_info.second_animator
        local hand_node = anim_info.hand_obj
        local zimo_node = anim_info.node
        zimo_node.parent.localScale = Vector3(1,1,1)
        hand_node.transform.localEulerAngles = pos_info.rot
        local zimo_pos = pos_info.zimo_pos
        cache_vec3:Set(zimo_pos.x, zimo_pos.y, zimo_pos.z)
        local scale = GameParam.MjDiscardScale
        self:AddHandAnimPos(chair_id, cache_vec3, hu_card_pos, scale, offset_x, offset_z)
        hand_node.transform.localPosition = cache_vec3
        cardGo.transform.parent = zimo_node
        cardGo.transform.localPosition = cache_vec3:Set(0, 0, 0)
        cardGo.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
        hand_node.gameObject:SetActive(true)
        zimo_animator:Play("hand_zimo",0,0)
        if zimo_second_animator then
            zimo_second_animator:Play("hand_zimo",0,0)
            zimo_second_animator:Update(0)
        end
        zimo_animator:Update(0)
        coroutine.wait(0.417)
        SoundManager.Play(EnumDefine.SoundName.HuZiMo, SoundType.GameAct)
        coroutine.wait(0.5)
        huCard:ShowShadowBack()
        self.cor_tab:AppendFun(function()
            self:PushHandCardsCor(player, action)
        end)
        coroutine.wait(1)
    end
    local room_data = self.componentOwner:GetEnterRoomData()
    local start_data = self.componentOwner:GetGameStartData()
    UIHelper.ShowView(UIViewDef.GameResultCheat, self.game_end_data, room_data, start_data)
end

function M:OnShowGameEnd(data)
    --关闭指令战相关界面
    UIHelper.HideView(UIViewDef.TaiwanMahjongGameStart)
    UIHelper.HideView(UIViewDef.DirectiveReady)
    UIHelper.HideView(UIViewDef.DirectiveStart)
    UIHelper.HideView(UIViewDef.DirectiveCardInfo)
    UIHelper.HideView(UIViewDef.DirectiveReplenish)
    UIHelper.HideView(UIViewDef.DirectiveLog)
    UIHelper.HideView(UIViewDef.DirectiveSelectPlayer)
    UIHelper.HideView(UIViewDef.DirectiveWreck)
    UIHelper.HideView(UIViewDef.DirectiveTingTip)
    UIHelper.HideView(UIViewDef.DirectiveStateInfo)
    --关闭所有流血玩法界面
    UIHelper.HideView(UIViewDef.BleedLog)

    local room_data = self.componentOwner:GetEnterRoomData()
    if data.end_type == EMjGameEndType.VoteTermination then
        --不处理
        if room_data.options.game_play == EnumDefine.GamePlayType.Friend then
            --友人房 游戏中的投票终止 需要等终止界面动效播放完成
            if self.componentOwner.game_type == EGameType.Replay then
                UIHelper.ShowView(UIViewDef.GameResultVote)
            end
        else
            UIHelper.ShowView(UIViewDef.GameResultVote)
        end
        return
    end
    
    --强制结束，比如-超时
    if data.end_type == EMjGameEndType.ForcedEnd then
        UIHelper.ShowView(UIViewDef.GameResultVote)
        return 
    end

    self.is_show_game_end_over = false
    self.is_liujumanguan = false
    self.game_end_data = data

    --咋胡
    if data.end_type == EMjGameEndType.Cheat then
        for k,v in pairs(data.cheat_info_list or {}) do
            self.cor_tab:AppendFun(self.ShowCheatCor, self,v.user_id)
        end
        return 
    end

    if room_data.options.game_play == EnumDefine.GamePlayType.Purgatory then
        self.purgatoryResultStage = "settling"
        self.purgatoryFinalShown = false
        self.cor_tab:AppendFun(self.PurgatoryGameEndCor, self, data)
        return
    end

    --血流玩法慌牌流局不一样
    if room_data.options.game_play == EnumDefine.GamePlayType.BleedMahjong then
        if self.is_playing_bleed_hu then
            self.wait_play_bleed_game_end = true
        else
            self.wait_play_bleed_game_end = false
            self.cor_tab:AppendFun(self.BleedGameEndCor,self,data)
        end
        return
    end
        
    if data.end_type ~= EMjGameEndType.BaXianGuoHaiAndZiMoEnd and
        data.end_type ~= EMjGameEndType.BaXianGuoHaiEnd and  
        data.end_type ~= EMjGameEndType.ChiHu and 
        data.end_type ~= EMjGameEndType.ZiMo and
        data.end_type ~= EMjGameEndType.QiQiangYiAndChiHuEnd and 
        data.end_type ~= EMjGameEndType.QiQiangYiAndZiMoEnd and 
        data.end_type ~= EMjGameEndType.QiQiangYiEnd and
        data.end_type ~= EMjGameEndType.BleedAllKonck and
        data.end_type ~= EMjGameEndType.AK2PGuessSuccess then
            self.cor_tab:AppendFun(self.ShowTingPaiCor, self)
        return
    end

    self.cor_tab:AppendFun(self.ShowGameEndCor, self, data)
end

function M:OnGameResultSingleClose()

    --如果是血流麻将直接到结算上
    local room_data = self.componentOwner:GetEnterRoomData()
    if room_data.options.game_mode == EnumDefine.GameModeType.Bleed then
        if self.room_end_data then 
            local game_start_data = self.componentOwner:GetGameStartData()
            UIHelper.ShowView(UIViewDef.GameResultFinal,self.room_end_data,room_data,game_start_data)
        else
            Event.Brocast(InternalEvt.on_game_end_action_over)
        end
        return
    end

    --这里判断有没受卡影响分
    local command_game_info = GameHelper.GetCommandGameInfo(self.game_end_data) or {}
    local effect_score = command_game_info.affect_point_cards
    local be_directive_eff = effect_score and #effect_score > 0 
    if be_directive_eff then
        local look_chair_id = self.gameTable:GetLookChairID()
        UIHelper.ShowView(UIViewDef.GameResultDirectiveEffect,EnumDefine.DirectiveEffectType.NormalScore,self.game_end_data,self.componentOwner:GetEnterRoomData(),look_chair_id,effect_score)
    else
        UIHelper.ShowView(UIViewDef.GameResultScore, self.game_end_data, self.componentOwner:GetEnterRoomData())
    end

    if room_data.options.game_mode == EnumDefine.GameModeType.AK2P then
        local lookPlayer = self.gameTable:GetLookPlayer()
        lookPlayer:SetPrivateDisable(false)
    end
end

--指令战：最小改动
function M:OnGameResultDirectiveEffectClose(effect_type)
    local room_data = self.componentOwner:GetEnterRoomData()
    local start_data = self.componentOwner:GetGameStartData()
    if effect_type == EnumDefine.DirectiveEffectType.NormalFan then
        UIHelper.ShowView(UIViewDef.GameResultSingle, self.game_end_data, room_data, start_data)
    elseif effect_type == EnumDefine.DirectiveEffectType.NormalScore then
        UIHelper.ShowView(UIViewDef.GameResultScore, self.game_end_data,room_data)
    elseif effect_type == EnumDefine.DirectiveEffectType.LiuJuCloseFang then
        --判断有没有影响分的数据
        local command_game_info = GameHelper.GetCommandGameInfo(self.game_end_data) or {}
        local effect_score = command_game_info.affect_point_cards
        local be_directive_eff = effect_score and #effect_score > 0 
        if be_directive_eff then
            local look_chair_id = self.gameTable:GetLookChairID()
            UIHelper.ShowView(UIViewDef.GameResultDirectiveEffect,EnumDefine.DirectiveEffectType.LiuJuCloseScore,self.game_end_data,self.componentOwner:GetEnterRoomData(),look_chair_id,effect_score)
        else
            self:PlayLiuju()
        end
    elseif effect_type == EnumDefine.DirectiveEffectType.LiuJuCloseScore then
        self:PlayLiuju()
    end
end

function M:OnShowRoomEnd(data)
    self.room_end_data = data
    if self.componentOwner:GetEnterRoomData().options.game_play == EnumDefine.GamePlayType.Purgatory then
        if self.is_show_game_end_over then
            self:FinishPurgatoryGameEnd()
        end
        return
    end
    if self.componentOwner.game_type == EGameType.PlayGuide then
        local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
        if guideModel:GetIsSkipStuEnd() then
            self.is_show_game_end_over = true
        end       
    end
    if self.is_show_game_end_over then
        local enter_room_data = self.componentOwner:GetEnterRoomData()
        UIHelper.ShowView(UIViewDef.GameResultFinal, self.room_end_data, enter_room_data, self.componentOwner:GetGameStartData())
    end
end

function M:OnGameResultScoreClose()
    self.is_show_game_end_over = true
    local room_data = self.componentOwner:GetEnterRoomData()
    local cur_game_play = room_data.options.game_play
    if cur_game_play == EnumDefine.GamePlayType.BleedMahjong then
        if self.wait_play_bleed_game_end then
            --等待播结算
            -- BleedHu -> GameEnd
            self.wait_play_bleed_game_end = false
            self.cor_tab:AppendFun(self.BleedGameEndCor,self,self.game_end_data)
        else
            if self.game_end_data ~= nil then
                UIHelper.HideView(UIViewDef.GameResultScore) --必要的
                UIHelper.HideView(UIViewDef.BleedCurrencySettlement)
                if self.game_end_data.end_type == EMjGameEndType.BleedSomeBobyAndLiuJu or self.game_end_data.end_type == EMjGameEndType.BleedAllKonck then
                    --终局流局但是有人胡过牌
                    local enter_room_data = self.componentOwner:GetEnterRoomData()
                    local game_start_data =  self.componentOwner:GetGameStartData()
                    UIHelper.ShowView(UIViewDef.BleedResultSingle,self.game_end_data,enter_room_data,game_start_data)
                else
                    if self.room_end_data ~= nil then
                        UIHelper.ShowView(UIViewDef.GameResultFinal, self.room_end_data, self.componentOwner:GetEnterRoomData(), self.componentOwner:GetGameStartData())
                    else
                        if not self.is_replay then
                            GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqUserPrepare()
                        end
                        Event.Brocast(InternalEvt.on_game_end_action_over) 
                    end
                end
            else
                if not self.is_replay then
                    GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqUserPrepare()
                end
            end
        end
        return
    end

    if self.room_end_data ~= nil then
        UIHelper.HideView(UIViewDef.BleedCurrencySettlement)
        UIHelper.HideView(UIViewDef.GameResultScore) --必要的
        UIHelper.ShowView(UIViewDef.GameResultFinal, self.room_end_data, self.componentOwner:GetEnterRoomData(), self.componentOwner:GetGameStartData())
    else
        if not self.is_replay then
            GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqUserPrepare()
        end
        Event.Brocast(InternalEvt.on_game_end_action_over)
    end
end

function M:OnGameResultLiuiJuClose(end_type)
    
    --这里需要处理
    local command_game_info = GameHelper.GetCommandGameInfo(self.game_end_data) or {}
    local effect_fang = command_game_info.affect_fang_cards
    local be_eff_fang = effect_fang and #effect_fang > 0 
    local effect_score = command_game_info.affect_point_cards
    local be_eff_score = effect_score and #effect_score > 0 
    if be_eff_fang then
        local look_chair_id = self.gameTable:GetLookChairID()
        local room_data = self.componentOwner:GetEnterRoomData()
        UIHelper.ShowView(UIViewDef.GameResultDirectiveEffect,EnumDefine.DirectiveEffectType.LiuJuCloseFang,self.game_end_data,room_data,look_chair_id,effect_fang)
    elseif be_eff_score and not self.is_liujumanguan then
        local look_chair_id = self.gameTable:GetLookChairID()
        local room_data = self.componentOwner:GetEnterRoomData()
        UIHelper.ShowView(UIViewDef.GameResultDirectiveEffect,EnumDefine.DirectiveEffectType.LiuJuCloseScore,self.game_end_data,room_data,look_chair_id,effect_score)
    else
        self:PlayLiuju()
    end
end

function M:PlayLiuju()
    --流局滿貫在走一遍胡牌的流程
    if self.is_liujumanguan then
        self.cor_tab:AppendFun(self.ShowLiuJuManGuanCor, self, self.game_end_data)
        return
    end
    --流局界面显示结束后 查看是否有支付点棒
    local has_profit_change = false
    if self.game_end_data ~= nil and self.game_end_data.user_profit ~= nil then
        for _, profit in ipairs(self.game_end_data.user_profit) do
            if profit.point_profit ~= nil and profit.point_profit ~= 0 then
                has_profit_change = true
                break
            end
        end
    end

    --这个结束类型一定
    if self.game_end_data.end_type == EMjGameEndType.BleedAllKonck then
        self:OnGameResultScoreClose()
        if not self.is_replay then
            GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqUserPrepare()
        end
    end

    if has_profit_change then
        local enter_room_data = self.componentOwner:GetEnterRoomData()
        if enter_room_data.options.game_mode == EnumDefine.GameModeType.Bleed then
            UIHelper.ShowView(UIViewDef.BleedCurrencySettlement,self.game_end_data,enter_room_data)
        else
            UIHelper.ShowView(UIViewDef.GameResultScore,self.game_end_data,enter_room_data)
        end
    else
        self:OnGameResultScoreClose()
    end
end

function M:OnBackLogTable()
    if self.is_replay then
        self.room_end_data = nil
    end
end

function M:OnGameResultVoteShow()
    --需要投票界面显示完成 在显示终局结算界面
    self.is_show_game_end_over = false
end

function M:OnGameResultVoteClose()
    self.is_show_game_end_over = false
    if self.room_end_data ~= nil then
        UIHelper.ShowView(UIViewDef.GameResultFinal, self.room_end_data, self.componentOwner:GetEnterRoomData(), self.componentOwner:GetGameStartData())
    end
end

function M:OnBleedExchangeCardReady()
    self.gameTable:PlayerPrepareToExChange()
end

function M:OnBleedExchangeCardComplate(display_type,swap_out_cards,swap_in_cards)
    --交换的牌全部放下
    if not self.disable_anim then
        self.cor_tab:AppendFun(self.BleedExchangeCardAnimCor, self,display_type,swap_out_cards,swap_in_cards)
    else
        self.gameTable:PlayerPrepareToExChange(swap_out_cards)
        self.gameTable:BringDownExchangeCards()
        self.gameTable:BleedExchangeCardToHand(swap_in_cards)
        self.gameTable:ReSetBleedExchangeNode()
        local lookPlayer = self.gameTable:GetLookPlayer()
        lookPlayer:BleedExCardFallDone()
    end
end

---血流玩法 换牌流程
function M:BleedExchangeCardAnimCor(display_type,swap_out_cards,swap_in_cards)

    Event.Brocast(InternalEvt.on_bleed_exchange_card_uianim,display_type)
    self.gameTable:PlayerPrepareToExChange(swap_out_cards)
    coroutine.wait(0.4)
    self.gameTable:BringDownExchangeCards()
    coroutine.wait(0.4)
    self.gameTable:BleedAnimExchangeDisplay(display_type)
    coroutine.wait(0.4)
    self.gameTable:BleedExchangeCardToHand(swap_in_cards)
    coroutine.wait(1)
    self.gameTable:ReSetBleedExchangeNode()
    local lookPlayer = self.gameTable:GetLookPlayer()
    lookPlayer:BleedExCardFallDone()
  
    Event.Brocast(InternalEvt.on_bleed_exchange_card_animation_done)
end

--胡牌表现 (如果是自摸chong_chair_id = 0)
-- 血流使用原来的效果选择和表现流程。
function M:OnBleedHuDisplay(data)
    --谁放铳,获取糊打那张牌
    local hu_chair_ids = {}
    local huPlayers = {}
    local hu_user_data = {}
    local is_man_guan = false
    local is_yi_man = false

    for k,hu_user in pairs(data.hu_users or {}) do
        local huPlayerData = self.componentOwner:GetPlayerData(hu_user.user_id)
        if huPlayerData then
            local chair_id = huPlayerData.position_at + 1
            table.insert(hu_chair_ids,chair_id)
            local huPlayer = self.gameTable:GetPlayer(chair_id)
            hu_user_data[chair_id] = hu_user
            table.insert(huPlayers,huPlayer)
        end
        --役满or满贯
        if hu_user.bash_points and hu_user.bash_points >= 2000 then
            is_man_guan = true
        end
        if hu_user.fang_num and hu_user.fang_num >= 13 then
            is_yi_man = true
        end
    end

    if data.chong_user_id ~= 0 then
        local chongPlayerData = self.componentOwner:GetPlayerData(data.chong_user_id)
        if chongPlayerData then
            local chong_chair_id = chongPlayerData.position_at + 1
        end
    end

    --取其中一个玩家的胡牌信息
    local onePlayer = huPlayers[1]
    local huCard = nil
    if data.hu_type == 0 then
        --吃糊
        local lastActionPlayer = self.gameTable:GetLastActionPlayer()
        huCard = lastActionPlayer:GetLastOutCard()
    else
        --當前視角的玩家自摸胡牌且沒有放下手牌需要考慮牌的位置
        local look_chair_id = self.gameTable:GetLookChairID()
        if look_chair_id == hu_chair_ids[1] then
            local lastCard = onePlayer.privateList[#onePlayer.privateList]
            local hu_flag = hu_user_data[look_chair_id].hu_card
            local findCard = nil
            if lastCard:GetFlag() ~= hu_flag then
                local aimHuCard = onePlayer:GetHandCard(hu_flag,1)
                if aimHuCard then
                    local operateSet = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOperateSet()
                    if operateSet[EMjOperateType.Li] then
                        onePlayer:BleedExchangeTwoCard(lastCard,aimHuCard)
                        onePlayer:SortHandCard(true)
                        onePlayer:RepositionHandCard(false,true)
                    else
                        local aimpos = aimHuCard:GetPos()
                        local curpos = lastCard:GetPos()
                        aimHuCard:SetPos(curpos)
                        lastCard:SetPos(aimpos)
                    end
                    findCard = aimHuCard
                end
            end
            huCard = findCard == nil and lastCard or findCard
        else
            local hu_chair_id = hu_chair_ids[1]
            local hu_flag = hu_user_data[hu_chair_id].hu_card
            huCard = onePlayer.privateList[#onePlayer.privateList]
            huCard:ChangeFlag(hu_flag)
        end
    end

    local hu_level = 2
    local hu_sound_eff = "se_he_Fury_Waves_2"
    local effect_name = "Hu_WaterTornado_FXs2"
    local hu_times = 0.5
    if is_man_guan then
        effect_name = "Hu_WaterTornado_FXs3"
        hu_sound_eff = "se_he_Fury_Waves_3"
        hu_level = 3
        hu_times = 0.5
    end
    if is_yi_man then
        effect_name = "Hu_WaterTornado_FX"
        hu_sound_eff = "se_he_Fury_Waves_4"
        hu_level = 4
        hu_times = 2
    end

    local play_params = {
        level          = hu_level,
        effect_res     = effect_name,
        effect_audio   = hu_sound_eff,
        hu_effect_time = hu_times,
    }
    if huCard == nil then
        logError("没有胡的牌")
        return
    end

    --牌谱 切禁用动画
    if self.disable_anim and self.is_replay then
        if data.hu_type == 0 then
            huCard:SetBleedChongDisplay(true)
        else
            --把牌放到拔北的位置上
            local huPlayer  = huPlayers[1]
            huCard:ShowShadowBack()
            huPlayer:RemoveBleedZiMoCard(huCard)
            huPlayer:MoveToBleedZimoNode(huCard)
        end

        local lookPlayer = self.gameTable:GetLookPlayer()
        for k,player in pairs(huPlayers or {}) do
            if lookPlayer == player then
                if not lookPlayer:GetIsPutDownHandCard() then
                    lookPlayer:PutDownHandCards()
                    break
                end
            end
        end
        self.is_playing_bleed_hu = false
    else
        self.is_playing_bleed_hu = true
        --荣和
        if data.hu_type == 0 then
            self.cor_tab:AppendFun(self.BleedRongDisplayCor,self,hu_chair_ids,play_params,data.hu_type,huCard,huPlayers,data)
        else
            --自摸不存在一炮多响不处理
            self.cor_tab:AppendFun(self.BleedZiMoDisplayCor,self,hu_chair_ids[1],play_params,data.hu_type,huCard,huPlayers[1],data)
        end
    end
end

-- 展示本次和牌并播放固定特效。
---@param data CMDPurgatoryHuInfoBrc
function M:OnPurgatoryHuDisplay(data)
    --谁放铳,获取糊打那张牌
    local hu_chair_ids = {}
    local huPlayers = {}
    local hu_user_data = {}

    for k, hu_user in pairs(data.hu_users or {}) do
        local huPlayerData = self.componentOwner:GetPlayerData(hu_user.user_id)
        if huPlayerData then
            local chair_id = huPlayerData.position_at + 1
            table.insert(hu_chair_ids, chair_id)
            local huPlayer = self.gameTable:GetPlayer(chair_id)
            hu_user_data[chair_id] = hu_user
            table.insert(huPlayers, huPlayer)
        end
    end

    --取其中一个玩家的胡牌信息
    local onePlayer = huPlayers[1]
    ---@type Card
    local huCard = nil
    if data.hu_type == 0 then
        --吃糊
        local lastActionPlayer = self.gameTable:GetLastActionPlayer()
        huCard = lastActionPlayer:GetLastOutCard()
    else
        --當前視角的玩家自摸胡牌且沒有放下手牌需要考慮牌的位置
        local look_chair_id = self.gameTable:GetLookChairID()
        if look_chair_id == hu_chair_ids[1] then
            local lastCard = onePlayer.privateList[#onePlayer.privateList]
            local hu_flag = hu_user_data[look_chair_id].hu_card
            local findCard = nil
            local selected = onePlayer.purgatoryInfo.selectedZiMoCard
            onePlayer.purgatoryInfo.selectedZiMoCard = nil
            if selected and (TableUtil.IndexOf(onePlayer.privateList, selected) == -1 or selected:GetFlag() ~= hu_flag) then
                selected = nil
            end
            if lastCard:GetFlag() ~= hu_flag or (selected and selected ~= lastCard) then
                local aimHuCard = selected or onePlayer:GetHandCard(hu_flag, 1)
                if aimHuCard then
                    local operateSet = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOperateSet()
                    if operateSet[EMjOperateType.Li] then
                        onePlayer:ExchangeHandCards(lastCard, aimHuCard)
                        onePlayer:SortHandCard(true)
                        onePlayer:RepositionHandCard(false, true)
                    else
                        local aimpos = aimHuCard:GetPos()
                        local curpos = lastCard:GetPos()
                        aimHuCard:SetPos(curpos)
                        lastCard:SetPos(aimpos)
                    end
                    findCard = aimHuCard
                end
            end
            huCard = findCard == nil and lastCard or findCard
        else
            local hu_chair_id = hu_chair_ids[1]
            local hu_flag = hu_user_data[hu_chair_id].hu_card
            huCard = onePlayer.privateList[#onePlayer.privateList]
            huCard:ChangeFlag(hu_flag)
        end
    end

    local hu_level = 2
    local hu_sound_eff = "se_event_purgatory_he"
    local effect_name = "Hu_BloodTornado_FX"
    local hu_times = 0.5

    local play_params = {
        level = hu_level,
        effect_res = effect_name,
        effect_audio = hu_sound_eff,
        hu_effect_time = hu_times,
    }
    if huCard == nil then
        logError("没有胡的牌")
        self:UpdatePurgatoryTableScores(data.profit_list)
        return
    end

    --牌谱 切禁用动画
    if self.disable_anim and self.is_replay then
        if data.hu_type == 0 then
            huCard:SetPurgatoryChongDisplay(true)
        else
            --把牌放到拔北的位置上
            local huPlayer = huPlayers[1]
            huCard:ShowShadowBack()
            huPlayer:RemovePurgatoryZiMoCard(huCard)
            huPlayer:MoveToPurgatoryZimoNode(huCard)
        end

        local lookPlayer = self.gameTable:GetLookPlayer()
        for k, player in pairs(huPlayers or {}) do
            if lookPlayer == player then
                if not lookPlayer:GetIsPurgatoryPutDownHandCard() then
                    lookPlayer:PutDownPurgatoryHandCards()
                    break
                end
            end
        end
        self:UpdatePurgatoryTableScores(data.profit_list)
        self.is_playing_purgatory_hu = false
    else
        self.is_playing_purgatory_hu = true
        --荣和
        if data.hu_type == 0 then
            self.cor_tab:AppendFun(self.PurgatoryRongDisplayCor, self, hu_chair_ids, play_params, data.hu_type, huCard, huPlayers, data)
        else
            --自摸不存在一炮多响不处理
            self.cor_tab:AppendFun(self.PurgatoryZiMoDisplayCor, self, hu_chair_ids[1], play_params, data.hu_type, huCard, huPlayers[1], data)
        end
    end
end

-- 连续和牌通用表现入口，协议对象本身保持原样。


--胡牌特效是固定的，这里不做过多处理
function M:BleedRongDisplayCor(hu_chair_ids,play_params,hu_type,huCard,huPlayers,data)
    local enter_room_data = self.componentOwner:GetEnterRoomData()
    local look_chair_id = self.gameTable:GetLookChairID()
    --胡牌表现数据
    local hu_level = play_params.level
    local hu_effect_name = play_params.effect_res
    local eff_audio_name = play_params.effect_audio
    local hu_effect_time = play_params.hu_effect_time
    if not self.disable_effect then
        for k,chair_id in pairs(hu_chair_ids or {}) do
            local player_data = self.componentOwner:GetPlayerDataByChairID(chair_id)
            SoundManager.PlayRoleAct(player_data.user.role_id,player_data.user.skin_id, player_data.user.model,EMjActionType.ActionChiHu,nil,nil,player_data.user.voice_model,nil,player_data.user.special_effect_id)
            Event.Brocast(InternalEvt.show_room_anim, EMjActionType.ActionChiHu, chair_id, self.gameTable:GetLookChairID(), self.componentOwner:GetPlayerDataByChairID(chair_id),nil,data)
        end
        coroutine.wait(0.5)
    end

    local hu_effect_go = GameModules.EffectMgr:GetEffect(hu_effect_name)
    --播放特效音效
    SoundManager.PlayWithPath("bleedmahjong",eff_audio_name, SoundType.GameAct)
    local hu_card_world_pos = huCard:GetWorldPos()
    if hu_level >= 4 then
        hu_effect_go.transform.position = cache_vec3:Set(0,0,-0.357)
    else
        hu_effect_go.transform.position = hu_card_world_pos
    end

    self.hu_effect_go = hu_effect_go
    self.hu_effect_name = hu_effect_name
    coroutine.wait(hu_effect_time)

    --销毁特效
    self.timerTable:Append(function()
        GameModules.EffectMgr:DestroyEffectByGo(hu_effect_go, hu_effect_name)
        self:ClearHuEffectGoCache()
    end, 5 + hu_effect_time, 1)

    self.timerTable:Append(function()
        huCard.cardTrans.position = hu_card_world_pos
    end, 0.7, 1)

    huCard:SetBleedChongDisplay(true)
    coroutine.wait(1)
    -- --特效播完开始算分
    local make_game_end_data = {
        user_profit   = data.profit_list,
        look_chair_id = look_chair_id,
        bleed_data    = data,
        chong_user_id = data.chong_user_id
    }

    UIHelper.ShowView(UIViewDef.BleedCurrencySettlement,make_game_end_data,enter_room_data)
    -- --同时把这个玩家的手牌放下去
    local lookPlayer = self.gameTable:GetLookPlayer()
    for k,player in pairs(huPlayers or {}) do
        if lookPlayer == player then
            if not lookPlayer:GetIsPutDownHandCard() then
                lookPlayer:PutDownHandCards()
            end
        end
    end
    self.is_playing_bleed_hu = false
end


function M:BleedZiMoDisplayCor(hu_chair_id, play_params,hu_type,huCard,huPlayer,data)
    local enter_room_data = self.componentOwner:GetEnterRoomData()
    local look_chair_id = self.gameTable:GetLookChairID()

    if not self.disable_effect then
        local player_data = self.componentOwner:GetPlayerDataByChairID(hu_chair_id)
        SoundManager.PlayRoleAct(player_data.user.role_id,player_data.user.skin_id, player_data.user.model,EMjActionType.ActionZiMo,nil,nil,player_data.user.voice_model,nil,player_data.user.special_effect_id)
        Event.Brocast(InternalEvt.show_room_anim, EMjActionType.ActionZiMo, hu_chair_id, self.gameTable:GetLookChairID(), self.componentOwner:GetPlayerDataByChairID(hu_chair_id),nil,data)
        coroutine.wait(0.5)
    end

    --拍牌
     local lookPlayer = self.gameTable:GetLookPlayer()
     if lookPlayer == huPlayer then
         self:MoveToPrivateNode(lookPlayer, EMjActionType.ActionZiMo)
     end

     --天糊自摸先处理自摸的牌（把牌放在最后）

     --自摸为先把胡的牌放下(需要手动作) ,推开手牌，在播放特效
     local huCard = huCard
     local offset_x = GameParam.MjCardW
     local offset_z = GameParam.MjCardH / 4
     offset_x = 0
     offset_z = 0
     local hu_card_pos = huCard:GetPos()
     huCard.cardTrans.parent = huPlayer:GetSrcPrivateNode()
     huCard.cardTrans.localEulerAngles = cache_vec3:Set(0, 0, 0)
     huCard:SetPos(cache_vec3:Set(hu_card_pos.x + offset_x, hu_card_pos.y + offset_z, hu_card_pos.z))
     local hu_card_world_pos = huCard.cardTrans.position
     self:ChangeCardToPrivate(huCard, huPlayer:GetSrcPrivateNode())
     huCard:ShowShadow(false)
     local hand_info = self:GetHandInfo(huPlayer)
     local chair_id = huPlayer:GetChairID()
     local zimo_animator
     local second_animator
     local hand_node
     local cardGo = huCard.cardGo
     local hu_parent = cardGo.transform.parent
     local is_add_wait = false
     if not self.disable_hand then
         local pos_info = hand_info:GetAnimPosInfo(chair_id, self.gameTable:GetLookChairID())
         local anim_info = hand_info:GetHandAnimInfo()
         zimo_animator = anim_info.animator
         second_animator = anim_info.second_animator
         hand_node = anim_info.hand_obj
         local zimo_node = anim_info.node
         zimo_node.parent.localScale = Vector3(1,1,1)
         hand_node.transform.localEulerAngles = pos_info.rot
         local zimo_pos = pos_info.zimo_pos
         cache_vec3:Set(zimo_pos.x, zimo_pos.y, zimo_pos.z)

         local scale = GameParam.MjDiscardScale
         self:AddHandAnimPos(chair_id, cache_vec3, hu_card_pos, scale, offset_x, offset_z)
         hand_node.transform.localPosition = cache_vec3

         cardGo.transform.parent = zimo_node
         cardGo.transform.localPosition = cache_vec3:Set(0, 0, 0)
         cardGo.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
         hand_node.gameObject:SetActive(true)
         zimo_animator:Play("hand_zimo",0,0)
         if second_animator then
             second_animator:Play("hand_zimo",0,0)
             second_animator:Update(0)
         end
         zimo_animator:Update(0)
         coroutine.wait(0.417)   --另外的时间放在了 is_add_wait 内 0.3 
         is_add_wait = true
     else
         huCard:SetLocalAngles(cache_vec3:Set(90, 0, 0))
     end
     SoundManager.Play(EnumDefine.SoundName.HuZiMo, SoundType.GameAct)
     
     if is_add_wait then
         coroutine.wait(0.2)
         cardGo.transform.parent = hu_parent
         hand_node.gameObject:SetActive(false)
     end

     --等0.3s 间隔拍牌音效和胡牌音效
     coroutine.wait(0.3)
     huCard:ShowShadowBack()

    if not self.disable_hand then
        coroutine.wait(0.5)
    end

    --胡牌表现数据
    local level = play_params.level
    local hu_effect_name = play_params.effect_res
    local eff_audio_name = play_params.effect_audio
    local hu_effect_time = play_params.hu_effect_time

    local hu_effect_go = GameModules.EffectMgr:GetEffect(hu_effect_name)
    hu_effect_go.transform.position = cardGo.transform.position

    if level >= 4 then
        hu_effect_go.transform.position = cache_vec3:Set(0,0,-0.357)
    else
        hu_effect_go.transform.position = hu_card_world_pos
    end
    self.hu_effect_go = hu_effect_go
    self.hu_effect_name = hu_effect_name
    SoundManager.PlayWithPath("bleedmahjong",eff_audio_name, SoundType.GameAct)
    coroutine.wait(hu_effect_time)

    self.timerTable:Append(function()
        if hand_node ~= nil then
            hand_node.gameObject:SetActive(false)
        end
        GameModules.EffectMgr:DestroyEffectByGo(hu_effect_go, hu_effect_name)
        self:ClearHuEffectGoCache()
    end, 5 + hu_effect_time, 1)

    --把牌放到拔北的位置上
    huPlayer:RemoveBleedZiMoCard(huCard)
    huPlayer:MoveToBleedZimoNode(huCard)


    local out_list = {}
    for _, player_info in ipairs(enter_room_data.players) do
        local player_data = self.componentOwner:GetPlayerData(player_info.user.user_id)
        if player_data then
            local player = self.gameTable:GetPlayer(player_data.position_at + 1)
            if player and player:GetIsBleedOut() then
                --被击飞了
                table.insert(out_list,player_info.user.user_id)
            end
        end
    end

    coroutine.wait(1)
    -- --特效播完开始算分
    local make_game_end_data = {
        user_profit  = data.profit_list,
        look_chair_id = look_chair_id,
        bleed_data = data,
        zi_mo = true,
        out_list = out_list,--被击飞的玩家
    }

    UIHelper.ShowView(UIViewDef.BleedCurrencySettlement,make_game_end_data,enter_room_data)


    -- --同时把这个玩家的手牌放下去
    local lookPlayer = self.gameTable:GetLookPlayer()
    if lookPlayer == huPlayer then
        if not lookPlayer:GetIsPutDownHandCard() then
            lookPlayer:PutDownHandCards()
        end
    end
    self.is_playing_bleed_hu = false
end


-- 展示荣和与点数变化。
---@param data CMDPurgatoryHuInfoBrc
function M:PurgatoryRongDisplayCor(hu_chair_ids, play_params, hu_type, huCard, huPlayers, data)
    --胡牌表现数据
    local hu_level = play_params.level
    local hu_effect_name = play_params.effect_res
    local eff_audio_name = play_params.effect_audio
    local hu_effect_time = play_params.hu_effect_time
    if not self.disable_effect then
        for k, chair_id in pairs(hu_chair_ids or {}) do
            local player_data = self.componentOwner:GetPlayerDataByChairID(chair_id)
            SoundManager.PlayRoleAct(
                player_data.user.role_id,
                player_data.user.skin_id,
                player_data.user.model,
                EMjActionType.ActionChiHu,
                nil,
                nil,
                player_data.user.voice_model,
                nil,
                player_data.user.special_effect_id
            )
            Event.Brocast(
                InternalEvt.show_room_anim,
                EMjActionType.ActionChiHu,
                chair_id,
                self.gameTable:GetLookChairID(),
                self.componentOwner:GetPlayerDataByChairID(chair_id),
                nil,
                data
            )
        end
        coroutine.wait(0.5)
    end

    local hu_effect_go = GameModules.EffectMgr:GetEffect(hu_effect_name)
    --播放特效音效
    SoundManager.PlayWithPath("purgatory", eff_audio_name, SoundType.GameAct)
    local hu_card_world_pos = huCard:GetWorldPos()
    if hu_level >= 4 then
        hu_effect_go.transform.position = cache_vec3:Set(0, 0, -0.357)
    else
        hu_effect_go.transform.position = hu_card_world_pos
    end

    self.hu_effect_go = hu_effect_go
    self.hu_effect_name = hu_effect_name
    coroutine.wait(hu_effect_time)

    --销毁特效
    self.timerTable:Append(function()
        GameModules.EffectMgr:DestroyEffectByGo(hu_effect_go, hu_effect_name)
        self:ClearHuEffectGoCache()
    end, 5 + hu_effect_time, 1)

    self.timerTable:Append(function()
        huCard.cardTrans.position = hu_card_world_pos
    end, 0.7, 1)

    huCard:SetPurgatoryChongDisplay(true)
    coroutine.wait(1)
    self:ShowPurgatoryCurrencySettlement(data.profit_list, data)
    -- --同时把这个玩家的手牌放下去
    local lookPlayer = self.gameTable:GetLookPlayer()
    for k, player in pairs(huPlayers or {}) do
        if lookPlayer == player then
            if not lookPlayer:GetIsPurgatoryPutDownHandCard() then
                lookPlayer:PutDownPurgatoryHandCards()
            end
        end
    end
    self.is_playing_purgatory_hu = false
end

-- 展示自摸与点数变化。
---@param data CMDPurgatoryHuInfoBrc
function M:PurgatoryZiMoDisplayCor(hu_chair_id, play_params, hu_type, huCard, huPlayer, data)

    if not self.disable_effect then
        local player_data = self.componentOwner:GetPlayerDataByChairID(hu_chair_id)
        SoundManager.PlayRoleAct(
            player_data.user.role_id,
            player_data.user.skin_id,
            player_data.user.model,
            EMjActionType.ActionZiMo,
            nil,
            nil,
            player_data.user.voice_model,
            nil,
            player_data.user.special_effect_id
        )
        Event.Brocast(
            InternalEvt.show_room_anim,
            EMjActionType.ActionZiMo,
            hu_chair_id,
            self.gameTable:GetLookChairID(),
            self.componentOwner:GetPlayerDataByChairID(hu_chair_id),
            nil,
            data
        )
        coroutine.wait(0.5)
    end

    --拍牌
    local lookPlayer = self.gameTable:GetLookPlayer()
    if lookPlayer == huPlayer then
        self:MoveToPrivateNode(lookPlayer, EMjActionType.ActionZiMo)
    end

    --天糊自摸先处理自摸的牌（把牌放在最后）

    --自摸为先把胡的牌放下(需要手动作) ,推开手牌，在播放特效
    local huCard = huCard
    local offset_x = GameParam.MjCardW
    local offset_z = GameParam.MjCardH / 4
    offset_x = 0
    offset_z = 0
    local hu_card_pos = huCard:GetPos()
    huCard.cardTrans.parent = huPlayer:GetSrcPrivateNode()
    huCard.cardTrans.localEulerAngles = cache_vec3:Set(0, 0, 0)
    huCard:SetPos(cache_vec3:Set(hu_card_pos.x + offset_x, hu_card_pos.y + offset_z, hu_card_pos.z))
    local hu_card_world_pos = huCard.cardTrans.position
    self:ChangeCardToPrivate(huCard, huPlayer:GetSrcPrivateNode())
    huCard:SetDisable(false)
    huCard:ShowShadow(false)
    local hand_info = self:GetHandInfo(huPlayer)
    local chair_id = huPlayer:GetChairID()
    local zimo_animator
    local second_animator
    local hand_node
    local cardGo = huCard.cardGo
    local hu_parent = cardGo.transform.parent
    local is_add_wait = false
    if not self.disable_hand then
        local pos_info = hand_info:GetAnimPosInfo(chair_id, self.gameTable:GetLookChairID())
        local anim_info = hand_info:GetHandAnimInfo()
        zimo_animator = anim_info.animator
        second_animator = anim_info.second_animator
        hand_node = anim_info.hand_obj
        local zimo_node = anim_info.node
        zimo_node.parent.localScale = Vector3(1, 1, 1)
        hand_node.transform.localEulerAngles = pos_info.rot
        local zimo_pos = pos_info.zimo_pos
        cache_vec3:Set(zimo_pos.x, zimo_pos.y, zimo_pos.z)

        local scale = GameParam.MjDiscardScale
        self:AddHandAnimPos(chair_id, cache_vec3, hu_card_pos, scale, offset_x, offset_z)
        hand_node.transform.localPosition = cache_vec3

        cardGo.transform.parent = zimo_node
        cardGo.transform.localPosition = cache_vec3:Set(0, 0, 0)
        cardGo.transform.localEulerAngles = cache_vec3:Set(0, 0, 0)
        hand_node.gameObject:SetActive(true)
        zimo_animator:Play("hand_zimo", 0, 0)
        if second_animator then
            second_animator:Play("hand_zimo", 0, 0)
            second_animator:Update(0)
        end
        zimo_animator:Update(0)
        coroutine.wait(0.417) --另外的时间放在了 is_add_wait 内 0.3
        is_add_wait = true
    else
        huCard:SetLocalAngles(cache_vec3:Set(90, 0, 0))
    end
    SoundManager.Play(EnumDefine.SoundName.HuZiMo, SoundType.GameAct)

    if is_add_wait then
        coroutine.wait(0.2)
        cardGo.transform.parent = hu_parent
        hand_node.gameObject:SetActive(false)
    end

    --等0.3s 间隔拍牌音效和胡牌音效
    coroutine.wait(0.3)
    huCard:ShowShadowBack()

    if not self.disable_hand then
        coroutine.wait(0.5)
    end

    --胡牌表现数据
    local level = play_params.level
    local hu_effect_name = play_params.effect_res
    local eff_audio_name = play_params.effect_audio
    local hu_effect_time = play_params.hu_effect_time

    local hu_effect_go = GameModules.EffectMgr:GetEffect(hu_effect_name)
    hu_effect_go.transform.position = cardGo.transform.position

    if level >= 4 then
        hu_effect_go.transform.position = cache_vec3:Set(0, 0, -0.357)
    else
        hu_effect_go.transform.position = hu_card_world_pos
    end
    self.hu_effect_go = hu_effect_go
    self.hu_effect_name = hu_effect_name
    SoundManager.PlayWithPath("purgatory", eff_audio_name, SoundType.GameAct)
    coroutine.wait(hu_effect_time)

    self.timerTable:Append(function()
        if hand_node ~= nil then
            hand_node.gameObject:SetActive(false)
        end
        GameModules.EffectMgr:DestroyEffectByGo(hu_effect_go, hu_effect_name)
        self:ClearHuEffectGoCache()
    end, 5 + hu_effect_time, 1)

    --把牌放到拔北的位置上
    huPlayer:RemovePurgatoryZiMoCard(huCard)
    huPlayer:MoveToPurgatoryZimoNode(huCard)

    coroutine.wait(1)
    self:ShowPurgatoryCurrencySettlement(data.profit_list, data)
    -- --同时把这个玩家的手牌放下去
    local lookPlayer = self.gameTable:GetLookPlayer()
    if lookPlayer == huPlayer then
        if not lookPlayer:GetIsPurgatoryPutDownHandCard() then
            lookPlayer:PutDownPurgatoryHandCards()
        end
    end
    self.is_playing_purgatory_hu = false
end

-- 本桌和牌汇总关闭后处理终局。
function M:OnPurgatoryTableResultClose()
    local room = self.componentOwner:GetEnterRoomData()
    if room.options.game_play ~= EnumDefine.GamePlayType.Purgatory or self.purgatoryResultStage ~= "summary" then
        return
    end
    self:FinishPurgatoryGameEnd()
end

-- 荒牌展示关闭后先刷新本桌最终点数。
function M:OnPurgatoryDrawResultClose()
    local room = self.componentOwner:GetEnterRoomData()
    if room.options.game_play ~= EnumDefine.GamePlayType.Purgatory or self.purgatoryResultStage ~= "draw" then
        return
    end
    self.purgatoryResultStage = "settling"
    self.cor_tab:AppendFun(self.PurgatoryEndScoreCor, self, self.game_end_data.user_profit)
end

return M
