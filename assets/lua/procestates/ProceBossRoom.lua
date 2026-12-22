local FishingGameBossRoom = require("ProceStates/FishingGame/FishingGameBossRoom")
local M = class()

function M:Init()
end

function M:OnEnter(ignoreLoading)
    log("M:OnEnter")

    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    -- 处理断线重连的消息
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnNetEvtLoginBack)
    Event.AddSelfListener(self, InternalEvt.LOADING_SCENE_UPDATE_FAIL, self.OnLoadingSceneUpdateFail)
    
    GameModules.UIMgr:CloseAll()

    if not ignoreLoading then
        
        local tmpRoomListModel = GameModules.ModelMgr:GetModel(EModelType.RoomList)
        local tmpGameRoomModel = GameModules.ModelMgr:GetModel(EModelType.GameRoom)
        local tmpRoomConfigData = tmpGameRoomModel:GetCurrentRoomConfigData()
        UIHelper.ShowView(UIViewDef.Loading, tmpRoomConfigData.loadingImg)
        --tmpLoadingView:SetLoadingImg(tmpRoomConfigData.loadingImg)
        LoadingSceneHelper.SetNxSceneName(SceneType.SoulRoom1)
        LoadingSceneHelper.SetHotresCode(tmpRoomListModel:GetHotresCode(tmpRoomConfigData.HotRes))
        GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):LoadScene(SceneType.Loading)
    else
        self:StartGame()
    end
end

function M:OnExit()
    log("M:OnExit")
    Event.RemoveSelfListener(self)
    GameModules.GraphicMgr:SetShaderLod(100)
    if self.fishGame then
        self.fishGame:Release()
        self.fishGame = nil
    end
end

function M:Release()
    
    if self.fishGame then
        self.fishGame:Release()
        self.fishGame = nil
    end
end

function M:OnInnerEvtLevelLoaded(level)
    if level ~= SceneType.SoulRoom1 then
        return
    end

    self.preloadCoroutine = coroutine.start(self.PreLoadRes, self)
end

-- 登录成功
function M:OnNetEvtLoginBack()
    log("M LoginBack")
    local tmpGameRoomModel = GameModules.ModelMgr:GetModel(EModelType.GameRoom)
    local curRoomID = tmpGameRoomModel:GetCurrentRoomID()
    tmpGameRoomModel:ReqRoomSignUp(curRoomID)
    tmpGameRoomModel:SetIsSignUpRoomByReconnect()
end

function M:PreLoadRes()
    -- do pre load
    -- do pre load

    local tmpLoadingView = GameModules.UIMgr:FindView("LoadingView")

    if tmpLoadingView then
        tmpLoadingView:PreLoadFinish(
            function()
                self:StartGame()
            end
        )
    end
end

function M:StartGame()
    GameModules.GraphicMgr:SetShaderLod(50)
    self.fishGame = FishingGameBossRoom.new()
    self.fishGame:Init()
end

function M:Update()
    if self.fishGame ~= nil and self.fishGame.Update ~= nil then
        self.fishGame:Update()
    end
end

function M:LateUpdate()
    if self.fishGame ~= nil and self.fishGame.LateUpdate ~= nil then
        self.fishGame:LateUpdate()
    end
end

function M:OnLoadingSceneUpdateFail()
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall)
    CommonHelper.ShowMessageBoxBtn1("资源下载失败，请重试!")
end

return M
