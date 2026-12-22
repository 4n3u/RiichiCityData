
SkinReviewFilter = {}
local M = SkinReviewFilter


-- 当前包 flag = 98000
local FLAG_THRESHOLD = 97997

local _enabled -- nil = 未探测, true/false = 已确定

-- flag 是编译期常量, 一个进程内不会变, 只探测一次。
local function isEnabled()
    if _enabled == nil and AppInfo.Channel == "default" and UnityEngine.Application.platform == UnityEngine.RuntimePlatform.Android then
        _enabled = ShenHeFlag ~= nil and ShenHeFlag.flag < FLAG_THRESHOLD
    end
    return _enabled
end

local _ownedSrc -- 上次构建所依据的那张表, 用于识别服务端重新下发
local _ownedSet -- skin_id -> true

--[[
    玩家是否已拥有该皮肤。
    数据来自 users/getUserAllRoleSkin(PlayerModel.userRoleSkinInfo), 含原皮,
    是登录协议之一(ProceLogin.lua:133 发起, :264 登记), 进游戏前必然已就绪。
    RSP 每次都赋一张新表, 所以比较表身份就能感知刷新(抽卡/购买后会重拉), 不会用到旧缓存。
]]
local function isOwned(skin_id)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    if playerModel == nil then
        return false
    end
    ---@type UserRoleSkinInfo[]
    local list = playerModel:GetUserRoleSkinInfo()
    if list == nil then
        return false
    end
    if _ownedSrc ~= list then
        _ownedSrc = list
        _ownedSet = {}
        for _, v in ipairs(list) do
            if v.skinID ~= nil then
                _ownedSet[v.skinID] = true
            end
        end
    end
    return _ownedSet[skin_id] == true
end

--[[
    单个皮肤是否该被隐藏
    Configuration 惰性在函数内取 —— Configuration.role_skin_config 是首次索引时
    才由 __index 构建的 skin_id -> entry 映射, 不要在模块顶部提前取。
]]
function M.IsHidden(skin_id)
    if skin_id == nil or skin_id == 0 or not isEnabled() then
        return false
    end
    local cfg = Configuration.role_skin_config[skin_id]
    if cfg == nil or cfg.is_review_hindden ~= 1 then
        return false
    end
    -- 命中屏蔽名单, 但已拥有的一律放行, 无论是否穿戴。
    -- 先判配置再判拥有: 绝大多数皮肤在上一步就返回了, 拥有表只为这几个皮肤构建。
    return not isOwned(skin_id)
end

--[[
    各协议的皮肤 id 字段名不统一(skinID / itemID / skinId), 必须显式传 id_field,
    传错不会报错、只会静默不过滤。倒序 table.remove, 与 Configuration.filter_skin_list 同一写法。
]]
function M.FilterList(list, id_field)
    if list == nil or not isEnabled() then
        return list
    end
    for idx = #list, 1, -1 do
        local entry = list[idx]
        if entry ~= nil and M.IsHidden(entry[id_field]) then
            table.remove(list, idx)
        end
    end
    return list
end

return SkinReviewFilter
