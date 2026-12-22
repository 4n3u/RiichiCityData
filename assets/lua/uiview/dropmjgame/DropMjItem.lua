---@class DropMjItem
---@field gameObject UnityEngine.GameObject
---@field transform UnityEngine.RectTransform
---@field flags number[]
---@field id number
---@field isCache boolean
---@field width number
---@field height number
local M = class()

local MjItem_Width = 0.8
local MjItem_Height = 1.04
local MjItem_Edge_Radius = 0.1

local Lock_Org_Widht = 0.23
local Lock_Org_Height = 0.25
local Outline_Org_Widht = 0.485
local Outline_Org_Height = 0.485

---@class FlagData
---@field flag number
---@field isSubstitute boolean

---@class DropMjItemBinder
---@field collision2DHandler Collision2DHandlerComp
---@field collision2D UnityEngine.BoxCollider2D
---@field mjItemRoot UnityEngine.RectTransform
---@field rigidbody2D UnityEngine.Rigidbody2D
---@field outline UnityEngine.UI.Image
---@field button UnityEngine.UI.Button
---@field lock UnityEngine.GameObject
---@field outlineRoot UnityEngine.RectTransform
---
function M:ctor(gameObject, uiResLoaderCmptCache, fnOnCache, fnGetMjItem, fnOnCollisionEnter2D, fnOnCollisionExit2D)
    self.isCache = true

    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.gameObject = gameObject
    self.fnOnCache = fnOnCache
    self.fnGetMjItem = fnGetMjItem
    self.fnOnCollisionEnter2D = fnOnCollisionEnter2D
    self.fnOnCollisionExit2D = fnOnCollisionExit2D
    self.transform = gameObject.transform

    self.width = MjItem_Width
    self.height = MjItem_Height

    ---@type DropMjItemBinder
    self.elemsBinder = CommonHelper.GetUIElemBinder(gameObject)
    ---@type MjItem[]
    self.mjItems = {}

    local collision2DHandler = self.elemsBinder.collision2DHandler
    collision2DHandler.onCollisionEnter = function(collision2D)
        self:OnCollisionEnter(collision2D)
    end

    collision2DHandler.onCollisionExit = function(collision2D)
        self:OnCollisionExit(collision2D)
    end
end

---@param collision2D UnityEngine.Collider2D
function M:OnCollisionEnter(collision2D)
    if self.fnOnCollisionEnter2D then
        self.fnOnCollisionEnter2D(self.gameObject, collision2D.gameObject)
    end
end

function M:OnCollisionExit(collision2D)
    if self.fnOnCollisionExit2D then
        self.fnOnCollisionExit2D(self.gameObject, collision2D.gameObject)
    end
end

---@param id number
---@param flagDatas FlagData[]
---@param isSimulated boolean
---@param parent UnityEngine.Transform
---@param localPos UnityEngine.Vector3
function M:SetData(id, flagDatas, isLock, isSimulated, parent, localPos)
    self.id = id
    self.gameObject.name = id
    self:UpdateMjItems(flagDatas)
    self:SetLock(isLock)
    self:SetSimulated(isSimulated)
    self:SetParent(parent, localPos)
    self.isCache = false
end

function M:EncodeData(ignorePos)
    local pos = self:GetPos()

    local flagDatas = {}
    for i, flagData in ipairs(self.flagDatas) do
        table.insert(flagDatas, DropMjGameHelper.EncodeFlagData(flagData))
    end

    local data = {
        self.id,
        flagDatas,
        self.isLock and 1 or 0,
    }

    if not ignorePos then
        table.insert(data, pos.x)
        table.insert(data, pos.y)
        table.insert(data, self.transform.localEulerAngles.z)
    end

    return data
end

---@param parent UnityEngine.Transform
---@param localPos UnityEngine.Vector3
function M:SetParent(parent, localPos)
    self.transform:SetParent(parent)
    self.transform.localScale = Vector3.one
    self.transform.localRotation = Quaternion.identity
    if localPos then
        self:SetPos(localPos)
    end
end

---@param localPos UnityEngine.Vector3
function M:SetPosAndResetRot(localPos)
    self:SetPos(localPos)
    self.transform.localRotation = Quaternion.identity
end

function M:ResetZ()
    local pos = self:GetPos()
    pos.z = 0
    self:SetPos(pos)
end

---@param localPos UnityEngine.Vector3
function M:SetPos(localPos)
    self.transform.localPosition = localPos
end

---@type UnityEngine.Vector3
function M:GetPos()
    return self.transform.localPosition
end

---@type UnityEngine.Vector3
function M:GetWorldPos()
    return self.transform.position
end

---@type UnityEngine.Vector3
function M:GetRotate()
    return self.transform.localEulerAngles
end

function M:SetRotate(rotate)
    self.transform.localEulerAngles = Vector3(0, 0, rotate)
end

---@param isSimulated boolean
function M:SetSimulated(isSimulated)
    self.elemsBinder.rigidbody2D.simulated = isSimulated
end

function M:ClearSubstitute()
    for i, item in ipairs(self.mjItems) do
        item:UpdateSubstitute(false)
    end
end

function M:SetLock(isLock)
    self.isLock = isLock
    self.elemsBinder.lock.gameObject:SetActive(isLock)
end

---@param flagDatas FlagData[]
---@param localPos UnityEngine.Vector3
function M:UpdateMjItems(flagDatas, localPos, isLock)
    self:CacheMjItems()

    local sortMap = GameHelper.GetSortTable(1)
    table.sort(flagDatas, function(a, b)
        return sortMap[a.flag] < sortMap[b.flag]
    end)

    self.width = MjItem_Width * #flagDatas
    self.height = MjItem_Height

    local itemOffset = -(self.width - MjItem_Width) * 0.5

    self.flagDatas = flagDatas
    for i, flagData in ipairs(flagDatas) do
        local mjItem = self.fnGetMjItem()
        local pos = Vector3(MjItem_Width * (i - 1) + itemOffset, 0, 0)
        mjItem:SetData(flagData, self.elemsBinder.mjItemRoot, pos)
        table.insert(self.mjItems, mjItem)
    end

    local collision2D = self.elemsBinder.collision2D
    -- 因为有圆角 所以减去圆角部分产生的厚度
    local offset = MjItem_Edge_Radius * 2
    collision2D.size = Vector2(self.width - offset, self.height - offset)

    self.elemsBinder.outline.size = Vector2(self.width + Outline_Org_Widht, self.height + Outline_Org_Height)
    self.elemsBinder.lock.size = Vector2(self.width + Lock_Org_Widht, self.height + Lock_Org_Height)

    if localPos then
        self:SetPosAndResetRot(localPos)
    end

    if isLock ~= nil then
        self:SetLock(isLock)
    end

    self:UpdateOutline()
end

function M:UpdateOutline()
    local spriteName = nil

    if self:GroupIsPair() then
        spriteName = "meldscape_highlight_03"
    elseif self:GroupIsContinuouSequence() then
        spriteName = "meldscape_highlight_02"
    elseif self:GroupIsIntervalSequence() then
        spriteName = "meldscape_highlight"
    end

    local outline = self.elemsBinder.outline
    if spriteName then
        outline.gameObject:SetActive(true)
        outline.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DropMjGame", spriteName)
    else
        outline.gameObject:SetActive(false)
    end
end

---@type boolean
function M:IsGroup()
    return #self.flagDatas > 1
end

---@param flag number
---@type boolean
function M:IsCanCombine(flag)
    return self:IsCanCombineTriplet(flag) or self:IsCanCombineSequence(flag)
end

---@param flag number
---@type boolean
function M:IsCanCombineTriplet(flag)
    local flag1 = DropMjGameHelper.GetFlag(self.flagDatas[1].flag)
    local flag2 = DropMjGameHelper.GetFlag(self.flagDatas[2].flag)
    local flag3 = DropMjGameHelper.GetFlag(flag)
    return flag1 == flag2 and flag2 == flag3
end

---@param flag number
---@type boolean
function M:IsCanCombineSequence(flag)
    local flag1 = DropMjGameHelper.GetFlag(self.flagDatas[1].flag)
    local flag2 = DropMjGameHelper.GetFlag(self.flagDatas[2].flag)
    local flag3 = DropMjGameHelper.GetFlag(flag)
    local flags = {flag1, flag2, flag3}
    table.sort(flags, function(a, b)
        return a < b
    end)
    return flags[3] - flags[2] == 1 and flags[2] - flags[1] == 1
end

---@type boolean
function M:GroupIsPair()
    if #self.flagDatas == 2 then
        return DropMjGameHelper.GetFlag(self.flagDatas[1].flag) == DropMjGameHelper.GetFlag(self.flagDatas[2].flag)
    end
    return false
end

---@type boolean
function M:GroupIsSequence()
    return self:GroupIsIntervalSequence() or self:GroupIsContinuouSequence()
end

---@type boolean
function M:GroupIsIntervalSequence()
    if #self.flagDatas == 2 then
        local flag1 = DropMjGameHelper.GetFlag(self.flagDatas[1].flag)
        local flag2 = DropMjGameHelper.GetFlag(self.flagDatas[2].flag)
        return flag1 < 0x30 and flag2 < 0x30 and math.abs(flag1 - flag2) == 2
    end
    return false
end

---@type boolean
function M:GroupIsContinuouSequence()
    if #self.flagDatas == 2 then
        local flag1 = DropMjGameHelper.GetFlag(self.flagDatas[1].flag)
        local flag2 = DropMjGameHelper.GetFlag(self.flagDatas[2].flag)
        return flag1 < 0x30 and flag2 < 0x30 and math.abs(flag1 - flag2) == 1
    end
    return false
end

---@param index number
---@type number
function M:GetFlag(index)
    local flagData = self:GetFlagData(index)
    return flagData ~= nil and flagData.flag
end

function M:IsSubstitute(index)
    local flagData = self:GetFlagData(index)
    return flagData ~= nil and flagData.isSubstitute or false
end

function M:UpdateMjItemKyuushuKyuuhaiState(isKyuushuKyuuhai)
    if (not self:IsGroup() or self:GroupIsPair()) then
        if DropMjGameHelper.IsTerminalsOrHonor(self.flagDatas[1].flag) then
            for i, item in ipairs(self.mjItems) do
                item:UpdateKyuushuKyuuhaiState(isKyuushuKyuuhai)
            end
            return
        end
    end

    for i, item in ipairs(self.mjItems) do
        item:UpdateKyuushuKyuuhaiState(false)
    end
end

---@type FlagData
function M:GetFlagData(index)
    return self.flagDatas[index]
end

function M:CacheMjItems()
    for i, item in ipairs(self.mjItems) do
        item:Cache()
    end
    self.mjItems = {}
end

function M:Cache(isIgnoreCallabck)
    if self.isCache then
        return
    end

    self:OnCache()
    if not isIgnoreCallabck and self.fnOnCache then
        self:fnOnCache()
    end
end

function M:OnCache()
    self.isCache = true
    self:CacheMjItems()
    self:SetSimulated(false)
end

return M