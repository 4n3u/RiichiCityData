--将手牌中的其它花色牌改为筒牌
local SkillItem  = require "UIView/MiniGame/SkillMahjong/Skills/SkillItem"
local M          = class(SkillItem)

function M:ReadyTrigger()
    local selectCards = self.skillMahjongModel:GetSelectCards()
    for k,card in pairs(selectCards or {}) do
        local flag = card:GetFlag()
        local change_to_same_red = self:CheckChangeSameRedCard(flag) --这张牌会导致多一张红5t
        if GameHelper.GetCardType(flag) == 1 or GameHelper.GetCardType(flag) == 4 or change_to_same_red then --不等于筒子
            card:SetDisable(true)
        else
            local change_flag = self:GetTongFlag(flag)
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

function M:GetTongFlag(flag)
    local num = 0x0F & flag
    return num
end

function M:CheckChangeSameRedCard(flag)
     --红5s变成 5w的情况？，红5t变成，5t的情况？
     if flag == 0x125 or flag == 0x115 then
        local count = self:GetFlagNumIncRed(0x105)
        return count > 0 
    else
        return false  
    end
end


return M


