--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/08/5 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local M = class(UIViewBase)


local guide_pages = {

    {
        poster = "center_image_1",
        content = "act_gh_cook_rules_title_01",
        lan = false,
    },
    {
        poster = "center_image_2",
        content = "act_gh_cook_rules_title_02",
        lan = false,
    },
    {
        poster = "center_image_3",
        content = "act_gh_cook_rules_title_03",
        lan = true,
    },
    {
        poster = "center_image_4",
        content = "act_gh_cook_rules_title_04",
        lan = false,
    },
    {
        poster = "center_image_5",
        content = "act_gh_cook_rules_title_05",
        lan = true,
    },
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.cur_idx = 1
    self.maxPage = 0
    self.call_back = nil
    self.guide_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitGuide, self.OnUpdateGuide, self)
    self.guide_list_view:SetCenterOnFun(uiElemsBinder.swip, self.OnCenterOn)
end

function M:OnShow(call_back)
    local uiElemsBinder = self.uiElemsBinder
    self.call_back = call_back
    self.guide_list_view:UpdateListData(guide_pages)
    self.maxPage = #guide_pages
    uiElemsBinder.title.text = string.format(i18NStr.act_gh_cook_rules_title,self.cur_idx,self.maxPage)
    self:RefreshInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftBtn, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightBtn, self.OnClickRight)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    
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
    if data.lan then
        local spr = LocalizationUtil.GetLanSprite(data.poster, "SuShiMiniGameGuide", self.uiResLoaderCmptCache)
        elemsBinder.poster.sprite = spr
        elemsBinder.poster:SetNativeSize()
    else
        elemsBinder.poster:SetNativeSize()
        elemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SuShiMiniGameGuide",data.poster)
    end
    elemsBinder.content.text = i18NStr[data.content]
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

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end


return M