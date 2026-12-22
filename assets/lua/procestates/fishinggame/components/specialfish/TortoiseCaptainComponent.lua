local M = class()
local TortiseCaptainHandle = require "ProceStates/FishingGame/Components/SpecialFish/Tortoise/TortoiseCaptainHandle"

function M:Init(entity)
    --uid -> 
    self.handles = {}

    local tmpPlayerCmpt = entity:GetComponent(EFishingGameCmptType.Player)
    self.turretParentTrans = tmpPlayerCmpt:GetTurretParent()
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.ON_FUNC_FISH_DIE, self.OnFuncFishDie)

    Event.AddSelfListener(self, NetEvt.NET_PENETRATION_SHOOT_RESP, self.OnPenetrationShootResp)
    Event.AddSelfListener(self, NetEvt.FUNC_PENETRATION_CONN, self.OnPenetraionConn)

    Event.AddSelfListener(self, InternalEvt.ON_FUNC_ID_FISH_NET, self.OnFuncIDFishNet)

end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
    self.turretParentTrans = nil

    for _, handle in pairs(self.handles) do
        handle:Release()
    end
    self.handles = nil
end

function M:Update()
    for _, handle in pairs(self.handles) do
        handle:Update()
    end
end

-- function M:OnInitTurretParentNode(parentsTrans)
--     self.turretParentTrans = parentsTrans
-- end

function M:OnPenetrationShootResp(data)
    local handle = self.handles[data.uid] 
    if handle == nil then
        logError("handle is nil uid = %s", data.uid)
        return
    end

    handle:Emission(data.rot)
end

function M:OnPenetraionConn(data)
    if not self:IsProcessFishID(data.fishid) then
        return
    end

    local handle = self.handles[data.uid] 
    if handle == nil then
        logError("handle is nil uid = %s", data.uid)
        return
    end

    if data.func_id == nil or data.net_id == nil then
        logError("OnPenetraionConn func_id or net_id is nil data = %s", TableUtil.ToString(data))
        handle:OnError()
        return
    end

    handle:RespExplosion(data)
end

function M:OnFuncIDFishNet(fish_net)
    --乌龟队长最后一个爆炸网是走的 fish_bomb
    local func_id = fish_net.func_id
    local is_bomb = func_id == const.all_func_id.fish_bomb or func_id == const.all_func_id.match_fish_bomb
    if not self:IsProcessFuncID(func_id) and not is_bomb then
        return
    end

    local handle = self.handles[fish_net.uid]
    if handle == nil then
        return
    end

    --有可能是黑洞鱼
    handle:OnFuncIDFishNet(fish_net) 
end


function M:OnFuncFishDie(fish_net, victim, tmpFishBehaviour)
    local func_id = victim.func_id
    local fish_id = victim.id
    
    if not self:IsProcessFuncID(func_id) or not self:IsProcessFishID(fish_id) then
        return
    end

    local battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    local tmpLocalChairID = tmpGameTableCtrl:GetLocalChairIDByUID(fish_net.uid)

    --乌龟队长死亡
    local handle = self.handles[fish_net.uid]
    if handle ~= nil then
        logError("TortoiseCaptainComponent already exist uid = %s", fish_net.uid)
        --容错处理
        handle:OnError()
    end

    local gameTable = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local my_info = gameTable:GetSelfInfo()
    local is_self = my_info.uid == fish_net.uid
    if is_self then
        -- 关闭自动开炮 （直接在BattleCtrl禁用就行，自动开炮的UI特效可以先不用关闭）
        battleCtrl:SetFishFuncInfo(func_id, fish_net)
    end

    local handle = TortiseCaptainHandle.new()
    self.handles[fish_net.uid] = handle
    handle:Init(fish_net, victim, tmpFishBehaviour, self.turretParentTrans[tmpLocalChairID], is_self, function()
        self.handles[fish_net.uid] = nil
        if is_self then
            battleCtrl:SetFishFuncInfo(func_id, nil)
        end
    end)

end

--是否穿透网
function M:IsProcessFuncID(func_id)
    if true then
        return false
    end
    if func_id ~= const.all_func_id.penetration and func_id ~= const.all_func_id.match_penetration then
        return false
    end

    return true
end

function M:IsProcessFishID(fish_id)
    if true then
        return false
    end
    --不是乌龟队长
    if fish_id ~= 29 and fish_id ~= 89 then
        return false
    end

    return true
end



return M