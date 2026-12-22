--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2023/1/9 16:08:44
    Comment: 年度报告 关键词选择
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local annual_keyid_to_bgidx = Configuration.annual_keyid_to_bgidx

local function get_keyword_name(id, report_data)
    local name = i18NStr["ANNUAL_KEYWORDS_NAME_" .. id]
    if id == 23 then
        --取最高段位
        local highestPhase = 0
        for k, v in ipairs(report_data.stageInfoList) do
            if v.highestPhase ~= nil and v.highestPhase > highestPhase then
                highestPhase = v.highestPhase
            end
        end
        name = string.format(name, i18NStr["STAGE_NAME_" .. highestPhase])
    elseif id == 13 then
        --取最高点数
        local max_points = 0
        for k, v in ipairs(report_data.gameBiggestHuInfoList) do
            if v.points ~= nil and v.points > max_points then
                max_points = v.points
            end
        end
        name = string.format(name, max_points)
    end
    return name
end

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.world, self.OnInitItem, self.OnUpdateItem, self)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(keywordList, annual_report_data, ok_cb, selectKeywordList)
    self.ok_cb = ok_cb
    self.annual_report_data = annual_report_data
    --self.timerTable = TimerTable.new()
    if selectKeywordList == nil then
        --直接用默认的
        local mainKeyword = annual_report_data.mainKeyword
        local secondKeywordList = {}
        for i = 1, #keywordList do
            if mainKeyword ~= keywordList[i] then
                table.insert(secondKeywordList, keywordList[i])
            end
            if #secondKeywordList >= 8 then
                break
            end
        end
        selectKeywordList = secondKeywordList
    end
    --去掉第一个主关键词
    local datas = {}
    for i = 1, #keywordList do
        local keyword_data = {id = keywordList[i], is_select = false}
        table.insert(datas, keyword_data)
        for j = 1, #selectKeywordList do
            if selectKeywordList[j] == keywordList[i] then
                keyword_data.is_select = true
            end
        end
    end
    self.list_view:UpdateListData(datas)
    self.datas = datas
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.okBtn, self.OnClickOk)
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

function M:OnClickOk()
    local ok_cb = self.ok_cb
    local datas = self.datas
    self:Close()
    if ok_cb ~= nil then
        local keywordList = {}
        for k, v in ipairs(datas) do
            if v.is_select then
                table.insert(keywordList, v.id)
            end
        end
        ok_cb(keywordList)
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickItem(go, item_info)
    item_info.data.is_select = not item_info.data.is_select
    local select_num = 0
    for k, v in ipairs(self.datas) do
        if v.is_select then
            select_num = select_num + 1
        end
    end
    if select_num > 8 then
        --还原
        item_info.data.is_select = not item_info.data.is_select
        CommonHelper.ShowTips(i18NStr.ANNUAL_KEYWORDS_6)
        return
    end
    local elemsBinder = item_info.elemsBinder
    elemsBinder.select:SetActive(item_info.data.is_select)
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfButtonClick(self, elemsBinder.btn, self.OnClickItem, item_info)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.nameTxt.text = get_keyword_name(data.id, self.annual_report_data.data[1]) --i18NStr["ANNUAL_KEYWORDS_NAME_" .. data.id]
    local res_idx = annual_keyid_to_bgidx[data.id]
    elemsBinder.bg.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("AnnualReportKeyWord", string.format("activity_1stanniv_frame_keywords_bold_0%sn5", res_idx))
    elemsBinder.select:SetActive(data.is_select)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.okBtnTxt.text = i18NStr.COMMON_NAME_OK
    uiElemsBinder.tipsTxt.text = i18NStr.ANNUAL_KEYWORDS_5
end

return M
