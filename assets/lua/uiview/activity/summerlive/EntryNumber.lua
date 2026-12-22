local M = class()

function M:ctor()
    self.val = 0
    self.ran = math.random(1,2)
end

function M:GetValue()
    return self.val ^ (1 / self.ran) 
end

function M:SetValue(v)
    self.val = v
    self.ran = math.random(1,2)
    self.val = self.val ^ self.ran
end

function M:Offset(v)
    self:SetValue(self:GetValue() + v)
end

return M