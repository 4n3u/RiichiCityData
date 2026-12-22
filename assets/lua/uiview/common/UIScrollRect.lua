--[[
    主要是适应某些需要动态改变大小的item元素，所有不重用item
]]
local M = class()
local FunctionUtil = FunctionUtil
local CommonHelper = CommonHelper

--[[
    scrollRect:ScrollRect 对象
    contentRoot:放置item的父对象RectTransform
    item:不足时创建新item的模板
]]
function M:ctor(scrollRoot, update_item_fun, handler)
    if scrollRoot == nil then
        logError("UIScrollRect scrollRoot is nil")
        return
    end
    if update_item_fun == nil then
        logError("update_item_fun is nil?")
    end
    local elemsBinder = CommonHelper.GetUIElemBinder(scrollRoot)
    self.contentRoot = elemsBinder.contentRoot
    self.templateGo = elemsBinder.item
    if self.contentRoot == nil or self.templateGo == nil then
        logError("contentRoot or item is nil")
        return
    end
    self.update_item_fun = update_item_fun
    self.handler = handler
end

function M:UpdateData(datas)
    local childCount = self.contentRoot.childCount
    self.datas = datas
    local dataLen = #datas
    for _, data in ipairs(datas) do
        local go
        if _ <= childCount then
            go = self.contentRoot:GetChild(_ - 1).gameObject
        else
            go = FunctionUtil.newObject(self.templateGo, self.contentRoot)
        end
        go:SetActive(true)
        if self.update_item_fun ~= nil then
            self.update_item_fun(self.handler, go, data, _)
        end
    end

    if childCount > dataLen then
        for i = dataLen, childCount do
            local go = self.contentRoot:GetChild(i - 1)
            go.gameObject:SetActive(false)
        end
    end
end

function M:ReloadDatas()
    if self.datas ~= nil then
        self:UpdateData(self.datas)
    end
end

return M