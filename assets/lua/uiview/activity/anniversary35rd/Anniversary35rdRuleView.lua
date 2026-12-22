
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)


local rules = {
    [1] = {
        {
            title = "Fury_Waves_rule_tab1",
            content = "Fury_Waves_rule_tab1_des",
        },
    },
    [2] = {

        {
            title = "Fury_Waves_rule_tab2",
            content = "Fury_Waves_rule_tab2_des",
        },
    },
    [3] = {

        {
            title = "Fury_Waves_rule_tab3",
            content = "Fury_Waves_rule_tab3_des",
        },
    }
}

local tabs = {

    {
        name = "Fury_Waves_rule_tab1",
        idx = 1
    },
    {
        name = "Fury_Waves_rule_tab2",
        idx = 2
    },
    {
        name = "Fury_Waves_rule_tab3",
        idx = 3
    }

}


function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.activity_id     = 0
    self.select_tab_idx  = 1
    self.free_list       = {}
    self.use_list        = {}
    self.tempGo          = uiElemsBinder.ruleItem
    self.container       = uiElemsBinder.content
    self.tab_list_view   = SimpleListView.new(uiElemsBinder.tabscontent, uiElemsBinder.tabItem, self.OnInitTabItem, self.OnUpdateTabItem, self)
end

function M:OnShow(activity_data)
    local uiElemsBinder = self.uiElemsBinder
    self.tab_list_view:UpdateListData(tabs)
    self:RefreshContents()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnInitTabItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickTabItem, item_info)
end

function M:OnUpdateTabItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if self.select_tab_idx == data_idx then
        elemsBinder.bg:SetActive(true)
        elemsBinder.tabText.color = Color.New(235 / 255,63 / 255,130 / 255 ,1)
    else
        elemsBinder.bg:SetActive(false)
        elemsBinder.tabText.color = Color.New(185 / 255,185 / 255,185 / 255 ,1)
    end
    elemsBinder.tabText.text = i18NStr[data.name]
end

function M:OnClickTabItem(go,item_info)    
    local data = item_info.data
    self.select_tab_idx = data.idx
    self.tab_list_view:ReloadDatas()
    self:RefreshContents()
end

function M:RefreshContents()
    local uiElemsBinder = self.uiElemsBinder
    for k,v in pairs(self.use_list or {}) do
        v.go:SetActive(false)
        v.go.transform.parent = self.ViewGo.transform
        table.insert(self.free_list,v)
    end
    self.use_list = {}
    local cfgs = rules[self.select_tab_idx]
    for k,v in ipairs(cfgs or {}) do
        local item = self:GetOrCreateRuleItem()
        table.insert(self.use_list,item)
        item.go:SetActive(true)
        item.go.transform.parent = self.container
        item.titleText.text = i18NStr[v.title]
        item.contentText.text = i18NStr[v.content]
    end
end

function M:GetOrCreateRuleItem()

    local item = self.free_list[1]
    if item then
        table.remove(self.free_list,1)
        return item
    end
    local go = FunctionUtil.newObject(self.tempGo,self.container)
    local ele = CommonHelper.GetUIElemBinder(go)
    return ele
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.titleText.text = i18NStr.Fury_Waves_rule_title
end

return M
