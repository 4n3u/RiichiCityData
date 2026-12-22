--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 
    Comment: 麒麟， 不游动，只是站桩
]]
local FishBase = require "Unit/Fish/FishBase"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(FishBase)

function M:Init(cfgID, srvData)
    local success = self.super.Init(self, cfgID, srvData)
    if success then
        self.fishTrans.position = cache_vec3:Set(0, -0.9, 14)
        self.fishTrans.localEulerAngles = Vector3.zero
    end
    return success
end

function M:InitComponents()
    self.pathCmpt = self:AddComponent(EFishCmptType.Path)
    self.animCmpt = self:AddComponent(EFishCmptType.Anim)
    self.standAnimCmpt = self:AddComponent(EFishCmptType.StandAnim)
    --self.paopaoCmpt = self:AddComponent(EFishCmptType.Paopao)
    self.pathCmpt:Enable(false)
    self.standAnimCmpt:PlayShowByInterval(10)
end

function M:InitFrozen(srvData)

end

function M:Release()
    self.super.Release(self)
end

function M:Destroy()
    self.super.Destroy(self)
end

function M:StopMove(flag)
end

return M