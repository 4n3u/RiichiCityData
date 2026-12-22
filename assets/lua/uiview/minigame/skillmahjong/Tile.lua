--ins Tile
local Coord      = require "UIView/MiniGame/SkillMahjong/Coord"
local M          = class()
local ColorRed   = Color.New(1,0,0,1)
local ColorWhite = Color.New(1,1,1,1)

local EventStatus = {
    Todo 	    = 0, -- 未进行
    Doing 	    = 1, -- 进行中
    Finish    	= 2, -- 已完成
}


function M:ctor(parent)
    self.parent               = parent
    self.coord                = nil
    self.is_walk_able         = false
    self.cfg                  = nil
    self.id                   = 0
    self.tile_type            = nil
    self.event_list_data      = nil
    self.is_camera_visible    = true
    self.cloud_go             = nil
    self.make_sure_cover      = false
    self.can_jump             = false
    self.is_player_visible    = false --玩家是否可见
    self.cover_order          = 0
    self.vr_pos               = nil
    self.catch_cloud_ins      = nil
    self.is_ready_select      = false
    self.cache_obj_ins        = nil
    self.cloud_sort_order     = 0
    self.sorting_order        = 0
    self.mesh_text_order      = 0
end

function M:Reset()
    self.coord                = nil
    self.is_walk_able         = false 
    self.cfg                  = nil
    self.id                   = 0
    self.tile_type            = nil
    self.event_list_data      = nil
    self.is_camera_visible    = true
    self.is_player_visible    = false
    self.make_sure_cover      = false
    self.can_jump             = false
    self.cover_order          = 0
    self.sorting_order        = 0
    self.vr_pos               = nil
    self.catch_cloud_ins      = nil
    self.is_ready_select      = false
    self.cache_obj_ins        = nil
    self.mesh_text_order      = 0
end

function M:GetCanJump()
    return self.can_jump
end

function M:SetCanJump(flag)
    self.can_jump = flag
    if self.cache_obj_ins then
        self.cache_obj_ins:SetCanJump(flag)
    end
end


function M:GetCameraIsVisiable()
    return self.is_camera_visible
end

function M:SetCameraIsVisiable(flag)
    self.is_camera_visible = flag
   
end

function M:GetPlayerIsVisiable()
    return self.is_player_visible
end

function M:SetPlayerIsVisiable(flag)
    self.is_player_visible = flag
end

function M:Init()


end

function M:InitEvent()

end

function M:InitCfg(cfg)
    self.cfg = cfg
    self.id  = cfg.id
    local wpos = Vector3.New(cfg.wpos.x,cfg.wpos.y,cfg.wpos.z)
    self.coord = Coord.new(cfg.id,cfg.coord.x,cfg.coord.y,wpos)
    self.vr_pos = wpos
    self.is_walk_able = cfg.node_type == 0 or cfg.node_type == 2
end

function M:GetNeighborsId()

    local list = {}

    if self.cfg.l1 ~= 0 then
        table.insert(list,self.cfg.l1)
    end

    if self.cfg.l2 ~= 0 then
        table.insert(list,self.cfg.l2)
    end
    
    if self.cfg.l3 ~= 0 then
        table.insert(list,self.cfg.l3)
    end

    if self.cfg.l4 ~= 0 then
        table.insert(list,self.cfg.l4)
    end

    if self.cfg.l5 ~= 0 then
        table.insert(list,self.cfg.l5)
    end

    if self.cfg.l6 ~= 0 then
        table.insert(list,self.cfg.l6)
    end
    return list
end

function M:GetOneEventId()
    local one_data = self.event_list_data[1]
    if one_data then
        return one_data.eventId
    end
    return nil
end

function M:GetCoord()
    return self.coord
end

function M:GetId()
    return self.id
end

function M:GetCfg()
    return self.cfg
end

function M:GetWalkAble()
    return self.is_walk_able
end

function M:GetWorldPos()
    return self.vr_pos
end

function M:GetVrPos()
    return self.vr_pos
end

function M:GetTileType()
    return self.tile_type 
end

function M:SetSortingOrder(idx)
    self.cloud_sort_order = idx
    self.sorting_order = idx
end

function M:SetMeshTxtSortingOrder(idx)
    self.mesh_text_order = idx
end

function M:SetCoverSortingOrder(idx)

    self.cover_order = idx
end

function M:SetEventListData(event_list_data)
    self.event_list_data = event_list_data
    if self.cache_obj_ins then
        self.cache_obj_ins:RefreshTileEventShow(self)
    end
end

function M:GetEventListData()
    return self.event_list_data
end

function M:GetIsAllDoneEvent()
    local all_done = true
    for k,v in pairs(self.event_list_data or {}) do
        if v.status == EventStatus.Todo or v.status == EventStatus.Doing then
            all_done = false
            break
        end
    end
    return all_done
end

function M:UpdateEventStatus(id,status)
    for k,v in pairs(self.event_list_data or {}) do
        if v.eventId == id then
           v.status = status
           break
        end
    end
    if self.cache_obj_ins then
        self.cache_obj_ins:RefreshTileEventShow(self)
    end
end

function M:CheckNeedCatchCloud()
    return self.catch_cloud_ins == nil
end

function M:CheckNeedFreeClound()
    return self.catch_cloud_ins ~= nil
end

--补获云
function M:DoCatchCloud(cloud_go)
    self.catch_cloud_ins = cloud_go
end

--释放云
function M:DoFreeCloud()
    local ins = self.catch_cloud_ins
    self.catch_cloud_ins = nil
    return ins
end

function M:GetCloudSortOrder()
    return self.cloud_sort_order
end

function M:SetReadySelect(flag)
    self.is_ready_select = flag
    if self.cache_obj_ins then
        self.cache_obj_ins:SetReadySelect(flag)
    end
end

function M:GetIsReadySelect()
    return self.is_ready_select
end

function M:CheckNeedFreeObject()
    return self.cache_obj_ins ~= nil
end

function M:CheckNeedCatchObject()
    return self.cache_obj_ins == nil
end

function M:DoCatchObjectGo(obj_go)
    self.cache_obj_ins = obj_go
end

function M:DoFreeObjectGo()
    local ins = self.cache_obj_ins
    self.cache_obj_ins = nil
    return ins
end


function M:Destroy() 

end

return M
