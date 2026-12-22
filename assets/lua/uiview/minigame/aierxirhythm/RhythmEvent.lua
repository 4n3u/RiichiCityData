local M  = class()

function M:ctor(event)
    self.event = event
    self.StartSample = event.hitMs  --到达判定线的时间
    self.EndSample = event.hitMs 
    self.nodeType =  0
    self.holdTime = 0
    if event.holdMs then
        self.EndSample = event.hitMs +  event.holdMs
        self.nodeType =  1
        self.holdTime = event.holdMs
    end
end

return M
