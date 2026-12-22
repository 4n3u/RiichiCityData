local TimerTable = require "Common/TimerTable"
local InfoComp   = require "UIView/MahjongStudy/PlayerInfo"
local M          = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = nil
    self.timerTable           = nil
    self.infoLeft             = nil
    self.infoRight            = nil
    self:InitEvent()
    self:Init()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.timerTable = TimerTable.new()
    
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder

end

function M:SetData(data)
    self.game_data = data
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
end

return M