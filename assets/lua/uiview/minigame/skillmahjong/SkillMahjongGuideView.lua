--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/07/5 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local M = class(UIViewBase)

local guide_pages = {

    {
        poster = "yindao_tu1",
        content = "act_4anniv_game_guidelines_001",
        lan = false,
    },
    {
        poster = "yindao_tu2",
        content = "act_4anniv_game_guidelines_002",
        lan = false,
    },
    {
        poster = "yindao_tu3",
        content = "act_4anniv_game_guidelines_003",
        lan = false,
    },
    {
        poster = "yindao_tu4",
        content = "act_4anniv_game_guidelines_006",
        lan = false,
    },
    {
        poster = "yindao_tu5",
        content = "act_4anniv_game_guidelines_004",
        lan = false,
    },
    {
        poster = "yindao_tu6",
        content = "act_4anniv_game_guidelines_005",
        lan = false,
    },
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.cur_idx              = 1
    self.maxPage              = 0
    self.call_back            = nil
    self.dots_eles            = {}

    for k,go in pairs(uiElemsBinder.dots or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.dots_eles,ele)
    end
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
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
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
        local spr = LocalizationUtil.GetLanSprite(data.poster, "SkillMahjongGuide", self.uiResLoaderCmptCache)
        elemsBinder.poster.sprite = spr
        elemsBinder.poster:SetNativeSize()
    else
        elemsBinder.poster:SetNativeSize()
        elemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SkillMahjongGuide",data.poster)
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
    uiElemsBinder.title.text = string.format("%s (%s/%s)",i18NStr.activity_bunny_tip_006,self.cur_idx,self.maxPage)

    for k,ele in pairs(self.dots_eles or {}) do
        if k == self.cur_idx then
            ele.select:SetActive(true)
        else
            ele.select:SetActive(false)
        end
    end

end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.leftTxt.text = i18NStr.act_4anniv_game_btn_025
    uiElemsBinder.rightTxt.text = i18NStr.GUIDE_CONTINUE
end


return M