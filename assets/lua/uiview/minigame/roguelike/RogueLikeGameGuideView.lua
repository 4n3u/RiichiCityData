--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/12/11 10:48:42
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local M          = class(UIViewBase)
local MaxPage    = 5

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.binders = {}
    for k,go in pairs(uiElemsBinder.pages or {}) do
        local elemsBinder = CommonHelper.GetUIElemBinder(go)
        table.insert(self.binders,elemsBinder)
    end

    self.guide_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitGuide, self.OnUpdateGuide, self)
    self.guide_list_view:SetCenterOnFun(uiElemsBinder.swipe, self.OnCenterOn)

    self.show_idx = 1
    self.call_back = nil
end

function M:OnShow(call_back)
    self.guide_list_view:UpdateListData({1,2,3,4,5})
    self.call_back = call_back
    self:RefreshPageInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightBtn, self.OnClickRight)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftBtn, self.OnClickLeft)
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClose()

end
--界面销毁
function M:OnDestroy()

end


function M:OnCenterOn(item_info, idx)
    self.show_idx = idx
   
    self:RefreshPageInfo()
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


function M:OnClickClose()
    self:Close()
    if self.call_back then
        self.call_back()
    end
end

function M:OnClickRight()
    self.show_idx = self.show_idx + 1
    if self.show_idx > MaxPage then
        self.show_idx = 1
    end
    self.guide_list_view:SmoothScrollTo(self.show_idx)
    self:RefreshPageInfo()
end

function M:OnClickLeft()
    self.show_idx = self.show_idx - 1
    if self.show_idx <=0 then
        self.show_idx = MaxPage
    end
    self.guide_list_view:SmoothScrollTo(self.show_idx)
    self:RefreshPageInfo()
end

function M:RefreshPageInfo()
    local uiElemsBinder = self.uiElemsBinder

    if self.show_idx >= MaxPage then
        uiElemsBinder.rightBtn:SetActive(false)
    else
        uiElemsBinder.rightBtn:SetActive(true)
    end

    if self.show_idx <= 1 then
        uiElemsBinder.leftBtn:SetActive(false)
    else
        uiElemsBinder.leftBtn:SetActive(true)
    end
    uiElemsBinder.title.text = string.format(i18NStr.activity_3anniv_game_guidelines_013,self.show_idx,MaxPage)
end

function M:UpdateLanguage()
  
    local binder1 = self.binders[1]
    binder1.text.text = i18NStr.activity_3anniv_game_guidelines_001
    local binder2 = self.binders[2]
    binder2.name1.text = i18NStr.activity_3anniv_game_guidelines_002
    binder2.name2.text = i18NStr.activity_3anniv_game_guidelines_003
    binder2.desc1.text = i18NStr.activity_3anniv_game_guidelines_004
    binder2.desc2.text = i18NStr.activity_3anniv_game_guidelines_005
    binder2.desc3.text = i18NStr.activity_3anniv_game_guidelines_006
    binder2.desc4.text = i18NStr.activity_3anniv_game_guidelines_007
    binder2.title2.text = i18NStr.activity_3anniv_game_guidelines_014

    local binder3 = self.binders[3]
    binder3.desc2.text = i18NStr.activity_3anniv_game_guidelines_009
    binder3.desc1.text = i18NStr.activity_3anniv_game_guidelines_008
    
    local binder4 = self.binders[4]
    binder4.desc1.text = i18NStr.activity_3anniv_game_guidelines_010
    binder4.desc2.text = i18NStr.activity_3anniv_game_guidelines_011
    binder4.desc3.text = i18NStr.activity_3anniv_game_guidelines_012

    local icons = {
        [1] = 1,
        [2] = 4,
        [3] = 5,
        [4] = 6,
        [5] = 7,
        [6] = 8,
        [7] = 9
    }
    local binder5 = self.binders[5]
    for k,go in pairs(binder5.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.icon.sprite = self.uiResLoaderCmptCache:LoadRogueLikeGoodsIcon(icons[k])
        ele.name.text = i18NStr["activity_3anniv_game_item_00"..k]
        ele.desc.text = i18NStr["activity_3anniv_game_item_explain_00"..k]
    end
end

return M
