--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/11/29 12:07:06
    Comment: 
]]

---@class SkinItem 随机雀士数据
---@field roleId number 雀士id
---@field skinId number 皮肤id
---@field model number

---@class SuitSkinItem 随机雀士数据
---@field roleId number 雀士id
---@field skinId number 皮肤id
---@field model number
---@field favor boolean 星标

---@class DecoratData 装饰品数据
---@field IsRand boolean 是否随机
---@field RandItemIDs number[] 随机物品列表
---@field RandSkinItems SkinItem[] 随机雀士列表
---@field ItemType number 物品类型
---@field ItemID number 指定物品
---@field Category number 种类
---@field Model number 形态-针对皮肤

---@class DecoratDesignData 装饰品方案数据
---@field id number id
---@field name string 方案名
---@field usable boolean 是否可用
---@field items DecoratData[] 方案饰品列表
---@field createTime number 创建时间

---@class DecoratDesignModel
local M = class()
--网络消息
local RSP = {}
--此模块使用到的事件定义
NetEvt.userEquipSuit = "userEquipSuit"
NetEvt.removeEquipSuit = "removeEquipSuit"
NetEvt.addEquipSuit = "addEquipSuit"
NetEvt.editEquipSuit = "editEquipSuit"
NetEvt.useEquipSuit = "useEquipSuit"
NetEvt.equipSuitSort = "equipSuitSort"

local _instance
--初始化
function M:Init()
    _instance = self
    ---@type DecoratDesignData[]
    self.decoratDesignDatas = nil
    ---@type DecoratData[]
    self.curDecoratData = nil
    ---@type SuitSkinItem[]
    self.curHaveSkinDatas = nil
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--当前的装饰品方案数据
---@return DecoratDesignData[]
function M:GetDecoratDesignDatas()
    return self.decoratDesignDatas or {}
end

--当前的正在装备的装饰品数据
---@return DecoratData[]
function M:GetCurDecoratData()
    return self.curDecoratData
end

--当前的玩家所拥有的所有皮肤数据
---@return SuitSkinItem[]
function M:GetCurHaveSkinDatas()
    return self.curHaveSkinDatas or {}
end

--获取装饰品方案数据
---@return DecoratDesignData
function M:GetDecoratDesignData(desinId)
    for i,data in pairs(self.decoratDesignDatas or {}) do
        if data.id == desinId then
            return data
        end
    end
end

function M:GetShowAnimatorItemId()
    return self.showAnimatorItemId
end

function M:ClearShowAnimatorItemId()
    self.showAnimatorItemId = nil
end

--皮肤ID是否是方案随机中
function M:IsDesignRadomBySkinId()
    local curDecoratData = self:GetCurDecoratData()
    for i,v in pairs(curDecoratData.items) do

    end
end

function M:GetCurTotal()
    return self.curTotal or 0
end

function M:AddCurTotal()
    if self.curTotal then
        self.curTotal = self.curTotal + 1
        ---@type HallDiyDesignModel
        local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
        local suitLimit = hallDiyDesignModel:GetSuitLimit()
        if self.curTotal > suitLimit then
            self.curTotal = suitLimit
        end
    end
end

function M:DeleteCurTotal()
    if self.curTotal then
        self.curTotal = self.curTotal - 1
        if self.curTotal < 0 then
            self.curTotal = 0
        end
    end
end

--region-----------------------------------------REQ----------------------------
--用户装扮方案
function M:userEquipSuit(tab)
    local data = {tab = tab}
    HttpUtil.MjGamePost("backpack/userEquipSuitV2", data, RSP.userEquipSuit, data)
end

--移除装扮方案
function M:removeEquipSuit(id)
    local data = {id = id}
    HttpUtil.MjGamePost("backpack/removeEquipSuit", data, RSP.removeEquipSuit, data)
end

--新增装扮方案
---@param name string
function M:addEquipSuit(name,tab)
    local data = {name = name,tab = tab}
    HttpUtil.MjGamePost("backpack/addEquipSuitV1", data, RSP.addEquipSuit, data)
end

--编辑装扮方案
---@param id number
---@param name string
---@param items DecoratData[] 方案饰品列表
function M:editEquipSuit(id, name, items,isOnlyChangeName)
    local newItems = TableUtil.DeepCopy(items)
    for i,v in pairs(newItems) do
        if #v.RandItemIDs <= 0 then
            v.RandItemIDs = nil
        end
        if v.RandSkinItems and #v.RandSkinItems <= 0 then
            v.RandSkinItems = nil
        end
        --v.designId = nil
    end
    local data = {id = id, name = name, items = newItems}
    local req_data = {isOnlyChangeName = isOnlyChangeName}
    HttpUtil.MjGamePost("backpack/editEquipSuitV1", data, RSP.editEquipSuit, req_data)
end

--使用装扮方案
---@param id number
---@param name string
---@param items DecoratData[] 方案饰品列表
function M:useEquipSuit(id, name, items)
    local newItems = TableUtil.DeepCopy(items)
    for i,v in pairs(newItems) do
        if #v.RandItemIDs <= 0 then
            v.RandItemIDs = nil
        end
        if v.RandSkinItems and #v.RandSkinItems <= 0 then
            v.RandSkinItems = nil
        end
    end
    local data = {id = id, name = name, items = newItems}
    HttpUtil.MjGamePost("backpack/useEquipSuitV1", data, RSP.useEquipSuit, data)
end

--装扮方案排序
---@param id number
---@param name string
---@param suitIds string[] 方案ID列表
function M:equipSuitSort(suitIds,sortItemData)
    local data = {suitIds = suitIds}
    HttpUtil.MjGamePost("backpack/equipSuitSort", data, RSP.equipSuitSort, sortItemData)
end

function M:suitSkins()
    local data = {}
    HttpUtil.MjGamePost("backpack/suitSkins", data, RSP.suitSkins)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.userEquipSuit(ret_data, req_data)
    ---@type DecoratDesignModel
    local self = _instance
    self.decoratDesignDatas = ret_data.data.list
    self.curTotal = ret_data.data.total
    Event.Brocast(NetEvt.userEquipSuit, ret_data.list, req_data)
end

function RSP.removeEquipSuit(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    ---@type DecoratDesignModel
    local self = _instance
    self:DeleteCurTotal()
    local removeId
    for i,v in pairs(self.decoratDesignDatas) do
        if v.id == req_data.id then
            removeId = i
            break
        end
    end
    table.remove(self.decoratDesignDatas, removeId)
    CommonHelper.ShowTips(i18NStr.DECORATION_PLAN_DELETE_SUCCESS)
    CommonHelper.GameFlowLog("decoration_plan_delete_success")
    Event.Brocast(NetEvt.removeEquipSuit, ret_data.data, req_data)
end

function RSP.addEquipSuit(ret_data, req_data)
    ---@type DecoratDesignModel
    local self = _instance
    self:AddCurTotal()
    local data = ret_data.data
    if self.decoratDesignDatas == nil then
        self.decoratDesignDatas = {}
    end
    table.insert(self.decoratDesignDatas, data)
    self.showAnimatorItemId = data.id
    Event.Brocast(NetEvt.addEquipSuit, ret_data.data, req_data)
end

function RSP.editEquipSuit(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    ---@type DecoratDesignModel
    local self = _instance
    local data = ret_data.data
    for i,v in pairs(self.decoratDesignDatas) do
        if v.id == data.id then
            self.decoratDesignDatas[i] = data
        end
    end
    if req_data.isOnlyChangeName then
        CommonHelper.ShowTips(i18NStr.DECORATION_PLAN_NAME_CHANGE_SUCCESS)
        CommonHelper.GameFlowLog("decoration_plan_name_change_success")
    else
        CommonHelper.ShowTips(i18NStr.DECORATION_PLAN_EDIT_SAVE_SUCCESS)
    end
    Event.Brocast(NetEvt.editEquipSuit, ret_data.data, req_data.isOnlyChnageName)
end

function RSP.useEquipSuit(ret_data, req_data)
    ---@type DecoratDesignModel
    local self = _instance
    ---@type table<string,boolean> 方案可用状态
    local map = ret_data.data.useable
    local roleData = {}
    for i,v in pairs(self.decoratDesignDatas) do
        v.usable = map[tostring(v.id)]
        if v.id == req_data.id then
            v.items = req_data.items
        end
    end
    local roleRand = false
    ---@param data DecoratData
    for i,data in pairs(req_data.items) do
        if data.Category == EnumDefine.Category.Skin then
            roleData.roleID = data.ItemType
            roleData.skinID = data.ItemID
            roleData.model = data.Model
            roleData.headID = data.headID
            roleRand = data.IsRand
            break
        end
    end
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local curRoleID = playerModel:GetCurRoleID()
    local useSkinID = playerModel:GetUseSkinID()
    if curRoleID ~= roleData.roleID or useSkinID ~= roleData.skinID then
        playerModel:SetChangeRoleState(true)
        playerModel.changedRole = true
        Event.Brocast(InternalEvt.forceCloseMsg)
    end
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    --hallDiyDesignModel:ChangeMatchRoleInfo(roleData.roleID,roleData.skinID,roleData.model)
    hallDiyDesignModel:userHomePage()
    playerModel:homeUserData()
    ---@type BagpackModel
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    --playerModel:ChangeMyUserBaseDatas(roleData)
    bagpackModel:ChangeEquipBaseDatas(req_data.items)
    CommonHelper.ShowTips(i18NStr.DECORATION_PLAN_USE_SUCCESS)
    CommonHelper.GameFlowLog("decoration_plan_sort_use")

    --若是发现大厅装饰品的同步按钮勾选，并且此次选中了随机雀士，那么告知玩家取消了同步按钮
    local isSyncInGame = hallDiyDesignModel:GetIsSynchronous()
    if isSyncInGame then
        if roleRand then
            hallDiyDesignModel:SetIsSynchronous(false)
            CommonHelper.ShowTips(i18NStr.Lobby_Custom_Synchronous_Switch_Cancel)
            Event.Brocast(NetEvt.useEquipSuit, map, req_data)
        else
            hallDiyDesignModel:userHomePage(nil,nil,true)
            Event.Brocast(NetEvt.useEquipSuit, map, req_data) --额外刷新下
        end
    else
        Event.Brocast(NetEvt.useEquipSuit, map, req_data)
    end
end

function RSP.equipSuitSort(ret_data, req_data)
    ---@type DecoratDesignModel
    local self = _instance
    self.decoratDesignDatas = req_data
    CommonHelper.GameFlowLog("decoration_plan_sort_change_success")
    Event.Brocast(NetEvt.equipSuitSort, ret_data, req_data)
end

function RSP.suitSkins(ret_data, req_data)
    ---@type DecoratDesignModel
    local self = _instance
    self.curHaveSkinDatas = ret_data.list
end

--endregion--------------------------------------RSP----------------------------
return M
