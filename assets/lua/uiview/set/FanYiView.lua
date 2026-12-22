--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/17 19:31:12
    Comment: 番役型一览
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local M = class(UIViewBase)
local tab_clolors = {
    Color.New(246 / 255, 241 / 255, 1, 1),
    Color.New(163 / 255, 173 / 255, 224 / 255, 1),
}

local log_event = {
    [1] = "homepage3_help_yaku_noyaku_click",
    [2] = "homepage3_help_yaku_1han_click",
    [3] = "homepage3_help_yaku_2han_click",
    [4] = "homepage3_help_yaku_3han_click",
    [5] = "homepage3_help_yaku_yakuman_click",
    [6] = "homepage3_help_yaku_2yakuman_click",
    [7] = "homepage3_help_yaku_ryuukyoku_click",
}

function M:ctor()
    self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.tab_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 1, tab_clolors, self.OnTabChange, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    if self.cur_select_tab_idx ~= nil then
        self:OnTabChange(self.cur_select_tab_idx)
    else
        self:OnTabChange(1)
    end
    local eventStr = UIHelper.CreateEventKey("yaku_han");
    CommonHelper.GameFlowLog(eventStr);
end


--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    CommonHelper.GameFlowLog("homepage3_help_yaku_close_click")
end

--界面销毁
function M:OnDestroy()
    self.cur_select_tab_idx = nil
end

function M:OnTabChange(idx, pre_select_idx)
    self.cur_select_tab_idx = idx
    if pre_select_idx ~= nil then
        self.uiElemsBinder.panels[pre_select_idx]:SetActive(false)
    end
    self.uiElemsBinder.panels[idx]:SetActive(true)
    --self.uiElemsBinder.scrollView:SmoothScrollTo(1)
    self.uiElemsBinder.scrollView.verticalNormalizedPosition = 1
    local log_ev = log_event[idx]
    if log_ev then
        CommonHelper.GameFlowLog(log_ev)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
--[[    local tab_names = {}
    for i = 1, 7 do
        tab_names[i] = i18NStr["SET_YI_TAB_NAME_" .. i]
    end
    self.tab_comp:UpdateName(tab_names)]]

    local panels = uiElemsBinder.panels
    local elemsBinder1 = CommonHelper.GetUIElemBinder(panels[1])
    elemsBinder1.content_title_1.text = i18NStr.SET_YI_BAO_NAME
    elemsBinder1.content_title_2.text = i18NStr.SET_YI_LI_BAO_NAME
    for i = 1, 7 do
        elemsBinder1.tile_names1[i].text = i18NStr["sound_name_100" .. i]
        elemsBinder1.tile_names2[i].text = i18NStr["sound_name_100" .. i]
    end
    local elemsBinder2 = CommonHelper.GetUIElemBinder(panels[2])
    elemsBinder2.desk_des1.text = i18NStr.SET_DESK_TIPS_1
    elemsBinder2.desk_test2.text = i18NStr.SET_DESK_TIPS_2

    for _, panel in ipairs(uiElemsBinder.panels) do
        local elemsBinder = CommonHelper.GetUIElemBinder(panel)
        for idx, txt in ipairs(elemsBinder.text_list) do
            txt.text = i18NStr[string.format("SET_YI_NAME_%s_%s", _, idx)]
        end
    end
end

return M
