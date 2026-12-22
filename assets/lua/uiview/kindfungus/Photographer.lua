local Grid       = require "UIView/KindFungus/Grid"
local VrGrid     = require "UIView/KindFungus/VrGrid"
local M          = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local color_a    = Color.New(0,0,0,0.05)
local color_b    = Color.New(1,1,1,0.05)
local DOTween    = csharp.DOTween

--instane:摄影师

function M:ctor(go,parent)
    self.go          = go
    self.parent      = parent
    self.grids       = {} --生成网格
    self.vrgrids     = {}
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.is_gen_grid = false
    self:GenVrGrid()
end

--抖动
function M:Shake(count,time)
    count = count or 10
    local go = self.go
    if go == nil then
        return
    end
    go.transform:DOShakePosition(time,40,count,0)
end

--运镜
function M:ShotTo(cfgs)

    if cfgs and #cfgs <= 0 then
        return
    end
    local steps = {}
    local focals = {}

    --路径
    for k,cfg in pairs(cfgs or {}) do
        local idx = 1
        if cfg.path and #cfg.path > 0 then
            local cur_cfg ={ points = {},type = cfg.type,time = cfg.time}
            for _,id  in pairs(cfg.path or {}) do
                if id == 0 then
                    local pos = cache_vec3:Set(0,0,0)
                    cur_cfg.points[idx] = pos
                    idx = idx + 1
                else
                    local grid = self.vrgrids[id]
                    if grid then
                        local pos = grid:GetWorldPos()
                        cur_cfg.points[idx] = pos
                        idx = idx + 1
                    else
                       --CommonHelper.ShowTips("Out Bounce idx %s",id)
                    end
                end
            end
            table.insert(steps,cur_cfg) 
        end
    end

    --焦距
    for k,cfg in pairs(cfgs or {}) do
        if cfg.focal then
            local cur_cfg ={ scale = cfg.focal, time = cfg.time}
            table.insert(focals,cur_cfg)
        end
    end
    local seq = DOTween.Sequence()
    seq:SetAutoKill(true)

    if #steps >= #focals then
        for idx,step in pairs(steps or {}) do
            local act = nil
            if step.type == "curve" then
                if #step.points > 1 then
                    act = self.go.transform:DOPath(step.points,step.time, csharp.PathType.CatmullRom, csharp.PathMode.Ignore)
                else
                    act = self.go.transform:DOPath(step.points,step.time, csharp.PathType.Linear, csharp.PathMode.Ignore)
                end
            else
                act = self.go.transform:DOPath(step.points,step.time, csharp.PathType.Linear, csharp.PathMode.Ignore)
            end
            local jon_act = nil
            local focal = focals[idx]
            if focal then 
                jon_act = self.go.transform:DOScale(focal.scale,focal.time)
            end
            seq:Append(act)
            if jon_act then
                seq:Join(jon_act)
            end
        end
    else
        for idx,focal in pairs(focals or {}) do
            local step = steps[idx]
            local act = nil
            if step then
                if step.type == "curve" then
                    if #step.points > 1 then
                        act = self.go.transform:DOPath(step.points,step.time, csharp.PathType.CatmullRom, csharp.PathMode.Ignore)
                    else
                        log("gogogogog----->>>>>111")
                        act = self.go.transform:DOPath(step.points,step.time, csharp.PathType.Linear, csharp.PathMode.Ignore)
                    end
                else
                    act = self.go.transform:DOPath(step.points,step.time, csharp.PathType.Linear, csharp.PathMode.Ignore)
                end
            end
            local jon_act = self.go.transform:DOScale(focal.scale,focal.time)
            if act then
                seq:Append(act)
                seq:Join(jon_act)
            else
                seq:Append(jon_act)
            end
        end
    end
end

function M:GenGrid()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    local width = 1920 --elemsBinder.gridNode.rect.width
    local height = 1080 --elemsBinder.gridNode.rect.height
    local count_x = 20 
    local count_y = 11 
    local flag = true
    local count = 0

    for x = 1,count_x do
        for y = 1,count_y do
            count = count + 1
            local go = FunctionUtil.newObject(elemsBinder.grid,elemsBinder.gridNode)
            local grid = Grid.new(go,count)
            local color = flag and color_a or color_b
            local start_x = - width / 2
            local start_y = height / 2
            local pos = cache_vec3(start_x + (x - 1) * 100 + 50, start_y - (y - 1) * 100 - 50)
            flag = not flag
            grid:SetXY(x,y)
            grid:SetColor(color)
            grid:SetAnPos(pos)
            grid:SetCountTxt(count)
            self.grids[count] = grid
        end
    end
    self.is_gen_grid = true
end

function M:TryGenGrids()
    local elemsBinder = self.elemsBinder
    if self.is_gen_grid then
        local state = self.elemsBinder.gridNode.gameObject.activeSelf
        elemsBinder.gridNode.gameObject:SetActive(not state)
        elemsBinder.aim:SetActive(not state)
    else
        self:GenGrid()
        elemsBinder.aim:SetActive(true)
        elemsBinder.gridNode.gameObject:SetActive(true)
    end
end

function M:GenVrGrid()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    local width = 1920 --elemsBinder.gridNode.rect.width
    local height = 1080-- elemsBinder.gridNode.rect.height
    local count_x = 20
    local count_y = 11
    local id = 0
    for x = 1,count_x do
        for y = 1,count_y do
            id = id + 1
            local grid = VrGrid.new(id,self)
            local start_x = - width / 2
            local start_y = height / 2
            local pos = cache_vec3(start_x + (x - 1) * 100 + 50, start_y - (y - 1) * 100 - 50 )
            grid:SetXY(x,y)
            grid:SetAnPos(pos)
            self.vrgrids[id] = grid
        end
    end    
end

function M:GetVrGridPos(idx)
    local vrg = self.vrgrids[idx]
    if vrg then
       local wpos = vrg:GetWorldPos()
       return wpos
    else
        return nil
    end
end

function M:ToWorldPos(localpos)
    local elemsBinder = self.elemsBinder
    local pos = elemsBinder.gridNode:TransformPoint(localpos)
    return pos
end

function M:Destroy()
    
end

return M