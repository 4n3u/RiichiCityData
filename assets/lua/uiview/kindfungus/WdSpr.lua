local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

--instane:单图

function M:ctor(go)
    self.go = go
    self.imgCmp = nil
    self.rtf = nil
    self:Init()
end

function M:Init()
    self.imgCmp = self.go:GetComponent("Image")
    self.rtf = self.go:GetComponent("RectTransform")
end

function M:SetPos(pos)
    self.rtf.anchoredPosition = pos
end

function M:SetSpr(spr)
    self.imgCmp.sprite = spr
    self.imgCmp:SetNativeSize()
    csharp.Util.ForceRebuildLayoutImmediate(self.rtf)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetWH()
    return math.max(43,self.rtf.rect.width),self.rtf.rect.height
end

return M

