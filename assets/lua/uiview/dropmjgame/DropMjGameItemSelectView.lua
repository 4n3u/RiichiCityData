local SimpleListView = require "UIView.Common.SimpleListView"

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    self.propListView = SimpleListView.new(self.uiElemsBinder.propItemGroup, self.uiElemsBinder.propItemPrefab, self.OnInitPropItem, self.OnUpdatePropItem, self)
end

function M:OnShow(canSelectCnt, maxSelectCnt, fnCallback)
    self.uiElemsBinder.animRoot:Update(0)

    self.selectedProps = {}
    self.canSelectCnt = canSelectCnt
    self.maxSelectCnt = maxSelectCnt
    self.fnCallback = fnCallback
    self.lastSelected = nil

    self:UpdateView()
    self:SetPopViewActive(true)
end

function M:SetPopViewActive(isShow)
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.props:SetActive(isShow)
    uiElemsBinder.hideBtn:SetActive(isShow)
    uiElemsBinder.showBtn:SetActive(not isShow)

    uiElemsBinder.mask:SetActive(isShow)
    uiElemsBinder.hideMask:SetActive(not isShow)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.skipBtn, self.OnSkipBtnClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.hideBtn, self.OnShowOrHideBtnClick, false)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.showBtn, self.OnShowOrHideBtnClick, true)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnSkipBtnClick()
    self:Close()
end

function M:OnShowOrHideBtnClick(go, isShow)
    self:SetPopViewActive(isShow)
end

function M:OnClose()
    if self.fnCallback then
        self.fnCallback(self.selectedProps)
        self.fnCallback = nil
    end
end

function M:UpdateView(isAutoClose)
    if not self:IsCanSelect() and isAutoClose then
        self:Close()
        return
    end

    self.uiElemsBinder.skipBtn.gameObject:SetActive(not self:IsCanSelect())
    self:RandomProps()
end

function M:RandomProps()
    local allProps = {}

    for k, v in pairs(Configuration.drop_mj_game_prop_config) do
        if k ~= self.lastSelected then
            table.insert(allProps, v)
        end
    end

    local props = {}
    for i = 1, 3 do
        local len = #allProps
        local index = math.random(1, len)
        table.insert(props, allProps[index])
        allProps[index] = allProps[len]
        allProps[len] = nil
    end

    self.propListView:UpdateListData(props)
end

function M:OnInitPropItem(itemInfo, params, index)

end

function M:OnUpdatePropItem(itemInfo, data, index)
    itemInfo.elemsBinder.propText.text = data.name

    itemInfo.elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DropMjGame", data.icon)
    itemInfo.elemsBinder.icon:SetNativeSize()

    UITools.AddSelfClickHandleSafe(self, itemInfo.elemsBinder.getBtn, self.OnPropItemGetClick, data)
    UITools.AddSelfClickHandleSafe(self, itemInfo.elemsBinder.icon.gameObject, self.OnPropItemClick, data)
end

function M:OnPropItemClick(go, data)
    UIHelper.ShowView(UIViewDef.DropMjGamePropItemTips, go, data)
end

function M:OnPropItemGetClick(go, data)
    if not self:IsCanSelect() then
        CommonHelper.ShowTips(i18NStr.activity_2_5anniv_tip_020)
        return
    end

    self.lastSelected = data.id
    table.insert(self.selectedProps, data)
    self:UpdateView(#self.selectedProps == self.maxSelectCnt)
end

function M:IsCanSelect()
    return #self.selectedProps < self.canSelectCnt
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M