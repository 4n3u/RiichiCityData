local M             = class()
local Ease          = csharp.Ease
local LoopType      = csharp.LoopType
local FloatDistance = 0.03
local FloatDuration = 1

---节奏点
function M:ctor(go,parent)
    self.go               = go
    self.parent           = parent
    self.elemBinder       = CommonHelper.GetUIElemBinder(go)
    self.polygon          = self.elemBinder.polygon
    self.is_active        = false
    self.rtf              = nil
    self.fill             = self.elemBinder.fill
    self.animator         = self.elemBinder.animator
    self.fill.fillAmount  = 0
end

function M:Init()
    self.rtf = self.elemBinder.rtf
    self.is_active = true
    self.animator:Update(0)
    self.animator.enabled = false
    self.is_stop = false
end


function M:SetActive(flag)
    self.is_active = flag
    self.go:SetActive(flag)
end

function M:Trigger()
    if self.is_active then
        self.is_active = false
        self.animator.enabled = true
        self.is_stop = true
        self.animator:Play("rhy_temp_go_success")
        self.animator:Update(0)
    end
end

function M:Miss()

    self.animator.enabled = true
    self.animator:Play("rhy_temp_go_fail")
    self.animator:Update(0)
end


function M:GetIsActive()
    return self.is_active
end

function M:SetPos(pos)
    self.go.transform.position = pos
end

function M:GetPos()
    local pos = self.go.transform.position
    return pos
end

function M:CheckOverlapPoint(point)
    if self.polygon == nil then
        return false
    end
    local is_overlap = self.polygon:OverlapPoint(point)
    return is_overlap
end

function M:SetAnchorPos(pos)
    self.rtf.anchoredPosition = pos
end

function M:Floating(time)
    local startPos = self.go.transform.position
    self.go.transform:DOMoveY(startPos.y + FloatDistance,FloatDuration):SetEase(Ease.InOutSine):SetLoops(-1, LoopType.Yoyo)
    --滚动
    csharp.Util.DOTweenFloatTo(function(x)
        if not self.is_stop then
            self.fill.fillAmount = x
        end
    end,0,1,time)
end

function M:Destroy()
    self.go.transform:DOKill()
end

return M
