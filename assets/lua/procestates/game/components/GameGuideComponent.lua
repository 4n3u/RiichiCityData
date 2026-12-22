--[[
    回看
]]
local M = class()
local csharp = csharp
local GameModules = GameModules
local CommonHelper = CommonHelper

local cache_vec3 = Vector3.New(0, 0, 0)

function M:Init(gameGuide)
    self.lockCamera = gameGuide:GetLockCamera()
    self.gameTable = gameGuide:GetGameTable()
    self.componentOwner = gameGuide
    self.gameGuide = gameGuide
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
end

function M:OnInitEvent()
    


end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
   

end




return M