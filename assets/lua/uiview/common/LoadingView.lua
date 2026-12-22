
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)
local cjson = require "cjson"
local ELoadingState = {
    Invalid = 0,
    LoadScene = 1,
    Preload = 2,
    RemoteLoad = 3,
    SpineRemoteLoad = 4,
    WaitOtherPlayer=5,
    GameStart=6,
}

local NormalSpeed = 2
local FastSpeed = 5

--需要预加载的prefa资源配置
local scene_type_to_pre_loading_res

local function GetPreLoadingRes(scene_type)
    if scene_type_to_pre_loading_res == nil then
        scene_type_to_pre_loading_res = {
            [SceneType.NormalGame] = {
                UIViewDef.Room,
                UIViewDef.RoomAnim,
                UIViewDef.MatchingResult
            }
        }
    end

    return scene_type_to_pre_loading_res[scene_type]
end

function M:ctor()
end

function M:OnInit(go)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    if Channel.current.ostype == const.os_type.android or Channel.current.ostype == const.os_type.ios then
        self.spine_bg_pos = Vector3.New(0, 0, 0)
        FixedUpdateBeat:Add(self.OnAcceleration, self)
    end
    ---@type NormalGameModel
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)

    ---@type ReplayModel
    self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)

    ---@type ResourceLoadModel
    self.resourceLoaderModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)

end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, NetEvt.cmd_user_prepare, self.OnCMDUserPrepare)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_game_start, self.OnStart)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnEnterRoom)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room_notify, self.OnEnterRoom)--正在加载中的进房信息
end

function M:OnShow(nextSceneType, on_pre_load_func, load_num)
    log("LoadingView Show")
    self.timerTable = TimerTable.new()
    self.curDownloadTimer = nil;
    local galleryBgId = self.bagpackModel:GetEquipID(EnumDefine.ItemType.Gallery)
    galleryBgId = CommonHelper.GetRandomGalleryId(galleryBgId);
    local item_cfg = Configuration.item_config[galleryBgId]
    if item_cfg == nil then
        galleryBgId = 38001
    end
    local galleryBg = self.uiResLoaderCmptCache:LoadPrefab(EResType.Gallery, string.format("gallery_%s", galleryBgId))
    self.galleryBg = FunctionUtil.newObject(galleryBg, self.uiElemsBinder.galleryBg.transform)
    self.galleryUIElemsBinder = CommonHelper.GetUIElemBinder(self.galleryBg.gameObject)
    LocalizationUtil.UpdateUILanguage(self.galleryUIElemsBinder)
    
    self.isGameStart = false;
    self.nextSceneType = nextSceneType
    self.uiElemsBinder.loadingSlider.value = 0
    --GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):LoadScene(SceneType.Loading)
    --LoadingSceneHelper.LoadScene(SceneType.Loading)
    self.on_pre_load_func = on_pre_load_func
    self.currentState = ELoadingState.LoadScene
    self.start_download_time = Time.realtimeSinceStartup
    self.preloadProgress = 0
    self.targetProgress = 100
    self.uiElemsBinder.tipsTxt.gameObject:SetActive(true)
    local async_operation = LoadingSceneHelper.LoadScene(self.nextSceneType)
    local pre_loading_res = GetPreLoadingRes(nextSceneType)
    self.scene_async_operation = nil
    if pre_loading_res ~= nil then
        self.scene_async_operation = async_operation
        async_operation.allowSceneActivation = false
        self.pre_loading_res = pre_loading_res
        self.pre_load_count = #pre_loading_res
        if self.on_pre_load_func ~= nil then
            if load_num == nil then
                load_num = load_num
            end
            self.pre_load_count = self.pre_load_count + load_num
        end
        --self.pre_load_res_cor = coroutine.start(self.PreloadRes, self)
        --self.currentState = ELoadingState.Preload
        self:StartRemoteLoad();
    end

    UpdateBeat:Add(self.Update, self)

    self.uiElemsBinder.progressRect.sizeDelta = Vector2(self.uiElemsBinder.loadingSlider.transform.rect.width,self.uiElemsBinder.progressRect.sizeDelta.y)
end

--开始预加载
function M:StartPreload()
    self.pre_load_res_cor = coroutine.start(self.PreloadRes, self)
    self.currentState = ELoadingState.Preload
    log("StartPreload ");
end

function M:CheckRemoteLoadTime()
    if self.curDownloadTimer == nil then
        return;
    end
    self.curDownloadTimer = nil;
    self:StartPreload();
end

--开始远端资源加载
function M:StartRemoteLoad()
    if CommonHelper.CanPreloadSpine() ==false then
        self:StartPreload();
        return;
    end
    self.curDownloadTimer =  self.timerTable:Append(self.CheckRemoteLoadTime,13,1,self);--13秒内还没加载完毕则强制进入游戏
    self.currentState = ELoadingState.RemoteLoad;
    self.must_res_list = {};
    self.skillRes = {};
    local notimportant_res_list = {};
    local game_type = GameModules.ProceMgr.readyProce;
    local must_load,notimportant,skillRes
    if game_type == EProceStateType.ReplayRoom then
        must_load,notimportant,skillRes = self.replayModel:GetAllPlayersEquips();
    elseif game_type == EProceStateType.NormalRoom then
        must_load,notimportant,skillRes = self.normalGameModel:GetAllPlayersEquips();
    elseif game_type == EProceStateType.GuideGame then
        local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
        must_load,notimportant,skillRes = guideModel:GetAllPlayersEquips()
    end
    self.skillRes = skillRes
    for resType, data in pairs(must_load or {}) do
        for id, v in pairs(data) do
            local _resType = string.gsub(string.lower(resType), "/", "_")
            local res_name = string.format("%s_%s", _resType, string.lower(tostring(v)))
            --log("StartRemoteLoad %s",res_name);
            table.insert(self.must_res_list, res_name)
        end
    end
    for resType, data in pairs(notimportant or {}) do
        for id, v in pairs(data) do
            local _resType = string.gsub(string.lower(resType), "/", "_")
            local res_name = string.format("%s_%s", _resType, string.lower(tostring(v)))
            --log("StartRemoteLoadNotimportant %s",res_name);
            table.insert(notimportant_res_list, res_name)
        end
    end
    self.resourceLoaderModel:LoadBaseRes(notimportant_res_list);
    if game_type == EProceStateType.NormalRoom then--断线重连不预加载
        if self.normalGameModel:IsReconnectJustInTime() then
            self.resourceLoaderModel:LoadBaseRes(self.must_res_list);
            self.resourceLoaderModel:LoadSpineRes(self.skillRes);
            self.timerTable:Clear();
            self.curDownloadTimer = nil;
            self:StartPreload();
            return;
        end
    end
    if #self.skillRes > 0 then
        self.currentState = ELoadingState.SpineRemoteLoad;
        self.hotDownload = self.resourceLoaderModel:LoadSpineRes(self.skillRes,function(success)
            --log("resourceLoaderModel Spine %s",success);
            if self.curDownloadTimer == nil then
                return;
            end
            self:StartBaseResLoad();
        end)
    else
        self:StartBaseResLoad();
    end

end

function M:StartBaseResLoad()
    self.currentState = ELoadingState.RemoteLoad;
    self.hotDownload = self.resourceLoaderModel:LoadBaseRes(self.must_res_list,function(success)
        if self.curDownloadTimer == nil then
            return;
        end
        self.timerTable:Clear();
        self.curDownloadTimer = nil;
        self:StartPreload();
    end,false)
end

function M:OnClose()
    log("LoadingView Close");
    self.callbackFunc = nil
    UpdateBeat:Remove(self.Update, self)
    if self.pre_load_res_cor ~= nil then
        coroutine.stop(self.pre_load_res_cor)
        self.pre_load_res_cor = nil
    end
    --容错处理，防止卡死
    self:SceneLoadReady();
    log("Loading start load next scene = %s", self.nextSceneType)
    --GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):LoadScene(self.nextSceneType)
    --LoadingSceneHelper.LoadScene(self.nextSceneType)

    if Channel.current.ostype == const.os_type.android or Channel.current.ostype == const.os_type.ios then
        FixedUpdateBeat:Remove(self.OnAcceleration, self)
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.curDownloadTimer = nil;
    self.hotDownload = nil;
    self.isGameStart = false;
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnDestroy()
    self.galleryUIElemsBinder = nil
end

function M:Update()
    local uiElemsBinder = self.uiElemsBinder
    if self.currentState == ELoadingState.RemoteLoad or self.currentState == ELoadingState.SpineRemoteLoad then
        if not FunctionUtil.IsNil(self.hotDownload) then
            local progress = self.hotDownload:GetPorgress()
            uiElemsBinder.loadingSlider.value = progress
            --uiElemsBinder.loadingProgress.text = math.floor(progress*100) .. "%"
            uiElemsBinder.tipsTxt.text = i18NStr.Resource_download_state_7.." "..math.floor(progress*100) .. "%"
        else
            uiElemsBinder.loadingSlider.value = 0
            uiElemsBinder.loadingProgress.text = "0%"
            uiElemsBinder.tipsTxt.text = i18NStr.Resource_download_state_7.." ".."0%"
        end
    elseif self.currentState == ELoadingState.Preload then
        local tmpSpeed = NormalSpeed
        if self.targetProgress >= 100 then
            tmpSpeed = FastSpeed
        end

        self.preloadProgress = self.preloadProgress + tmpSpeed
        self.preloadProgress = Mathf.Clamp(self.preloadProgress, 0 , self.targetProgress)
        uiElemsBinder.loadingSlider.value = self.preloadProgress * 0.01
        uiElemsBinder.tipsTxt.text = i18NStr.Resource_download_state_6.." "..tostring(self.preloadProgress).."%";
        --if self.preloadProgress >= 100 and self.scene_async_operation ~= nil then
        --    self.scene_async_operation.allowSceneActivation = true
        --    self.scene_async_operation = nil
        --end
        if self.preloadProgress >= 100 then
            self:ReadyPlay();
        end
    elseif self.currentState == ELoadingState.WaitOtherPlayer then

    end
end

function M:AddProgress()
    local step_count = 100 / self.pre_load_count
    self.targetProgress = self.targetProgress + step_count
end

function M:PreloadRes()
    local step_count = 100 / self.pre_load_count
    for _, ui_view_def in ipairs(self.pre_loading_res) do
        UIViewHelper.PreloadViweGo(ui_view_def)
        self.targetProgress = self.targetProgress + step_count
        coroutine.step()
    end
    if self.on_pre_load_func ~= nil then
        self.on_pre_load_func(self)
        coroutine.step()
    end
    self.targetProgress = 100
    self.pre_load_res_cor = nil
end

function M:PreLoadFinish(callbackFunc)
    self.targetProgress = 100
    self.callbackFunc = callbackFunc
end

function M:ReadyPlay()
    if self.isGameStart ~= true and GameModules.ProceMgr.readyProce == EProceStateType.NormalRoom and self.normalGameModel:IsReconnectJustInTime() == false then--重连不用准备
        self.normalGameModel:ReqUserPrepare();
        self.currentState = ELoadingState.WaitOtherPlayer;
    else
        self:SceneLoadReady();
    end
end

function M:SceneLoadReady()
    if self.scene_async_operation ~= nil then
        self.scene_async_operation.allowSceneActivation = true
        self.scene_async_operation = nil
    end
end

function M:OnInnerEvtLevelLoaded(level)
    if level == self.nextSceneType then
        if self.callbackFunc then
            self.callbackFunc()
        end
        self:Close()

        --if self.isGameStart ~= true and GameModules.ProceMgr.readyProce == EProceStateType.NormalRoom and self.normalGameModel:IsReconnectJustInTime() == false then--重连不用准备
        --    self.normalGameModel:ReqUserPrepare();
        --    self.currentState = ELoadingState.WaitOtherPlayer;
        --else
        --    if self.callbackFunc then
        --        self.callbackFunc()
        --    end
        --    self:Close()
        --end
    end
end

function M:OnCMDUserPrepare(data)
    local playerCount,count = self.normalGameModel:GetRealUserCount();
    self.playerList = data.user_ids;
    --local fakeCount = playerCount-count;
    if self.currentState == ELoadingState.WaitOtherPlayer then
        local playerDes = string.format(" (%s/%s) ",#self.playerList, playerCount);
        self.uiElemsBinder.tipsTxt.text = i18NStr.Resource_download_state_8..playerDes;
    end

    if #self.playerList >= playerCount then
        self.isGameStart = true;
        self:SceneLoadReady();
    end
    log("OnCMDUserPrepare %s %s",count,#self.playerList)
end

function M:OnEnterRoom(data)
    local hand_status = data.hand_status
    if  self.currentState == ELoadingState.WaitOtherPlayer and data.is_reconnect then
        --hand_status 为空标识牌局还未开始
        if FunctionUtil.IsLuaNil(hand_status) then
            self.normalGameModel:ReqUserPrepare();
        else
           self:Close();
        end
    elseif data.is_reconnect and not FunctionUtil.IsLuaNil(hand_status) then--重连牌局已经开始时，强制进入游戏
        self:OnStart();
    end
    log("LoadingView OnEnterRoom %s %s %s",data.is_reconnect,data.hand_status,self.currentState);
end

function M:OnStart()
    self.isGameStart = true;
    if self.currentState == ELoadingState.RemoteLoad or self.currentState == ELoadingState.SpineRemoteLoad then
        self:StartPreload();
        if self.curDownloadTimer then
            self.curDownloadTimer:Stop();
            self.curDownloadTimer = nil;
        end
    elseif self.currentState == ELoadingState.WaitOtherPlayer then
        self:SceneLoadReady();
    end
    log("Force OnStart %s ",self.currentState);
    --self:Close()
end

local speed = 5
local max_move_distance = 50
local max_move_distance_h = 25
function M:OnAcceleration()
    if self.galleryUIElemsBinder and self.galleryUIElemsBinder.spineBg then
        --移动平台下动力感应
        local acceleration = csharp.Input.acceleration
        local spine_bg_pos = self.spine_bg_pos
        spine_bg_pos.x = spine_bg_pos.x + acceleration.x * speed
        spine_bg_pos.y = spine_bg_pos.y + acceleration.y * speed
        if spine_bg_pos.x > max_move_distance_h then
            spine_bg_pos.x = max_move_distance_h
        elseif spine_bg_pos.x < -max_move_distance_h then
            spine_bg_pos.x = -max_move_distance_h
        end
        if spine_bg_pos.y > max_move_distance then
            spine_bg_pos.y = max_move_distance
        elseif spine_bg_pos.y < -max_move_distance then
            spine_bg_pos.y = -max_move_distance
        end
        local spineBg = self.galleryUIElemsBinder.spineBg
        spineBg.localPosition = spine_bg_pos
    end
end

return M