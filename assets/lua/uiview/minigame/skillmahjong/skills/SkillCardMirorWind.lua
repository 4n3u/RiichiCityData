--将手牌中风牌换为相反风向的牌，例使用后东风变为南风
local SkillItem  = require "UIView/MiniGame/SkillMahjong/Skills/SkillItem"
local M          = class(SkillItem)

function M:ReadyTrigger()
    local selectCards = self.skillMahjongModel:GetSelectCards()
    for k,card in pairs(selectCards or {}) do
        local flag = card:GetFlag()
        if self:IsWind(flag) then --风牌
            local miror_flag = self:GetMirorWin(flag)
            local realFlag = miror_flag & 0xFF
            local count = self:GetFlagNum(realFlag)
            if count >= 4 then
                card:SetDisable(true)
            else
                card:SetDisable(false)
            end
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

function M:IsWind(flag)
    if flag == 49 or flag == 65 or flag == 81 or flag == 97 then
        return true
    end
    return false
end

function M:GetMirorWin(flag)
    
    if flag == 49 then
        return 81
    end

    if flag == 65 then
        return 97
    end
    if flag == 81 then
        return 49
    end
    if flag == 97 then
        return 65
    end
end


return M


