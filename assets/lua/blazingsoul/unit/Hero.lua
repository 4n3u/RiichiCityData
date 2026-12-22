local Unit = require("BlazingSoul.Unit.Unit")
local M = class(Unit)

function M:Init(tagID, go)
    self.super.Init(self, tagID, go)
end

function M:Update(deltaTime)
    self.super.Update(self, deltaTime)
end

function M:Destroy()
    return self.super.Destroy(self)
end

return M