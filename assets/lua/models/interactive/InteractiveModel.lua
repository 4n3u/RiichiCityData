--交互保存数据

---@class InteractiveModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义

local _instance
--初始化
function M:Init()
    _instance = self
    self.cache_info = {}
end

--清理
function M:Release()
    _instance = nil
end


--获取当前阶段
function M:GetAnimationStage(user_id,role_id,skin_id,model,binder)
    local info = self:GetCacheInfo(user_id,role_id,skin_id,model,binder)
    if info == nil then
        if skin_id == 1001405 then
            return 1
        elseif skin_id == 1002205 then
            return 2
        elseif skin_id == 1001005 then
            return 1
        end
        return
    end
    return info.stage
end

function M:GetIdleAnim(user_id,role_id,skin_id,model,binder)

    local info = self:GetCacheInfo(user_id,role_id,skin_id,model,binder)
    if info == nil then
        return
    end
    local idle_anim = ""
    if info.stage and info.stage ~= "" then
        idle_anim = info.stage.."/"
    end

    if info.idle_anim and info.idle_anim ~= "" then
        idle_anim = idle_anim..info.idle_anim
    end
    return idle_anim
end

function M:GetDefaultSkin(user_id,role_id,skin_id,model,binder)

    local info = self:GetCacheInfo(user_id,role_id,skin_id,model,binder)
    if info == nil then
        return info
    end
    if info.skin and info.skin ~= "" then
        return info.skin
    end
    return nil
end


function M:GetCacheKey(user_id,role_id,skin_id,model,binder)
    local cache_key = string.format("spine_cache_%s_%s_%s_%s_%s",user_id,role_id,skin_id,model,binder)
    return cache_key
end

--缓存spine状态，binder 绑定的skeletonGraphic对象，idle_anim 待机动画，anim_stage 某个阶段，skin 皮肤
function M:SetCacheInfo(user_id,role_id,skin_id,model,binder,idle_anim,anim_stage,skin)
    local info = {
        idle_anim = idle_anim or "",
        stage = anim_stage or "",
        skin = skin or "",
    }
    local str = Json.encode(info)
    local cache_key = self:GetCacheKey(user_id,role_id,skin_id,model,binder)
    self.cache_info[cache_key] = info
    csharp.PlayerPrefs.SetString(cache_key,str)
end

--获取spine状态
function M:GetCacheInfo(user_id,role_id,skin_id,model,binder)
    local cache_key = self:GetCacheKey(user_id,role_id,skin_id,model,binder)
    local info = self.cache_info[cache_key]
    if info then
        return info
    end
    local str = csharp.PlayerPrefs.GetString(cache_key,"")
    if str == "" then
       return nil
    end


    local tb = Json.decode(str)
    self.cache_info[cache_key] = tb
  

    return tb
end

--endregion--------------------------------------REQ---------------------------

--region-----------------------------------------RSP----------------------------


--endregion--------------------------------------RSP----------------------------
return M


