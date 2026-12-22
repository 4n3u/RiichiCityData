--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/08/06 18:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.tab_list_view = SimpleListView.new(uiElemsBinder.tabList, uiElemsBinder.tab, self.OnInitTabItem, self.OnUpdateTabItem, self)
    self.paramObj = nil
    self.select_tab_idx = 1
    self.select_color =  Color.New(0,0,0,1) 
    self.default_color = Color.New(162 / 255,189 / 255,203 / 255,1)
    self.select_callback = nil
    self.title_tmp_go = uiElemsBinder.titleTmp
    self.content_tmp_go = uiElemsBinder.contentTmp
    self.container = uiElemsBinder.content
    self.title_list = {}
    self.content_list = {}
end

function M:OnShow(paramObj,select_callback)
    self.paramObj = paramObj
    self.select_callback = select_callback
    self:RefreshDisplay()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
end

function M:OnInitTabItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickTab, item_info)
end

function M:OnUpdateTabItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.name_txt.text = data
    if self.select_tab_idx == data_idx then
        elemsBinder.name_txt.color = self.select_color
        elemsBinder.select:SetActive(true)
        if elemsBinder.normal then
            elemsBinder.normal:SetActive(false)
        end
    else
        elemsBinder.name_txt.color = self.default_color
        elemsBinder.select:SetActive(false)
        if elemsBinder.normal then
            elemsBinder.normal:SetActive(true)
        end
    end
end

function M:OnClickTab(go,item_info)
    local data_idx = item_info.data_idx
    self.select_tab_idx = data_idx
    self.tab_list_view:ReloadDatas()
    if self.select_callback then
        self.select_callback(data_idx)
    end
    self:RefreshContent()
end

function M:RefreshDisplay()
    local data = self.paramObj
    local uiElemsBinder = self.uiElemsBinder
    if data.title then
        uiElemsBinder.titleTxt.text = data.title
    end
    if data.select_idx then
        self.select_tab_idx = data.select_idx
    end

    if data.select_color then
        self.select_color = data.select_color
    end

    if data.default_color then
        self.default_color = data.default_color
    end

    if data.tabs then
        self.tab_list_view:UpdateListData(data.tabs)
    end
    self.tab_list_view:ScrollTo(self.select_tab_idx)
    self:RefreshContent()
end

function M:RefreshContent()

    for k,v in pairs(self.title_list or {}) do
        v.transform.parent = self.uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.content_list or {}) do
        v.transform.parent = self.uiElemsBinder.free
        v:SetActive(false)
    end

    local idx = self.select_tab_idx
    local contents = self.paramObj.contents
    if contents == nil then
        return
    end
    local data = contents[idx]
    if data == nil then
        return
    end
    --显示
    local title_idx = 0
    local content_idx = 0
    for k,item in ipairs(data or {}) do

        if item.title then
           title_idx = title_idx + 1
           local go = self:GetOrCreateTitle(title_idx)
           local ele = CommonHelper.GetUIElemBinder(go)
           ele.content.text = item.title
           go.transform.parent = self.container
           go:SetActive(true)
        end
        if item.content then
            content_idx = content_idx + 1
            local go = self:GetOrCreateContent(content_idx)
            local ele = CommonHelper.GetUIElemBinder(go)
            ele.content.text = item.content
            go.transform.parent = self.container
            go:SetActive(true)
        end
    end
end


function M:GetOrCreateTitle(idx)

    local uiElemsBinder = self.uiElemsBinder
    local aim_go = self.title_list[idx]
    if aim_go == nil then
        local uiElemsBinder = self.uiElemsBinder
        aim_go = FunctionUtil.newObject(self.title_tmp_go, self.container)
        table.insert(self.title_list,aim_go)
    end
    return aim_go
end


function M:GetOrCreateContent(idx)
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.content_list[idx]
    if aim_go == nil then
        local uiElemsBinder = self.uiElemsBinder
        aim_go = FunctionUtil.newObject(self.content_tmp_go, self.container)
        table.insert(self.content_list,aim_go)
    end
    return aim_go
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    CommonHelper.GameFlowLog("activity_sg_cpm_info_close")
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M