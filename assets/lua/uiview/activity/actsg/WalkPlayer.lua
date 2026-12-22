local TimerTable = require "Common/TimerTable"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local MoveTime = 1
--行为类型
local ActionType = {
    Idle = 1,
    Move = 2,
    Jump = 3,
    Wait = 4,
}

local MoveDir = {
    Forward = 1,
    Back = 2,
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                    = go
    self.uiResLoaderCmptCache  = uiResLoaderCmptCache
    self.prefabLoader          = PrefabLoader.new()
    self.parent                = parent
    self.role_id               = nil
    self.elemsBinder           = CommonHelper.GetUIElemBinder(go)
    self.skeleton_forward      = nil
    self.skeleton_back         = nil
    self.timerTable            = nil
    self.cur_state             = ActionType.Idle
    self.grid_idx              = nil
    self.is_moveing            = false
    self.camera_fouce_callback = nil
    self.cur_move_idx          = 0
    self.ready_move_path       = {}
    self.is_active             = false
    self.ins_go_forward        = nil
    self.ins_go_back           = nil
    self.cur_move_dir          = MoveDir.Forward
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    LateUpdateBeat:Add(self.OnLateUpdate, self)
end

function M:OnLateUpdate()
    if self.is_moveing then
        if self.camera_fouce_callback then
            self.camera_fouce_callback(self.parent,self:GetPos())
        end
    end
end


function M:BindFocusCallBack(binder,call_back)
    self.camera_fouce_callback = call_back
end

function M:SetActive(flag)
    local elemsBinder = self.elemsBinder
    self.is_active = flag
    local aim_alpha = flag and 1 or 0
    FunctionUtil.SetCanvasGroupAlpha(elemsBinder.canvas, aim_alpha)
end

function M:SetParent(parent)
    self.go.transform.parent = parent
end

function M:SetPos(pos)
    self.go.transform.position = pos
end

function M:GetPos()
    local pos = self.go.transform.position
    return pos
end

function M:GetLocalPos()
    local pos = self.go.transform.localPosition
    return pos
end

function M:SetGridIdx(grid_idx)
    self.grid_idx = grid_idx
end

function M:GetGridIdx()
    return self.grid_idx
end

function M:GetIsActive()
    return self.is_active
end

function M:SetMovePath(move_paths)
    self.ready_move_path = move_paths
    self.cur_move_idx = 0
end

function M:MoveNext()
    self.cur_move_idx = self.cur_move_idx + 1
    local item = self.ready_move_path[self.cur_move_idx]
    if item then
       self.is_moveing = true
       self:SetActionState(ActionType.Move)
       local cur_pos = self.go.transform.localPosition
       if cur_pos.x > item.pos.x then
           self.cur_move_dir = MoveDir.Back
           self:RefreshMoveDirDisplay()
       else
            self.cur_move_dir = MoveDir.Forward
           self:RefreshMoveDirDisplay()
       end

       self.go.transform:DOLocalMove(item.pos,MoveTime):OnComplete(function ()
           self.is_moveing = false
           self:SetActionState(ActionType.Idle)
           self:SetGridIdx(item.grid_idx)
           Event.Brocast(InternalEvt.on_sg_player_arrive,item,self.cur_move_idx == #self.ready_move_path)
       end):SetEase(csharp.Ease.Linear)
    end
end

function M:SetActionState(state)
    -- 设置状态
    self.cur_state = state
    if self.cur_state == ActionType.Idle then
        self.skeleton_forward.AnimationState:SetAnimation(0,"animation",true)
        self.skeleton_back.AnimationState:SetAnimation(0,"animation",true)
    elseif  self.cur_state == ActionType.Move then
        self.skeleton_forward.AnimationState:SetAnimation(0,"RUN",true)
        self.skeleton_back.AnimationState:SetAnimation(0,"RUN",true)
    end
end

function M:RefreshMoveDirDisplay()

    local alpha_forward = 1
    local alpha_back = 1
    if self.cur_move_dir == MoveDir.Back then
        alpha_forward = 0
        alpha_back = 1
    elseif self.cur_move_dir == MoveDir.Forward then
        alpha_forward = 1
        alpha_back = 0
    end
    self.skeleton_back.color = Color.New(1,1,1,alpha_back)
    self.skeleton_forward.color = Color.New(1,1,1,alpha_forward)
end

function M:GetCurActionState()

    return self.cur_state
end

function M:SetRole(role_id)
    self.role_id = role_id
    if self.ins_go_back ~= nil then
        FunctionUtil.destroy(self.ins_go_back)
        self.ins_go_back = nil
    end
    if self.ins_go_forward ~= nil then
        FunctionUtil.destroy(self.ins_go_forward)
        self.ins_go_forward = nil
    end
    
    local q1 = "q_"..role_id.."_forward"
    local q2 =  "q_"..role_id.."_back"

    self.ins_go_back = self:GenSpineGo(q2)
    self.ins_go_forward = self:GenSpineGo(q1)
    local ele1 = CommonHelper.GetUIElemBinder(self.ins_go_forward)
    local ele2 = CommonHelper.GetUIElemBinder(self.ins_go_back)
    self.skeleton_forward = ele1.skeleton
    self.skeleton_back = ele2.skeleton
    self:RefreshMoveDirDisplay()
    self:SetActionState(self.cur_state)
end


function M:GenSpineGo(q_spine)

    local role_prfab = self.prefabLoader:Load(EResType.Spine, q_spine)
    if role_prfab then
        local parent = self.elemsBinder.container.transform
        local go = FunctionUtil.newObject(role_prfab, parent)
        go.transform.localScale = cache_vec3:Set(0.11,0.11,0.11)
        go.transform.localPosition = cache_vec3:Set(-45,0,0)
        go:SetActive(true)
        return go
    end
end

function M:GetRoleId()
    return self.role_id
end

function M:GetIsMoveing()
    return self.is_moveing
end

function M:Destroy()

    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    LateUpdateBeat:Remove(self.OnLateUpdate, self)
end

function M:UpdateLanguage()
    
end

return M