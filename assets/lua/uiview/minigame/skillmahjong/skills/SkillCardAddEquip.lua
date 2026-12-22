--永久增加一个阈限藏品道具栏位(上限为8)
local SkillItem = require "UIView/MiniGame/SkillMahjong/Skills/SkillItem"
local M         = class(SkillItem)

function M:Trigger()
    local net_id = self:GetNetId()
    Event.Brocast(InternalEvt.on_skillmahjong_item_trigger,net_id,0)
end

return M


