local ObjGo = require "UIView/KindFungus/ObjGo"
local M     = class()

--instane:物件

function M:ctor(go,parent)
    self.go          = go
    self.parent      = parent
    self.objs        = {}
    self.obj_cfg     = {}
    self.elemsBinder = nil
    self:Init()
end

function M:Init()
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
end

function M:SetObjCfg(cfg)
    self.obj_cfg = cfg or {}
end

--获取物件
function M:GetOrCreateObj(obj_id)
    local cache_obj = self.objs[obj_id]
    if cache_obj then        
        return cache_obj
    end
    local go,cfg = self:GetActorGoAndCfg(obj_id)
    local obj = ObjGo.new(go,cfg)
    self.objs[obj_id] = obj
    return obj
end

--创建物件
function M:GetActorGoAndCfg(obj_id)
    if obj_id == nil then
        return
    end
    local cfg = self.obj_cfg[obj_id]
    local elemsBinder = self.elemsBinder
    local obj_name = "object_"..obj_id
    local obj_prfab = self.parent.prefabLoader:Load(EResType.StoryRole,obj_name)
    local obj_go = FunctionUtil.newObject(obj_prfab, elemsBinder.actorRtf)
    return obj_go,cfg
end


function M:Destroy()
    for _,obj in pairs(self.objs or {}) do
        obj:Destroy()
    end
end

return M