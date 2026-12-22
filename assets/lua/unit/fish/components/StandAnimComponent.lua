--[[
    站桩动画播放组件
]]
local TimerTable = require "Common/TimerTable"
local EFishAnimName = EnumDefine.EFishAnimName
local M = class()


function M:Init(entity)
    self.entity = entity
    local tmpFishGo = self.entity:GetFishGo()
    self.fishBehaviour = self.entity:GetFishBehaviour()
    self.timerTable = TimerTable.new()
    self:InitAnimShow()
end

function M:Release()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:RandomPlayShow()
    local tmpAnimCmpt = self.entity.animCmpt
     --循环播放show动画
     if self.anim_action1_idx == nil then
        self.anim_action1_idx = 1
    end

    local info = self.anim_show_infos[self.anim_action1_idx]
    if info ~= nil then
        local duration = tmpAnimCmpt:Play(info.name)
        self.timerTable:Append(self.RandomPlayShow, duration, 1, self)
    else
        logError("info is nil %s", self.anim_action1_idx)
    end

    self:AddAnimIdx()
end

function M:AddAnimIdx()
    self.anim_action1_idx = self.anim_action1_idx + 1
    if self.anim_action1_idx > #self.anim_show_infos then
        self.anim_action1_idx = 1
    end
end

--[[
    初始化show动画
]]
function M:InitAnimShow()
    local tmpAnimCmpt = self.entity.animCmpt
    local show_idx = 1
    local tmpCondition = true
    self.anim_show_infos = {}
    repeat
        local show_anim_name = "show" .. show_idx
        if tmpAnimCmpt:HasAnim(show_anim_name) then
            tmpCondition = false
            local info = {}
            info.name = show_anim_name
            info.length = self.fishBehaviour:GetAnimTime(show_anim_name)
            self.anim_show_infos[show_idx] = info
        else
            tmpCondition = true
        end
        show_idx = show_idx + 1
        
    until (tmpCondition)
end

local function GetCurrentAnimIndex(anim_show_infos, offsetTime)
    local tmpCondition
    local tmpIndex = 1
    local tmpPathCount = #anim_show_infos
    repeat
        local dt = anim_show_infos[tmpIndex].length

        if offsetTime < dt then
            tmpCondition = true
        else
            offsetTime = offsetTime - dt
            tmpIndex = tmpIndex + 1

            if tmpIndex > tmpPathCount then
                tmpIndex = 1
            end
        end 
    until (tmpCondition)
    
    return tmpIndex, offsetTime
end

--[[
    循环播放show动画
]]
function M:StartPlayAnim()
    local tmpCurrSrvTime = CommonHelper.GetCurrSrvTime()
    local tmpFishSpawnTime = self.entity:GetFishSpawnTime()

    local idx, offsetTime = GetCurrentAnimIndex(self.anim_show_infos, tmpCurrSrvTime - tmpFishSpawnTime)
    self.anim_action1_idx = idx
    local info = self.anim_show_infos[self.anim_action1_idx]
    if info ~= nil then
        local tmpAnimCmpt = self.entity.animCmpt
        local duration = tmpAnimCmpt:PlayWithTime(info.name, offsetTime / info.length)
        self.timerTable:Append(self.RandomPlayShow, info.length - offsetTime, 1, self)
        self:AddAnimIdx()
    else
        logError("StartPlayAnim info is nil %s", self.anim_action1_idx)
    end

end

local function GetCurrentAnimIndex2(anim_show_infos, offsetTime, interval)
    local tmpIndex = 1
    local tmpPathCount = #anim_show_infos
    local is_show = false

    local t1, t2 = math.modf(offsetTime / interval)
    local tmpIndex = math.fmod(t1, tmpPathCount) + 1
    local dt = anim_show_infos[tmpIndex].length
    if t2 < dt then
        is_show = true
        offsetTime = t2 * interval
    else
        is_show = false
        offsetTime = t2 * interval
    end
    
    return tmpIndex, offsetTime, is_show
end

--[[
    show + idle_len = interval
]]
function M:PlayShowByInterval(interval)
    local tmpCurrSrvTime = CommonHelper.GetCurrSrvTime()
    local tmpFishSpawnTime = self.entity:GetFishSpawnTime()

    local idx, offsetTime, is_show = GetCurrentAnimIndex2(self.anim_show_infos, tmpCurrSrvTime - tmpFishSpawnTime, interval)
    self.anim_action1_idx = idx
    local left_time = 0
    local tmpAnimCmpt = self.entity.animCmpt
    if is_show then
        local info = self.anim_show_infos[self.anim_action1_idx]
        if info ~= nil then
            local duration = tmpAnimCmpt:PlayWithTime(info.name, offsetTime / info.length)
            self:AddAnimIdx()
            left_time = interval - offsetTime
        else
            logError("PlayShowByInterval info is nil %s", self.anim_action1_idx)
        end
        
    else
        --local length = self.fishBehaviour:GetAnimTime(EFishAnimName.IDLE)
        --local duration = tmpAnimCmpt:PlayWithTime(EFishAnimName.IDLE, 0)
        left_time = interval - offsetTime
    end
    --logWarn("idx:%s, offsetTime:%s, is_idle:%s, left_time:%s", idx, offsetTime, is_idle, left_time)
    self.timerTable:Append(function()
        self:OnIntervalTimer()
        self.timerTable:Append(self.OnIntervalTimer, interval, -1, self)
    end, left_time, 1, self)
    
end

function M:OnIntervalTimer()
    local tmpAnimCmpt = self.entity.animCmpt
    if tmpAnimCmpt:IsPlaying(EFishAnimName.IDLE) then
        --循环播放show动画
        if self.anim_action1_idx == nil then
           self.anim_action1_idx = 1
       end
   
       local info = self.anim_show_infos[self.anim_action1_idx]
       if info ~= nil then
           local duration = tmpAnimCmpt:Play(info.name)
       else
           logError("OnIntervalTimer info is nil %s", self.anim_action1_idx)
       end
   
       self:AddAnimIdx()
    end
end

return M