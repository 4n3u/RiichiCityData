local BattleController = class()
local vector_zero = Vector3.zero
local Util = csharp.Util

function BattleController:Init()
    self.is_fire_cost = true
end

function BattleController:Release()

end

function BattleController:Start()
    self.uiCameraCache = GameModules.UIMgr:GetCamera()
    --记录当前功能鱼的死亡后的信息 （只记录自己的）
    self.func_id_fishinfos = {}
    self.localChairID2UIPos = {}
end

function BattleController:Clear()
    self.uiCameraCache = nil
    self.fish3dCameraCache = nil
    self.playersItem = {}
    self.uid2Turret = {}
    self.isAutoFire = false
    self.isFreeAutoFire = false
    self.isForbitShot = false

    self.func_id_fishinfos = nil
end

-- 设置位置模式
function BattleController:SetSeatMode(seatModeType)
    self.seatModeType = seatModeType
end

-- 获取位置模式
function BattleController:GetSeatMode()
    return self.seatModeType or EnumDefine.ESeatModeType.Relative
end

function BattleController:SetFish3DCamera(fish3dCamera)
    self.fish3dCameraCache = fish3dCamera
end

function BattleController:GetFish3DCamera()
    return self.fish3dCameraCache
end

function BattleController:Pos2DTo3D(pos2D)
    local tmpPos3D = csharp.Util.Pos2DTo3D(self.uiCameraCache, self.fish3dCameraCache, pos2D)
    return tmpPos3D
end

function BattleController:Pos3DTo2D(pos3D, z)
    local outpos2D = self.fish3dCameraCache:WorldToScreenPoint(pos3D)
    outpos2D.z = z or 1
    local outPs = self.uiCameraCache:ScreenToWorldPoint(outpos2D)
    return outPs
end

function BattleController:Pos3DToScreenPos(pos3D)
    local screenPos = self.fish3dCameraCache:WorldToScreenPoint(pos3D)
    return screenPos
end


-- 设置玩家座位的UI位置
function BattleController:SetLocalChairUIPos(localChairID, posType, pos)
    local tmpType2Pos = self.localChairID2UIPos[localChairID]

    if not tmpType2Pos then
        tmpType2Pos = {}
        self.localChairID2UIPos[localChairID] = tmpType2Pos
    end

    tmpType2Pos[posType] = pos
end

-- 获取玩家座位的UI位置
function BattleController:GetLocalChairUIPos(localChairID, posType)
    local tmpType2Pos = self.localChairID2UIPos[localChairID]

    if tmpType2Pos then
        return tmpType2Pos[posType]
    end
end

-- 获取自己座位的UI位置
function BattleController:GetSelfChairUIPos(posType)
    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    return self:GetLocalChairUIPos(tmpGameTableCtrl:GetSelfLocalChairID(), posType)
end

function BattleController:SetPlayersItem(playersItem)
    self.playersItem = playersItem
end

function BattleController:SetTurrets(uid2Turret)
    self.uid2Turret = uid2Turret
    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    for k, v in pairs(self.uid2Turret) do
        if tmpPlayerModel:GetUserID() == k then
            self.myTurret = v
            break
        end
    end
end

function BattleController:GetTurretByUID(uid)
    return self.uid2Turret[uid]
end

function BattleController:GetMyTurret()
    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    return self:GetTurretByUID(tmpPlayerModel:GetUserID())
end

-- 获取自己的炮台倍数
function BattleController:GetMyTurretMultiple()
    local tmpMultiple = 1
    local tmpMyTurret = self:GetMyTurret()

    if tmpMyTurret then
        tmpMultiple = tmpMyTurret:GetMultiple()
    end

    return tmpMultiple
end

--奖励节点，在玩家UI栏上
function BattleController:SetPlayersAwardNodes(awardNodes)
    self.playersAwardNodes = awardNodes
end

function BattleController:GetPlayersAwardNodes()
    return self.playersAwardNodes
end

InternalEvt.PAY_AUTO_FIRE_STATUS_CHANGE = "PAY_AUTO_FIRE_STATUS_CHANGE" -- 付费自动开炮状态改变
InternalEvt.FREE_AUTO_FIRE_STATUS_CHANGE = "FREE_AUTO_FIRE_STATUS_CHANGE" -- 免费自动开炮状态改变
-- 外部逻辑禁止调用此接口
function BattleController:SetAutoFire(enable)
    self.isAutoFire = enable
    Event.Brocast(InternalEvt.PAY_AUTO_FIRE_STATUS_CHANGE, enable)
end

-- 是否付费自动开炮
function BattleController:GetAutoFire()
    return self.isAutoFire or false
end

-- 外部逻辑禁止调用此接口
function BattleController:SetFreeAutoFire(enable)
    self.isFreeAutoFire = enable
    Event.Brocast(InternalEvt.FREE_AUTO_FIRE_STATUS_CHANGE, enable)
end

-- 是否免费自动开炮
function BattleController:GetFreeAutoFire()
    return self.isFreeAutoFire or false
end

-- 禁止开炮 -> 机械风暴
function BattleController:SetForbitShotByMachineStorm(enable)
    self.isForbitShotByMachineStorm = enable
end

-- 禁止开炮 -> 世界BOSS
function BattleController:SetForbitShotByWorldBoss(enable)
    self.isForbitShotByWorldBoss = enable
end

-- 禁止开炮 -> 传统小游戏
function BattleController:SetForbitShotByLegacySmallGame(enable)
    self.isForbitShotByLegacySmallGame = enable
end

function BattleController:IsForbitShot()
    local is_forbit = self.isForbitShotByMachineStorm or self.isForbitShotByWorldBoss or self.isForbitShotByLegacySmallGame
    if not is_forbit then
        --乌龟队长功能进行中
        is_forbit = self.func_id_fishinfos[const.all_func_id.penetration] ~= nil
        is_forbit = is_forbit or self.func_id_fishinfos[const.all_func_id.match_penetration] ~= nil
    end

    return is_forbit
end

function BattleController:SetFishFuncInfo(func_id, info)
    self.func_id_fishinfos[func_id] = info
end

function BattleController:GetFishFuncInfo(func_id, info)
    return self.func_id_fishinfos[func_id]
end

function BattleController:GetAllFuncInfos()
    return self.func_id_fishinfos
end

--开炮是否有消耗
function BattleController:SetIsFireCost(b)
    self.is_fire_cost = b
end

function BattleController:GetIsFireCost()
    return self.is_fire_cost
end

--[[
    机械风暴打死鱼后金币飘向的位置
    目前只有自己需要，再顶部UI初始化的时候设置
]]

function BattleController:SetMachineStromScoreBordPos(pos)
    self.machine_storm_scorebord_pos = pos
end

function BattleController:GetMachineStromScoreBordPos()
    return self.machine_storm_scorebord_pos
end

--[[
    话费券所在的位置， 掉落的时候时候，话费券会飞向此位置
]]

function BattleController:SetLotteryPos(pos)
    self.lottery_pos = pos
end

function BattleController:GetLotteryPos()
    return self.lottery_pos
end

return BattleController