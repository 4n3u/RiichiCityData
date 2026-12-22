--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/2/17 14:29:12
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local M = class(UIViewBase)
local max_page = 4
local content_cfg = {
    [1] = "activity_Marionette_ill_001",
    [2] = "activity_Marionette_ill_002",
    [3] = "activity_Marionette_ill_003",
    [4] = "activity_Marionette_ill_004",
}

function M:ctor()
    
end

function M:OnInit(viewGo)

    local uiElemsBinder = self.uiElemsBinder
    self.guide_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitGuide, self.OnUpdateGuide, self)
    self.guide_list_view:SetCenterOnFun(uiElemsBinder.swipe, self.OnCenterOn)
    self.cur_page = 1
    self:RefreshUI()
end

function M:OnShow()
    self.guide_list_view:UpdateListData({1,2,3,4})
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftBtn, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightBtn, self.OnClickRight)
end

function M:OnInitGuide(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    return item_info
end

function M:OnUpdateGuide(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    for k,v in pairs(elemsBinder.pages) do
        if k == data_idx then
            v:SetActive(true)
        else
            v:SetActive(false)
        end
    end

end

function M:OnCenterOn(item_info, idx)

    self.cur_page = idx
    self:RefreshUI()
end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:ChangePage(x)
    if x > 0 then
        self:OnClickLeft()
    else
        self:OnClickRight()
    end
end


function M:OnClickClose()

    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickLeft()

    self.cur_page = self.cur_page - 1
    if self.cur_page <= 1 then
        self.cur_page = 1
    end
    self.guide_list_view:SmoothScrollTo(self.cur_page)
    self:RefreshUI()
end

function M:OnClickRight()
    self.cur_page = self.cur_page + 1
    if self.cur_page >= max_page then
        self.cur_page = max_page
    end
    self.guide_list_view:SmoothScrollTo(self.cur_page)
    self:RefreshUI()
end

function M:RefreshUI()
    local uiElemsBinder = self.uiElemsBinder
    for idx,v in ipairs(uiElemsBinder.dots or {}) do
        local page = uiElemsBinder.pages[idx]
        if idx == self.cur_page then
            v:SetActive(true)
            page:SetActive(true)
        else
            v:SetActive(false)
            page:SetActive(false)
        end
    end

    if self.cur_page >= max_page then
        uiElemsBinder.rightBtn:SetActive(false)
    else
        uiElemsBinder.rightBtn:SetActive(true)
    end

    if self.cur_page <= 1 then
        uiElemsBinder.leftBtn:SetActive(false)
    else
        uiElemsBinder.leftBtn:SetActive(true)
    end
    uiElemsBinder.title.text = string.format("%s (%s/%s)",i18NStr.activity_Marionette_title_004,self.cur_page,max_page)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    for idx,v in ipairs(uiElemsBinder.pages or {}) do
        local ele = CommonHelper.GetUIElemBinder(v)
        if ele.content then
            ele.content.text = i18NStr[content_cfg[idx]]
        end
        if ele.rewardTxt then
            ele.rewardTxt.text = i18NStr.ACT_WV_REWARDS_2
        end

    end
end

return M