--ins：time mgr
local M              = class()
local cache_vec3     = Vector3.New(0, 0, 0)
local MonsterFactory = {}


function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                    = go
    self.uiResLoaderCmptCache  = uiResLoaderCmptCache
    self.parent                = parent
    self.elemsBinder           = CommonHelper.GetUIElemBinder(go)
    self.left_time             = 120
    self.calc_time             = 0
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:Pause()
    
end

function M:Stop()
    
end

function M:OnUpdate()
    --游戏时间显示
    self.calc_time = self.calc_time + Time.deltaTime
    if self.calc_time >= 1 then
        self.left_time = self.left_time - 1
        self.calc_time = 0
        self:RefreshDisplay()
    end
end

function M:RefreshDisplay()
    

end

function M:Destroy()
      UpdateBeat:Remove(self.OnUpdate, self)
end

return M