local SimpleComponentEntity = require "Common/SimpleComponentEntity"
local GameGuide = require("ProceStates/Game/GameGuide")
local M = class(SimpleComponentEntity)
local PrefabLoader = require "Modules/Resource/PrefabLoader"
function M:Init()
end

function M:OnEnter(ignoreLoading)
    self.prefabLoader = PrefabLoader.new()
    self.pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    log("M:OnEnter")
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnInnerEvtLoginBack)
    Event.AddSelfListener(self, InternalEvt.ON_TCP_CONNECT_GAME, self.OnTCPConnectGame)
    Event.AddSelfListener(self, InternalEvt.game_quality_change, self.OnGameQualityChange)
    GameModules.UIMgr:CloseAllBut(UIViewDef.LiveModelTag.viewName)
    SoundManager.StopBgMusic()
    if not ignoreLoading then
        UIHelper.ShowView(UIViewDef.Loading, SceneType.NormalGame, function(...)
            self:PreLoadRes((...))
        end, 2)
    else
        self:StartGame()
    end

    self.isLoading = true;
end

function M:OnExit()
    self:RemoveAllComponents()
    Event.RemoveSelfListener(self)
    if self.mjGame then
        self.mjGame:Release()
        self.mjGame = nil
    end
    self.user_equip_data = nil
    csharp.ObjPoolMgr:DestroyAll()
    csharp.ObjPoolMgr:DestroyAll()
    if csharp.ObjPoolMgr.RootTrans then
        csharp.GameObject.Destroy(csharp.ObjPoolMgr.RootTrans.gameObject)
    end
  
    self.desk_spine_prefab = nil
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    self.desk_item_id = nil 
    self.desk_edge_pf = nil
    self.desk_edge_go = nil
    self.desk_spine = nil
end

function M:Release()

    if self.mjGame then
        self.mjGame:Release()
        self.mjGame = nil
    end
    self.user_equip_data = nil
    self.desk_spine_prefab = nil
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    self.desk_item_id = nil 
    self.desk_edge_go = nil
    self.desk_spine = nil
end

function M:Update()
    self:UpdateComponents()
end


function M:PreLoadRes(loading_view)
    csharp.ObjPoolMgr.RootTrans = csharp.GameObject.New("GameObjectRoot").transform
    csharp.GameObject.DontDestroyOnLoad(csharp.ObjPoolMgr.RootTrans.gameObject)

    local tablecloth_id = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetEquipID(EnumDefine.ItemType.Tablecloth)
    if tablecloth_id == nil then
        tablecloth_id = 15001
        logError("can't get table cloth ")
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
        else 
            self.desk_edge_pf = self.prefabLoader:Load(EResType.Room, tableedge_item_cfg.res_name)
        end
    else
        self.desk_edge_texture = GameModules.ResMgr:LoadTexture(EResType.DeskEdge, tableedge_res_name)
    end

    local tablecloth_res_name = "15001"
    local tablecloth_item_cfg = Configuration.item_config[tablecloth_id]
    if tablecloth_item_cfg ~= nil then
        tablecloth_res_name = tablecloth_item_cfg.res_name
    else
        logError("tablecloth_item_cfg is nil %s", tablecloth_id)
    end

    self.desk_item_id = tablecloth_id

    if tablecloth_item_cfg.res_type == 1 then
        self.desk_spine_prefab = self.prefabLoader:Load(EResType.NormalSpine, tablecloth_res_name)
    else
        self.desk_texture = GameModules.ResMgr:LoadTexture(EResType.DeskTexture, tablecloth_res_name)
    end
    
    local card_bg_id = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetEquipID(EnumDefine.ItemType.CardBack)
    if card_bg_id == nil then
        card_bg_id = 14001
        logError("can't get card bg id")
    end
    self.tile_texture_heap = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_heap_" .. card_bg_id)
    self.tile_texture_normal = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_normal_" .. card_bg_id)
    self.tile_texture_shadow = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_shadow_" .. card_bg_id)

     --牌面
     local card_face_name = "MjTile"
     local card_face_id = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetEquipID(EnumDefine.ItemType.CardFace)
     if card_face_id == nil and card_face_id == 0 then
         card_face_id = 26001
     end
     local item_config = Configuration.item_config[card_face_id]
     if item_config then
         card_face_name = item_config.res_name
     end
     GameParam.MjTileResName = card_face_name

    loading_view:AddProgress()
    coroutine.step()
    -- 预加载胡牌特效
    local gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local enter_room_data = gameModel:GetEnterRoomData()
    if enter_room_data ~= nil then
        local pre_load_hu_effect = {}
        for _, player_data in ipairs(enter_room_data.players) do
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
            end
        end
    end
end

function M:StartGame()

    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    local enter_room_data = guideModel:GetEnterRoomData()
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, "DeskMatConfig")
    local desk_mat_config = FunctionUtil.newObject(prefab)
    local change_tex_comp = desk_mat_config:GetComponent("MatChangeTexComp")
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

    if enter_room_data == nil then
        log("the enter room data is nil!!")
        return
    end

    local game_start_data = guideModel:GetGameStartData()
    if game_start_data ~= nil then
        if enter_room_data.dealer_pos ~= nil then
            GameParam.FirstBanker = game_start_data.dealer_pos + 1
        else
            GameParam.FirstBanker = 1
        end
    end

    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    replayModel:SetLookChairID(1)
    self.mjGame = GameGuide.new()
    self.mjGame:Init(enter_room_data)

    replayModel:ResetSetting()
    UIHelper.ShowView(UIViewDef.Room, enter_room_data,false)
    UIHelper.ShowView(UIViewDef.OperateSet)    
    UIHelper.ShowView(UIViewDef.RoomAnim, enter_room_data)
    UIHelper.ShowView(UIViewDef.GuideProgress,enter_room_data)

    -- --顯示匹配成功界面
    if not enter_room_data.is_reconnect then
        if enter_room_data.options.player_count == 3 then
            UIHelper.ShowView(UIViewDef.MatchingResult3P, enter_room_data)
        else
            UIHelper.ShowView(UIViewDef.MatchingResult, enter_room_data)
        end
    end
    GameModules.ProceMgr:LoadingComplete();
end


function M:GetGame()
    return self.mjGame
end


function M:LateUpdate()
    self:LateUpdateComponents()
end

function M:InitGameComponents()
end

function M:OnInnerEvtLevelLoaded(level)
    --加载完成
    if level ~= SceneType.NormalGame then
        return
    end
    local pre_view_offset = 0
    UnityEngine.Shader.SetGlobalColor("_MyPointLightPos", Color.New(pre_view_offset, 1 + pre_view_offset, pre_view_offset, pre_view_offset))
    UnityEngine.Shader.SetGlobalColor("_MyLightColor", Color.New(0.25, 0.25, 0.25, 0))
    UnityEngine.RenderSettings.ambientLight = Color.New(1, 1, 1, 1)

    self:StartGame()
    self.isLoading = false;
    GameModules.ProceMgr:LoadingComplete();

    --继续引导
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    guideModel:GoToNextStep()
    log("继续引导")
end

function M:OnInnerEvtLoginBack()
    log("Hall LoginBack") 
end

function M:LoadingComplete( ... )
    
end



function M:OnTCPConnectGame(state)
    if state == EnumDefine.ServerConnectState.START then
        UIHelper.ShowView(UIViewDef.Reconnect)
    else
        UIHelper.HideView(UIViewDef.Reconnect)
    end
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
