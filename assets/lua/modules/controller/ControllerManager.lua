require "Controllers/ControllerDefine"
---@class ControllerManager
local ControllerManager = class()

function ControllerManager:Init()

end

function ControllerManager:GetCtrl(controllerType)
    if not self.controllers then
        self.controllers = {}
    end
    
    local tmpCtrlTable = self.controllers[controllerType]

    if not tmpCtrlTable then
        local tmpCtrlTableType = require(controllerType)
        tmpCtrlTable = tmpCtrlTableType.new()
        self.controllers[controllerType] = tmpCtrlTable

        if tmpCtrlTable.Init then
            tmpCtrlTable:Init()
        end
    end
    
    return tmpCtrlTable
end

function ControllerManager:Release()
    if self.controllers then
        for _, v in pairs(self.controllers) do
            if v.Release then
                v:Release()
            end
        end
    end

    self.controllers = {}
end

return ControllerManager