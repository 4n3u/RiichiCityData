--将手牌中的数牌数字+1
local SkillItem  = require "UIView/MiniGame/SkillMahjong/Skills/SkillItem"
local M          = class(SkillItem)

function M:ReadyTrigger()
    local selectCards = self.skillMahjongModel:GetSelectCards()
    for k,card in pairs(selectCards or {}) do
        local flag = card:GetFlag()
        local realFlag = flag & 0xFF
        local count = self:GetFlagNum(realFlag + 1) 
        local card_type = GameHelper.GetCardType(flag) 
        if (card_type  == 1 or card_type == 2 or card_type == 3) and self:IsLast(realFlag) == false and  count <= 3 then --数字牌
            card:SetDisable(false)
        else
            card:SetDisable(true)
        end
    end
end


function M:ExitTrigger()
    local selectCards = self.skillMahjongModel:GetSelectCards()
    for k,card in pairs(selectCards or {}) do
        card:SetDisable(false)
        card:ReBindClickEvent()
    end
end

function M:Trigger(cardId)
    local net_id = self:GetNetId()
    Event.Brocast(InternalEvt.on_skillmahjong_item_trigger,net_id,cardId)
end

function M:IsLast(flag)
    --不是9万9筒9索
    local last = false
    if flag == 41 or flag == 25 or flag == 9 then
        last = true
    end
    return last
end

return M


