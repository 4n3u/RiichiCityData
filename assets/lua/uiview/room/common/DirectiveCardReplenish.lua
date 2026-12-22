local DirectiveCardBase = require "UIView/Room/Common/DirectiveCardBase"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(DirectiveCardBase)
local DOTween = csharp.DOTween
local Ease = csharp.Ease

function M:Init()
    self.super.Init(self)
    self.start_fly = false
    self.cur_pos = self.go.transform.position
    FixedUpdateBeat:Add(self.OnUpdate, self)
end


function M:OnUpdate()
    if self.start_fly then
        local now_pos = self.go.transform.position
        local move_dir = (self.cur_pos - now_pos).normalized
        local targetAngle = Mathf.Atan2(move_dir.y, move_dir.x) * Mathf.Rad2Deg + 90;
        self.go.transform.rotation = Quaternion.Slerp(self.go.transform.rotation,Quaternion.Euler (0, 0,targetAngle),10 * Time.deltaTime)
        self.cur_pos = now_pos
    end
end

--飞牌动作
function M:DoFlyCardCurve(middle_pos,aim_pos,aim_scale,aim_time,call_back)
    self.start_fly = true
    local seq = DOTween.Sequence()
    seq:SetAutoKill(true)
    local points = {[1] = middle_pos,[2] = aim_pos}
    local act1 = self.go.transform:DOPath(points,aim_time, csharp.PathType.CatmullRom, csharp.PathMode.Ignore):SetEase(Ease.OutCubic)
    local act2 = self.go.transform:DOScale(aim_scale,aim_time):SetEase(Ease.OutCubic)
    seq:Append(act1)
    seq:Join(act2)
    seq:OnComplete(function ()
        if call_back then
            call_back()
        end
        self.start_fly = false
    end)
end

function M:Destroy()
    self.super.Destroy(self)
    self.start_fly = false
    FixedUpdateBeat:Remove(self.OnUpdate, self)
end

return M
