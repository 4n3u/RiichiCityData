--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 2020/8/18 20:41:27
    Comment: z炸弹河豚
]]

local M = class()
local ZhaDanHeTunHandle = require "ProceStates/FishingGame/Components/SpecialFish/ZhaDanHeTun/ZhaDanHeTunHandle"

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

function M:Update()
    for _, handle in pairs(self.handles) do
        handle:Update()
    end
end

function M:IsProcessFuncID(func_id)
    if true then
        return false
    end
   if func_id ~= const.all_func_id.fish_bomb and func_id ~= const.all_func_id.match_fish_bomb then
       return false
   end

   return true
end

function M:IsProcessFishID(fish_id)
    if true then
        return false
    end
   --不是乌龟队长
   if fish_id ~= 30 and fish_id ~= 90 then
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
   --不是炸弹河豚
   if not self:IsProcessFishID(fish_id) then
       return
   end

   local handle = self.handles[fish_net.uid]
   if handle ~= nil then
       logError("zhadanhetun already exist uid = %s", fish_net.uid)
       --容错处理
       handle:Release()
   end

   local gameTable = GameModules.ModelMgr:GetModel(EModelType.GameTable)
   local my_info = gameTable:GetSelfInfo()
   local is_self = my_info.uid == fish_net.uid

   local handle = ZhaDanHeTunHandle.new()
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
       return
   end

   handle:OnFuncIDFishNet(fish_net)
end

return M