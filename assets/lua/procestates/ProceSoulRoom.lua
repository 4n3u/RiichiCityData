--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 2020/8/13 14:21:27
    Comment: 进入魂石房流程
]]
local FishingGameSoulRoom = require("ProceStates/FishingGame/FishingGameSoulRoom")
local ProceSoulRoom = class()

function ProceSoulRoom:Init()
end

function ProceSoulRoom:OnEnter(ignoreLoading)
    log("ProceSoulRoom:OnEnter")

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
        LoadingSceneHelper.SetNxSceneName(SceneType.Room)
        LoadingSceneHelper.SetHotresCode(tmpRoomListModel:GetHotresCode(tmpRoomConfigData.HotRes))
        GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):LoadScene(SceneType.Loading)
    else
        self:StartGame()
    end
end

function ProceSoulRoom:OnExit()
    log("ProceSoulRoom:OnExit")
    Event.RemoveSelfListener(self)

    if self.fishGame then
        self.fishGame:Release()
        self.fishGame = nil
    end
end

function ProceSoulRoom:Release()
    if self.fishGame then
        self.fishGame:Release()
        self.fishGame = nil
    end

    if self.preloadCoroutine then
        coroutine.stop(self.preloadCoroutine)
    end
end

function ProceSoulRoom:OnInnerEvtLevelLoaded(level)
    if level ~= SceneType.Room then
        return
    end

    self.preloadCoroutine = coroutine.start(self.PreLoadRes, self)
end

function ProceSoulRoom:OnNetEvtLoginBack()
    log("ProceSoulRoom LoginBack")
    local tmpGameRoomModel = GameModules.ModelMgr:GetModel(EModelType.GameRoom)
    local curRoomID = tmpGameRoomModel:GetCurrentRoomID()
    tmpGameRoomModel:ReqRoomSignUp(curRoomID)
    tmpGameRoomModel:SetIsSignUpRoomByReconnect()
end

function ProceSoulRoom:PreLoadRes()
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

function ProceSoulRoom:StartGame()
    self.fishGame = FishingGameSoulRoom.new()
    self.fishGame:Init()
end

function ProceSoulRoom:Update()
    if self.fishGame ~= nil and self.fishGame.Update ~= nil then
        self.fishGame:Update()
    end
end

function ProceSoulRoom:LateUpdate()
    if self.fishGame ~= nil and self.fishGame.LateUpdate ~= nil then
        self.fishGame:LateUpdate()
    end
end

function ProceSoulRoom:OnLoadingSceneUpdateFail()
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall)
    CommonHelper.ShowMessageBoxBtn1("资源下载失败，请重试!")
end

return ProceSoulRoom
