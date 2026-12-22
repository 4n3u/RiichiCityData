
local TimerTable = require "Common/TimerTable"
local AvatarBase = require "UIView/Avatar/AvatarBase"
local M          = class(AvatarBase)
local NoramlIdx  = 0
local HpIdx      = 1


function M:Init()
    self.super.Init(self)
    self.elemsBinder     = CommonHelper.GetUIElemBinder(self.go)
    self.skeleton        = self.elemsBinder.skeleton
    self.normalTrack     = self.skeleton.AnimationState:SetAnimation(NoramlIdx,"50%",true)
    self.hpTrack         = self.skeleton.AnimationState:SetAnimation(HpIdx,"0-100",false)
    self.hpTrack.TimeScale = 0
end

function M:ReSizeGameTable()
    if self.elemsBinder.skeletonGo then
        self.elemsBinder.skeletonGo.transform.localScale = Vector3.New(0.8,0.8,0.8)
    end
end

function M:RefreshDisplayByTaiWanEnd(offset)

    local anim_name,present = self:GetTaiwanAnimationAndPresent(offset)
    self:RefreshDisplay(anim_name,present)
end

function M:RefreshDisplayByTaiWanData(enter_room_data,game_start_data)

    local init_point = 0
    for _, player in ipairs(enter_room_data.players) do
        if player.user.user_id == self.user_id then
            init_point = player.init_points
            break
        end
    end

    local cur_hand_point = 0
    for k,v in pairs(game_start_data.user_info_list or {}) do
        if v.user_id == self.user_id then
            cur_hand_point = v.hand_points
            break
        end
    end
    local present = self:GetTaiwanAnimationAndPresent(cur_hand_point - init_point)
    self:RefreshDisplay(present)
end

function M:RefreshDisplayByGameStartData(game_start_data)
    local cur_hand_point = 0
    for k,v in pairs(game_start_data.user_info_list or {}) do
        if v.user_id == self.user_id then
            cur_hand_point = v.hand_points
            break
        end
    end

    local init_points = self.init_points
    local present = self:GetHpPresent(init_points,cur_hand_point)
    -- 30428
    self:RefreshDisplay(present)
end

function M:RefreshDisplayByGameEndData(room_end_data)
    
    local cur_hand_point = 0
    for k,v in pairs(room_end_data.user_data or {}) do
        if v.user_id == self.user_id then
            cur_hand_point = v.point_num
            break
        end
    end

    local init_points = self.init_points
    local present = self:GetHpPresent(init_points,cur_hand_point)
    self:RefreshDisplay(present)
end

function M:RefreshDisplay(present)

    if present > 0 and present < 0.1 then
        present = 0.1
    end
    local scale = 10 ^ 1
    local present2 = math.floor(present * scale) / scale
    if present > 0 then
        present2 = math.max(present2,0)
    end

    local time = math.max(1.65 * present2,0)
    if present2 >= 1 then
        time = 1.65
    end

    local switch_anim = true
    local track = self.skeleton.AnimationState:GetCurrent(0)
    local name = FunctionUtil.GetSpineAnimationName(track.Animation)
    if name == "Normal" then
        switch_anim = false
    end  
    --是否切换动画
    if switch_anim then
        self.skeleton.AnimationState:SetAnimation(NoramlIdx,"Normal",true)
    end
    --调整Hp高度
    self.hpTrack.TimeScale = 0
    self.hpTrack.AnimationStart = time
end

--获取血量的高度
function M:GetHpPresent(init_points,cur_hand_point)
    
    local present = 0
    if init_points > 0 then
        if init_points * 0.5 <= cur_hand_point and cur_hand_point < init_points then

            local full = init_points - init_points * 0.5
            local offset = cur_hand_point - init_points * 0.5
            present = (offset / full) * 0.5
        end

        if cur_hand_point >= init_points then
            local full = init_points * 1.4 - init_points
            local offset = cur_hand_point - init_points
            present = 0.5 * (offset / full) + 0.5
        end
    else
        if cur_hand_point < 0 then
            present = 0
        end
        if cur_hand_point == 0 then
            present = 0.5
        end

        if cur_hand_point > 0 then
            present = 1
        end
    end
    return present
end


--台麻
function M:GetTaiwanAnimationAndPresent(offset)

    local present = 0
    if offset > 0 then
        present = 0
    end

    if offset == 0 then
        present = 0.5
    end

    if offset > 0 then
        present = 1
    end
    return present
end

function M:Destroy()
    self.super.Destroy(self)
end

return M