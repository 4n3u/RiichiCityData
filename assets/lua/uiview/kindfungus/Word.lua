local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

--instane:单字

function M:ctor(go)
    self.go = go
    self.txtCm = nil
    self.rtf = nil
    self:Init()
end

function M:Init()
    self.txtCm = self.go:GetComponent("Text")
    self.rtf = self.go:GetComponent("RectTransform")
end

function M:SetPos(pos)
    self.rtf.anchoredPosition = pos
end

function M:SetText(str)
    self.txtCm.text = str
    csharp.Util.ForceRebuildLayoutImmediate(self.rtf)
end

function M:GetWH()
    return self.rtf.rect.width,self.rtf.rect.height
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

return M

