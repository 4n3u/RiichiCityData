local TimerTable = require "Common/TimerTable"

local FlyTime = 0.5

---@class MeldDropMjItem
---@field mjItems UnityEngine.GameObject[]
---@field mjImgs UnityEngine.UI.Image[]
---@field mjSubstitutes UnityEngine.GameObject[]
---@field outline UnityEngine.UI.Image
---@field mjRootAnim UnityEngine.Animator
local M = class()

function M:ctor(gameObject, uiResLoaderCmptCache, fnOnCache)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.gameObject = gameObject
    self.fnOnCache = fnOnCache

    self.transform = gameObject.transform

    self.elemsBinder = CommonHelper.GetUIElemBinder(gameObject)
end

---@param meldData MeldData
---@param worldPos UnityEngine.Vector3
function M:SetData(meldData, worldPos, flyPos, fnOnDone)
    self.timerTable = TimerTable.new()

    self.fnOnDone = fnOnDone
    self.meldData = meldData

    for i, mjImg in ipairs(self.elemsBinder.mjImgs) do
        local substitute = self.elemsBinder.mjSubstitutes[i]
        local flagData = meldData.flagDatas[i]

        self.elemsBinder.mjItems[i]:SetActive(flagData ~= nil)
        if flagData then
            DropMjGameHelper.SetMjImgSprite(mjImg, flagData.flag, self.uiResLoaderCmptCache)
            substitute:SetActive(flagData.isSubstitute)
        end
    end

    for i, flagData in ipairs(meldData.flagDatas) do
        DropMjGameHelper.SetMjImgSprite(self.elemsBinder.mjImgs[i], flagData.flag, self.uiResLoaderCmptCache)
        self.elemsBinder.mjSubstitutes[i]:SetActive(flagData.isSubstitute)
    end

    if #meldData.flagDatas > 1 then
        local spriteName = self:IsPair() and "meldscape_highlight_03" or "meldscape_highlight_02"
        self.elemsBinder.outline.gameObject:SetActive(true)
        self.elemsBinder.outline.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DropMjGame", spriteName)
    else
        self.elemsBinder.outline.gameObject:SetActive(false)
    end

    self.transform.position = worldPos
    self.elemsBinder.mjRootAnim.gameObject:SetActive(true)
    self.elemsBinder.effect:SetActive(false)

    local animLength = self.elemsBinder.mjRootAnim:GetCurrentAnimatorStateInfo(0).length
    self.timerTable:Append(function()
        self:OnFlyAnimDone(flyPos)
    end, animLength, 1)

    self.timerTable:Append(function()
        self:OnFlyDone()
    end, animLength + FlyTime + 0.2, 1)
end

function M:IsPair()
    local flagDatas = self.meldData.flagDatas
    return DropMjGameHelper.GetFlag(flagDatas[1].flag) == DropMjGameHelper.GetFlag(flagDatas[2].flag)
end

function M:OnFlyAnimDone(flyPos)
    self.elemsBinder.mjRootAnim.gameObject:SetActive(false)
    self.elemsBinder.effect:SetActive(true)
    self.transform:DOMove(flyPos, FlyTime)
end

function M:OnFlyDone()
    self:Cache()
    if self.fnOnDone then
        self.fnOnDone(self)
    end
end

function M:Cache()
    self:OnCache()
    if self.fnOnCache then
        self.fnOnCache(self)
    end
end

function M:OnCache()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

return M