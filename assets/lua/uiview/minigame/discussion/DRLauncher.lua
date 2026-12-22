local DRBullet = require "UIView/MiniGame/Discussion/DRBullet"
local M        = class()
local cache_vec3 = Vector3.New(0, 0, 0)

--instane:DR 子弹发生器

local bullet_configs = {
    [1] = {
        "center_yandan6",
    },
    [2] = {
        "center_yandan6",
    },
    [3] = {
        "center_yandan6",
    },
    [4] = {
        "center_yandan6",
    },
    [5] = {
        "center_yandan6",
    },
}

local Speed = 15

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent = parent
    self.elemsBinder = nil
    self.bullets = {}
    self.bullet_type = nil
    self.fire_trans = nil
    self.show_bullets = {}
    self.bind_fire_call = nil
    self.hander = nil
    self:Init()
end

function M:Init()
    self.elemBinder = CommonHelper.GetUIElemBinder(self.go)
    self.fire_trans = self.elemBinder.fireNode.transform
end

function M:BindFireEvent(call_back,hander)
    self.bind_fire_call = call_back
    self.hander = hander
end

function M:InitBullet(bullet_type)
    bullet_type = 1
    self.bullet_type = bullet_type
    local cfg = bullet_configs[bullet_type]
    self.show_bullets = {}
    for idx,spr_name in pairs(cfg or {}) do
        local bullet = self.bullets[idx]
        if bullet == nil then
            bullet = self:CreateBullet()
        end
        local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("DiscussGame",spr_name)
        bullet:SetSprite(spr)
        buttle:SetIdx(idx)
        table.insert(self.show_bullets,bullet)
    end
end

function M:Fire(aim_pos)
    local fire_pos = self.fire_trans.position
    for idx, bullet in pairs(self.show_bullets or {}) do
        local width = bullet:GetWidth()
        local pos = cache_vec3:Set(fire_pos.x,fire_pos.y,fire_pos.z - (idx * width))
        bullet:SetOriginPos(pos)
        bullet:Fire(aim_pos)
    end
end

function M:CreateBullet()
    local elemBinder = self.elemBinder
    local bullet_go = FunctionUtil.newObject(elemBinder.bullet,self.go.transform)
    local bullet = DRBullet.new(bullet_go,self)
    return bullet
end

function M:MoveDone(bullet,is_turn_around)
    if self.bind_fire_call then
        self.bind_fire_call(self.hander,bullet,is_turn_around,#self.show_bullets)
    end
end

function M:Reset()
    for idx,bullet in pairs(self.bullets) do
        bullet:Reset()
    end
end

function M:Destory()
end

return M