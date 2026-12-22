--血流麻将 收益
local M = class()

local ColorGold  = Color.New(255 / 255,221 / 255,103 / 255,1)
local ColorRed   = Color.New(255 / 255,65 / 255,99 / 255,1)
local ColorWhite = Color.New(1,1,1,1)
function M:ctor(go,parent)
    self.go          = go
    self.parent      = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.stage_type  = 0
    self:Init()
end

function M:Init()
    
end

function M:SetStageType(stage_type)
    self.stage_type = stage_type
end


function M:SetCurrency(num)
    local elemsBinder = self.elemsBinder
    if self.stage_type == 0 then
        num = math.floor(num / 10)
    else
        num = math.floor(num)
    end

    if num > 0 then
        elemsBinder.num.text = string.format("+%s",num)
        elemsBinder.num.color = ColorGold
    elseif num == 0 then
        elemsBinder.num.text = string.format("+%s",num)
        elemsBinder.num.color = ColorWhite
    else
        elemsBinder.num.text = num
        elemsBinder.num.color = ColorRed
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()


end

return M