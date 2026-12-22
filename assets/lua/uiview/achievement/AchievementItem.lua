
local M          = class()
local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0,0)

local star_scale = {
    [1] = {x = 0.98,   y = 0.98,   z = 0.98},
    [2] = {x = 1.43,y = 1.43,z = 1.43},
    [3] = {x = 1.93, y = 1.93, z = 1.93},
}

function M:ctor(go,id,level,plan_idx,is_edit,parent)
    self.go              = go
    self.id              = id
    self.parent          = parent
    self.ele             = CommonHelper.GetUIElemBinder(go)
    self.origin          = self:GetWorldPos()
    self.in_canvas       = false
    self.is_edit         = is_edit
    self.rtf             = self.ele.rtf
    self.is_overlops     = false --是否跟其他有重叠
    self.polygon2d       = self.ele.polygon2d
    self.level           = level
    self.grid_x          = 0
    self.grid_y          = 0
    self.plan_idx        = plan_idx
    self.ele.icon.sprite = self.parent:LoadAchievementIcon(self.id)
    self:InitEvent()
end

function M:InitEvent()
    local ele = self.ele
    --删除&确认
    if self.is_edit then
        UITools.AddDrags(ele.go, nil, nil)
        UITools.AddSelfOnDrag(self, ele.go, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
        UITools.AddSelfClickHandle(self, ele.delete, self.OnClickRemove)
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickItemCtrl)
    else
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickAchInfo)
    end
end

function M:GetPlanIdx()
    return self.plan_idx
end

function M:SetGridXY(x,y)
    self.grid_x = x
    self.grid_y = y
end

function M:GetGridX()
    return self.grid_x
end

function M:GetGridY()
    return self.grid_y
end

function M:RefreshSize()
    local scale = star_scale[self.level]
    self.go.transform.localScale = cache_vec3:Set(scale.x,scale.y,scale.z)
end

function M:GetSize()
    if self.level == 1 then
        return {x = 154,y = 154}
    elseif self.level == 2 then
        return { x = 220,y = 220}
    else
        return { x = 280,y = 280}
    end
end

function M:GetPoints()
    local points = self.ele.polygon2d.points
    return points   
end

function M:ToWorldPos(local_pos)
    local world_pos = self.go.transform:TransformPoint(local_pos)
    return world_pos
end

function M:SetOverlapsDisplay(is_overlaps)
    self.is_overlops = is_overlaps
    if is_overlaps then
        self.ele.notMask:SetActive(true)
    else
        self.ele.notMask:SetActive(false)
    end
end

function M:SetInCanvasDisplay(is_in)
    if is_in then
        self.ele.notMask:SetActive(false)
    else
        self.ele.notMask:SetActive(true)
    end
end

function M:SetDragDisable(dis)
    if dis then
        self.ele.notMask:SetActive(true)
    else
        self.ele.notMask:SetActive(false)
    end
end

function M:CheckOverlaps(world_pos)
    local is_overlaps = self.polygon2d:OverlapPoint(world_pos)
    return is_overlaps
end

function M:GetIsOverlapsOther()
    return self.is_overlops
end

function M:CleanOverlapsState()
    self.is_overlops = false
end

function M:SetHolderEdit(is_edit)
    self.ele.delete:SetActive(is_edit)
end

function M:SetInCanvas(in_canvas)
    self.in_canvas = in_canvas
end

function M:GetIsEdit()
    return self.is_edit
end

function M:GetInCanvas()
    return self.in_canvas
end

function M:GetId()
    return self.id
end

function M:GetWorldPos()
    return self.go.transform.position
end

function M:GetAnchorPos()
    return self.ele.rtf.anchoredPosition
end

function M:GetRtf()
    return self.rtf
end

function M:GetLevel()
    return self.level
end

function M:SetWorldPos(pos)
    self.go.transform.position = pos
end

function M:SetLocalPos(x,y)
    local pos = cache_vec2:Set(x,y)
    self.rtf.anchoredPosition = pos
end

function M:GetConfig()
    local pos = self:GetAnchorPos()
    local cfg = {}
    cfg.achieveId = self.id
    cfg.xAxis = pos.x
    cfg.yAxis = pos.y
    cfg.level = self.level
    return cfg
end

function M:GetCheckPointList(level)
    local check_list = {}
    local origin_x = self.gridx
    local origin_y = self.gridy
    local offsets = {}
    if level == 1 then
        offsets = {   
            { x = -2, y = { begany = -2, endy = 2 }},
            { x = -1, y = { begany = -3, endy = 3 }},
            { x = 0, y = { begany = -4, endy = 4 }},
            { x = 1, y = { begany = 3, endy = 3 }},
            { x = 2, y = { begany = 2, endy = 2 }},
        }

    elseif level == 2 then

        offsets = {   
            { x = -3, y = { begany = -3, endy = 3 }},
            { x = -2, y = { begany = -4, endy = 4 }},
            { x = -1, y = { begany = -5, endy = 5 }},
            { x = 0, y = { begany = -6, endy = 6 }},
            { x = 1, y = { begany = -5, endy = 5 }},
            { x = 2, y = { begany = -4, endy = 4 }},
            { x = 3, y = { begany = -3, endy = 3 }},
        }

    elseif level == 3 then

        offsets = {   
            { x = -4, y = { begany = -4, endy = 4 }},
            { x = -3, y = { begany = -5, endy = 5 }},
            { x = -2, y = { begany = -6, endy = 6 }},
            { x = -1, y = { begany = -7, endy = 7 }},
            { x = 0, y = { begany = -8, endy = 8 }},
            { x = 1, y = { begany = -7, endy = 7 }},
            { x = 2, y = { begany = -6, endy = 6 }},
            { x = 3, y = { begany = -5, endy = 5 }},
            { x = 4, y = { begany = -4, endy = 4 }},
        }
    end

    for idx,v in pairs(offsets) do
        for oy = v.y.begany ,v.y.endy do
            local item = {x = origin_x + v.x ,y = origin_y + oy }
            table.insert(check_list,item)
        end
    end
    return check_list
end

function M:OnClickItemCtrl()
    if self:GetInCanvas() then
        self.parent:SetCtrlItem(self)
        local count = self.parent:GetCanvasContainerChildCount()
        self.go.transform:SetSiblingIndex(count - 1)
    end
end

function M:OnClickAchInfo()
    if self.parent.OnClickAchInfo then
        --构造
        local data = {
            achieveId = self.id,
            finishAt = 0,
            status = EnumDefine.TaskStatus.Received,
            award = {}
        }
        self.parent:OnClickAchInfo(data)
    end
end

function M:OnClickRemove()
    if self:GetInCanvas() then
        self:SetInCanvas(false)
        self.go.transform.localScale = cache_vec3:Set(1,1,1)
        self.go.transform.parent = self.parent:GetHolderContainer(self.plan_idx)
        --回到holder
        self.parent:AddToHolder(self)
        self.parent:SetIsChange(true)
        self.parent:RemoveFromCanvas(self)
        self:SetOverlapsDisplay(false)
        self:SetHolderEdit(true)
    else
        --移除
        self.parent:RemoveFromHolder(self)
        self:DestroySelf()
    end
end

function M:OnDrag()
    local w_pos = self:GetWorldPos()
    if self:GetInCanvas() then
        self.parent:FollowAimItem(w_pos)
        self.parent:CheckIsOverlab()
        local is_over = self.parent:CheckIsOverlabWithMe(self)  
        if is_over then
            self:SetDragDisable(true)
        else
            local is_in = self.parent:CheckInCanvas(self)
            self:SetInCanvasDisplay(is_in)
        end
    else
       self.parent:CheckIsOverlab()
       local is_over = self.parent:CheckIsOverlabWithMe(self)
       if is_over then
          self:SetDragDisable(true)
       else
            local is_in = self.parent:CheckInCanvas(self)
            if not is_over then
                self:SetInCanvasDisplay(is_in)
            end
       end
    end
end

function M:OnBeginDrag()
    self.parent:SetRectState(self.plan_idx,false)
    self:SetHolderEdit(false)
    local scale = star_scale[self.level]
    self.go.transform.localScale = cache_vec3:Set(scale.x,scale.y,scale.z)
    if self:GetInCanvas() then
        self.parent:SetCtrlItem(self)
        local count = self.parent:GetCanvasContainerChildCount()
        self.go.transform:SetSiblingIndex(count - 1)
    end
end

function M:OnEndDrag()
    local pos = self:GetAnchorPos()
    local is_enter = self.parent:TryEnterCanvas(pos,self)
    if not is_enter then
        if self:GetInCanvas() == true then
            self.go.transform.localScale = cache_vec3:Set(1,1,1)
            self.go.transform.parent = self.parent:GetHolderContainer(self.plan_idx)
            self.go:SetActive(false)
            self.go:SetActive(true)
            self:SetInCanvas(false)
            self.parent:CleanCtrlItem()
            self.parent:RemoveFromCanvas(self)
            self.parent:AddToHolder(self)
            self:SetOverlapsDisplay(false)
        else
            self.go.transform.localScale = cache_vec3:Set(1,1,1)
            self.go:SetActive(false)
            self.go:SetActive(true)
        end
        self:SetInCanvasDisplay(true)
        self:SetHolderEdit(true)
    else
        if self:GetInCanvas() == false then
            self:SetInCanvas(true)
            self.go.transform.parent = self.parent:GetCanvasContainer()
            self.parent:SetCtrlItem(self)
            self:SetHolderEdit(false)
        end
        self.parent:SetCtrlItem(self)
        self.parent:SetIsChange(true)
        --吸附效果
        if self.parent:GetIsAdsorption() then
            local world_pos = self.parent:GetNearGrid(self)
            self.parent:DelayCheckIsOverlab(0.1)
            self:SetWorldPos(world_pos)
        end
    end
    self.parent:SetRectState(self.plan_idx,true) 
end

function M:MoveToHolder()
    
    self.go.transform.localScale = cache_vec3:Set(1,1,1)
    self.go.transform.parent = self.parent:GetHolderContainer(self.plan_idx)
    --回到holder
    self:SetInCanvas(false)
    self.parent:AddToHolder(self,true)
    self.parent:SetIsChange(true)
    self:SetHolderEdit(true)
    self:SetOverlapsDisplay(false)
end

function M:DestroySelf()
    csharp.GameObject.Destroy(self.go)
end

return M