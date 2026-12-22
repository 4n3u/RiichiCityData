--将手牌中的其它花色牌改为万牌
local SkillItem  = require "UIView/MiniGame/SkillMahjong/Skills/SkillItem"
local M          = class(SkillItem)

function M:ReadyTrigger()
    local selectCards = self.skillMahjongModel:GetSelectCards()
    for k,card in pairs(selectCards or {}) do
        local flag = card:GetFlag()
        local change_to_same_red = self:CheckChangeSameRedCard(flag) --这张牌会导致多一张红5w
        if GameHelper.GetCardType(flag) == 3 or GameHelper.GetCardType(flag) == 4  or change_to_same_red then --不等于万子
            card:SetDisable(true)
        else
            local change_flag = self:GetWanFlag(flag)
            local count = self:GetFlagNum(change_flag)
            if count >= 4 then
                card:SetDisable(true)
            else
                card:SetDisable(false)
            end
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

function M:GetWanFlag(flag)    
    local num = 0x0F & flag
    return num + 32
end


function M:CheckChangeSameRedCard(flag)
    --红5筒变成 5w的情况？，红5t变成，5w的情况？
    if flag == 0x105 or flag == 0x115 then
        local count = self:GetFlagNumIncRed(0x125)
        return count > 0 
    else
        return false  
    end
end


return M


