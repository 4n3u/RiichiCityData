--飘字
local PayEffect = require "UIView/MiniGame/Sushi/PayEffect"
local M = class()

function M:ctor(go,parent)
    self.go                   = go
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.container            = self.elemsBinder.container
    self.tempGo               = self.elemsBinder.payNode
    self.free_list            = {}
    self.income               = 0 --收益
    self:Init()
    self:InitEvent()
end

function M:Init()
end

function M:InitEvent()
    
end

function M:Append(pos,count)
    local elemsBinder = self.elemsBinder
    local effect = self:GetOrCreatePayNode()
    count = math.floor(count)
    effect:Play(pos,count)
    self.income = self.income + count
    elemsBinder.currecnyNum.text = self.income
end

function M:GetInCome()
    return self.income
end

function M:JoinFree(playEffect)
    table.insert(self.free_list,playEffect)
end

function M:GetOrCreatePayNode()
    local effect = self.free_list[1]
    if effect == nil then
        local go = FunctionUtil.newObject(self.tempGo,self.container)
        effect = PayEffect.new(go,self)
        return effect
    else
        table.remove(self.free_list,1)
    end
    return effect
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()    
    UpdateBeat:Remove(self.OnUpdate, self)
end

return M
