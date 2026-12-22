--[[
    Component method: Init(Entity) OnInitEvent Update LateUpdate OnUnInitEvent Release
]]

local SimpleComponentEntity = class()

function SimpleComponentEntity:GetComponent(tableType)
    if not tableType then
        logError("SimpleComponentEntity:GetComponent tableType is Nil!")
        return nil
    end

    if not self.type2Component then
        self.type2Component = {}
        self.componentList = {}
    end

    local tmpComponent = self.type2Component[tableType]

    if not tmpComponent then
        local tmpTableType = require(tableType)

        if not tmpTableType then
            logError("SimpleComponentEntity:GetComponent not found lua module!")
            return nil
        end

        tmpComponent = tmpTableType.new()
        self.type2Component[tableType] = tmpComponent
        table.insert(self.componentList, tmpComponent)

        if tmpComponent.Init then
            safe_call(tmpComponent.Init, tmpComponent, self)
        end

        if tmpComponent.OnInitEvent then
            tmpComponent:OnInitEvent()
        end
    end

    return tmpComponent
end

function SimpleComponentEntity:AddComponent(tableType)
    return self:GetComponent(tableType)
end

function SimpleComponentEntity:RemoveComponent(tableType)
    if not tableType then
        logError("SimpleComponentEntity:RemoveComponent tableType is Nil!")
        return nil
    end

    if not self.type2Component or not self.type2Component[tableType] then
        return
    end

    local tmpComponent = self.type2Component[tableType]

    if tmpComponent.OnUnInitEvent then
        tmpComponent:OnUnInitEvent()
    end

    if tmpComponent.Release then
        tmpComponent:Release()
    end

    self.type2Component[tableType] = nil
    TableUtil.removeValue(self.componentList, tmpComponent)
end

function SimpleComponentEntity:RemoveAllComponents()
    if not self.componentList then
        return
    end

    for _, v in ipairs(self.componentList) do
        if v.OnUnInitEvent then
            v:OnUnInitEvent()
        end

        if v.Release then
            safe_call(v.Release, v)
        end
    end

    self.type2Component = nil
    self.componentList = nil
end

function SimpleComponentEntity:UpdateComponents()
    if not self.componentList then
        return
    end

    local comps = self.componentList
    for _, v in ipairs(comps) do
        local cmp = comps[_]
        if cmp.Update then
            cmp:Update()
        end
    end
end

function SimpleComponentEntity:LateUpdateComponents()
    if not self.componentList then
        return
    end

    for _, v in ipairs(self.componentList) do
        if v.LateUpdate then
            v:LateUpdate()
        end
    end
end

return SimpleComponentEntity