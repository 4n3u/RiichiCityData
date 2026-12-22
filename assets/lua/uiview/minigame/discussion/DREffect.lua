local M = class()

--instane:DR 特效

function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.elemBinder = nil
    self:Init()
end

function M:Init()
    self.elemBinder = CommonHelper.GetUIElemBinder(self.go)
    self.effect_ok = self.elemBinder.effect_ok
    self.effect_fail = self.elemBinder.effect_fail
end

function M:PlayShootEffect(pos,state)
    local aim_go = nil
    if state then
        aim_go = self.effect_ok
    else
        aim_go = self.effect_fail
    end
    aim_go.transform.position = pos
    aim_go:SetActive(false)
    aim_go:SetActive(true)
end

function M:Destory()


end

return M