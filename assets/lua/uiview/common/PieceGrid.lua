local M = class()

--棋子格子

function M:ctor(go,x,y)
    self.go = go
    self.x = x
    self.y = y
    self.is_ocp = false --是否被占据
    self.belond = 0  --所属
    self.position = self.go.transform.localPosition
    self.call_func = nil
    self.binder = nil
    self:Init()
end

function M:BindPiecesEvent(call_func,binder)
    self.call_func = call_func
    self.binder = binder
end

function M:Init()
    UITools.AddSelfClickHandle(self,self.go,self.OnClickPieceGrid)
end

function M:OnClickPieceGrid()
    if self.call_func then
        self.call_func(self.binder,self)
    end
end


function M:GetBelond()
    return self.belond
end

function M:SetIsOcp(flag)
    self.is_ocp = flag
end

function M:GetIsOcp()
    return self.is_ocp
end

function M:GetX()
    return self.x
end

function M:GetY()
    return self.y
end

function M:GetPosition()
    return self.position 
end

function M:Fall(belond)
    self.belond = belond
    self.is_ocp = true
end

function M:Reset()
    self.is_ocp = false
    self.belond = 0
end

function M:Destroy()

end

return M