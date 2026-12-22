--ins LinePath
local M  = class()

function M:ctor(go,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.point_list           = {}
    self.temp_go              = nil
    self.container            = nil
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.temp_go = elemsBinder.circle
    self.container = elemsBinder.container
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Clear()
    for k,go in pairs(self.point_list or {}) do
        go:SetActive(false)
    end
end

function M:GetOrCreatePoint(idx)
    local point_go = self.point_list[idx]
    if point_go == nil then
        point_go = FunctionUtil.newObject(self.temp_go,self.container)
        table.insert(self.point_list,point_go)
    end
    point_go:SetActive(true)
    return point_go
end

function M:SetPathLine(points)
    for k,go in pairs(self.point_list or {}) do
        go:SetActive(false)
    end

    if points == nil or #points <= 1 then
        return
    end

    local point_count = 0
    for i = 1,#points do
        local cur_point = points[i]
        local next_point = points[i + 1]
        if next_point then
            local dir = (next_point - cur_point).normalized
            local dis = Vector3.Distance(cur_point,next_point) 
            local create_count = dis >= 1.0 and 4 or 3
            for k = 1,create_count do
                point_count = point_count + 1
                local go = self:GetOrCreatePoint(point_count)
                local new_pos = cur_point + dir * ((dis /create_count ) * k)
                go.transform.position = new_pos
            end
        end
        point_count = point_count + 1
        local go = self:GetOrCreatePoint(point_count)
        go.transform.position = cur_point
    end
end

function M:Destroy() 

end

return M
