local SimpleComponentEntity = require "Common/SimpleComponentEntity"
local EHallCmptType = require "ProceStates/Hall/HallCmptType"
local M = class(SimpleComponentEntity)

function M:Init()
    
end

function M:OnEnter(show_view_def, params, self_match_id, call_back, params2,isTinyWatch)
    self.pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    log("M:OnEnter")
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnInnerEvtLoginBack)
    Event.AddSelfListener(self, NetEvt.cmd_official_room_over, self.OnOfficailRoomOver)
    Event.AddSelfListener(self, NetEvt.cmd_timing_room_over, self.OnGrandPrixRoomOver)
    Event.AddSelfListener(self, NetEvt.cmd_timing_match_going_start, self.OnGrandPrixGoingStart)
    
    Event.AddSelfListener(self, InternalEvt.ON_TCP_CONNECT_GAME, self.OnTCPConnectGame)
    --装备物品（目前只针对BGM）
    Event.AddSelfListener(self, NetEvt.equipItem, self.OnEquipItem)

    --GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):LoadSceneAsync(SceneType.Hall)
    self.is_scene_load_over = false
    LoadingSceneHelper.LoadScene(SceneType.Hall)
    self.show_view_def = show_view_def
    self.params = params
    self.self_match_id = self_match_id
    self.call_back = call_back
    self.isTinyWatch = isTinyWatch
    self.params2 = params2
    self.isLoading = true;
    if self.pre_proce_type ~= EProceStateType.Login then
        GameModules.ModelMgr:GetModel(EModelType.Player):homeUserData()
        GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel):userHomePage()
    end
    CommonHelper.UpdateDiscordState();
end

function M:OnExit()
    log("M:OnExit")
    self:RemoveAllComponents()
    Event.RemoveSelfListener(self)
    csharp.ObjPoolMgr:DestroyAll()
    if csharp.ObjPoolMgr.RootTrans ~= nil then
        csharp.GameObject.Destroy(csharp.ObjPoolMgr.RootTrans.gameObject)
    end
    --还原成默认的
    UnityEngine.Shader.SetGlobalColor("_MyPointLightPos", Color.New(0, 1, 0, 0))
    UnityEngine.Shader.SetGlobalColor("_MyLightColor", Color.New(0.25, 0.25, 0.25, 0))
end

function M:Release()
end

function M:Update()
    self:UpdateComponents()
end

function M:LateUpdate()
    self:LateUpdateComponents()
end

function M:InitGameComponents()
    self:AddComponent(EHallCmptType.HallPopup)
end

function M:OnInnerEvtLevelLoaded(level)
    if level ~= SceneType.Hall then
        return
    end

    csharp.ObjPoolMgr.RootTrans = csharp.GameObject.New("GameObjectRoot").transform
    csharp.GameObject.DontDestroyOnLoad(csharp.ObjPoolMgr.RootTrans.gameObject)

    local pre_view_offset = 0
    UnityEngine.Shader.SetGlobalColor("_MyPointLightPos", Color.New(pre_view_offset, 1 + pre_view_offset, pre_view_offset, pre_view_offset))
    UnityEngine.Shader.SetGlobalColor("_MyLightColor", Color.New(0.25, 0.25, 0.25, 0))
    UnityEngine.RenderSettings.ambientLight = Color.New(1, 1, 1, 1)


    self.is_scene_load_over = true
    if self.isTinyWatch == true then
      
    else
        GameModules.UIMgr:CloseAllBut(UIViewDef.LiveModelTag.viewName, UIViewDef.Reconnect.viewName,UIViewDef.MatchingStatus.viewName)
       
       
        local trigger_rank_guide = nil
        if self.pre_proce_type == EProceStateType.Login then
            trigger_rank_guide = true
        end

        if not trigger_rank_guide then
            if self.pre_proce_type == EProceStateType.GuideGame then
                local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide) 
                if guideModel:GetSeeReview() then
                    trigger_rank_guide = true
                end
            end 
        end
        UIHelper.ShowView(UIViewDef.Hall, self.pre_proce_type == EProceStateType.Login,self.params2,trigger_rank_guide)
    end

    self:InitGameComponents()
    
    --判断如果是回到大会战晋级
    if not (self.show_view_def and (self.show_view_def.viewName == "TournamentResultView" or self.show_view_def.viewName == "TournamentGrandPrixResultView")) then
        GameHelper.PlayDefaultBGM()  
    end    
    
    --引导特殊处理 需要关掉bgm循环
    if self.pre_proce_type == EProceStateType.GuideGame then
        GameHelper.StopHallBGMTimer()
    end

    if self.show_view_def ~= nil then
        UIHelper.ShowView(self.show_view_def, self.params)
    end
    
    if self.call_back ~= nil then
        self.call_back()
    end
    local hallPopup = self:GetComponent(EHallCmptType.HallPopup)
    hallPopup:OnLevelLoaded(self.pre_proce_type == EProceStateType.Login or self.pre_proce_type == EProceStateType.Guide, self.show_view_def)
    self.isLoading = false;
    GameModules.ProceMgr:LoadingComplete();

    if AppInfo.Channel == ChannelName.epic then
        GameModules.ModelMgr:GetModel(EModelType.EpicSDKModel):InitOrderCacheInfo()
    end

    --这里判断智雀学院有没有断线重来进来
    local mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    mahjongStudyModel:TryReconnect()

    -- 仅从登录流程进入大厅时消费逃杀登录 ID，普通离桌由结算按钮自己的回调处理。
    if self.pre_proce_type == EProceStateType.Login then
        GameModules.ModelMgr:GetModel(EModelType.KJGameModel):RestoreAfterLogin()
    end
    
    --有没有打开其他游戏标识
    CommonHelper.RefreshGameTag()
end

function M:OnInnerEvtLoginBack()
    log("Hall LoginBack")
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    --断线重连，刷新下货币
    bagpackModel:ReqCurrency()
    local achievementModel = GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
    achievementModel:ReSetReqState()
end

function M:OnTCPConnectGame(state)
    if state == EnumDefine.ServerConnectState.START then
        GameModules.ModelMgr:GetModel(EModelType.Lobby):ResetMatchingStatus()
        Event.Brocast(NetEvt.cancelStage, true)
        Event.Brocast(NetEvt.cancelMatchReady, true)
        UIHelper.ShowView(UIViewDef.Reconnect)
    else
        Event.Brocast(NetEvt.cancelMatchReady, false) 
        UIHelper.HideView(UIViewDef.Reconnect)
    end
end


function M:OnEquipItem(data,req_data)

    local cfg_item = Configuration.item_config[req_data.itemID]
    if cfg_item and cfg_item.type == EnumDefine.ItemType.HallBGM then --TODO 当前大厅bgm
        local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
        local use_bgm_id = bagpackModel:GetEquipID(EnumDefine.ItemType.HallBGM)    
        local bgm_res = EnumDefine.SoundName.BGLobby
        if use_bgm_id then
            local item_config = Configuration.item_config[use_bgm_id]
            if item_config and item_config.res_name ~= "" then
                bgm_res = item_config.res_name
            end
        end
        if not SoundManager.IsPlayBgMusic(bgm_res) then
            SoundManager.PlayBgMusic(bgm_res);
        end
    end
end

function M:OnOfficailRoomOver(data)
    if self.is_scene_load_over then
        --关闭bgm
        SoundManager.PauseAudioByType(SoundType.back,true)
        UIHelper.ShowView(UIViewDef.TournamentResult, data)
    else
        self.show_view_def = UIViewDef.TournamentResult
        self.params = data
    end
end

function M:OnGrandPrixRoomOver(data)
    print("OnGrandPrixRoomOver ",self.is_scene_load_over);
    if self.is_scene_load_over then
        SoundManager.PauseAudioByType(SoundType.back,true)
        UIHelper.ShowView(UIViewDef.TournamentGrandPrixResult, data)
    else
        self.show_view_def = UIViewDef.TournamentGrandPrixResult
        self.params = data
    end
end

function M:OnGrandPrixGoingStart( data )
    if self.is_scene_load_over then
        local leftTime = 10;
        if data ~= nil and data.leftTime ~= nil then
            leftTime = data.leftTime;
        end
        CommonHelper.GameFlowLog("table_enter_grandprix_game");
        UIHelper.ShowView(UIViewDef.CommonCountDownPanel,i18NStr.GRAND_PRIX_VIEW_TIPS_5,leftTime)
    end
end

return M
