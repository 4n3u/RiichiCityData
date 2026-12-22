--增加2换牌数量
local SkillItem = require "UIView/MiniGame/SkillMahjong/Skills/SkillItem"
local M         = class(SkillItem)
function M:Trigger()
    local net_id = self:GetNetId()
    Event.Brocast(InternalEvt.on_skillmahjong_item_trigger,net_id,0)
end

return M


