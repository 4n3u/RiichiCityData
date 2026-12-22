
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

local ELoadingState = {
    Invalid = 0,
    LoadScene = 1,
    Preload = 2,
    RemoteLoad = 3,
    SpineRemoteLoad = 4,
    WaitOtherPlayer=5,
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
    ---@type ReplayModel
    self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    ---@type ResourceLoadModel
    self.resourceLoaderModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
end

function M:OnShow(nextSceneType, on_pre_load_func, load_num)
    self.timerTable = TimerTable.new()
    self.curDownloadTimer = nil;
    self.nextSceneType = nextSceneType
    self.uiElemsBinder.progressText.text = "0%"
    --GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):LoadScene(SceneType.Loading)
    --LoadingSceneHelper.LoadScene(SceneType.Loading)
    self.on_pre_load_func = on_pre_load_func
    self.currentState = ELoadingState.LoadScene
    self.start_download_time = Time.realtimeSinceStartup
    self.preloadProgress = 0
    self.targetProgress = 100
    local LoadSceneMode = typeof("UnityEngine.SceneManagement.LoadSceneMode")
    local Additive = System.Enum.ToObject(LoadSceneMode, 1)
    local async_operation = LoadingSceneHelper.LoadSceneByMode(self.nextSceneType,Additive)
    --local async_operation = LoadingSceneHelper.LoadScene(self.nextSceneType)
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
    self.curDownloadTimer =  self.timerTable:Append(self.CheckRemoteLoadTime,10,1,self);--10秒内还没加载完毕则强制进入游戏
    self.must_res_list = {};
    self.skillRes = {};
    local notimportant_res_list = {};
    local game_type = GameModules.ProceMgr.readyProce;
    local must_load,notimportant,skillRes;
    if game_type == EProceStateType.ReplayRoom then
        must_load,notimportant,skillRes = self.replayModel:GetAllPlayersEquips();
    elseif game_type == EProceStateType.NormalRoom then
        must_load,notimportant,skillRes = self.normalGameModel:GetAllPlayersEquips();
    elseif game_type == EProceStateType.GuideGame then
        local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
        must_load,notimportant,skillRes = guideModel:GetAllPlayersEquips()
    end
    self.skillRes = skillRes;
    for resType, data in pairs(must_load or {}) do
        for id, v in pairs(data) do
            local _resType = string.gsub(string.lower(resType), "/", "_")
            local res_name = string.format("%s_%s", _resType, string.lower(tostring(id)))
            log("StartRemoteLoad %s",res_name);
            table.insert(self.must_res_list, res_name)
        end
    end
    for resType, data in pairs(notimportant or {}) do
        for id, v in pairs(data) do
            local _resType = string.gsub(string.lower(resType), "/", "_")
            local res_name = string.format("%s_%s", _resType, string.lower(tostring(id)))
            log("StartRemoteLoadNotimportant %s",res_name);
            table.insert(notimportant_res_list, res_name)
        end
    end
    self.resourceLoaderModel:LoadBaseRes(notimportant_res_list);
    if #self.skillRes > 0 then
        self.currentState = ELoadingState.SpineRemoteLoad;
        self.hotDownload = self.resourceLoaderModel:LoadSpineRes(self.skillRes,function(success)
            log("resourceLoaderModel Spine %s",success);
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
        log("resourceLoaderModel %s",success);
        if self.curDownloadTimer == nil then
            return;
        end
        self.timerTable:Clear();
        self.curDownloadTimer = nil;
        self:StartPreload();
    end,false)
end
--开始预加载
function M:StartPreload()
    self.pre_load_res_cor = coroutine.start(self.PreloadRes, self)
    self.currentState = ELoadingState.Preload
    print("StartPreload ");
end

function M:OnClose()
    self.callbackFunc = nil
    UpdateBeat:Remove(self.Update, self)
    if self.pre_load_res_cor ~= nil then
        coroutine.stop(self.pre_load_res_cor)
        self.pre_load_res_cor = nil
    end
    --容错处理，防止卡死
    if self.scene_async_operation ~= nil then
        self.scene_async_operation.allowSceneActivation = true
        self.scene_async_operation = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.curDownloadTimer = nil;
    self.hotDownload = nil;
    log("Loading start load next scene = %s", self.nextSceneType)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnDestroy()
end

function M:Update()
    local uiElemsBinder = self.uiElemsBinder
    if self.currentState == ELoadingState.RemoteLoad or self.currentState == ELoadingState.SpineRemoteLoad then
        if not FunctionUtil.IsNil(self.hotDownload) then
            local progress = self.hotDownload:GetPorgress()
            self.uiElemsBinder.progressText.text = math.floor(progress*100) .. "%"
        else
            self.uiElemsBinder.progressText.text = "0%"
        end
    elseif self.currentState == ELoadingState.Preload then
        local tmpSpeed = NormalSpeed
        if self.targetProgress >= 100 then
            tmpSpeed = FastSpeed
        end

        self.preloadProgress = self.preloadProgress + tmpSpeed
        self.preloadProgress = Mathf.Clamp(self.preloadProgress, 0 , self.targetProgress)
        self.uiElemsBinder.progressText.text = tostring(self.preloadProgress) .. "%"

        if self.preloadProgress >= 100 and self.scene_async_operation ~= nil then
            self.scene_async_operation.allowSceneActivation = true
            self.scene_async_operation = nil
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

function M:OnInnerEvtLevelLoaded(level)
    if level == self.nextSceneType then
        log("M enter...")
        --self:ChangeLoadingState(ELoadingState.Download)
        --self.start_download_time = Time.realtimeSinceStartup

        if self.callbackFunc then
            self.callbackFunc()
        end
        self:Close()
    end
end

return M