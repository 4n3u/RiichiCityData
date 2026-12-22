--周报图表共用的比例动画；只插值显示比例，不改业务数据、坐标轴或数值文案。
local M = class()

local function SameValues(first,second)
    if #first ~= #second then
        return false
    end
    for idx,value in ipairs(first) do
        if value ~= second[idx] then
            return false
        end
    end
    return true
end

function M:ctor(on_update)
    self.on_update = on_update
    self.values = {}
    self.targets = {}
    self.active = false
    self.entered = false
end

function M:SetData(targets)
    local changed = not SameValues(self.targets,targets)
    self.targets = targets
    if #targets == 0 then
        self:Stop()
        self.values = {}
    elseif self.active then
        if not self.entered then
            self.entered = true
            self:Play(0.5,true)
            return
        elseif changed then
            self:Play(0.3,false)
            return
        end
    elseif not self.entered then
        self.values = {}
        for idx = 1,#targets do
            self.values[idx] = self.entry_values and self.entry_values[idx] or 0
        end
    elseif not self.keep_pose then
        self:Stop()
        self.values = targets
    end
    self.on_update()
end

function M:SetActive(flag,keep_pose)
    if self.active == flag then
        return
    end
    self.active = flag
    self.keep_pose = not flag and keep_pose
    if not flag then
        self:Stop()
        if self.entered and not keep_pose then
            self.values = self.targets
        end
    elseif #self.targets > 0 then
        local from_entry = not self.entered
        self.entered = true
        self:Play(from_entry and 0.5 or 0.3,from_entry)
        return
    end
    self.on_update()
end

function M:Play(duration,from_entry)
    self:Stop()
    local start,display = {},{}
    local targets = self.targets
    for idx = 1,#targets do
        local entry = self.entry_values and self.entry_values[idx] or 0
        start[idx] = from_entry and entry or (self.values[idx] or entry)
        display[idx] = start[idx]
    end
    self.values = display
    self.on_update()
    if SameValues(start,targets) then
        return
    end
    self.tween = csharp.Util.DOTweenFloatTo(function(progress)
        for idx,value in ipairs(targets) do
            display[idx] = start[idx] + (value - start[idx]) * progress
        end
        self.on_update()
    end,0,1,duration):SetEase(csharp.Ease.OutCubic):SetUpdate(true):OnComplete(function()
        self.tween = nil
        self.values = targets
        self.on_update()
    end)
end

function M:Stop()
    if self.tween then
        self.tween:Kill(false)
        self.tween = nil
    end
end

function M:Reset()
    self:Stop()
    self.active = false
    self.entered = false
    self.keep_pose = false
end

function M:Destroy()
    self:Stop()
    self.on_update = nil
    self.entry_values = nil
    self.values,self.targets = nil,nil
end

return M
