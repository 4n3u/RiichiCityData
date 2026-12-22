--[[
    回看
]]
local GameReplay = require("ProceStates/Game/GameReplay")
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local csharp = csharp
local M = class()
function M:Init()
end

function M:OnEnter(ignoreLoading, options, look_user_id,in_table_enter)
    log("M:OnEnter")
    self.isEnter = true
    local gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    gameModel:SetCurGameState(false)
    self.mahjongStudyModel  = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.prefabLoader = PrefabLoader.new()
    self.isLoading = true;
    self.is_scene_load_over = false
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    -- 处理断线重连的消息
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnNetEvtLoginBack)
    Event.AddSelfListener(self, InternalEvt.LOADING_SCENE_UPDATE_FAIL, self.OnLoadingSceneUpdateFail)
    Event.AddSelfListener(self, InternalEvt.ON_TCP_CONNECT_GAME, self.OnTCPConnectGame)
    Event.AddSelfListener(self, NetEvt.cmd_timing_match_going_start, self.OnGrandPrixGoingStart)
    Event.AddSelfListener(self, InternalEvt.game_quality_change, self.OnGameQualityChange)

    self.jump_game_idx = options.jump_game_idx
    self.options = options
    self.look_user_id = look_user_id
    self.in_table_enter = in_table_enter

    if self.options.isTinyWatch ~= true then
        GameModules.UIMgr:CloseAllBut(UIViewDef.LiveModelTag.viewName,UIViewDef.MatchingStatus.viewName)
    end
    if not ignoreLoading then
        if self.options.isTinyWatch == true then
            UIHelper.ShowView(UIViewDef.WatchingWindow, SceneType.NormalGame, function(...)
                self:PreLoadRes((...))
            end, 2)
        else
            UIHelper.ShowView(UIViewDef.Loading, SceneType.NormalGame, function(...)
                self:PreLoadRes((...))
            end, 2)
        end
        --LoadingSceneHelper.LoadScene(SceneType.NormalGame)
    else
        self:StartGame()
    end
end

function M:ReleaseResource()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
        Event.RemoveSelfListener(self)
    end
end

function M:OnExit()
    log("M:OnExit")
    self.isEnter = false
    Event.RemoveSelfListener(self)
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    if self.mjGame then
        self.mjGame:Release()
        self.mjGame = nil
    end
    self.user_equip_data = nil
    csharp.ObjPoolMgr:DestroyAll()
    csharp.ObjPoolMgr:DestroyAll()
    csharp.GameObject.Destroy(csharp.ObjPoolMgr.RootTrans.gameObject)
    self.desk_spine_prefab = nil
    self.desk_item_id = nil
    self.desk_edge_pf = nil
    self.desk_edge_go = nil
    self.desk_spine = nil
    
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    replayModel:SetLastReplayBack(false)
    replayModel:SetViewPaiPuData(nil)
end

function M:Release()
    if self.mjGame then
        self.mjGame:Release()
        self.mjGame = nil
    end
    self.user_equip_data = nil
    self.desk_spine_prefab = nil
    self.desk_item_id = nil
    self.desk_edge_go = nil
    self.desk_spine = nil
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

function M:OnInnerEvtLevelLoaded(level)
    if self.isEnter == false then
        self:ReleaseResource();
        return;
    end
    if level ~= SceneType.NormalGame then
        return
    end
    self.is_scene_load_over = true

    self:StartGame()
    self.isLoading = false;
    GameModules.ProceMgr:LoadingComplete();
    
    --是否有匹配成功的雀道修行
    local cur_match_id = self.mahjongStudyModel:GetCurMatchId()
    if cur_match_id ~= nil then
        if UIHelper.IsViewShow(UIViewDef.MatchingResult) or UIHelper.IsViewShow(UIViewDef.MahjongStudyQA) then
        else
            local pk_data = self.mahjongStudyModel:GetPkQAData()
            if pk_data then
                self.mahjongStudyModel:MatchingSuccess(pk_data)
            end
        end
    end
end

-- 登录成功
function M:OnNetEvtLoginBack()
    log("M LoginBack")
end

function M:PreLoadRes(loading_view)
    csharp.ObjPoolMgr.RootTrans = csharp.GameObject.New("GameObjectRoot").transform
    csharp.GameObject.DontDestroyOnLoad(csharp.ObjPoolMgr.RootTrans.gameObject)

    local tablecloth_id = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetEquipID(EnumDefine.ItemType.Tablecloth)
    if tablecloth_id == nil then
        tablecloth_id = 15001
        logError("can't get table cloth")
    end

    local table_edge_id = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetEquipID(EnumDefine.ItemType.TableEdge)
    if table_edge_id == nil then
        table_edge_id = 36001
        logError("can't get table edge ")
    end
    self.desk_edge_id = table_edge_id
    local tableedge_res_name = "36001"
    local tableedge_item_cfg = Configuration.item_config[table_edge_id]
    if tableedge_item_cfg ~= nil then
        if tableedge_item_cfg.res_type == 0 then
            tableedge_res_name = tableedge_item_cfg.res_name
            self.desk_edge_texture = GameModules.ResMgr:LoadTexture(EResType.DeskEdge, tableedge_res_name)
            if self.desk_edge_texture == nil then
                logError("can't get table edge %s ",tableedge_res_name)
                self.desk_edge_texture = GameModules.ResMgr:LoadTexture(EResType.DeskEdge, "36001")
            end
        else
            local res_name = CommonHelper.GetResNameByItemConfig(tableedge_item_cfg)
            self.desk_edge_pf = self.prefabLoader:Load(EResType.Room, res_name)
        end
    else
        self.desk_edge_texture = GameModules.ResMgr:LoadTexture(EResType.DeskEdge, tableedge_res_name)
        if self.desk_edge_texture == nil then
            self.desk_edge_texture = GameModules.ResMgr:LoadTexture(EResType.DeskEdge, "36001")
            logError("can't get table edge %s ",tableedge_res_name)
        end
    end

    self.desk_item_id = tablecloth_id
    local tablecloth_res_name = "15001"
    local tablecloth_item_cfg = Configuration.item_config[tablecloth_id]
    if tablecloth_item_cfg ~= nil then
        tablecloth_res_name = CommonHelper.GetResNameByItemConfig(tablecloth_item_cfg)
    else
        logError("tablecloth_item_cfg is nil %s", tablecloth_id)
    end

    if tablecloth_item_cfg.res_type == 1 then
        self.desk_spine_prefab = self.prefabLoader:Load(EResType.NormalSpine, tablecloth_res_name)
    else
        self.desk_texture = GameModules.ResMgr:LoadTexture(EResType.DeskTexture, tablecloth_res_name)
        if self.desk_texture == nil then
            logError("tablecloth_res is nil %s", tablecloth_id)
            self.desk_texture = GameModules.ResMgr:LoadTexture(EResType.DeskTexture, "15001")
        end
    end

    local card_bg_id = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetEquipID(EnumDefine.ItemType.CardBack)
    if card_bg_id == nil then
        card_bg_id = 14001
        logError("can't get card bg id")
    end

    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    local cur_room_data = replayModel:GetCurRoomData()
    local handRecord = cur_room_data.handRecord[1]    
    local PoolName = "YzSpEffectGo"
    for _, player in ipairs(handRecord.players) do
         if player.skinID == 1002404 then
            local pool = csharp.ObjPoolMgr:GetPool(PoolName)
            if pool == nil then
                local prefab = GameModules.ResMgr:LoadPrefab(EResType.Effect, CommonHelper.GetVideoResName("YzSpEffectGo"))
                pool = csharp.ObjPoolMgr:CreatePool(PoolName, 1, prefab)
            end
            local hu_effect_go = csharp.ObjPoolMgr:Get(PoolName)
            local ele = CommonHelper.GetUIElemBinder(hu_effect_go)
            csharp.ObjPoolMgr:Release(PoolName, hu_effect_go)
            hu_effect_go:SetActive(true)
            ele.videoPlayer:Prepare()
            break
         end
    end   

    --牌面----
    local card_face_name = "MjTile"
    local card_face_id = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetEquipID(EnumDefine.ItemType.CardFace)
    if card_face_id == nil or card_face_id == 0 or card_face_id == 26002  then
        card_face_id = 26001
    end
    local item_config = Configuration.item_config[card_face_id]
    if item_config then
        card_face_name = item_config.res_name
    end
    GameParam.MjTileResName  = card_face_name

    self.tile_texture_heap = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_heap_" .. card_bg_id)
    self.tile_texture_normal = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_normal_" .. card_bg_id)
    self.tile_texture_shadow = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_shadow_" .. card_bg_id)

    loading_view:AddProgress()
    coroutine.step()
    --预加载胡牌特效
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    local cur_room_data = replayModel:GetCurRoomData()
    local handRecord = cur_room_data.handRecord[1]
    if handRecord ~= nil then
        local pre_load_hu_effect = {}
        local pre_load_lizhi_effect = {}
        for _, player_data in ipairs(handRecord.players) do
            local special_effect_id = player_data.specialEffectID
            if special_effect_id == nil then
                special_effect_id = 16001
                logError("special_effect_id is nil %s", TableUtil.ToString(player_data))
            end
            if pre_load_hu_effect[special_effect_id] == nil then
                pre_load_hu_effect[special_effect_id] = true
                local effect_cfg_item = Configuration.item_config[special_effect_id]
                local hu_effect_name = "e3d_mjtile_gun_hard"
                if effect_cfg_item ~= nil then
                    hu_effect_name = effect_cfg_item.res_name
                else
                    logError("effect_cfg_item is nil %s", special_effect_id)
                end
                
                GameModules.EffectMgr:CacheEffect(hu_effect_name)
                if special_effect_id == 16026 then
                    GameModules.EffectMgr:CacheEffect("HuEffectCamera")
                end
            end

             --立直特效
             local lizhi_effect_id = player_data.riichiEffectID
             if lizhi_effect_id and lizhi_effect_id ~= 17001 then
                 if pre_load_lizhi_effect[lizhi_effect_id] == nil then
                     pre_load_lizhi_effect[lizhi_effect_id] = true
                     local lizhi_cfg_item = Configuration.item_config[lizhi_effect_id]
                     if lizhi_cfg_item and lizhi_cfg_item.res_name then
                         local lizhi_effect_name = lizhi_cfg_item.res_name
                         GameModules.EffectMgr:CacheEffect(lizhi_effect_name)
                     end
                 end
             end
        end
    end
end

function M:StartGame()

    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    local cur_room_data = replayModel:GetCurRoomData()
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, "DeskMatConfig")
    local desk_mat_config = FunctionUtil.newObject(prefab)
    local change_tex_comp = desk_mat_config:GetComponent("MatChangeTexComp")
    --1为桌子
    if self.desk_texture ~= nil then
        change_tex_comp:ChangeTex(0, self.desk_texture)
    end
    --其他麻将子
    change_tex_comp:ChangeTex(1, self.tile_texture_heap)
    change_tex_comp:ChangeTex(2, self.tile_texture_heap)

    change_tex_comp:ChangeTex(3, self.tile_texture_normal)
    change_tex_comp:ChangeTex(4, self.tile_texture_normal)

    change_tex_comp:ChangeTex(5, self.tile_texture_shadow)
    change_tex_comp:ChangeTex(6, self.tile_texture_shadow)
    change_tex_comp:ChangeTex(7, self.tile_texture_normal)

    
    --桌框
    if self.desk_edge_pf then
        local pf = self.desk_edge_pf
        local MjSceneRoot = csharp.GameObject.Find("MjSceneRoot")
        if MjSceneRoot then
            local elemsBinder = CommonHelper.GetUIElemBinder(MjSceneRoot.gameObject)
            local find_go = nil
            if cur_room_data.options.player_count == EnumDefine.PlayerCount.Three then
                find_go = elemsBinder.majiang_table2
            else
                find_go = elemsBinder.mjTable
            end
            self.desk_edge_go = FunctionUtil.newObject(pf,find_go.transform)
            CommonHelper.SetEffectQuality(self.desk_edge_go)
            local other_tans = find_go.transform:Find("zhuozi2")
            other_tans.gameObject:SetActive(false)
        end
    else
        change_tex_comp:ChangeTex(10, self.desk_edge_texture)
    end

    self.change_tex_comp = change_tex_comp
    if self.desk_spine_prefab ~= nil then
        local desk_cfg = Configuration.item_config[self.desk_item_id or 0]
        local DeskSpineRoot = csharp.GameObject.Find("DeskSpineRoot")
        local deskBinder = CommonHelper.GetUIElemBinder(DeskSpineRoot)
        self.desk_spine = FunctionUtil.newObject(self.desk_spine_prefab, DeskSpineRoot.transform)
        CommonHelper.SetEffectQuality(self.desk_spine)
        for _, render in ipairs(deskBinder.desk_renders) do
            if desk_cfg and desk_cfg.res_type == 1 then
                render.sharedMaterial = change_tex_comp.mats[9]
            else
                render.sharedMaterial = change_tex_comp.mats[8]
            end
        end
    end

    local look_chair_id
    local my_chair_id
    local banker_chair_id
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()

    local options = self.options
    local handRecord = cur_room_data.handRecord[1]
    local room_data = {}
    room_data.options = options
    local players = {}
    room_data.players = players
    
    for _, player in ipairs(handRecord.players) do
        local player_data = {}
        player_data.user = {user_id = player.userId, nickname = player.nickname}
        player.official_match_stage = cur_room_data.matchStage
        player_data.position_at = player.position
        player_data.hand_chips = player.points
        player_data.user.role_id = player.roleID
        player_data.user.skin_id = player.skinID
        player_data.user.title_id = player.titleID
        player_data.user.riichi_stick_id = player.riichiStickID
        player_data.user.card_back_id = player.cardBackID
        player_data.user.tablecloth_id = player.tableclothID
        player_data.user.hand_id = player.handId
        player_data.user.special_effect_id = player.specialEffectID
        player_data.user.riichi_effect_id = player.riichiEffectID
        player_data.user.head_tag = player.headTag
        player_data.user.profile_frame_id = player.profileFrameId
        player_data.user.match_music_id = player.matchMusicId
        player_data.user.game_music_id = player.gameMusicId
        player_data.user.riichi_music_id = player.riichiMusicId
        player_data.user.identity = player.identity
        player_data.user.card_face_id = player.cardFaceID
        player_data.user.model = player.model
        player_data.user.user_tag = player.userTag
        player_data.user.userTag = player.userTag
        player_data.official_match_stage = player.official_match_stage
        player_data.identity = player.identity
        player_data.mortalModule= player.mortalModule
        player_data.robot_level = player.robotLevel
        player_data.init_points = player.initPoints or 0
        player_data.user.voice_model = player.voiceModel or 0
        players[_] = player_data
        if self.look_user_id ~= nil then
            if player.userId == self.look_user_id then
                look_chair_id = player.position + 1
            end
        else
            if player.userId == my_user_id then
                my_chair_id = player.position + 1
            end
        end

        if not cur_room_data.isWithUser then
            player_data.user.nickname = string.format("%s%s", i18NStr.REPLAY_VIEW_HIDE_NAME, player.position + 1)
        end

        --地铁模式设置
        player_data.user.skin_id = CommonHelper.TrySetSubWaySkinId(player_data.user.user_id,player_data.user.skin_id)

        --这里需要判断下，牌谱分享链接有指定座位,參數是風 
        if cur_room_data.look_chair_at and cur_room_data.look_chair_at >= 0 and (room_data.options.player_count - 1) >= cur_room_data.look_chair_at  then
            --台湾麻将

            log("the cur_room_data.look_cha is %s",TableUtil.ToString(cur_room_data.look_chair_at))
            if self.options.game_mode == EnumDefine.GameModeType.TaiWan then
                local pos = handRecord.game_start_data.dong_pos
                --东南西北
                for i = 1,4 do
                    pos = pos + 1
                    if pos > room_data.options.player_count - 1 then
                        pos = 0
                    end
                    
                    if pos == cur_room_data.look_chair_at then
                        look_chair_id = pos + 1
                        break
                    end
                end
            else
                local start = handRecord.game_start_data.dealer_pos + 1
                start = start + cur_room_data.look_chair_at
                if start > room_data.options.player_count then
                    start = start - room_data.options.player_count
                end
                look_chair_id = start
            end 
        end
    end

    if look_chair_id == nil then
        look_chair_id = my_chair_id
        if my_chair_id == nil then
            if handRecord.game_start_data ~= nil then
                look_chair_id = handRecord.game_start_data.dealer_pos + 1
                --默认东家位置
            end
        end
    end

    if look_chair_id == nil then
        look_chair_id = 1
    end

    if CommonHelper.IsWatchingWindow() then
        ---@type RankWeekYimanModel
        local rankWeekYimanModel = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel)
        local curVideoData = rankWeekYimanModel:GetCurVideoData()
        if handRecord.game_start_data ~= nil then
            look_chair_id = handRecord.user_id_to_chair_id[curVideoData.userID]
        end
    end

    GameModules.ModelMgr:GetModel(EModelType.NormalGame):FixVersionRoomPlayerData(room_data)

    --根据第一局的东家 确定座位
    if handRecord.game_start_data ~= nil then
        GameParam.FirstBanker = handRecord.game_start_data.dealer_pos + 1
    else
        GameParam.FirstBanker = 1
    end
    self:CheckSpineResLoad(room_data);

    replayModel:SetLookChairID(look_chair_id)
    self.mjGame = GameReplay.new()
    self.mjGame:Init(room_data)
    
    replayModel:ResetSetting()


    if UIHelper.IsViewShow(UIViewDef.ReportWeeklyMain) then
        local model = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel)
        if model then
            local video_data = model:GetCurVideoData()
            if video_data and video_data.isWeeklyReport then
                --需要调整必杀技的层级
                UIViewDef.Room.weekly_pop_layer = UILAYER.MIDLE       
            end
        end
    end
    UIHelper.ShowView(UIViewDef.Room, room_data, true)
    UIViewDef.Room.weekly_pop_layer = nil
    local is_watch = replayModel:GetIsWatching()

    UIHelper.ShowView(UIViewDef.RoomAnim, room_data)
    --观战默认不显示
    if not is_watch then
        UIHelper.ShowView(UIViewDef.Replay, replayModel:GetLookChairID(),self.jump_game_idx)
    else
        --直接最后一局开始
        local gameIdx, eventIdx, event_pos = replayModel:GetCurWatchEventIdx()

        Event.Brocast(InternalEvt.replay_change_round_idx, gameIdx, event_pos)

        Event.Brocast(InternalEvt.replay_play_in_real_time, true)
        self.mjGame:OnChangeToRealTime(true)
    end

    local is_analyze = false
    --AI牌谱界面
    if replayModel:GetAnalyzeUserId() then
        is_analyze = true
        UIHelper.HideView(UIViewDef.Replay)
        UIHelper.ShowView(UIViewDef.AnalyzeInfo,room_data,self.in_table_enter)
    end
    -- ReplaySet 在Replay 上一层
    UIHelper.ShowView(UIViewDef.ReplaySet, is_watch,is_analyze)
    self.isLoading = false;
end

function M:OnGrandPrixGoingStart( data )
    if self.options ~= nil and self.options.isTinyWatch == true then
        if self.is_scene_load_over then
            local leftTime = 10;
            if data ~= nil and data.leftTime ~= nil then
                leftTime = data.leftTime;
            end
            UIHelper.ShowView(UIViewDef.CommonCountDownPanel,i18NStr.GRAND_PRIX_VIEW_TIPS_5,leftTime)
        end
    end
end

function M:CheckSpineResLoad(enter_room_data)
    if CommonHelper.CanPreloadSpine() == false then
        return
    end
    local preload_list = {};
    for _, player_data in ipairs(enter_room_data.players) do
        local role_id = player_data.user.role_id;
        local skin_id = player_data.user.skin_id;
        local model = player_data.user.model;
        local spine_res = CommonHelper.GetSpineResName(role_id,skin_id,model)
        local skill_spine_res = CommonHelper.GetSkillSpineResName(role_id,skin_id,model)
        table.insert(preload_list,spine_res);
        table.insert(preload_list,skill_spine_res);
    end
    ---@type ResourceLoadModel
    local resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
    self.download_handle = resourceLoadModel:LoadSpineRes(preload_list,function()
        if self.download_handle ~= nil then
            FunctionUtil.destroy(self.download_handle)
            self.download_handle = nil
        end
    end)
    --self.download_handle = csharp.ResourceMgr:PreloadResourceList(EResType.Spine,preload_list,function()
    --    if self.download_handle ~= nil then
    --        FunctionUtil.destroy(self.download_handle)
    --        self.download_handle = nil
    --    end
    --end);
end

function M:GetGame()
    return self.mjGame
end

function M:Update()
    if self.mjGame ~= nil and self.mjGame.Update ~= nil then
        self.mjGame:Update()
    end
end

function M:LateUpdate()
    if self.mjGame ~= nil and self.mjGame.LateUpdate ~= nil then
        self.mjGame:LateUpdate()
    end
end

function M:OnLoadingSceneUpdateFail()
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall)
    CommonHelper.ShowMessageBoxBtn1("资源下载失败，请重试!")
end

function M:OnTCPConnectGame(state)
    if state == EnumDefine.ServerConnectState.START then
        UIHelper.ShowView(UIViewDef.Reconnect)
    else
        UIHelper.HideView(UIViewDef.Reconnect)
    end
end

function M:OnUserEquip(data)
    self.user_equip_data = data
end

function M:OnGameQualityChange()
    if not FunctionUtil.IsNil(self.desk_spine) then
        CommonHelper.SetEffectQuality(self.desk_spine)
    end
    if not FunctionUtil.IsNil(self.desk_edge_go) then
        CommonHelper.SetEffectQuality(self.desk_edge_go)
    end
end

return M
