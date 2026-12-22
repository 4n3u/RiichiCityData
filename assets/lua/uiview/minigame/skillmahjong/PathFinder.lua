--ins PathFinder 
local AstarNode  = require "UIView/MiniGame/SkillMahjong/AstarNode"
local M          = class()

function M:ctor()
    self.tiles       = nil
    self.coordToTile = {}
    self.idToTile    = {}
end

function M:InitTiles(tiles)
    self.tiles = tiles
    for k,v in pairs(self.tiles or {}) do
        local coord = v:GetCoord()
        if self.coordToTile[coord] == nil then
            self.coordToTile[coord] = v
        end
        local id = v:GetId()
        if self.idToTile[id] == nil then
            self.idToTile[id] = v
        end
    end
end

function M:GetTileCoordById(id)
    local tile = self.idToTile[id]
    if tile then
        return tile:GetCoord()
    end
    return nil
end

function M:GetTileById(id)
    local tile = self.idToTile[id]
    return tile
end

function M:GetWolrdPosListByIds(ids)
    local list = {}
    for _,id in ipairs(ids or {}) do
        local tile = self.idToTile[id]
        if tile then
            local pos = tile:GetWorldPos()
            table.insert(list,pos)
        end
    end
    return list
end


function M:FindPath(start_coord,end_coord)

    --检查边界
    if(self.coordToTile[start_coord] == nil or self.coordToTile[end_coord] == nil) then
        log("overflow")
        return 
    end  
    local open_list = {}
    local close_coord_list = {}
    local startNode = AstarNode.new(start_coord)
    startNode.gCost = 0
    startNode.hCost = start_coord:DistanceTo(end_coord)
    startNode:UpdateFCost()
    table.insert(open_list,startNode)
  
    while (#open_list > 0) do

        local curNode = open_list[1]
        for i = 2, #open_list,1 do
            if open_list[i].fCost < curNode.fCost or (open_list[i].fCost == curNode.fCost and open_list[i].hCost < curNode.hCost) then
               curNode = open_list[i]
            end
        end

        for pos,v in ipairs(open_list or{}) do
            if v == curNode then
                table.remove(open_list,pos)
                break
            end
        end

        close_coord_list[curNode.coord] = curNode

        if curNode.coord == end_coord then
            return self:RetracePath(startNode,curNode)
        end

        --遍历当前节点6个邻居
        local curTile = self.coordToTile[curNode.coord]
        local neighbor_ids = curTile:GetNeighborsId()
        local neighbors_coords = {}

        for _,id in pairs(neighbor_ids or {}) do
            local item = self.idToTile[id]
            local coord = item:GetCoord()
            table.insert(neighbors_coords,coord)
        end

        for _,cor in pairs(neighbors_coords or {}) do
            if self.coordToTile[cor] == nil or self.coordToTile[cor].is_walk_able == false or close_coord_list[cor] ~= nil or self.coordToTile[cor].is_player_visible == false then
                 --do someting
            else
                local newGCost = curNode.gCost + 1
                local neighborNode = nil
                for k,node in pairs(open_list or {}) do
                    if node.coord == cor then
                       neighborNode = node
                       break 
                    end
                end

                if neighborNode == nil then
                    neighborNode = AstarNode.new(cor)
                    neighborNode.gCost = newGCost
                    neighborNode.hCost = cor:DistanceTo(end_coord)
                    neighborNode.parent = curNode
                    neighborNode:UpdateFCost()
                    table.insert(open_list,neighborNode)
                elseif (newGCost < neighborNode.gCost) then
                    neighborNode.gCost = newGCost
                    neighborNode.parent = curNode
                    neighborNode:UpdateFCost()
                end
            end
        end 
    end
    log("无路可走")
    return nil
end

function M:RetracePath(startNode,endNode)
    local path_list = {}
    local curNode = endNode

    while (curNode ~= startNode) do
        table.insert(path_list,curNode.coord)
        curNode = curNode.parent
    end
    table.insert(path_list,startNode.coord)
    --翻转数组
    local filp_path_id = {}

    for i = #path_list ,1,-1 do
        local cor = path_list[i]
        local tile = self.coordToTile[cor]
        if tile then
            table.insert(filp_path_id,tile:GetId())
        end
    end

    local world_pos_list = self:GetWolrdPosListByIds(filp_path_id)
    return filp_path_id,world_pos_list
end

function M:Destroy()
    
    
end

return M
