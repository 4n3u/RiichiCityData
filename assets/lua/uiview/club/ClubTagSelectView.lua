--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local UIViewBase   = require "Modules/UIView/UIViewBase"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.tmpGo     = uiElemsBinder.tagItem
    self.container = uiElemsBinder.layout
    self.clubModel = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.tags                 = nil
    self.tag_eles             = {}
    self.select_ids           = {}
    self.callback             = nil

    self.tags = {
        {name = i18NStr.Club_Tags_1,id = 1},
        {name = i18NStr.Club_Tags_2,id = 2},
        {name = i18NStr.Club_Tags_3,id = 3},
        {name = i18NStr.Club_Tags_4,id = 4},
        {name = i18NStr.Club_Tags_5,id = 5},
        {name = i18NStr.Club_Tags_6,id = 6},
        {name = i18NStr.Club_Tags_7,id = 7},
        {name = i18NStr.Club_Tags_8,id = 8},
        {name = i18NStr.Club_Tags_9,id = 9},
        {name = i18NStr.Club_Tags_10,id = 10},
        {name = i18NStr.Club_Tags_11,id = 11},
        {name = i18NStr.Club_Tags_12,id = 12},
    }

    for k,v in pairs(self.tags or {}) do
        local go = FunctionUtil.newObject(self.tmpGo,self.container)
        local ele =  CommonHelper.GetUIElemBinder(go)
        ele.tagName.text = v.name
        table.insert(self.tag_eles,ele)
    end
end

function M:OnShow(pos,ids,callback)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.root.transform.position = pos
    ids = ids or {}
    for k,id in pairs(ids or {}) do
        self.select_ids[id] = true
        self.tag_eles[id].select:SetActive(true)
    end
    self.callback = callback
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    for k,ele in pairs(self.tag_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnCliclTag,k)
    end
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickMask)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

    if self.callback then
        local list = {}
        for k,v in pairs(self.select_ids or {}) do
            if v then
                table.insert(list,k)
            end
        end
        self.clubModel:SortTags(list)
        self.callback(list)
    end
end

--界面销毁
function M:OnDestroy()
end


function M:SetDefaultTags(ids)
    for k,id in pairs(ids or {} ) do
        for _,v in pairs(self.tags or {}) do
            if v.id == id then
                local ele = self.tag_eles[_]
                ele.select:SetActive(true)
                self.select_ids[id] = true
                break
            end
        end
    end
end

function M:OnCliclTag(go,idx)
    local item = self.tags[idx]
    local count = 0
    local ele = self.tag_eles[idx]
    if self.select_ids[item.id] then
        self.select_ids[item.id] = false
        ele.select:SetActive(false)
    else
        for k,v in pairs(self.select_ids or {}) do
            if v then
                count = count + 1
            end
        end
        if count >= 4 then
            return
        end
        self.select_ids[item.id] = true
        ele.select:SetActive(true)
    end
end

function M:OnClickMask()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tagLimitTxt.text = i18NStr.Club_Tags_Tips
end

return M

