--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        : 2025/2/27 11:17:27
    Comment: 
]]
---@class RoleSortModel
local M = class()

--网络消息
local RSP = {}
--[[

--此模块使用到的事件定义
NetEvt.workplaceInfo = "workplaceInfo"
NetEvt.workplaceTasks = "workplaceTasks"
NetEvt.workplaceStore = "workplaceStore"
NetEvt.workplaceReceiveTask = "workplaceReceiveTask"
NetEvt.workplaceStoreExchange = "workplaceStoreExchange"
]]

local _instance
--初始化
function M:Init()
    _instance = self
    self:InitRoleNameCfgs()
end

--清理
function M:Release()
    _instance = nil
end


function M:RoleSortFun(a, b)
    local role_config = Configuration.role_config
    local a_roleID = a.roleID or a.roleId
    local b_roleID = b.roleID or b.roleId
    if a.isOwn == b.isOwn then
        if a.isStar == b.isStar then
            if a.priority == b.priority then --第三优先有优先级>0的
                local a_cfg = role_config[a_roleID]
                local b_cfg = role_config[b_roleID]
                if a_cfg ~= nil and b_cfg ~= nil and a_cfg.sort ~= b_cfg.sort then
                    return a_cfg.sort < b_cfg.sort
                else
                    if a.roleId == b.roleId then
                        local a_skinID = a.skinID or a.skinId
                        local b_skinID = b.skinID or b.skinId
                        if a_skinID == b_skinID then
                            return false
                        end
                        return a_skinID < b_skinID
                    else
                        return a_roleID < b_roleID
                    end
                end
                return false
            else
                if a.priority == 0 then
                    return false
                end
                if b.priority == 0 then
                    return true
                end
                return a.priority < b.priority
            end
        else
            if a.isStar then
                return true
            end
            if b.isStar then
                return false
            end
        end
    else
        if a.isOwn then
            return true
        end
        if b.isOwn then
            return false
        end
    end
end

--该接口默认剔除isHide为true的雀士！
function M:GetNormalSortRoles(rolesList,isNotFilterHide)
    if nil == rolesList or #rolesList <= 0 then
        return {}
    end
    if not isNotFilterHide then
        --首先剔除被隐藏的雀士
        local newList = {}
        for i,v in pairs(rolesList or {}) do
            if not v.isHide then
                table.insert(newList,v)
            end
        end
        rolesList = newList
    end
    table.sort(rolesList,function(a, b)
        return self:RoleSortFun(a,b)
    end)
    return rolesList
end

function M:InitRoleNameCfgs()
    self.roleNameToRoleIds = {}
    local role_config = Configuration.role_config
    for i,roleCfg in pairs(role_config) do
        if roleCfg.id <= 99999 then
            local roleName = i18NStr["role_name_"..roleCfg.id]
            local roleCvName = i18NStr["role_cv_name_" .. roleCfg.id]
            if nil ~= roleName then
                if self.roleNameToRoleIds[roleName] == nil then
                    self.roleNameToRoleIds[roleName] = {}
                end
                table.insert(self.roleNameToRoleIds[roleName],roleCfg.id)
            end
            if nil ~= roleCvName then
                if self.roleNameToRoleIds[roleCvName] == nil then
                    self.roleNameToRoleIds[roleCvName] = {}
                end
                table.insert(self.roleNameToRoleIds[roleCvName],roleCfg.id)
            end
        end
    end
end

function M:MatchRoleNames(matchStr)
    self.curSearchMap = {}
    if self:IsNull(matchStr) then
        return
    end
    matchStr = self:CheckSafeMatchStr(matchStr)
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        matchStr = self:NoCaseStr(matchStr)
    end
    for roleName,roleIds in pairs(self.roleNameToRoleIds) do
        local startIndex,endIndex = string.find(roleName,matchStr)
        if startIndex and endIndex then
            for i,roleId in pairs(roleIds or {}) do
                self.curSearchMap[roleId] = true
            end
        end
    end
    return self.curSearchMap
end

--检测一些不安全的特殊字符串，加上转义字符
function M:CheckSafeMatchStr(matchStr)
    --[[ local startIndex,endIndex = string.find(matchStr,"%%*%.*%(*%)*%[*%+*%-*%**%?*%^*%$")
     if startIndex and endIndex then

     end]]
    --为了防止用户输入特殊字符，需要在所有特殊字符下强制加上转义字符 "%"
    matchStr =  string.gsub(matchStr, "%%", "%%%%")
    matchStr =  string.gsub(matchStr, "%.", "%%.")
    matchStr =  string.gsub(matchStr, "%(", "%%(")
    matchStr =  string.gsub(matchStr, "%)", "%%)")
    matchStr =  string.gsub(matchStr, "%[", "%%[")
    matchStr =  string.gsub(matchStr, "%+", "%%+")
    matchStr =  string.gsub(matchStr, "%-", "%%-")
    matchStr =  string.gsub(matchStr, "%*", "%%*")
    matchStr =  string.gsub(matchStr, "%?", "%%?")
    matchStr =  string.gsub(matchStr, "%^", "%%^")
    matchStr =  string.gsub(matchStr, "%$", "%%$")
    return matchStr
end

function M:NoCaseStr(str)
    local noCaseMatchStr = string.gsub(str, '(%a)', function (v) return '['..string.upper(v)..string.lower(v)..']' end)
    return noCaseMatchStr
end

function M:IsNull(text)
    if text == nil then
        return true
    end
    local input = text
    if string.match(input, "^%s*$") then
        return true
    else
        return false
    end
end



function M:GetFilterRoleData(orignList,searchData)
    if searchData then
        local newDatas = TableUtil.DeepCopy(orignList or {})
        --先筛选一层名称搜索
        if searchData.matchRoles then
            local datas = {}
            for i,v in pairs(newDatas or {}) do
                if searchData.matchRoles[v.roleID] then
                    table.insert(datas,v)
                end
            end
            newDatas = datas
        end
        local role_config = Configuration.role_config
        local limitFilterValue,sexFilterValue,campFilterValues
        local isIgnoreXd = searchData.changzhuToggleValue and searchData.xiandingToggleValue
        if not isIgnoreXd then
            if searchData.changzhuToggleValue then
                limitFilterValue = 0
            elseif searchData.xiandingToggleValue then
                limitFilterValue = 1
            end
        end
        local isIgnoreXb = searchData.nanToggleValue and searchData.nvToggleValue
        if not isIgnoreXb then
            if searchData.nvToggleValue then
                sexFilterValue = 1
            elseif searchData.nanToggleValue then
                sexFilterValue = 2
            end
        end
        campFilterValues = {}
        for campType,v in pairs(searchData.campListValue) do
            if v then
                campFilterValues[campType] = true
            end
        end
        if #campFilterValues >= 8 then
            campFilterValues = nil
        end
        local filterDatas = {}
        for i,roleData in pairs(newDatas) do
            local isCanInsert = true
            local roleCfg = role_config[roleData.roleID]
            if limitFilterValue and roleCfg.isLimit ~= limitFilterValue then
                isCanInsert = false
            end
            if sexFilterValue and roleCfg.gender ~= sexFilterValue then
                if sexFilterValue == 2 and roleCfg.gender == 3 then

                else
                    isCanInsert = false
                end
            end
            if campFilterValues then
                if not campFilterValues[roleCfg.camp] then
                    isCanInsert = false
                end
            end
            if isCanInsert then
                table.insert(filterDatas,roleData)
            end
        end
        newDatas = filterDatas
        return newDatas
    else
        return orignList
    end
end

--公用方法

function M:SetCacheRoleDataTest(roleListData,noRoleListData)
    self.roleListData = roleListData
    self.noRoleListData = noRoleListData
end

function M:GetCacheRoleDataTest()
    return self.roleListData,self.noRoleListData
end

function M:GetSortRoleDatas()
    if self.roleDatas == nil then
        self.roleDatas = {}
        local role_config = Configuration.role_config
        for i,v in pairs(role_config) do
            if v.id <= 99999 then
                local data = {}
                data.roleID = v.id
                data.sort = v.sort
                data.using = false
                data.isHide = false
                table.insert(self.roleDatas,data)
            end
        end
        table.sort(self.roleDatas,function(a, b)
            if a.sort == b.sort then
                return false
            end
            return a.sort < b.sort
        end)
    end
    return self.roleDatas
end


function M:ResetRoleSortFilter()
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_changezhu, 1)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_xianding, 1)

    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_nan, 1)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_nv, 1)

    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp1, 1)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp2, 1)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp3, 1)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp4, 1)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp5, 1)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp6, 1)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp7, 1)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp8, 1)
end

return M
