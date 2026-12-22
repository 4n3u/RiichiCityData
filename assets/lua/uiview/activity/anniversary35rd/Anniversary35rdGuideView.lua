

--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/07/02 14:47:37
    Comment     : 3rdGuide
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local M = class(UIViewBase)

local guide_pages = {

    {
        poster = "center_neirong1",
        desc = "Fury_Waves_guide_content_1",
        content = "Fury_Waves_guide_content_1_1",
    },
    {
        poster = "center_neirong2",
        desc = "Fury_Waves_guide_content_2",
        content = "Fury_Waves_guide_content_2_1",
    },
    {
        poster = "center_neirong3",
        desc = "Fury_Waves_guide_content_3",
        content = "Fury_Waves_guide_content_3_1",
    },
    {
        poster = "center_neirong4",
        desc = "Fury_Waves_guide_content_4",
        content = "Fury_Waves_guide_content_4_1",
    },
    {
        poster = "center_neirong5",
        desc = "Fury_Waves_guide_content_5",
        content = "Fury_Waves_guide_content_5_1",
    },
    {
        poster = "center_neirong6",
        desc = "Fury_Waves_guide_content_6",
        content = "Fury_Waves_guide_content_6_1",
    },
    {
        poster = "center_neirong7",
        desc = "Fury_Waves_guide_content_7",
        content = "Fury_Waves_guide_content_7_1",
    }
}


function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.cur_idx = 1
    self.maxPage = 0
    self.call_back = nil
end

function M:OnShow(call_back)
    local uiElemsBinder = self.uiElemsBinder
    self.call_back = call_back
    self.guide_list_view:UpdateListData(guide_pages)
    self.maxPage = #guide_pages
    uiElemsBinder.title.text = string.format(i18NStr.activity_3anniv_game_guidelines_013,self.cur_idx,self.maxPage)
    self:RefreshInfo()
end
--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftBtn, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightBtn, self.OnClickRight)

    self.guide_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitGuide, self.OnUpdateGuide, self)
    self.guide_list_view:SetCenterOnFun(uiElemsBinder.swip, self.OnCenterOn)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.call_back then
        self.call_back()
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnCenterOn(item_info, idx)
    self.cur_idx = idx
    self:RefreshInfo()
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
    elemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Anniversary35rdRule",data.poster)
    elemsBinder.content.text = i18NStr[data.content]
    elemsBinder.desc.text = i18NStr[data.desc]
end

function M:OnClickLeft()
    if self.cur_idx >= 1  then
        self.cur_idx = self.cur_idx - 1
    end
    self.guide_list_view:SmoothScrollTo(self.cur_idx)
    self:RefreshInfo()
end

function M:OnClickRight()
    if self.cur_idx < self.maxPage then
        self.cur_idx = self.cur_idx + 1
    end
    self.guide_list_view:SmoothScrollTo(self.cur_idx)
    self:RefreshInfo()
end

function M:RefreshInfo()
    local uiElemsBinder = self.uiElemsBinder
    if self.cur_idx >= self.maxPage then
        uiElemsBinder.rightBtn:SetActive(false)
    else
        uiElemsBinder.rightBtn:SetActive(true)
    end

    if self.cur_idx <= 1 then
        uiElemsBinder.leftBtn:SetActive(false)
    else
        uiElemsBinder.leftBtn:SetActive(true)
    end
    uiElemsBinder.title.text = string.format(i18NStr.activity_3anniv_game_guidelines_013,self.cur_idx,self.maxPage)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
