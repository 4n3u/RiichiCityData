--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/7/5 11:51:57
    Comment: 
]]
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local sub_tab_colors = {
    Color.New(1, 1, 1, 1),
    Color.New(209 / 255, 209 / 255, 249 / 255, 1),
}

local link_color = Color.New(23/ 255, 134 / 255, 219 / 255)

local itemsMap = {10038,13004,11024}

local idx_to_url = {
    [1] = "https://mahjong-saikyosen.com/",
    [2] = "https://mahjong-saikyosen.com/?page_id=383#kts",
    [3] = "riichicitysupport@mahjong-jp.com",
}

local sub_tab_names =
{
    [1] = i18NStr.ACT_SAIKYOUSEN_RULE_TAB1,
    [2] = i18NStr.ACT_SAIKYOUSEN_RULE_TAB2,
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.sub_tab_comp = MultiToggleComp.new(uiElemsBinder.tabs, 1, sub_tab_colors, self.OnSubTabChange, self)
    self.sub_tab_comp:UpdateName(sub_tab_names)
end

function M:OnShow()
    self:OnSubTabChange(1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    for index,itemGo in pairs(uiElemsBinder.itemList) do
        UITools.AddSelfClickHandle(self, itemGo, self.OnClickItemGo,index)
    end
    for _, content in ipairs(uiElemsBinder.content_list) do
        UITools.AddSelfUrlClick(self,content, self.OnClickTxt, link_color)
        UITools.AddSelfEmailClick(self,content, self.OnEmailClick, link_color)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnSubTabChange(idx, pre_select_idx)
    self.curSelectIndex = idx
    if self.curSelectIndex == 1 then
        self.uiElemsBinder.conentList[1]:SetActive(true)
        self.uiElemsBinder.conentList[2]:SetActive(false)
    elseif self.curSelectIndex == 2 then
        self.uiElemsBinder.conentList[1]:SetActive(false)
        self.uiElemsBinder.conentList[2]:SetActive(true)
    end
end

function M:OnClickItemGo(go,index)
    if index == 2 then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, itemsMap[index], go.transform.position)
    else
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemsMap[index], num = 1}, go.transform.position)
    end
end

function M:OnClickTxt(url)
    csharp.Application.OpenURL(url)
    --[[if idx == 3 then
        csharp.NativeBridge.CopyTextToClipboard(idx_to_url[idx])
        CommonHelper.ShowTips(i18NStr.CONTACT_COPY_TIPS)
    else
        csharp.Application.OpenURL(idx_to_url[idx])
    end]]
end

function M:OnEmailClick(email)
    csharp.NativeBridge.CopyTextToClipboard(email)
    CommonHelper.ShowTips(i18NStr.NOTICE_COPY_EMAIL_TIPS)
end

function M:OnClickClose()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    uiElemsBinder.content_list[1].text = i18NStr.ACT_SAIKYOUSEN_RULE_TAB1_SUBTITLE_2_TEXT
    uiElemsBinder.content_list[2].text = i18NStr.ACT_SAIKYOUSEN_RULE_TAB1_SUBTITLE_6_TEXT
    uiElemsBinder.content_list[3].text = i18NStr.ACT_SAIKYOUSEN_RULE_TAB1_SUBTITLE_7_TEXT
end

return M
