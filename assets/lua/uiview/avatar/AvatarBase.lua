local M = class()

function M:ctor(go,id)
    self.id           = id
    self.go           = go
    self.init_points  = 0
    self.user_id      = nil
    self.origin_pos   = nil
    self.origin_scale = nil
    self:Init()
end

function M:Init()

end

function M:ReSizeGameTable()


end

function M:InitPlayer(init_points,user_id)
    self.init_points = init_points
    self.user_id = user_id
    self.origin_pos = self.go.transform.localPosition
    self.origin_scale = self.go.transform.localScale
end

function M:RefreshDisplayByGameStartData(data)

end

function M:RefreshDisplayByGameEndData(data)
    
end


function M:RefreshDisplayByTaiWanEnd(offset)


end

function M:RefreshDisplayByTaiWanData(enter_room_data,game_start_data)


end

function M:RefreshDisplay(present)

end

function M:SetParentRoot(root)
    self.go.transform.parent = root
    self.go.transform.localPosition = self.origin_pos
    self.go.transform.localScale = self.origin_scale
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetId()
    return self.id
end

function M:Destroy()

end

return M