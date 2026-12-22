local GameNormal = require("ProceStates/Game/GameNormal")
local MemoryMahjongGame = require("UIView/MiniGame/MemoryMahjong/MemoryMahjongGame")
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local csharp = csharp
local M = class()

function M:Init()
end

function M:OnEnter(ignoreLoading)
    log("M:OnEnter")
    self.isEnter = true
    self.prefabLoader = PrefabLoader.new()
    self.isLoading = true;
    self.download_handle = nil;
    local gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    gameModel:SetCurGameState(true)
    local enter_room_data = gameModel:GetEnterRoomData()
    gameModel:SetCacheChatIdx(1)
    if enter_room_data ~= nil then
        self.options = enter_room_data.options;
    end
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    -- 处理断线重连的消息
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnNetEvtLoginBack)
    Event.AddSelfListener(self, NetEvt.CMDInGame, self.OnCMDInGame)
    Event.AddSelfListener(self, InternalEvt.LOADING_SCENE_UPDATE_FAIL, self.OnLoadingSceneUpdateFail)
    Event.AddSelfListener(self, InternalEvt.ON_TCP_CONNECT_GAME, self.OnTCPConnectGame)
    Event.AddSelfListener(self, InternalEvt.updateLiveModelSetting, self.OnUpdateLiveModelSetting)
    Event.AddSelfListener(self, InternalEvt.game_quality_change, self.OnGameQualityChange)
    
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:ClearChangeRoleState()
    GameModules.UIMgr:CloseAllBut(UIViewDef.LiveModelTag.viewName)
    SoundManager.StopBgMusic()
    GameModules.ModelMgr:GetModel(EModelType.Lobby):ResetMatchingStatus()

    local scene_type = SceneType.NormalGame
    if enter_room_data ~= nil
        and enter_room_data.options ~= nil
        and enter_room_data.options.game_mode == EnumDefine.GameModeType.MemoryMahjong then
        scene_type = SceneType.MemoryMahjong
    end

    if not ignoreLoading then
        UIHelper.ShowView(UIViewDef.Loading, scene_type, function(...)
            self:PreLoadRes(...)
        end, 2)
    else
        self:StartGame()
    end

    --重置replaymodel loglist cache 
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    replayModel:SetBefSelectMenuInfo(nil)
end

function M:ReleaseResource()
    if self.prefabLoader ~= nil then
        print("GameNormal ReleaseResource");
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
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):OnExitRoom()



    if self.mjGame then
        self.mjGame:Release()
        self.mjGame = nil
    end
    self.desk_texture = nil
    csharp.ObjPoolMgr:DestroyAll()
    if csharp.ObjPoolMgr.RootTrans ~= nil then
        csharp.GameObject.Destroy(csharp.ObjPoolMgr.RootTrans.gameObject)
    end
    self.desk_spine_prefab = nil
    self.desk_item_id = nil
    self.desk_edge_id = nil
    self.desk_edge_pf = nil
    self.desk_edge_go = nil
    self.desk_spine = nil
    self.cur_desk_cloth_type = nil;
    self.cur_desk_edge_type = nil;
end

function M:Release()
    if self.mjGame then
        self.mjGame:Release()
        self.mjGame = nil
    end
    self.desk_texture = nil
    self.desk_spine_prefab = nil
    self.desk_item_id = nil
    self.desk_edge_id = nil
    self.desk_edge_go = nil
    self.desk_spine = nil
    self.cur_desk_cloth_type = nil;
    self.cur_desk_edge_type = nil;
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    csharp.ObjPoolMgr:DestroyAll()
end

function M:OnInnerEvtLevelLoaded(level)

    if self.isEnter == false then
        self:ReleaseResource();
        print("OnInnerEvtLevelLoaded NOrmalfalse");
        return;
    end
    if level ~= SceneType.NormalGame and level ~= SceneType.MemoryMahjong then
        return
    end
    log("LoadingView OnInnerEvtLevelLoaded")
    self:StartGame()
    self.isLoading = false;
    GameModules.ProceMgr:LoadingComplete();
    if UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        local view = UIHelper.FindView(UIViewDef.MatchingStatus)
        view:OnCMDEnterRoom()
    end
    UIHelper.HideView(UIViewDef.SuShiGameMain)
    --self.preloadCoroutine = coroutine.start(self.PreLoadRes, self)
end

-- 登录成功
function M:OnNetEvtLoginBack()
    log("M LoginBack")
end

function M:OnTCPConnectGame(state)
    if state == EnumDefine.ServerConnectState.START then
        UIHelper.ShowView(UIViewDef.Reconnect)
    else
        UIHelper.HideView(UIViewDef.Reconnect)
    end
end

function M:OnCMDInGame(data)
    --请求进入房间
    if FunctionUtil.IsLuaNil(data.room_id) then
        GameModules.ProceMgr:ChangeProce(EProceStateType.Hall)
    else
        GameModules.ModelMgr:GetModel(EModelType.Room):ReqReconnect()
    end
end

function M:GetMyShowIdByItemType(ItemType, isRole)
    ---@type NormalGameModel
    local gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local enter_room_data = gameModel:GetEnterRoomData()
    return gameModel:GetMyShowIdByItemTypeData(enter_room_data,ItemType, isRole,true)
end

function M:PreLoadRes(loading_view)
    csharp.ObjPoolMgr.RootTrans = csharp.GameObject.New("GameObjectRoot").transform
    csharp.GameObject.DontDestroyOnLoad(csharp.ObjPoolMgr.RootTrans.gameObject)
    local tablecloth_id = self:GetMyShowIdByItemType(EnumDefine.ItemType.Tablecloth)
    if tablecloth_id == nil then
        tablecloth_id = 15001
        logError("can't get table cloth ")
    end
    ---@type NormalGameModel
    local gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local enter_room_data = gameModel:GetEnterRoomData()
    self:CheckSpineResLoad(enter_room_data)
    local table_edge_id = self:GetMyShowIdByItemType(EnumDefine.ItemType.TableEdge)
    if table_edge_id == nil then
        table_edge_id = 36001
        logError("can't get table edge ")
    end
    
    self.desk_edge_id = table_edge_id
    self.desk_item_id = tablecloth_id
    local tableedge_res_name = "36001"
    local tableedge_item_cfg = Configuration.item_config[table_edge_id]
    self.cur_desk_edge_type = 0;
    if tableedge_item_cfg ~= nil then
        if tableedge_item_cfg.res_type == 0 then
            tableedge_res_name = tableedge_item_cfg.res_name
            self.desk_edge_texture = GameModules.ResMgr:LoadTexture(EResType.DeskEdge, tableedge_res_name)
        else
            self.cur_desk_edge_type = tableedge_item_cfg.res_type;
            local res_name = CommonHelper.GetResNameByItemConfig(tableedge_item_cfg)
            self.desk_edge_pf = self.prefabLoader:Load(EResType.Room, res_name)
        end
    else
        self.desk_edge_texture = GameModules.ResMgr:LoadTexture(EResType.DeskEdge, tableedge_res_name)
    end
    
    local tablecloth_res_name = "15001"
    local tablecloth_item_cfg = Configuration.item_config[tablecloth_id]
    self.cur_desk_cloth_type = 0;
    if tablecloth_item_cfg ~= nil then
        tablecloth_res_name = CommonHelper.GetResNameByItemConfig(tablecloth_item_cfg)
        self.cur_desk_cloth_type = tablecloth_item_cfg.res_type;
    else
        logError("tablecloth_item_cfg is nil %s", tablecloth_id)
    end

    if tablecloth_item_cfg and tablecloth_item_cfg.res_type == 1 then
        self.desk_spine_prefab = self.prefabLoader:Load(EResType.NormalSpine, tablecloth_res_name)
    else
        self.desk_texture = GameModules.ResMgr:LoadTexture(EResType.DeskTexture, tablecloth_res_name)
    end
    --self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode)
    local card_bg_id = self:GetMyShowIdByItemType(EnumDefine.ItemType.CardBack)
    if card_bg_id == nil then
        card_bg_id = 14001
        logError("can't get card bg id")
    end
    
    self.tile_texture_heap = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_heap_" .. card_bg_id)
    self.tile_texture_normal = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_normal_" .. card_bg_id)
    self.tile_texture_shadow = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_shadow_" .. card_bg_id)




    --请求数据
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local my_role_id = playerModel:GetCurRoleID()
    local catch_role_data = playerModel:GetRoleListData()
    if catch_role_data == nil then
        playerModel:getRoleInfo(my_role_id)
    end

    local catch_skin_data = playerModel:GetRoleSkinListData()
    if catch_skin_data == nil or catch_skin_data[my_role_id] == nil then
        playerModel:getSkinInfo(my_role_id)
    end

    --牌面
    local card_face_name = "MjTile"
    local card_face_id = self:GetMyShowIdByItemType(EnumDefine.ItemType.CardFace)
    if card_face_id == nil or card_face_id == 0 or card_face_id == 26002 then
        card_face_id = 26001
    end
    local item_config = Configuration.item_config[card_face_id]
    if item_config then
        card_face_name = item_config.res_name
    end
    GameParam.MjTileResName = card_face_name

    loading_view:AddProgress()
    coroutine.step()
    --预加载特效
    local gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local enter_room_data = gameModel:GetEnterRoomData()
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    if enter_room_data ~= nil then
        local pre_load_hu_effect = {}
        local pre_load_lizhi_effect = {}
        for _, player_data in ipairs(enter_room_data.players) do
            --胡牌特效
            local special_effect_id = player_data.user.special_effect_id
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
            local lizhi_effect_id = player_data.user.riichi_effect_id 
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
        
        --某个必杀技
        local PoolName = "YzSpEffectGo"
        for _, player_data in ipairs(enter_room_data.players) do
            if player_data.user.skin_id == 1002404 then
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
    end
    log("LoadingView on_pre_load_complete")
end

-- ShadowBorderMat

function M:StartGame()
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local enter_room_data = normalGameModel:GetEnterRoomData()
    local game_mode = enter_room_data and enter_room_data.options and enter_room_data.options.game_mode

    if game_mode == EnumDefine.GameModeType.MemoryMahjong then
        enter_room_data.options.viewDef = UIViewDef.MemoryMahjongEnter
        enter_room_data.options.viewParams = nil

        --地铁模式设置
        local settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
        local is_open_subway_set = settingModel:GetSubWayDisplaySetting()
        for _, player_data in ipairs(enter_room_data.players) do
            if is_open_subway_set.state then
                player_data.user.skin_id = 0
            end
        end
        UIHelper.ShowView(UIViewDef.MemoryMahjongGame, enter_room_data)
        if enter_room_data and not enter_room_data.is_reconnect then
            UIHelper.ShowView(UIViewDef.MatchingResult, enter_room_data)
        end
        self.mjGame = MemoryMahjongGame.new()
        self.mjGame:Init()
        self.isLoading = false
        return
    end
    
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, "DeskMatConfig")
    local desk_mat_config = FunctionUtil.newObject(prefab)
    local change_tex_comp = desk_mat_config:GetComponent("MatChangeTexComp")
    if self.cur_desk_cloth_type == 0 and  FunctionUtil.IsNil(self.desk_texture) then
        logError("self.desk_texture not exist")
        self.desk_texture = GameModules.ResMgr:LoadTexture(EResType.DeskTexture, "15001")
    end
    --1为桌子
    change_tex_comp:ChangeTex(0, self.desk_texture)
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
            if enter_room_data.options.player_count == EnumDefine.PlayerCount.Three then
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
        if self.cur_desk_edge_type == 0 and FunctionUtil.IsNil(self.desk_edge_texture) then
            logError("self.desk_edge_texture not exist")
            self.desk_edge_texture = GameModules.ResMgr:LoadTexture(EResType.DeskEdge, "36001")
        end
        change_tex_comp:ChangeTex(10, self.desk_edge_texture)
    end

    self.change_tex_comp = change_tex_comp

    if self.desk_spine_prefab ~= nil then
        local des_cfg = Configuration.item_config[self.desk_item_id or 0]
        local DeskSpineRoot = csharp.GameObject.Find("DeskSpineRoot")
        local deskBinder = CommonHelper.GetUIElemBinder(DeskSpineRoot)
        self.desk_spine = FunctionUtil.newObject(self.desk_spine_prefab, DeskSpineRoot.transform)
        CommonHelper.SetEffectQuality(self.desk_spine)
        for _, render in ipairs(deskBinder.desk_renders) do
            if des_cfg and des_cfg.res_type == 1 then
                render.sharedMaterial = change_tex_comp.mats[9]
            else
                render.sharedMaterial = change_tex_comp.mats[8]
            end
        end
    end

    ----根据第一局的东家 确定座位
    if enter_room_data.initial_dealer_pos ~= nil then
        GameParam.FirstBanker = enter_room_data.initial_dealer_pos + 1
    else
        GameParam.FirstBanker = 1
    end

    --地铁模式设置
    for _, player_data in ipairs(enter_room_data.players) do
        player_data.user.skin_id = CommonHelper.TrySetSubWaySkinId(player_data.user.user_id,player_data.user.skin_id )
    end
    
    --self:CheckSpineResLoad(enter_room_data);
    local player_count = enter_room_data.options.player_count
    local game_play = enter_room_data.options.game_play
    local game_mode = enter_room_data.options.game_mode
    if game_mode == EnumDefine.GameModeType.QingYiSeTrial then
        --二人玩法不一样的界面
        UIHelper.ShowView(UIViewDef.Room, enter_room_data)
        UIHelper.ShowView(UIViewDef.RoomAnim, enter_room_data)
    else
        UIHelper.ShowView(UIViewDef.Room, enter_room_data)
        -- 十七步不显示设置
        if game_mode ~= EnumDefine.GameModeType.Seventeen then
            UIHelper.ShowView(UIViewDef.OperateSet,enter_room_data.options)
        end
        if game_mode == EnumDefine.GameModeType.DirectiveWar then
            UIHelper.ShowView(UIViewDef.DirectiveCardOper,enter_room_data)
        end
        if game_mode == EnumDefine.GameModeType.AK2P then
            UIHelper.ShowView(UIViewDef.AK2PGuessMahjong, enter_room_data)
        end
        UIHelper.ShowView(UIViewDef.RoomAnim, enter_room_data)
    end

    if enter_room_data.options.is_game_icon then
        --is_game_icon 优先级比主播高
        CommonHelper.RefreshGameTag(true)
    end

    --顯示匹配成功界面
    local is_office_match = false
    local options = enter_room_data.options
    --or options.game_play == EnumDefine.GamePlayType.OneRoundFight or options.game_play == EnumDefine.GamePlayType.OneRoundFightLobby
    if (options.game_play == EnumDefine.GamePlayType.Match and options.match_type == EnumDefine.MatchType.Full)  then
        --官方赛 有自己的匹配界面
        is_office_match = true
    end
    CommonHelper.UpdateDiscordState(options.game_play,options.game_mode,options.player_count,options.stage_type,options.round,options.match_type);
    if not enter_room_data.is_reconnect and not is_office_match then
        if enter_room_data.options.player_count == 3 then
            UIHelper.ShowView(UIViewDef.MatchingResult3P, enter_room_data)
        elseif enter_room_data.options.player_count == 4 then
            UIHelper.ShowView(UIViewDef.MatchingResult, enter_room_data)
        elseif game_mode == EnumDefine.GameModeType.AK2P then
            UIHelper.ShowView(UIViewDef.MatchingResult, enter_room_data)
        elseif game_mode == EnumDefine.GameModeType.Seventeen then
            UIHelper.ShowView(UIViewDef.MatchingResult, enter_room_data)
        end
    end

    self.mjGame = GameNormal.new()
    self.mjGame:Init()
    self.isLoading = false;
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

function M:OnUpdateLiveModelSetting(live_model_setting)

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
