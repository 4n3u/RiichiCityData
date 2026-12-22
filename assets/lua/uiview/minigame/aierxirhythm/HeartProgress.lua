
local TimerTable = require "Common/TimerTable"
local M          = class()

local Lv2Spr = {
    [1] = {
        line      = "top_image_rhythm_blue",
        heart     = "top_image_blue",
        valBg     = "top_image_number_blue",
        textColor = Color.New(135 / 255,113 / 255,214 / 255,1)
    },
    [2] = {
        line      = "top_image_rhythm_yellow",
        heart     = "top_image_yellow",
        valBg     = "top_image_number_yellow",
        textColor = Color.New(247 / 255,177 / 255,106 / 255,1)
    },
    [3] = {
        line      = "top_image_rhythm_red",
        heart     = "top_image_red",
        valBg     = "top_image_number_red",
        textColor = Color.New(216 / 255,53 / 255,113 / 255,1)
    },
}

function M:ctor(go,parent,uiResLoaderCmptCache)
    self.go                   = go
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.curLv                = 1
    self.curPersent           = 0
    self:Init()
end

function M:Init()

end

function M:SetLv(lv)

    if self.curLv == lv then
        return
    end

    self.curLv = lv
    local cfg = Lv2Spr[lv]
    if cfg == nil then
        return
    end
    local elemsBinder = self.elemsBinder
    elemsBinder.heartVal.color = cfg.textColor
    elemsBinder.heart.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AierXiRhythmGame",cfg.heart)
    elemsBinder.valBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AierXiRhythmGame",cfg.valBg)
    for k,go in pairs(elemsBinder.lines or {}) do
        if k == lv then
            go:SetActive(true)
        else
            go:SetActive(false)
        end
    end
end

function M:GetLv()
    return self.lv
end

function M:AddPersent(val)
    local elemsBinder = self.elemsBinder
    self.curPersent = self.curPersent + val
    if self.curPersent > 100 then
        self.curPersent = 100
    end
    if self.curPersent <= 0 then
        self.curPersent = 0
    end
    elemsBinder.heartVal.text = self.curPersent.."%"
    Event.Brocast(InternalEvt.aierxi_heart_progress_change,self.curPersent)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()

end

return M