local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"

local M = class(UIViewBase)

local tab_clolors = {
    Color.New(153 / 255, 122 / 255, 188 / 255, 1),
    Color.New(1, 1, 1, 1),
}

local tabNames = {i18NStr.Seventeen_Steps_Rule_Label_2,i18NStr.Seventeen_Steps_Rule_Label_1}

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local tabCount = #tabNames
    local tabList = {}
    for i=1,tabCount do
        if i == 1 then
            table.insert(tabList,self.uiElemsBinder.tab)
        else
            local tabGo = FunctionUtil.newObject(self.uiElemsBinder.tab, self.uiElemsBinder.tabList)
            table.insert(tabList,tabGo)
        end
    end
    self.tab_comp = MultiToggleComp.new(tabList, self.typeIndex, tab_clolors, self.OnTabChange, self)
    self.tab_comp:UpdateName(tabNames,tabCount)
end


function M:OnTabChange(index,preSelectIdx)
    self.typeIndex = index
    for i,panelGo in pairs(self.uiElemsBinder.panelList) do
        panelGo:SetActive(index == i)
    end
end

function M:OnShow(data)
    self.tab_comp:SetSelect(1);
    self:OnTabChange(1)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnClickClose)
end

function M:OnClickClose()
    self:Close()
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    local tabNames = {i18NStr.Seventeen_Steps_Rule_Label_2,i18NStr.Seventeen_Steps_Rule_Label_1}
    self.tab_comp:UpdateName(tabNames,#tabNames)
end

return M