local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

--instane:演员

function M:ctor(go)
    self.go = go
    self.ele = CommonHelper.GetUIElemBinder(go)
    self.select = false
    self:InitEvent()
end

function M:InitEvent()
    UITools.AddSelfClickHandle(self,self.go,self.OnClickSelect,idx) 
end

function M:OnClickSelect()
    self.select = not self.select
    self.ele.select:SetActive(self.select)
end

function M:SetXY(x,y,id)
    self.x = x
    self.y = y
    self.id = id
end

function M:SetColor(color)

    self.ele.grid.color = color
end

function M:SetCountTxt(count)
    self.ele.gridNum.text = count
end

function M:SetAnPos(pos)
    self.ele.gridRtf.anchoredPosition = pos 
end

function M:GetPos()
    return self.go.transform.position
end

return M