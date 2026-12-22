--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIListView = require "UIView/Common/UIListView"
local SimpleListView = require "UIView.Common.SimpleListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local tabNames = {i18NStr.study_lexicon_tab,i18NStr.study_lexicon_tab1,i18NStr.study_lexicon_tab2,i18NStr.study_lexicon_tab3,i18NStr.study_lexicon_tab4,i18NStr.study_lexicon_tab5}

local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(169/255, 193/255, 212/255, 1),
}

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MahjongGlossaryViewBinder
---@field tabItem UnityEngine.GameObject
---@field searchBtn UnityEngine.GameObject
---@field delectBtn UnityEngine.GameObject
---@field buttonTabItem UnityEngine.GameObject
---@field wordItem UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field tabListContent UnityEngine.RectTransform
---@field searchInputField UnityEngine.UI.InputField
---@field buttonTabList UnityEngine.RectTransform
---@field detailContent UnityEngine.RectTransform
---@field glossaryText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type MahjongGlossaryViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    local uiElemsBinder = self.uiElemsBinder
    self.glossaryTabList = SimpleListView.new(uiElemsBinder.tabListContent, uiElemsBinder.tabItem, self.OnInitTabItem, self.OnUpdateTabItem, self)
    self.curSelectButtonTab = EnumDefine.GlossaryType.All
    local tabCount = #tabNames
    local tabList = {}
    for i=1,tabCount do
        if i == 1 then
            table.insert(tabList,uiElemsBinder.buttonTabItem)
        else
            local tabGo = FunctionUtil.newObject(uiElemsBinder.buttonTabItem, uiElemsBinder.buttonTabList)
            table.insert(tabList,tabGo)
        end
    end
    self.buttonTabList = MultiToggleComp.new(tabList, self.curSelectButtonTab, tab_clolors, self.OnTabChange, self)
    self.buttonTabList:UpdateName(tabNames)

    self.wordItemList = SimpleListView.new(uiElemsBinder.detailContent, uiElemsBinder.wordItem, self.OnInitWordItem, self.OnUpdateWordItem, self)
    ---@type MahjongGlossaryModel
    self.mahjongGlossaryModel = GameModules.ModelMgr:GetModel(EModelType.MahjongGlossaryModel)

    --self.curSelectGlissaryId = nil
    self.mahjongGlossaryModel:InitGlossaryLibrary()

    --[[self.uiElemsBinder.glossaryScrollRectView.onValueChanged:AddListener(
            function(index)
                csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.detailContent)
            end
    )]]
end

function M:OnShow(jumpGlossaryId)
    if jumpGlossaryId then
        self.curSelectGlissaryId = jumpGlossaryId
    end
    self.timerTable = TimerTable.new()
    self:OnTabChange(EnumDefine.GlossaryType.All)
    self.buttonTabList:SetSelect(EnumDefine.GlossaryType.All)
	CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewLexicon)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.searchBtn,self.OnClickSearchBtn)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.delectBtn,self.OnClickDelectBtn)

    Event.AddSelfListener(self,InternalEvt.jumpToGlossaryId,self.OnJumpToGlossaryId)

    UITools.AddInputValueChange(self.uiElemsBinder.searchInputField.gameObject,function(value)
        self:OnInputChange(self.uiElemsBinder.searchInputField)
    end)
end


function M:OnInputChange(input)
    if self.notRefershSearch then
        self.notRefershSearch = false
        return
    end
    local arg = input.text
    if self.searchDelayTimer ~= nil then
        self.searchDelayTimer:Stop()
        self.searchDelayTimer = nil
    end
    self.curSearchStr = arg
    if arg ~= "" then
        self.searchDelayTimer = self.timerTable:Append(function()
            self:RefershLeftTabShow(self.curSearchStr)
        end,0.8,1)
    else
        self:RefershLeftTabShow()
        self:DelayScrollToCurGlissaryId()
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefershLeftTabShow(searchStr)
    if not self.mahjongGlossaryModel:IsNull(searchStr) then
        local searchListData = self.mahjongGlossaryModel:CheckMatchStr(searchStr,self.curSelectButtonTab)
        --搜索版刷新
        self.curSearchListData = searchListData
    else
        self.curSearchListData = self.mahjongGlossaryModel:GetCfgDataByType(self.curSelectButtonTab)
    end
    local findId = false
    local isScrollToFirst = false
    for i,data in pairs(self.curSearchListData) do
        if self.curSelectGlissaryId == data.cfgId then
            findId = true
            break
        end
    end
    if not findId then
        if self.curSearchListData[1] then
            self.curSelectGlissaryId = self.curSearchListData[1].cfgId
            isScrollToFirst = true
        else
            self.curSelectGlissaryId = nil
        end
    end
    self.glossaryTabList:UpdateListData(self.curSearchListData)
    if isScrollToFirst then
        self.glossaryTabList:ScrollTo(1)
    end
    local glossaryCount = #self.curSearchListData
    self.uiElemsBinder.glossaryText.text = string.format(i18NStr.study_lexicon_content_text,glossaryCount)

    self:RefershConentShow()
end

function M:RefershConentShow()
    if self.curSelectGlissaryId == nil then
        self.uiElemsBinder.glossaryScrollView:SetActive(false)
        self.uiElemsBinder.emptyShow:SetActive(true)
    else
        self.uiElemsBinder.glossaryScrollView:SetActive(true)
        self.uiElemsBinder.emptyShow:SetActive(false)
        local conentStr = i18NStr["study_lexicon_text_dictionary_" .. self.curSelectGlissaryId]
        --local conentStr = "<#Jump@2_2@外部跳转2#>第二段\n第三段<#Jump@2_1@外部跳转1#>\n第四段<#Picture@1-dictionary_2#>第五段<#Jump@1_55@内部跳转55#>\n第六段<#Jump@1_90@内部跳转90#>\n第七段<#Jump@2_3@外部跳转3#>\n第八段<#Jump@2_4@外部跳转4#>阿瓦倒萨"
        --self.uiResLoaderCmptCache:LoadSingleSprite("MahjongGlossaryIcon", res_name)
        ---@type GlossaryConentData[]
        local conentDatas = self.mahjongGlossaryModel:TransGlossaryStr(conentStr)
        ---@type GlossaryConentData
        local conentData = {}
        conentData.type = 3
        conentData.titleStr = i18NStr["study_lexicon_title_dictionary_"..self.curSelectGlissaryId]
        table.insert(conentDatas,1,conentData)
        self.wordItemList:UpdateListData(conentDatas)
        self.wordItemList:ScrollTo(1)
    end
    CommonHelper.GameFlowLog("homepage3_help_lexicon_dictionary_display",self.curSelectGlissaryId)
end

function M:OnInitWordItem(item_info)
    local elemsBinder = item_info.elemsBinder

end

---@param data GlossaryConentData
function M:OnUpdateWordItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local wordType = data.type
    elemsBinder.title:SetActive(wordType == 3)
    elemsBinder.conentImg:SetActive(wordType == 2)
    elemsBinder.conentText:SetActive(wordType == 1)
    if wordType == 1 then
        elemsBinder.wordText.text = data.conentText
        elemsBinder.wordText.fnOnHrefClick = function(funName,paramStr)
            if self.curSearchStr ~= "" or self.curSearchStr == nil then
                --self.notRefershSearch = true
            end
            --self:OnClickDelectBtn()
            self.mahjongGlossaryModel:JumpToFun(funName,paramStr)
        end
    elseif wordType == 2 then
        if data.pictureType == "1" then
            elemsBinder.wordImg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite("MahjongGlossaryIcon", data.picturePath)
        elseif data.pictureType == "2" then
            elemsBinder.wordImg.sprite = LocalizationUtil.LoadSingleLanSprite(data.picturePath, "MahjongGlossaryIcon", self.uiResLoaderCmptCache)
        end
        elemsBinder.wordImg:SetNativeSize()
    elseif wordType == 3 then
        --local titleStr = LuaUtil.ReplaceSpaceComplete(data.titleStr)
        local titleStr = string.gsub(data.titleStr, "\n", "\u{00A0}")
        elemsBinder.titleText.text = titleStr
    end
end


function M:OnClickItemBtn(itemGo,item_info)
    if self.curSelectGlissaryId == item_info.data.cfgId then
        return
    end
    self.curSelectGlissaryId = item_info.data.cfgId
    self:RefershLeftTabShow(self.curSearchStr)
end

function M:OnInitTabItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.itemBtn, self.OnClickItemBtn, item_info)
end

function M:OnUpdateTabItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.selectBg:SetActive(self.curSelectGlissaryId == data.cfgId)
    elemsBinder.text.text = data.glossaryName

end

function M:ScrollToCurGlissaryId()
    if self.curSelectGlissaryId then
        local scrollIndex = 1
        for i,data in pairs(self.curSearchListData) do
            if data.cfgId == self.curSelectGlissaryId then
                scrollIndex = i
                break
            end
        end
        self.glossaryTabList:ScrollTo(scrollIndex)
    end
end

function M:DelayScrollToCurGlissaryId()
    self.timerTable:Append(function()
        self:ScrollToCurGlissaryId()
    end,0.02,1)
end

function M:OnTabChange(idx, pre_select_idx)
    self.curSelectButtonTab = idx
    self:RefershLeftTabShow(self.curSearchStr)
    self:DelayScrollToCurGlissaryId()
    if self.curSelectButtonTab == 1 then
        CommonHelper.GameFlowLog("homepage3_help_lexicon_tab_1_click")
    elseif self.curSelectButtonTab == 2 then
        CommonHelper.GameFlowLog("homepage3_help_lexicon_tab_2_click")
    elseif self.curSelectButtonTab == 3 then
        CommonHelper.GameFlowLog("homepage3_help_lexicon_tab_3_click")
    elseif self.curSelectButtonTab == 4 then
        CommonHelper.GameFlowLog("homepage3_help_lexicon_tab_4_click")
    elseif self.curSelectButtonTab == 5 then
        CommonHelper.GameFlowLog("homepage3_help_lexicon_tab_5_click")
    elseif self.curSelectButtonTab == 6 then
        CommonHelper.GameFlowLog("homepage3_help_lexicon_tab_6_click")
    end
end

function M:OnClose()
    if self.searchDelayTimer ~= nil then
        self.searchDelayTimer:Stop()
        self.searchDelayTimer = nil
    end

    self.curSearchStr = nil
end

function M:OnClickSearchBtn()

end

function M:OnClickDelectBtn()
    self.curSearchStr = ""
    self.uiElemsBinder.searchInputField.text = ""
end

function M:OnJumpToGlossaryId(id)
    self.curSelectGlissaryId = id
    self.curSelectButtonTab = EnumDefine.GlossaryType.All
    self.buttonTabList:SetSelect(self.curSelectButtonTab)
    self:RefershLeftTabShow()
    self:DelayScrollToCurGlissaryId()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    local tabNames = {i18NStr.study_lexicon_tab,i18NStr.study_lexicon_tab1,i18NStr.study_lexicon_tab2,i18NStr.study_lexicon_tab3,i18NStr.study_lexicon_tab4,i18NStr.study_lexicon_tab5}
    self.buttonTabList:UpdateName(tabNames)
    self.uiElemsBinder.searchInputField.placeholder.text = i18NStr.study_lexicon_search_1_text
end

return M
