require "Models/ModelDefine"
---@class ModelManager
local ModelManager = class()

function ModelManager:Init()
    for _, v in pairs(EModelType) do
        require(v)
    end
end

function ModelManager:GetModel(modelType)
    if not self.models then
        self.models = {}
    end
    
    local tmpModelTable = self.models[modelType]

    if not tmpModelTable then
        local tmpModelType = require(modelType)
        tmpModelTable = tmpModelType.new()
        self.models[modelType] = tmpModelTable

        if tmpModelTable.Init then
            tmpModelTable:Init()
        end
    end
    
    return tmpModelTable
end

function ModelManager:Update()
    if self.models then
        for _, v in pairs(self.models) do
            if v.Update then
                v:Update()
            end
        end
    end
end

function ModelManager:Release()
    if self.models then
        for _, v in pairs(self.models) do
            if v.Release then
                v:Release()
            end
        end
    end

    self.models = {}
end

return ModelManager