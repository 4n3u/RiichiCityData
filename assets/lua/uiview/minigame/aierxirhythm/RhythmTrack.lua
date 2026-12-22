local M           = class()
local RhythmNode  = require "UIView/MiniGame/AierXiRhythm/RhythmNode"

function M:ctor(go,trackId,parent,uiResLoaderCmptCache)
    self.go                   = go
    self.gameController       = parent
    self.trackId              = trackId
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder          = CommonHelper.GetUIElemBinder(go)
    self.events               = {}
    self.nodes                = {}
    self.miss_nodes           = {}
    self.cache_nodes          = {}
    self.container            = nil
    self.nodeTmp              = nil
    self.freeContainer        = nil
    self.hsaLoneNode          = false
    self.pendingEventIdx      = 1
    self.timeVal              = 0
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.container = self.go.transform
    self.nodeTmp = elemsBinder.node
    self.freeContainer = elemsBinder.free
end

function M:GetMoveDir()
    local elemsBinder = self.elemsBinder
    local dir = (elemsBinder.endPoint.localPosition - elemsBinder.startPoint.localPosition).normalized
    return dir
end

function M:GetEndLocalPos()
    local elemsBinder = self.elemsBinder
    return elemsBinder.endPoint.localPosition
end

function M:GetStartLocalPos()
    local elemsBinder = self.elemsBinder
    return elemsBinder.startPoint.localPosition
end

function M:InitEvent()
    
end

function M:PushEvent(evt)
    table.insert(self.events,evt)
end

function M:OnUpdate(delta)
    while #self.nodes > 0 and self.nodes[1]:IsMissed() do--清除无效音符
        table.insert(self.miss_nodes,self.nodes[1])
        if self.nodes[1].IsLongNode then
            self.nodes[1]:SetGray()
        end
        self.gameController:OnMiss()
        table.remove(self.nodes,1);
    end
    
    self:TrySpawnNextNode()

    local missCount = #self.miss_nodes
    for i = missCount, 1,-1 do
        local node = self.miss_nodes[i]
        if node.canDestroy then
            node:Dispose()
            table.remove(self.miss_nodes,i)
        else
            node:OnUpdate(delta)
        end
    end

    for i, v in ipairs(self.nodes) do
        v:OnUpdate(delta)
    end
end

function M:TrySpawnNextNode()
    local samplesToTarget = self:GetSpawnSampleOffset()
    local currentTime = self.gameController:GetDelayedSampleTime()
    while self.pendingEventIdx > 0 and self.pendingEventIdx <= #self.events and self.events[self.pendingEventIdx].StartSample < (currentTime + samplesToTarget) do
        local evt = self.events[self.pendingEventIdx]
        local is_long_node = evt.nodeType == 1 
        local node = self:GetOrCreateNode()
        node:Init(evt,self.gameController,self,self.trackId,self,is_long_node)
        node:SetActive(true)
        table.insert(self.nodes,node)
        self.pendingEventIdx = self.pendingEventIdx + 1
    end
end

function M:GetSpawnSampleOffset()
    local elemsBinder = self.elemsBinder
    --出生位置与目标点的位置.x值不变
    local spawnDistToTarget = (elemsBinder.startPoint.localPosition - elemsBinder.endPoint.localPosition).magnitude
    --到达目标点的时间
    local spawnPosToTargetTime = spawnDistToTarget / self.gameController:GetNodeSpeed()
    return spawnPosToTargetTime * 1000
end

function M:GetNodeObject()
    local node = FunctionUtil.newObject(self.nodeTmp,  self.container)
    node:SetActive(true)
    return node
end

function M:OnCheckAreaUp()
    self:CancelNodeHit()
end

function M:OnCheckAreaDown()
    local elemsBinder = self.elemsBinder
    if elemsBinder.longPress.activeSelf then
        return
    end
    self:CheckNoteHit()
end

function M:PlayHitEffect()
    local elemsBinder = self.elemsBinder
    elemsBinder.pressDownFX_Yellow:SetActive(true)
end

function M:ShowLongPress()
    local elemsBinder = self.elemsBinder
    elemsBinder.pressDownFX_Pink:SetActive(true)
end

function M:HideLongPress()
    local elemsBinder = self.elemsBinder
    elemsBinder.pressDownFX_Pink:SetActive(false)
end

function M:CancelNodeHit()
    if #self.nodes > 0 then
        local firstNode = self.nodes[1]
        if firstNode.IsLongNode == true then
            firstNode:CancelHit()
        end
    end
end

function M:CheckEnd()
    return self.pendingEventIdx >= #self.events and #self.nodes <= 0
end


function M:CheckNoteHit()
    --判定操作
    if #self.nodes > 0 then
        local first_node = self.nodes[1]
        if first_node:CanCheckHit() then
            local hitLv = first_node:IsNoteHittable()
            if first_node:GetNodeType() == 0 then
                --single tap
                table.remove(self.nodes,1)
                if hitLv ~= 0 then --命中                    
                    self.gameController:OnHit(hitLv,self.trackId,first_node:GetNodeType(),first_node:GetHitOffset(),first_node:GetPosition())
                    self:PlayHitEffect()
                    first_node:Dispose()
                else
                    table.insert(self.miss_nodes,first_node)
                    self.gameController:OnMiss()
                end
            else

                if first_node:GetNodeType() == 1 then
                    --这里？？？
                    if first_node.isTriggerLong then
                        self.gameController:OnLongHitting(self.trackId)
                        return
                    end
                end

                if hitLv ~= 0 then                
                    if first_node:GetNodeType() == 1 then
                        first_node:TriggerLongNode()    
                    end
                else
                    if first_node:GetNodeType() == 1 then
                        table.remove(self.nodes,1)
                        table.insert(self.miss_nodes,first_node)
                        self.gameController:OnMiss()
                        self.gameController:OnTriggerInValidTouch(self.trackId);
                    end
                end
            end
        end
    else
        self.gameController:OnTriggerInValidTouch(self.trackId);
    end
end

function M:LongNodeHit(hitLv,node)

    if #self.nodes > 0 then
        local first_node = self.nodes[1]
        if first_node.IsLongNode == true then
            table.remove(self.nodes,1)
            if hitLv ~= 0 then
                local touchLv = self.gameController:CheckHitLv(first_node.curHitDelta)
                hitLv = self.gameController:GetLastHitLv(touchLv,hitLv)
                self.gameController:OnHit(hitLv,self.trackId,first_node:GetNodeType(),first_node.curHitDelta)
                first_node:Dispose()
            else
                table.insert(self.miss_nodes,first_node)
                self.gameController:OnMiss()
            end
        end
    else
        node:Dispose()
    end
end

function M:CacheNode(node)
    node:SetActive(false)
    table.insert(self.cache_nodes,node)
end

function M:GetOrCreateNode()
    local cache_node = self.cache_nodes[1]
    if cache_node == nil then    
       local go = self:GetNodeObject()
       cache_node = RhythmNode.new(go)
    else
        cache_node:SetParent(self.freeContainer)
        cache_node:SetParent(self.container)
        table.remove(self.cache_nodes,1)
    end
    return cache_node 
end

function M:TriggerLight()
    local elemsBinder = self.elemsBinder
    elemsBinder.hightLight:SetActive(true)
    elemsBinder.normal:SetActive(false)
end

function M:TriggerNormal()
    local elemsBinder = self.elemsBinder
    elemsBinder.hightLight:SetActive(false)
    elemsBinder.normal:SetActive(true) 
    elemsBinder.pressDownFX_Yellow:SetActive(false)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Dispose()
    self:HideLongPress()
    for k,v in pairs(self.nodes or {}) do
        v:Destroy()
    end
    self.nodes = {}
    for k,v in pairs(self.miss_nodes or {}) do
        v:Destroy()
    end
    self.miss_nodes = {}

    for k,v in pairs(self.cache_nodes or {}) do
        v:Destroy()
    end
    self.cache_nodes = {}
end


return M
