local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
--[[
    name_txt:选中后展示的名称
    arrow: 指示箭头
    dropDownList:下拉框
    itemList:选项列表
    itemNames: Item Text列表
    eventMask:全屏事件遮罩
]]
function M:ctor(dropGo, select_idx, names, on_select_cb, handler, params)
    local elemsBinder = CommonHelper.GetUIElemBinder(dropGo)
    self.elemsBinder = elemsBinder
    --是否选则中 dropDownList显示
    self.is_selecting = false
    self.select_idx = select_idx
    self.on_select_cb = on_select_cb
    self.handler = handler
    self.params = params
    if names ~= nil then
        self:UpdateNames(names)
    end
    self:RefreshUI()
    
    UITools.AddSelfClickHandle(self, dropGo, self.OnClickDropGo)
    if elemsBinder.eventMask ~= nil then
        UITools.AddSelfClickHandle(self, elemsBinder.eventMask, self.OnClickEventMask)
    end

    for _, itemGo in ipairs(elemsBinder.itemList) do
        UITools.AddSelfClickHandle(self, itemGo, self.OnClcikDropDownItem, _)
    end
end

function M:RefreshUI()
    local elemsBinder = self.elemsBinder
    if elemsBinder.arrow ~= nil then
        if self.is_selecting then
            elemsBinder.arrow.localEulerAngles = cache_vec3:Set(0, 0, 180)
        else
            elemsBinder.arrow.localEulerAngles = cache_vec3:Set(0, 0, 0)
        end
    end
    if elemsBinder.arrows ~= nil then
        elemsBinder.arrows[1]:SetActive(not self.is_selecting)
        elemsBinder.arrows[2]:SetActive(self.is_selecting)
    end
    if elemsBinder.exraGo then
        elemsBinder.exraGo:SetActive(not self.is_selecting)
    end
    elemsBinder.dropDownList:SetActive(self.is_selecting)
    if self.names ~= nil  then
        elemsBinder.name_txt.text = self.names[self.select_idx]
    end
    if elemsBinder.itemSelectList ~= nil then
        for _, selectGo in ipairs(elemsBinder.itemSelectList) do
            selectGo:SetActive(_ == self.select_idx)
        end
    end

    if self.elemsBinder.hideItem ~= nil then
        self.elemsBinder.hideItem:SetActive(not self.is_selecting)
    end
    self:UpdateItemLock()
    self:UpdateNavSelect()
end

function M:UpdateNavSelect()
    for k,v in pairs(self.elemsBinder.navselects or {}) do
        v:SetActive(k ==self.select_idx)
    end
end

function M:UpdateNames(names)
    self.names = names
    for _, txt in ipairs(self.elemsBinder.itemNames) do
        txt.text = names[_]
    end
    self.elemsBinder.name_txt.text = self.names[self.select_idx]
end

function M:SetGreyIndexs(greyIndexs)
    self.greyIndexs = {}
    for i,v in pairs(greyIndexs) do
        self.greyIndexs[v] = true
    end
end

function M:UpdateItemLock()
    for index, itemGo in ipairs(self.elemsBinder.itemList) do
        local itemBinder = CommonHelper.GetUIElemBinder(itemGo)
        if itemBinder and itemBinder.lock then
            if self.greyIndexs and self.greyIndexs[index] then
                itemBinder.lock:SetActive(true)
            else
                itemBinder.lock:SetActive(false)
            end
        end
    end
end

function M:UpdateItemNum(itemNum)
    for index, itemGo in ipairs(self.elemsBinder.itemList) do
        if index > itemNum then
            itemGo:SetActive(false)
        else
            itemGo:SetActive(true)
        end
    end
end

function M:OnClickDropGo()
    self.is_selecting = true
    self:RefreshUI()
    
end

function M:OnClickEventMask()
    self.is_selecting = false
    self:RefreshUI()
end

function M:OnClcikDropDownItem(go, idx)
    if self.greyIndexs and self.greyIndexs[idx] then
        CommonHelper.ShowTips(i18NStr.MATCH_WORKING)
        return
    end
    local pre_select_idx = self.select_idx
    self.select_idx = idx
    self.is_selecting = false
    self:RefreshUI()
    if pre_select_idx ~= idx and self.on_select_cb ~= nil then
        self.on_select_cb(self.handler, idx, self.params)
    end
    if self.elemsBinder.hideItem ~= nil then
        self.elemsBinder.hideItem:SetActive(true)
    end
end

function M:SetSelect(idx)
    self.select_idx = idx
    self:RefreshUI()
end

function M:IsSelecting()
    return self.is_selecting
end

return M