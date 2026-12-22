--ins：map
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local M            = class()
local cache_vec3   = Vector3.New(0, 0, 0)

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.prefabLoader         = PrefabLoader.new()
    self.parent               = parent
    self.is_game_start        = false
    self.elemsBinder          = CommonHelper.GetUIElemBinder(go)
    self.camera               = nil
    self.cameraTrans          = nil
    self.player               = nil
    self.topPos               = nil
    self.bottomPos            = nil
    self.tileds               = {}
    self.game_map_id          = 0
    self.halfWidth            = 0
    self.halfHeight           = 0
    self.map_idx              = 1
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.camera = elemsBinder.camera
    self.cameraTrans = self.camera.transform

    self.halfWidth = self.camera.orthographicSize * self.camera.aspect;
    self.halfHeight = self.camera.orthographicSize;

    self.topPos = elemsBinder.top.position
    self.bottomPos = elemsBinder.bottom.position
    LateUpdateBeat:Add(self.OnLateUpdate, self)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:BindPlayer(player)
    self.player = player
end

function M:SetMap(map_idx)
    local elemsBinder = self.elemsBinder
    self.map_idx = map_idx
    local map_spr = self.uiResLoaderCmptCache:LoadAtlasSpr("RogueLikeMain","rl_map_"..self.map_idx)
    elemsBinder.scene.sprite = map_spr
end

function M:StartGame()
    self.is_game_start = true
end

function M:GetTop()
    return self.topPos
end

function M:GetBottom()
    return self.bottomPos
end

function M:StopGame()
    self.is_game_start = false
end

function M:OnLateUpdate()
    if not self.is_game_start then
        return
    end
    local pos = self.player:GetPos()
    local camera_pos = self.cameraTrans.position
    pos.z = camera_pos.z
    local cal_pos = self:GetBoundPos(pos)
    self.cameraTrans.transform.position = cal_pos
end

function M:GetBoundPos(pos)

    local minBounds = Vector3.New(
        self.topPos.x,
        self.bottomPos.y,
        -10
    )
    local maxBounds = Vector3.New(
        self.bottomPos.x,
        self.topPos.y,
        -10
    )

   local clampedPosition = Vector3.New(
        Mathf.Clamp(pos.x, minBounds.x + self.halfWidth, maxBounds.x - self.halfWidth),
        Mathf.Clamp(pos.y, minBounds.y + self.halfHeight, maxBounds.y - self.halfHeight),
        -10
   )
   return clampedPosition
end

--返回player
function M:GetPlayerMoveBoundPos(pos)
    local minBounds = Vector3.New(
        self.topPos.x,
        self.bottomPos.y,
        0
    )
    local maxBounds = Vector3.New(
        self.bottomPos.x,
        self.topPos.y,
        0
    )

   local clampedPosition = Vector3.New(
        Mathf.Clamp(pos.x, minBounds.x + 0.2, maxBounds.x - 0.2),
        Mathf.Clamp(pos.y, minBounds.y + 0.2, maxBounds.y - 0.2),
        0
   )
   return clampedPosition
end

---判斷點是否在地圖內
function M:CheckInMap(pos)
    local top_pos = self:GetTop()
    local bottom_pos = self:GetBottom()
    if pos.x > bottom_pos.x  or pos.x < top_pos.x  then
        return false
    end
    if pos.y > top_pos.y  or pos.y < bottom_pos.y  then
        return false
    end
    return true
end

function M:CheckInMapInner(pos)
    local top_pos = self:GetTop()
    local bottom_pos = self:GetBottom()
    if pos.x > bottom_pos.x - 2 or pos.x < top_pos.x + 2 then
        return false
    end
    if pos.y > top_pos.y -2 or pos.y < bottom_pos.y + 2 then
        return false
    end
    return true
end


--获取玩家的区域半径为R的N个随机点
function M:GetPlayerBoundPos(player_pos,count,radius)
    local res_list = {}
    for i = 0,count do
        -- local angle = math.random(0.1,2 * Mathf.PI) 
        local rdx = math.random(0,200)
        local angle = (rdx / 100) * Mathf.PI
        local x = radius * Mathf.Cos(angle)
        local y = radius * Mathf.Sin(angle)
        local pos = Vector3.New(x,y,0)
        local res_pos = player_pos + pos
        table.insert(res_list,res_pos)
    end
    return res_list
end

function M:Destroy()
    LateUpdateBeat:Remove(self.OnLateUpdate, self)
end

return M