--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local UIViewBase        = require "Modules/UIView/UIViewBase"
local SimpleListView    = require "UIView.Common.SimpleListView"
local ClubInfoPage      = require "UIView/Club/ClubInfoPage"
local ClubRecruitPage   = require "UIView/Club/ClubRecruitPage"
local ClubJobPage       = require "UIView/Club/ClubJobPage"
local ClubConditionPage = require "UIView/Club/ClubConditionPage"
local M                 = class(UIViewBase)


local menu_configs = {
    [1] = {
        tabTitle = "Club_Info",
    },
    [2] = {
        tabTitle = "Club_Manage_TAB_1"
    },
    [3] = {
        tabTitle = "Club_Manage_TAB_2"
    },
    [4] = {
        tabTitle = "Club_Manage_TAB_3"
    },
}

local menu_configs2 = {
    [1] = {
        tabTitle = "Club_Manage_TAB_1"
    },
}

local ClubRole = {
    President     = 1, -- 社长
    VicePresident = 2, -- 副社长
    Admin         = 3, -- 管理
    Member        = 4, -- 普通社员
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.tab_list_view        = SimpleListView.new(uiElemsBinder.tabCt, uiElemsBinder.tabItem, self.OnInitTabItem, self.OnUpdateTabItem, self)
    self.page_list            = {}
    self.select_page_idx      = 1
    self.per_page             = nil
    self.has_editor           = false
end

function M:OnShow()
    self.my_club_data = self.clubModel:GetMyClubData()
    if self.my_club_data == nil then
        return
    end
    local my_role = self.my_club_data.myRole
    if my_role == ClubRole.Admin then
        self.tab_list_view:UpdateListData(menu_configs2)
    else
        self.tab_list_view:UpdateListData(menu_configs)
    end

    self:ChangePage(self.select_page_idx)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    uiElemsBinder.maskEv.onPointEvent = function()
        Event.Brocast(InternalEvt.club_mask_mgr_trigger)
    end
    Event.AddSelfListener(self, NetEvt.clubEditInfo, self.OnClubEditInfo)
    Event.AddSelfListener(self, InternalEvt.club_transfer_ledder,self.OnClubTransferLedder)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.has_editor then
        self.clubModel:clubMyInfo()
    end
end

--界面销毁
function M:OnDestroy()
    for k,page in pairs(self.page_list or {}) do
        page:Destroy()
    end
    self.page_list = {}
    self.per_page = nil
end

function M:OnInitTabItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.item)
    UITools.AddSelfClickHandle(self, elemsBinder.item, self.OnClickTabItem, item_info)
end

function M:OnUpdateTabItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local is_select = self.select_page_idx == data_idx
    local color_format = is_select and "<color=#274c75>%s</color>" or "<color=#ffffff>%s</color>"
    local tab_title = i18NStr[data.tabTitle or ""] or data.tabTitle
    elemsBinder.name_txt.text = string.format(color_format,tab_title) 
    elemsBinder.select:SetActive(is_select)
end

function M:OnClickTabItem(go,item_info)
    if self.select_page_idx ~= item_info.data_idx then
        self.select_page_idx = item_info.data_idx
        self.tab_list_view:ReloadDatas()
        self:ChangePage(self.select_page_idx)
    end
end


function M:ChangePage(page_idx)
    local uiElemsBinder = self.uiElemsBinder
    local page = self.page_list[page_idx]

    if  self.my_club_data.myRole == ClubRole.Admin then
        if page_idx == 1 then
            page = ClubRecruitPage.new(uiElemsBinder.page2,self.uiResLoaderCmptCache,self)
            self.page_list[page_idx] = page
        end
    else
        if page == nil then
            if page_idx == 1 then
                page = ClubInfoPage.new(uiElemsBinder.page1,self.uiResLoaderCmptCache,self)
                self.page_list[page_idx] = page
            end
        
            if page_idx == 2 then
                page = ClubRecruitPage.new(uiElemsBinder.page2,self.uiResLoaderCmptCache,self)
                self.page_list[page_idx] = page
            end
        
            if page_idx == 3 then
                page = ClubJobPage.new(uiElemsBinder.page3,self.uiResLoaderCmptCache,self)
                self.page_list[page_idx] = page
            end
        
            if page_idx == 4 then
                page = ClubConditionPage.new(uiElemsBinder.page4,self.uiResLoaderCmptCache,self)
                self.page_list[page_idx] = page
            end
        end
    end

    if self.per_page then
        self.per_page:SetActive(false)
    end
    self.per_page = page
    page:SetActive(true)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClubTransferLedder()
    self:OnClickClose()
end

function M:OnClubEditInfo()
    self.has_editor = true
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title_txt.text = i18NStr.Club_Member_Manage
end

return M