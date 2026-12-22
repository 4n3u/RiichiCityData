
local M = class()

function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.contentRtf = self.elemsBinder.contentRtf
    self:Init()
    self:InitEvent()
end

function M:Init()
    
end

function M:InitEvent()
    
end

function M:GetSettings(data)


end

function M:SetSettings(data)


end

function M:AutoCorrection(val,min,max,mult)
    local auto_max = max
    local auto_min = min
    local auto_mult = mult
    local step = math.max(math.floor(val / auto_mult),math.floor(auto_min / auto_mult) )
    local res = LuaUtil.NumToStr(math.min(auto_max,step * auto_mult))
    return res
end

function M:RefreshLayout()
    if self.contentRtf then
        csharp.Util.ForceRebuildLayoutImmediate(self.contentRtf)
    end
end


function M:SetDisable(flag)

end

function M:SetModeDef(mode)
    self.cur_mode = mode
end

function M:SetPlayerCount(count)
    self.cur_player_count = count
end

function M:GetCurPlayerCount()
    return self.cur_player_count
end

function M:GetCurMode()
    return self.cur_mode
end

function M:ToTop()
    local elemsBinder = self.elemsBinder
    elemsBinder.scrollView.verticalNormalizedPosition = 1
end


function M:Destroy()

end


return M