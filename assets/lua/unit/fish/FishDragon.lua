--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 
    Comment: 龙， 不游动，只是站桩
]]
local FishBase = require "Unit/Fish/FishBase"
local TimerTable = require "Common/TimerTable"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(FishBase)

function M:Init(cfgID, srvData)
    local success = self.super.Init(self, cfgID, srvData)
    if success then
        self.fishTrans.position = cache_vec3:Set(0, -1, 11)
        local show_3d_cfg_item = self:GetFishShowConfig()
        if not self.is_3d_path and show_3d_cfg_item ~= nil and show_3d_cfg_item.rot ~= nil then
            self.fishTrans.localEulerAngles = Vector3(show_3d_cfg_item.rot, 0, 0)
        else
            self.fishTrans.localEulerAngles = Vector3.zero
        end
    end
    return success
end

function M:InitComponents()
    self.pathCmpt = self:AddComponent(EFishCmptType.Path)
    self.animCmpt = self:AddComponent(EFishCmptType.Anim)
    self.standAnimCmpt = self:AddComponent(EFishCmptType.StandAnim)
    --self.paopaoCmpt = self:AddComponent(EFishCmptType.Paopao)
    self.pathCmpt:Enable(false)
    self.standAnimCmpt:StartPlayAnim()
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