local PrefabLoader = require "Modules/Resource/PrefabLoader"
local TimerTable = require "Common/TimerTable"
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

--行为
local ActionType = {
    Idle = 1,
    Move = 2,
    Jump = 3,
    Wait = 4,
}

--方向
local DirInfo = {
    [1]  = 1,
    [2]  = 1,
    [3]  = 1,
    [4]  = 1,
    [5]  = 1,
    [6]  = -1,
    [7]  = -1,
    [8]  = -1,
    [9]  = -1,
    [10] = -1,
    [11] = -1,
    [12] = -1,
    [13] = -1,
    [14] = -1,
    [15] = 1,
    [16] = 1,
    [17] = 1,
    [18] = 1,
}

--instane:地图各种道具
function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.moGameModel = GameModules.ModelMgr:GetModel(EModelType.MOGameModel)
    self.origin_parent = go.transform.parent
    self.parent = parent
    self.skeleton = nil
    self.elemsBinder = nil
    self.rold_id = 0
    self.collect_count = 0
    self.cur_state = ActionType.Idle
    self.idx = 0
    self.cur_dir = 0
    self.prefabLoader = nil
    self.spine_go = nil
    self.timerTable = nil
    self:Init(go)
end

function M:SetRoleId(role_id)
    self.role_id = role_id
    --修改形象
    if self.spine_go then
        FunctionUtil.destroy(self.spine_go)
        self.skeleton = nil
    end
    local cfg = self.moGameModel:GetRoleCfgByRoleId(role_id)
    if cfg then
        local role_prfab = self.prefabLoader:Load(EResType.Spine, cfg.spine)
        self.spine_go = FunctionUtil.newObject(role_prfab, self.elemsBinder.roleNode.transform)
        self.skeleton = self.spine_go:GetComponent("Spine.Unity.SkeletonGraphic")
    end
    self.elemsBinder.qiehuan_FX:SetActive(false)
    self.elemsBinder.qiehuan_FX:SetActive(true)
end

function M:GetRoleId()
    return self.role_id
end

function M:SetIdx(idx)
    self.idx = idx
end

function M:GetIdx()
    return self.idx
end

function M:Init(go)
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.prefabLoader = PrefabLoader.new()
    self.timerTable = TimerTable.new()
end

function M:SetPlayerInfo(role_id,collect_count)
    self.role_id = role_id
    self.collect_count = collect_count
end

function M:GetCollectionCount()
    return self.collect_count
end

function M:GetPlayerRoleId()
    return self.role_id
end

function M:Move(path,time,ids,trigger_callback)
    local path_num = #path
    self.go.transform:DOPath(path,time, csharp.PathType.Linear, csharp.PathMode.Ignore):OnWaypointChange(function (idx)
        if idx == 0 then
           self:SetActionState(ActionType.Move)
        else
            if idx > path_num - 1 then
                self:SetActionState(ActionType.Idle)
            end
            trigger_callback(idx,ids[idx])
            self:SetDir(ids[idx])
        end
    end)
end

function M:SetDir(idx)
    local idx_dir = DirInfo[idx]
    if self.cur_dir == idx_dir then
        return
    end
    self.cur_dir = idx_dir
    local elemsBinder = self.elemsBinder
    elemsBinder.roleNode.transform.localScale = cache_vec3:Set(self.cur_dir,1,1) 
end

function M:SetActionState(action)
    if self.skeleton == nil then
        return
    end
    local action_name = ""
    if action == ActionType.Jump then
        action_name = "TIAO"
        self.skeleton.AnimationState:SetAnimation(0,action_name, false)
    elseif action == ActionType.Idle then
        action_name = "animation"
        self.skeleton.AnimationState:SetAnimation(0,action_name, true)
    elseif action == ActionType.Move then
        action_name = "RUN"
        self.skeleton.AnimationState:SetAnimation(0,action_name, true)
    end
    self.cur_state = action
end

function M:GetCurActionState()
    return self.cur_state
end

function M:ShowReward(data)
    local elemsBinder = self.elemsBinder
    if elemsBinder.getNode == nil then
        return
    end
    local award = data[1]
    if award then 
        elemsBinder.getNode:SetActive(false)
        elemsBinder.getNode:SetActive(true)
        local item_cfg = Configuration.item_config[award.itemId]
        if item_cfg then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.num.text = string.format("X%s",award.count)
        end
    end

    self.timerTable:Append(function ()
        elemsBinder.getNode:SetActive(false)
        self:SetActionState(ActionType.Idle)
    end,0.5,1)
    self:SetActionState(ActionType.Jump)
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_goods", SoundType.UIBg)
end

function M:GetPos()
    local pos = self.go.transform.position
    return pos
end

function M:SetPos(pos)
    self.go.transform.position = pos
end

function M:SetParent(root)
    self.go.transform.parent = root
end

function M:ReSetParent()
    self.go:SetActive(false)
    self.go.transform.parent = self.origin_parent
    self.go.transform.localScale = cache_vec3:Set(1,1,1)
    self.cur_state = ActionType.Wait
    local elemsBinder = self.elemsBinder
    if elemsBinder.shiqu_FX then
        elemsBinder.shiqu_FX:SetActive(false)
    end
end

function M:PlayAppear(wait_aim)
    if wait_aim then
        self.timerTable:Append(function ()
            self.go:SetActive(true)
            self.cur_state = ActionType.Idle
        end,0.5,1)
    else
        self.go:SetActive(true)
        self.cur_state = ActionType.Idle
    end
end

function M:ShowGetMemoryEff()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    if elemsBinder.shiqu_FX == nil then
        return
    end
    elemsBinder.shiqu_FX:SetActive(false)
    elemsBinder.shiqu_FX:SetActive(true)
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_memory", SoundType.UIBg)
end

function M:Destroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

return M