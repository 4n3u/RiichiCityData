local M = {}
local this = M
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local Hero = require "BlazingSoul.Unit.Hero"

function M.Init()
    this.prefabLoader = PrefabLoader.new()
    this.m_ID2UnitDict = {}
    this.m_UnitList = {}
end

function M.Destroy()
    for _, unit in pairs(M.m_ID2UnitDict) do
        local unitGo = unit:Destroy()
        FunctionUtil.destroy(unitGo)
    end
    this.m_ID2UnitDict = {}
    this.m_UnitList = {}
    if this.prefabLoader ~= nil then
        this.prefabLoader:UnLoadAll()
        this.prefabLoader = nil
    end
end

--region 公有方法
function M.CreateUnit(tagID, res_name, root_trans, ...)
    if this.m_ID2UnitDict[tagID] then
        logError("[UnitManager](CreateUnit) 重复tagID -> %s", tagID)
        return
    end

    --没有太多角色， 不需要做缓存处理
    local unit_prefab = this.prefabLoader:Load(EResType.Spine, res_name)
    local unitGo = FunctionUtil.newObject(unit_prefab,  root_trans)

    local tmpUnit = Hero.new()
    tmpUnit:Init(tagID, unitGo, ...)
    this.m_ID2UnitDict[tagID] = tmpUnit
    table.insert(M.m_UnitList, tmpUnit)
    return tmpUnit
end

function M.RemoveUnit(tagID)
    local unit = this.m_ID2UnitDict[tagID]
    local unitList = this.m_UnitList
    if unit then
        local unitGo = unit:Destroy()
        FunctionUtil.destroy(unitGo)
        M.m_ID2UnitDict[tagID] = nil
        for k, v in ipairs(unitList) do
            if v:GetTagID() == tagID then
                table.remove(unitList, k)
                break
            end
        end
    end
    return unit
end

function M.Foreach(func)
    local unitList = M.m_UnitList
    for i = #unitList, 1, -1 do
        func(unitList[i])
    end
end

--endregion

return M