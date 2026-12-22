local Actor = require "UIView/KindFungus/Actor"
local M     = class()

--instane:演员管理

function M:ctor(go,parent)
    self.go          = go
    self.parent      = parent
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.actors      = {}
    self.actor_cfg   = {}
    self.elemsBinder = nil
    self:Init()
end

function M:Init()
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
end

function M:SetActorCfg(cfg)
    self.actor_cfg = cfg or {}
end

--获取角色
function M:GetOrCreateActor(role)
    local cache_actor = self.actors[role]
    if cache_actor then        
        return cache_actor
    end
    local go,cfg,role_go,custom_head = self:GetActorGoAndCfg(role)
    local actor = Actor.new(go,cfg,role_go,custom_head)
    self.actors[role] = actor
    return actor
end

--创建角色物体
function M:GetActorGoAndCfg(role)
    if role == nil then
        return
    end
    --这里需要判断一下，有没有额外的设置
    local actor_set = self.actor_cfg
    local role_id = role
    local skin_id = 0
    local model = 0
    local name = self.parent:GetI18NStr("role_name_"..role)
    local target = actor_set[role_id]
    local sex = role >= 20000 and 2 or 1
    local head  = nil
    local custom = nil
    local scale = Vector3.New(1,1,1)
    local offset = Vector3.New(0,0,0)
    local custom_head = nil
    local animation = nil
    local loop = false
    if target then
        local name_key = target.name or ""
        skin_id = target.skin_id or 0
        role_id = target.role_id or role_id
        model   = target.model or 0

        if name_key == "player_name" then
            name = self.playerModel:GetNickName()
        else
            name = self.parent:GetI18NStr(name_key) or name
        end
        sex     = target.sex or sex
        head    = nil
        custom  = target.custom 
        custom_head = target.custom_head
        scale   = scale
        if target.scale then
            scale = Vector3.New(target.scale.x,target.scale.y,1)
        end
        if target.offset then
            offset = Vector3.New(target.offset.x,target.offset.y,0)
        end
        animation = target.animation
        loop = loop == nil and false or loop
    end

    if Configuration.role_config[role_id] and (custom == nil or custom == "") then
        head = UIHelper.LoadHeadSimple(role_id,skin_id,model, self.parent.uiResLoaderCmptCache)
    elseif custom == nil or custom == "" or role == 1 then 
        head = self.parent.uiResLoaderCmptCache:LoadAtlasSpr("StoryInterpretation","common_img_role_29")
    end

    local cfg = {
        role      = role,
        skin_id   = skin_id,
        role_id   = role_id,
        model     = model,
        name      = name,
        sex       = sex,
        virtual   = false,
        head      = head,
        offset    = offset,
        scale     = scale,
        animation = animation,
        loop      = loop,
    }

    local elemsBinder = self.elemsBinder
    local roleTemp = elemsBinder.roleTemp
    if Configuration.role_config[role_id] and (custom == nil or custom == "") then
        --创建一个模板出俩
        local roleContainer = FunctionUtil.newObject(roleTemp, elemsBinder.actorRtf)
        local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
        local role_prfab = self.parent.prefabLoader:Load(EResType.Spine, resName)
        local container_ele = CommonHelper.GetUIElemBinder(roleContainer)
        local role_go = FunctionUtil.newObject(role_prfab, container_ele.roleNode)
        --这里需要设置一下坐标等信息
        return roleContainer,cfg,role_go,custom_head
    elseif custom ~= nil and custom ~= "" then
        --自定义的对象
        local role_prfab = self.parent.prefabLoader:Load(EResType.StoryRole,custom)
        local role_go = FunctionUtil.newObject(role_prfab, elemsBinder.actorRtf)
        return role_go,cfg,role_go,custom_head
    else
        cfg.virtual = true
        local roleContainer = FunctionUtil.newObject(roleTemp, elemsBinder.actorRtf)
        return roleContainer,cfg,nil,custom_head
    end
end

--所有角色渐出
function M:RoleOut(time)
    time = time or 2
    local elemsBinder = self.elemsBinder
    for k,actor in pairs(self.actors or {}) do
        if actor:IsShow() then
            actor:FadeOut(time)
        end
    end
end

function M:SetHightLightByRole(role)
    if role == -1 then
        --全部置灰
        for _,actor in pairs(self.actors or {}) do
            if actor and actor.highlight == true then
                actor:SetHighLight(false)
            end
        end
    elseif role == -2 then
        --全部高亮
        for _,actor in pairs(self.actors or {}) do
            if actor and actor.highlight == false then
                actor:SetHighLight(true)
            end
        end
    else
        for _,actor in pairs(self.actors or {}) do
            if actor and actor.highlight == true and actor.role ~= role then
                actor:SetHighLight(false)
            end
        end
        local aim_actor = self.actors[role]
        if aim_actor and aim_actor.highlight == false then
            aim_actor:SetHighLight(true)
        end
    end
end

function M:StopAllActorVoice()
    for _,actor in pairs(self.actors or {}) do
        actor:StopVoice()
    end
end

function M:Destroy()
    for _,actor in pairs(self.actors or {}) do
        actor:Destroy()
    end
end

return M