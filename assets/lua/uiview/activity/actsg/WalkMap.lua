local WalkGrid = require "UIView/Activity/ActSg/WalkGrid"
local TimerTable = require "Common/TimerTable"
local M = class()

local OffsetX = 298
local OffsetY = 171
local FocusTime = 0.5

local cache_vec3 = Vector3.New(0, 0, 0)

local LineToOffset = {
    ["r1"] = { x = OffsetX,y = OffsetY,z = 0},
    ["r2"] = { x = OffsetX,y = 0,z = 0},
    ["r3"] = { x = OffsetX,y = -OffsetY,z = 0},

    ["l1"] = { x = -OffsetX,y = OffsetY,z = 0},
    ["l2"] = { x = -OffsetX,y = 0,z = 0},
    ["l3"] = { x = -OffsetX,y = -OffsetY,z = 0},
}

local Name2Name = {
    ["r1"] = "l3",
    ["r2"] = "l2",
    ["r3"] = "l1",
    ["l1"] = "r3",
    ["l2"] = "r2",
    ["l3"] = "r1"
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiCamera             = GameModules.UIMgr:GetCamera()
    self.sgProwlerModel       = GameModules.ModelMgr:GetModel(EModelType.SgProwlerModel)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.theme                = 0
    self.elemsBinder          = CommonHelper.GetUIElemBinder(go)
    self.container            = self.elemsBinder.container
    self.moveArea             = self.elemsBinder.moveArea
    self.mapArea              = self.elemsBinder.mapArea
    self.grids                = {}
    self.gridTemp             = self.elemsBinder.grid
    self.map_bounds           = {min_x = 0,min_y = 0, max_x = 0 ,max_y = 0} --地图极值
    self.start_drag_pos       = nil
    self.start_offset_pos     = nil
    self.map_center_pos       = nil
    self.centerNode           = self.elemsBinder.centerNode
    self.backGround           = self.elemsBinder.bg
    self.mapSize              = nil
    self.bgSize               = Vector2.New(2778,1440)
    self.is_drag              = false
    self.use_gos              = {}
    self.free_gos             = {}
    self.mapId                = 1
    self.run_idx              = 0
    self.timerTable           = TimerTable.new()
    self.back_timer           = nil
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfOnDrag(self, elemsBinder.dragNode, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
end

function M:SetScene(scene)
    local elemsBinder = self.elemsBinder
    local sprite_name = "sg_walk_map_bg1"
    if scene == 2 then
        sprite_name = "sg_walk_map_bg2"
    end
    elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.UIBg, sprite_name)
end

function M:GenGrids(mapId,sgmap_config)

    if self.is_drag then
        return
    end

    for k,grid in pairs(self.grids or {}) do
        grid:Destroy()
    end

    for k,go in pairs(self.use_gos or {}) do
        go:SetActive(false)
        table.insert(self.free_gos,go)
    end
    self.run_idx  = 0
    self.use_gos = {}
    self.map_bounds = {min_x = 0,min_y = 0, max_x = 0 ,max_y = 0} --地图极值
    self.grids = {}
    self.mapId = mapId
    local elemsBinder = self.elemsBinder
    self.container.parent = self.moveArea 
    self.centerNode.parent = self.moveArea
    self.container.localPosition = Vector2.New(0,0,0)
    self.centerNode.localPosition = Vector2.New(0,0,0)

    --创建所有格子
    for idx,cfg in pairs(sgmap_config or {}) do
        local id = cfg.gridID
        local go = self:GetGridGo(idx)
        local grid = WalkGrid.new(go,self,self.uiResLoaderCmptCache)
        grid:SetActive(true)
        grid:SetConfig(cfg)
        grid:SetIdx(id)
        grid:SetDisplay(cfg)
        self.grids[id] = grid
    end

    -- --设置位置
    local first_cfg = nil
    local set_pos = false
    for k,cfg in pairs(sgmap_config or {}) do
        local id = cfg.gridID
        local grid = self.grids[id]
        if id == 1 then
            local pos = cache_vec3:Set(-200,-200,0)
            grid:SetLocalPos(pos)
            self:InitMapBounds(pos)
            grid:SetSpawnState(true)
            set_pos = true
        end

        if first_cfg == nil then
            first_cfg = cfg
        end
        --各个部分连线
        self:LinkOtherGrid(grid,cfg)
    end

    --如果起点没设置(用第一个点设置)
    if not set_pos then
        if first_cfg then
            local id = first_cfg.gridID
            local grid = self.grids[id]
            local pos = cache_vec3:Set(-200,-200,0)
            grid:SetLocalPos(pos)
            self:InitMapBounds(pos)
            grid:SetSpawnState(true)
        end
    end

    --设置坐标
    self:AutoGridPos(sgmap_config)

    --计算地图中心坐标
    local center_x = (self.map_bounds.min_x + self.map_bounds.max_x) / 2
    local center_y = (self.map_bounds.min_y + self.map_bounds.max_y) / 2
    self.centerNode.localPosition = Vector2.New(center_x,center_y)
    self.mapSize = Vector2.New( math.abs(self.map_bounds.min_x) + math.abs(self.map_bounds.max_x) + 300 , 300 + math.abs(self.map_bounds.min_y) + math.abs(self.map_bounds.max_y) )
    --把地图放到这个节点里
    self.container.parent = self.centerNode
end

function M:PlayAppearAim(pos)
    for k,grid in pairs(self.grids or {}) do
        grid:TryPlayAim(pos)
    end
end

function M:AutoGridPos(configs)
    self.run_idx = self.run_idx + 1
    if self.run_idx >= 30 then
        return
    end

    if #configs <= 0 then
        return
    end
    local not_set_list = {}
    for k,cfg in pairs(configs or {}) do
        local id = cfg.gridID
        local grid = self.grids[id]
        local link_node = {"r1","r2","r3","l1","l2","l3"}
        for k,name in pairs(link_node) do
            local node = cfg[name]
            if node ~= "" and node ~= 0 then
                local link_idx = tonumber(node)
                local link_grid = self.grids[link_idx]
                if link_grid then
                    local set_pos = false
                    local spawn_state = link_grid:GetSpawnState()
                    if not spawn_state then
                        --位置已经确定了
                        local make_sure = grid:GetSpawnState()
                        if make_sure then 
                            set_pos = true
                            local origin_pos = grid:GetLocalPos()
                            local offset = LineToOffset[name]
                            local to_pos = cache_vec3:Set(origin_pos.x + offset.x,origin_pos.y + offset.y,0)
                            link_grid:SetLocalPos(to_pos)
                            self:RefreshMapBounds(to_pos)
                            link_grid:SetSpawnState(true)
                        end
                    else
                        set_pos = true
                    end
                    --如果当前的格子位置还没确定
                    local cur_state = grid:GetSpawnState()
                    if not cur_state then
                        local make_sure = link_grid:GetSpawnState()
                        if make_sure then
                            set_pos = true
                            local origin_pos = link_grid:GetLocalPos()
                            local to_name = Name2Name[name]
                            local offset = LineToOffset[to_name]
                            local to_pos = cache_vec3:Set(origin_pos.x + offset.x,origin_pos.y + offset.y,0)
                            grid:SetLocalPos(to_pos)
                            self:RefreshMapBounds(to_pos)
                            grid:SetSpawnState(true)   
                        end
                    else
                        set_pos = true
                    end
                    if not set_pos then
                        table.insert(not_set_list,cfg)
                    end
                end
            end
        end
    end
    self:AutoGridPos(not_set_list)
end


function M:LinkOtherGrid(grid,cfg)
    local link_node = {"r1","r2","r3","l1","l2","l3"}
    for k,name in pairs(link_node) do
        local node = cfg[name]
        if node ~= "" and node ~= 0 then
            local link_idx = tonumber(node)
            local link_grid = self.grids[link_idx]
            if link_grid then
                grid:AddLinkState(name,link_idx)
                local state = grid:GetLinkState(name)
                local same = link_grid:CheckLinkSame(state)
                if not same then
                    local is_display = link_grid:GetIsDisplay()
                    if is_display then
                        grid:SetLineEnAble(name,true)
                    end
                    local is_trigger = link_grid:GetIsTrigger()
                    local ready_trigger = link_grid:GetReadyTrigger()
                    if is_trigger and ready_trigger == nil then
                        --链接的格子要是被触发的，且自身的格子也需要被触发的，才能连接白色
                        local self_trigger = grid:GetIsTrigger()
                        local self_ready_trigger = grid:GetReadyTrigger()
                        if self_trigger and self_ready_trigger == nil then
                            grid:SetLinkLine(name,true)
                        else
                            grid:SetLinkLine(name,false)
                        end
                    else
                        grid:SetLinkLine(name,false)
                    end
                else
                    local is_trigger = link_grid:GetIsTrigger()
                    local ready_trigger = link_grid:GetReadyTrigger()
                    if is_trigger and ready_trigger == nil then
                        local self_trigger = grid:GetIsTrigger()
                        local self_ready_trigger = grid:GetReadyTrigger()
                        if self_trigger and self_ready_trigger == nil then
                            grid:SetLinkLine(name,true)
                        else
                            grid:SetLinkLine(name,false)
                        end
                    else
                        grid:SetLinkLine(name,false)
                    end
                end
            end
        end
    end
end

function M:RefreshDisplay(disaply_datas)

    for idx,cfg in pairs(disaply_datas or {}) do
        local id = cfg.gridID
        local grid = self.grids[id]
        if grid then
            grid:SetDisplay(cfg)
            grid:CleanLinkState()
        end
    end
    --刷新连接线
    for k,cfg in pairs(disaply_datas or {}) do
        local id = cfg.gridID
        local grid = self.grids[id]
        if grid then
            self:LinkOtherGrid(grid,cfg)
        end
    end
end

function M:InitMapBounds(pos)
    
    self.map_bounds.min_x = pos.x
    self.map_bounds.min_y = pos.y
    self.map_bounds.max_x = pos.x
    self.map_bounds.max_y = pos.y
end

function M:RefreshMapBounds(pos)
    local min_x = self.map_bounds.min_x
    local min_y = self.map_bounds.min_y
    local max_x = self.map_bounds.max_x
    local max_y = self.map_bounds.max_y

    if min_x > pos.x then
        min_x = pos.x
    end
    if min_y > pos.y then
        min_y = pos.y
    end
    if pos.x > max_x then
        max_x = pos.x
    end

    if pos.y > max_y then
        max_y = pos.y
    end
    self.map_bounds.min_x = min_x
    self.map_bounds.min_y = min_y
    self.map_bounds.max_x = max_x
    self.map_bounds.max_y = max_y
end


function M:GetMovePos(position)

    local elemsBinder = self.elemsBinder
    local mapSize = self.mapSize
    local moveSize  = self.moveArea.rect.size
    local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.moveArea,position)

    local minBounds = Vector2.New(
        - math.abs((mapSize.x / 2) - (moveSize.x / 2)),
        - math.abs((mapSize.y / 2) - (moveSize.y / 2))
    )

    local maxBounds = Vector2.New(
        math.abs((mapSize.x / 2) - (moveSize.x / 2)),
        math.abs((mapSize.y / 2) - (moveSize.y / 2))
    )

   local clampedPosition = Vector2.New(
        Mathf.Clamp(localPos.x, minBounds.x, maxBounds.x),
        Mathf.Clamp(localPos.y, minBounds.y, maxBounds.y)
   )
    return clampedPosition
end


function M:CalcBgPos(pos)
    local bgSize = self.bgSize
    local mapSize = self.mapSize
    local scale_x = 1 - bgSize.x / mapSize.x 
    local scale_y = 1 - bgSize.y / mapSize.y 
    local min_scale = math.min(scale_x,scale_y)
    local new_pos = Vector3.New(pos.x,pos.y,pos.z)
    new_pos.x = new_pos.x * min_scale
    new_pos.y = new_pos.y * min_scale
    local cal_pos = self:GetBgMovePosLocal(pos + new_pos)
    return cal_pos
end

function M:GetBgMovePosLocal(pos)

    local elemsBinder = self.elemsBinder
    local bgSize = self.bgSize
    local moveSize  = self.mapArea.rect.size
    local localPos = pos
    
    local minBounds = Vector2.New(
        - math.abs((bgSize.x / 2) - (moveSize.x / 2)),
        - math.abs((bgSize.y / 2) - (moveSize.y / 2))
    )

    local maxBounds = Vector2.New(
        math.abs((bgSize.x / 2) - (moveSize.x / 2)),
        math.abs((bgSize.y / 2) - (moveSize.y / 2))
    )

   local clampedPosition = Vector2.New(
        Mathf.Clamp(localPos.x, minBounds.x, maxBounds.x),
        Mathf.Clamp(localPos.y, minBounds.y, maxBounds.y)
   )
    return clampedPosition

end

function M:GetBgMovePos(position)

    local elemsBinder = self.elemsBinder
    local bgSize = self.bgSize
    local moveSize  = self.mapArea.rect.size
    local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.mapArea,position)
    
    local minBounds = Vector2.New(
        - math.abs((bgSize.x / 2) - (moveSize.x / 2)),
        - math.abs((bgSize.y / 2) - (moveSize.y / 2))
    )

    local maxBounds = Vector2.New(
        math.abs((bgSize.x / 2) - (moveSize.x / 2)),
        math.abs((bgSize.y / 2) - (moveSize.y / 2))
    )

   local clampedPosition = Vector2.New(
        Mathf.Clamp(localPos.x, minBounds.x, maxBounds.x),
        Mathf.Clamp(localPos.y, minBounds.y, maxBounds.y)
   )
    return clampedPosition
end


function M:GetGridGo(idx)

    local go = self.free_gos[1]
    if go == nil then
        go = FunctionUtil.newObject(self.gridTemp,self.container)
    else
        table.remove(self.free_gos,1)
    end
    table.insert(self.use_gos,go)
    return go 
end

function M:GetMapId()
    return self.mapId
end

function M:OnBeginDrag(eventData)
    local screen_pos = eventData.position
    screen_pos.z = 0
    self.start_drag_pos = screen_pos
    local origin_pos = self.uiCamera:WorldToScreenPoint(self.centerNode.transform.position)
    self.start_offset_pos = origin_pos - self.start_drag_pos
    self.is_drag = true
end

function M:OnDrag(eventData)

    if self.mapSize == nil then
        return
    end
    local screen_pos = eventData.position
    screen_pos.z = 0
    local new_pos = self:GetMovePos(screen_pos + self.start_offset_pos)
    local bg_pos = self:GetBgMovePos(screen_pos + self.start_offset_pos)
    local new_bg_pos = self:CalcBgPos(new_pos)
    self.centerNode.localPosition = new_pos
    self.backGround.localPosition = new_bg_pos
end

function M:OnEndDrag(eventData)
    --do something
    self.start_offset_pos = Vector2.New(0,0)
    self.is_drag = false
end

function M:GetContainer()

    return self.container
end

function M:GetRoot()
    return self.go.transform
end

function M:GetGridByIdx(idx)
    if idx == nil then
        return
    end
    local grid = self.grids[idx]
    return grid
end

function M:RemoveGridEndWith(end_idx)
    --从这里开始移除前面的格子

end

--拼接节点
function M:AppendGrids(grids)

    
end

--聚焦这个格子
function M:FocusByIdx(idx,back_idx,anim)
    local grid = self:GetGridByIdx(idx)
    if grid == nil then
        return
    end
    local pos = grid:GetPos()
    self:FocusByPos(pos,anim)
    self:StopBackTimer()
    if back_idx then
        self.back_timer = self.timerTable:Append(function ()
            local back_grid = self:GetGridByIdx(back_idx)
            if back_grid == nil then
                return
            end
            local back_pos = back_grid:GetPos()
            self:FocusByPos(back_pos,anim)
        end,2,1)
    end
end

function M:FocusByPos(pos,anim)
    if pos == nil then
        return
    end
    if self.is_drag then
        return
    end
    local time = anim and FocusTime or 0
    local origin_pos = self.centerNode.transform.position
    local offset = origin_pos - pos
    local screen_pos = self.uiCamera:WorldToScreenPoint(offset)
    screen_pos.z = 0
    local lcpos = self:GetMovePos(screen_pos)
    -- local bgpos = self:GetBgMovePos(screen_pos)
    local new_bgpos = self:CalcBgPos(lcpos)
    self.centerNode:DOLocalMove(lcpos,time):SetEase(csharp.Ease.InSine)
    self.backGround:DOLocalMove(new_bgpos,time):SetEase(csharp.Ease.InSine)
end

function M:Destroy()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopBackTimer()
end

function M:StopBackTimer()
    if self.back_timer then
        self.back_timer:Stop()
        self.back_timer = nil
    end
end

function M:UpdateLanguage()

end

return M