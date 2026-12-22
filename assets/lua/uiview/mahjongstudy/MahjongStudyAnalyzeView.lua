--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/5 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local AnalyzePage1 = require "UIView/MahjongStudy/AnalyzePage1"
local AnalyzePage2 = require "UIView/MahjongStudy/AnalyzePage2"
local AnalyzePage3 = require "UIView/MahjongStudy/AnalyzePage3"
local AnalyzePage4 = require "UIView/MahjongStudy/AnalyzePage4"
local AnalyzePage5 = require "UIView/MahjongStudy/AnalyzePage5"
local AnalyzePage6 = require "UIView/MahjongStudy/AnalyzePage6"
local AnalyzePage7 = require "UIView/MahjongStudy/AnalyzePage7"
local AnalyzePage8 = require "UIView/MahjongStudy/AnalyzePage8"
local AnalyzePage9 = require "UIView/MahjongStudy/AnalyzePage9"

local PagesIns = {
    [1] = AnalyzePage1,
    [2] = AnalyzePage2,
    [3] = AnalyzePage3,
    [4] = AnalyzePage4,
    [5] = AnalyzePage5,
    [6] = AnalyzePage6,
    [7] = AnalyzePage7,
    [8] = AnalyzePage8,
    [9] = AnalyzePage9,
}


local M          = class(UIViewBase)

function M:ctor()


end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.pages = uiElemsBinder.pages
end

function M:OnShow(analyze,data,answer_data)
    local an_idx = analyze

    if an_idx == 11 then
        local ins_class = PagesIns[9]
        local page = ins_class.new(self.pages[9],self.uiResLoaderCmptCache,self)
        page:SetData(an_idx,answer_data)
        page:SetActive(true)
    elseif an_idx >= 8 then
        local ins_class = PagesIns[8]
        local page = ins_class.new(self.pages[8],self.uiResLoaderCmptCache,self)
        page:SetData(an_idx,data)
        page:SetActive(true)
    else
        local ins_class = PagesIns[an_idx]
        local page = ins_class.new(self.pages[an_idx],self.uiResLoaderCmptCache,self)
        page:SetData(data)
        page:SetActive(true)
    end 
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("MSAP_close") 
    self:DelayClose(0.3)
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.ai_study_mahjong_learning_explanation_title
end

return M
