--[[
    回看table 处理一些回看才有的操作
]]
local GameTable = require("ProceStates.Game.Unit.GameTable")
local M = class(GameTable)
function M:ctor(elemsBinder, sceneElemsBinder)
    self.is_replay = true
end
--[[
    服务器下发一张摸牌
    玩家
    牌
]]
function M:Draw(chair_id, flag, is_gang_incard)
    --从岭上摸牌
    local card = self.super.Draw(self, chair_id, flag, is_gang_incard)
    card:OnDrawCard()
    if chair_id == self.look_chair_id then
        card:ChangeToNormalTex()
    else
        card:ChangeToSmallTex()
    end
end

return M