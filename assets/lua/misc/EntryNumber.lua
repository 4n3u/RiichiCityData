---@class EntryNumber
local M = class()

function M:ctor()
    self:SetValue(0);
end

function M:GetValue()
    return self.tempVal ~ self.key;
end

function M:SetValue(v)
    self.key = math.random(1,10000)
    self.tempVal = v ~ self.key;
end

function M:AddValue(add)
    local val = self:GetValue();
    val = val + add;
    self:SetValue(val);
end

return M