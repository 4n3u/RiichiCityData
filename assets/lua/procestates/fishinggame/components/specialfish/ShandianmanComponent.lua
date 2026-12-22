 local M = class()
 local ShandianmanHandle = require "ProceStates/FishingGame/Components/SpecialFish/Shandianman/ShandianmanHandle"

function M:Init()
    self.handles = {}
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.ON_FUNC_FISH_DIE, self.OnFuncFishDie)
    Event.AddSelfListener(self, InternalEvt.ON_FUNC_ID_FISH_NET, self.OnFuncIDFishNet)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
    for _, handle in pairs(self.handles) do
        handle:Release()
    end
    self.handles = nil
end

function M:IsProcessFuncID(func_id)
    if func_id ~= const.all_func_id.fish_bomb and func_id ~= const.all_func_id.match_fish_bomb then
        return false
    end

    return true
end

function M:IsProcessFishID(fish_id)
    --不是闪电鳗
    if fish_id ~= 28 then
        return false
    end

    return true
end

function M:OnFuncFishDie(fish_net, victim, tmpFishBehaviour)
    local func_id = victim.func_id
    local fish_id = victim.id
    if not self:IsProcessFuncID(func_id) then
        return
    end
    --不是闪电鳗
    if not self:IsProcessFishID(fish_id) then
        return
    end

    local handle = self.handles[fish_net.uid]
    if handle ~= nil then
        logError("shandianman already exist uid = %s", fish_net.uid)
        --容错处理
        handle:Release()
    end

    local gameTable = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local my_info = gameTable:GetSelfInfo()
    local is_self = my_info.uid == fish_net.uid

    local handle = ShandianmanHandle.new()
    self.handles[fish_net.uid] = handle
    handle:Init(fish_net, victim, tmpFishBehaviour, is_self, function()
        self.handles[fish_net.uid] = nil
    end)

end

function M:OnFuncIDFishNet(fish_net)
    local func_id = fish_net.func_id
    if not self:IsProcessFuncID(func_id) then
        return
    end

    local handle = self.handles[fish_net.uid]
    if handle == nil then
        logError("Shandianm handle is nil uid = %s", fish_net.uid)
        return
    end

    handle:OnFuncIDFishNet(fish_net)
end

return M