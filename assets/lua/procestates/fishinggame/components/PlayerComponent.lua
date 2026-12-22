-- 初始炮台父节点
InternalEvt.INIT_TURRET_PARENT_NODE = "INIT_TURRET_PARENT_NODE"
InternalEvt.SET_TURRET_ACTIVE = "SET_TURRET_ACTIVE"
local TurretFactroy = require "Unit/Turret/TurretBase"
local PlayerComponent = class()
local IsNil = FunctionUtil.IsNil

function PlayerComponent:Init(entity)
    self.uid2Turret = {}
    self.seatID2TurretParent = {}
    local tmpBattleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    local tmpSeatModeType = tmpBattleCtrl:GetSeatMode()
    local tmpRootNodeCmpt = entity:GetComponent(EFishingGameCmptType.RootNode)
    local tmpTurretSeatParentTrans = tmpRootNodeCmpt:GetTurretSeatMode1Trans()

    if tmpSeatModeType == EnumDefine.ESeatModeType.OneSide then
        tmpTurretSeatParentTrans = tmpRootNodeCmpt:GetTurretSeatMode2Trans()
    else
        tmpTurretSeatParentTrans = tmpRootNodeCmpt:GetTurretSeatMode1Trans()
    end

    for i = 1, 4 do
        self.seatID2TurretParent[i] = tmpTurretSeatParentTrans:Find(string.format("%s/Scaler", i))
    end

    Event.Brocast(InternalEvt.INIT_TURRET_PARENT_NODE, self.seatID2TurretParent)
    self:InitTurrets()
    local tmpBattleOperCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.BattleOper)
    tmpBattleOperCtrl:UpdateTurretPos()
    tmpBattleCtrl:SetTurrets(self.uid2Turret)

    -- 游戏 刚加载GameObject，如果直接存储位置信息 会不准确
    --todo: 暂时没有找到Transform位置改变的事件接口，直接监听update方法
    self.unityListerner = UnityEventListener.Get(tmpTurretSeatParentTrans.parent.gameObject)
    self.unityListerner.onRectTransformDimensionsChange = function()
        --logError("onRectTransformDimensionsChange")
        tmpBattleOperCtrl:UpdateTurretPos()
    end
end

function PlayerComponent:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.NET_CMD_SYNCMULTIPLEROOMPLAYER_PUSH, self.OnNetEvtOnTablePlayerEnter)
    Event.AddSelfListener(self, NetEvt.NET_CMD_SYNCMULTIPLEROOMPLAYEROUT_PUSH, self.OnNetEvtOnTablePlayerLeave)
    Event.AddSelfListener(self, NetEvt.NET_CHANGE_TURRET, self.OnEventChangeTurret)
    Event.AddSelfListener(self, NetEvt.NET_CMD_CHANGETURRETTIME_BACK, self.OnNetEvtChangeSelfTurretMultiple)
    Event.AddSelfListener(self, NetEvt.NET_CMD_CHANGETURRETTIME_PUSH, self.OnNetEvtChangeOtherTurretMultiple)
    Event.AddSelfListener(self, InternalEvt.CMD_CHANGE_TURRET, self.OnEventChangeTurret)
    Event.AddSelfListener(self, InternalEvt.SET_TURRET_ACTIVE, self.SetTurretActive)
    Event.AddSelfListener(self, NetEvt.c2s_req_upgrade_battery, self.OnReqUpgradeBattery)
end

function PlayerComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function PlayerComponent:Release()
    self.unityListerner.onRectTransformDimensionsChange = nil

    for _, tmpTurret in pairs(self.uid2Turret) do
        if tmpTurret then
            -- 删除炮台
            tmpTurret:Release()
        end
    end
    
    self.uid2Turret = {}
    self.seatID2TurretParent = {}
end

function PlayerComponent:GetTurretParent()
    return self.seatID2TurretParent
end

-- 初始化炮台数据
local function InitTurretData(player_data, turret_id)
    local tmpTurretData = {}
    local tmpGameTableModel = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    tmpTurretData.isOwner = tmpGameTableModel:IsMyChair(player_data.chair_id)

    if turret_id == nil then
        tmpTurretData.id = tmpGameTableModel:GetTurretID(player_data.uid)
    else
        tmpTurretData.id = turret_id
    end

    tmpTurretData.cannon_multiple = tmpGameTableModel:LimitMultipleByTable(player_data.using_cannon_multiple)
    
    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    tmpTurretData.seatID = tmpGameTableCtrl:ChairID2LocalID(player_data.chair_id)

    return tmpTurretData
end

--[[
    创建炮台
    func_id:某些炮带功能id的， 比如机械风暴的炮
]]
function PlayerComponent:CreateTurret(player_data, turret_id, func_id)
    local tmpTurretData = InitTurretData(player_data, turret_id)
        -- 生成炮台
    local tmpTurretBehaviour = TurretFactroy.new()
    tmpTurretBehaviour:Init(tmpTurretData, func_id)
    self.uid2Turret[player_data.uid] = tmpTurretBehaviour
    local tmpGameTableModel = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    local tmpLocalChairID = tmpGameTableCtrl:GetLocalChairIDByUID(player_data.uid)

    if tmpLocalChairID and not IsNil(self.seatID2TurretParent[tmpLocalChairID]) then
        tmpTurretBehaviour:SetParent(self.seatID2TurretParent[tmpLocalChairID])
    end

    if tmpTurretData.isOwner then
        --设置控制器的开炮速度
        local tmpCannonCfg = tmpTurretBehaviour:GetCannonCfg()
        local tmpBattleOperCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.BattleOper)
        tmpBattleOperCtrl:SetFireInterver(tmpCannonCfg.ShotSpeed)
        tmpBattleOperCtrl:SetSelfTurret(tmpTurretBehaviour)
        local tmpMultiple, tmpLimit = tmpGameTableModel:LimitMultipleByTable(player_data.using_cannon_multiple)

        if tmpLimit then
            GameModules.ModelMgr:GetModel(EModelType.GameTable):ReqChangeCannonMultiple(tmpMultiple)
        end
    end

    return tmpTurretBehaviour
end

-- 玩家进入
function PlayerComponent:OnNetEvtOnTablePlayerEnter(data)
    self:CreateTurret(data)
end

-- 玩家离开
function PlayerComponent:OnNetEvtOnTablePlayerLeave(data)
    local tmpTurret = self.uid2Turret[data.uid]

    if tmpTurret then
        -- 删除炮台
        tmpTurret:Release()
        self.uid2Turret[data.uid] = nil
    end
end

-- 服务器回复更改炮倍
function PlayerComponent:OnNetEvtChangeSelfTurretMultiple(time)
    UITools.HideFactorChooseView()
    local tmpGameTableModel = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local tmpSelfInfo = tmpGameTableModel:GetSelfInfo()
    self:UpdateTurretMultiple(tmpSelfInfo.uid, time)
end

-- 服务器广播炮倍率
function PlayerComponent:OnNetEvtChangeOtherTurretMultiple(data)
    self:UpdateTurretMultiple(data.uid, data.multiple)
end

-- 初始化所有炮台
function PlayerComponent:InitTurrets()
    local tmpGameRoomModel = GameModules.ModelMgr:GetModel(EModelType.GameRoom)
    local tmpGameTableModel = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local tmpGameTablePlayers = tmpGameTableModel:GetPlayersInfo()

    for k, v in pairs(tmpGameTablePlayers) do
        self:CreateTurret(v)
    end
end

-- 换炮台
function PlayerComponent:OnEventChangeTurret(netdata)
    self:ChangeTurret(netdata.uid, netdata.id, netdata.func_id)
end

-- 换炮台
function PlayerComponent:ChangeTurret(uuid, turretID, func_id)
    log("PlayerComponent:ChangeTurret turretID-> %s", turretID)
    local tmpTurret = self.uid2Turret[uuid]

    if tmpTurret then
        -- 删除炮台
        tmpTurret:Release()
        self.uid2Turret[uuid] = nil
    end

    local tmpGameTableModel = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local tmpPlayerData = tmpGameTableModel:GetPlayerInfo(uuid)

    if tmpPlayerData then
        self:CreateTurret(tmpPlayerData, turretID, func_id)
    end
end

-- 更新炮台的倍率
function PlayerComponent:UpdateTurretMultiple(uid, multiple)
    local tmpTurretBehaviour = self.uid2Turret[uid]

    if tmpTurretBehaviour then
        local tmpGameTableModel = GameModules.ModelMgr:GetModel(EModelType.GameTable)
        multiple = tmpGameTableModel:LimitMultipleByTable(multiple)
        tmpTurretBehaviour:UpdateMultiple(multiple)
    end
end

function PlayerComponent:SetTurretActive(uid, b)
    local turret = self.uid2Turret[uid]
    if turret == nil then
        logError("SetTurretActive turrent is nil uid = %s", uid)
        return
    end

    turret:SetActive(b)
end

-- 升级了炮台
function PlayerComponent:OnReqUpgradeBattery(cannonMultiple)
    -- 请求切换炮倍率
    GameModules.ModelMgr:GetModel(EModelType.GameTable):ReqChangeCannonMultiple(cannonMultiple)
end

return PlayerComponent