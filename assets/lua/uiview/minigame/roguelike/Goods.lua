--ins：goods
local M            = class()
local cache_vec3   = Vector3.New(0, 0, 0)

function M:ctor(go,id,gen_id,uiResLoaderCmptCache,parent)
    self.go                    = go
    self.uiResLoaderCmptCache  = uiResLoaderCmptCache
    self.parent                = parent
    self.gen_id                = gen_id
    self.elemsBinder           = CommonHelper.GetUIElemBinder(go)
    self.id                    = id
    self.player                = nil
    self.is_active             = false
    self.start_pick            = false
    self.transform             = go.transform
    self.pick_speed            = 8
    self.keep_time             = 4
    self.borth_time            = 0
    self.config                = nil
    self.add_bei               = 1
end

function M:Init()

    local cfg = RogueLikeHelper.GetGoodsCfg(self.id)
    local elemsBinder = self.elemsBinder
    if cfg then
        local spr = self.uiResLoaderCmptCache:LoadRogueLikeGoodsIcon(self.id)
        elemsBinder.spr.sprite = spr
        self.config = cfg
    end
    self.player = self.parent:GetPlayer()
    self.is_active = true
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:SetAddBei(bei)
    self.add_bei = bei
end

function M:GetAddBei()
    return self.add_bei
end

function M:Refresh(id)
    self.id = id
    local cfg = RogueLikeHelper.GetGoodsCfg(self.id)
    local elemsBinder = self.elemsBinder
    if cfg then
        local spr = self.uiResLoaderCmptCache:LoadRogueLikeGoodsIcon(self.id)
        elemsBinder.spr.sprite = spr
        self.config = cfg
    end
    self.is_active = true
end


function M:OnUpdate()

    if not self.is_active then
        return
    end

    if self.start_pick then
        local player_pos = self.player:GetPos()
        local orgin_pos = self:GetPos()
        local direction = (player_pos - orgin_pos).normalized
        local new_pos = orgin_pos + (direction * self.pick_speed * Time.deltaTime)
        self.transform.position = new_pos
        local dis = RogueLikeHelper.GetDistance(player_pos,new_pos)
        if dis <= 0.1 then
            --撿到什麼，獲得什麼效果
            self.parent:Pick(self.config,self.add_bei)
            self.is_active = false
            self.start_pick = false
            self.parent:RemoveGoods(self.gen_id)
        end
    else
        local pick_distance = self.player:GetPickDistance()
        local player_pos = self.player:GetPos()
        local pos = self:GetPos()
        local dis = RogueLikeHelper.GetDistance(player_pos,pos)
        if dis <= pick_distance then
            self.start_pick = true
        end
    end
end

function M:GetConfig()
    return self.config
end

function M:GetId()
    return self.id
end

function M:GetGenId()
    return self.gen_id
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetPos(pos)
    self.go.transform.position = pos
end

function M:Pick()
    self.start_pick = true
end

function M:GetPos()
    local pos = self.go.transform.position
    return pos
end

function M:Destroy()
    self.is_active = false
    UpdateBeat:Remove(self.OnUpdate, self)
    csharp.GameObject.DestroyImmediate(self.go)
end

return M