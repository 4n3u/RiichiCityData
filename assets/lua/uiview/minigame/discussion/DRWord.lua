local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local DOTween    = csharp.DOTween

--instane:DR 词

function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.elemBinder = nil
    self.is_active = false
    self.idx = 0
    self.rightBottom = nil
    self.leftTop = nil
    self:Init()
end

function M:Init()
    self.elemBinder = CommonHelper.GetUIElemBinder(self.go)
    self.rightBottom = self.elemBinder.rightBottom
    self.leftTop = self.elemBinder.leftTop
end

function M:SetActive(flag)
    self.is_active = flag
    self.go:SetActive(flag)
end

function M:GetIsActive()
    return self.is_active
end

function M:SetText(text)
    local elemBinder = self.elemBinder
    elemBinder.wordTxt.text = text
    csharp.Util.ForceRebuildLayoutImmediate(elemBinder.wordRtf)
end

function M:SetIdx(idx)
    self.idx = idx
end

function M:GetRect()
    local elemBinder = self.elemBinder
    return elemBinder.wordRtf.rect
end

function M:SetPosition(pos)
    local elemBinder = self.elemBinder
    elemBinder.wordRtf.anchoredPosition = pos
end

--文本爆炸
function M:Boom(call_back,canvas)
    local elemBinder = self.elemBinder
    local go = self.go
    local origin_pos = go.transform.position
    local rd_x = math.random(-100,100) / 100
    local rd_y = math.random(-100,100) / 100
    local rd_dr = cache_vec3:Set(rd_x,rd_y,0).normalized
    local rd_dis = math.random(-10,10) / 6
    local rd_scale = math.random(4,10)
    local rd_yinzi = math.random(1,10) >= 5 and 1 or -1
    local aim_pos = origin_pos + cache_vec3:Set(rd_dr.x * rd_dis,rd_dr.y * rd_dis,0)
    local act1 = go.transform:DOMove(aim_pos,0.5)
    local act2 = go.transform:DOScale(cache_vec3:Set(rd_scale, rd_scale, rd_scale), 0.5)
    local act3 = go.transform:DORotate(cache_vec3:Set(0,0,360 * rd_yinzi), 0.8, csharp.RotateMode.FastBeyond360)
    local seq = DOTween.Sequence()
    seq:SetAutoKill(true)
    seq:Append(act1)
    seq:Join(act2) 
    if canvas then
        local act4 = csharp.Util.DOTweenFloatTo(function(x)
            FunctionUtil.SetCanvasGroupAlpha(canvas,1 - x)
        end,0,1,0.5)
        seq:Join(act4)
    end
    --回调函数（rich_text color.a 不受影响，这里用上层的canvasgroup控制）
    if call_back then
        seq:OnComplete(function()
            if canvas then
                FunctionUtil.SetCanvasGroupAlpha(canvas,1)
            end
            call_back()
        end)
    end
end

--重置
function M:Reset()
    local elemBinder = self.elemBinder
    local go  = self.go
    go.transform.localScale = cache_vec3:Set(1,1,1)
    go.transform.localRotation = Quaternion.identity
    self:SetActive(false)
end

function M:GetLTP()
    return self.leftTop.transform.position
end

function M:GetRBWP()
    return self.rightBottom.transform.position
end

function M:Destroy()


end

return M