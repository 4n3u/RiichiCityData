--ins PlayerCmp
local M = class()

local ActionType = {
    Idle = 0,
    Move = 1
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.state                = ActionType.Idle
    self.ocpId                = 0
    self.is_pause             = false
    self.seeRange             = nil
    self.tiles_list           = nil
    self.skeletonAnimation    = nil
    self.is_busy              = false
    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.seeRange = elemsBinder.seeRange
    self.skeletonAnimation = elemsBinder.poster
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
end

function M:SetTileList(list)
    self.tiles_list = list
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetOcpId(id)
    self.ocpId = id
end

function M:GetOcpId()
    return self.ocpId
end

function M:IsCanWalk()
    return self.state == ActionType.Idle
end

function M:SetWorldPos(pos)
    self.transform.position = pos
end

function M:SetLocalPos(pos)
    self.transform.localPosition = pos
end

function M:SetParent(parent)
    self.transform.parent = parent
end

function M:GetWorldPos()
    return self.transform.position
end

function M:GetLocalPos()
    return self.transform.localPosition
end

function M:Pause()
    self.is_pause = true
end

function M:Keep()
    self.is_pause = false
end


function M:Move(path,time,ids,trigger_callback)
    local path_num = #path
    self.go.transform:DOPath(path,time, csharp.PathType.Linear, csharp.PathMode.Ignore):OnWaypointChange(function (idx)
        if idx == 0 then

        else
            trigger_callback(idx,ids[idx],idx >= path_num)
        end
    end)
end

function M:SetActionState(state)
    self.state = state
    if state == ActionType.Idle then
        self.skeletonAnimation.AnimationState:SetAnimation(0,"IDE",true)
    end
    if state == ActionType.Move then
        self.skeletonAnimation.AnimationState:SetAnimation(0,"RUN",true)
    end
end

function M:SetDir(dir)
    local elemsBinder = self.elemsBinder
    elemsBinder.rootGo.transform.localScale = Vector3.New(dir,1,1)
end

function M:GetActionState()
    return self.state
end

--设置表情
function M:SetFace(face_name)
    self.skeletonAnimation.Skeleton:SetSkin(face_name)
    self.skeletonAnimation.Skeleton:SetSlotsToSetupPose()
end

function M:SetBusy(is_busy)
    self.is_busy = is_busy
end

function M:GetBusy()
    return self.is_busy
end

function M:GetCanJumpTiles()
    --从自身触发开始遍历
    local can_jump_tiles = {}
    --3个格子直接这么写
    --id 2 tile 减少计算
    local level_1_ids = {}
    local level_2_ids = {}
    local level_3_ids = {}
    local start_links = self.tiles_list[self.ocpId]:GetNeighborsId()
    for k,id1 in pairs(start_links or {}) do
        if  id1 ~= self.ocpId  and level_1_ids[id1] == nil then
            can_jump_tiles[id1] = id1
            level_1_ids[id1] = id1
            local links = self.tiles_list[id1]:GetNeighborsId()
            for k,id2 in pairs(links or {}) do
                if id2 ~= self.ocpId and level_2_ids[id2] == nil then
                    can_jump_tiles[id2] = id2
                    level_2_ids[id2] = id2
                    local link2 = self.tiles_list[id2]:GetNeighborsId()
                    for k,id3 in pairs(link2 or {}) do
                        if  id3 ~= self.ocpId and level_3_ids[id3] == nil  then
                            can_jump_tiles[id3] = id3
                            level_3_ids[id2] = id3
                        end
                    end
                end
            end
        end
    end
    return can_jump_tiles
end

function M:Destroy() 

end

return M
