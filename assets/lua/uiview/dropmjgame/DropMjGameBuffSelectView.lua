local SimpleListView = require "UIView.Common.SimpleListView"

local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    self.buffListView = SimpleListView.new(self.uiElemsBinder.buffItemGroup, self.uiElemsBinder.buffItemPrefab, self.OnInitBuffItem, self.OnUpdateBuffItem, self)
end

function M:OnShow(buffs, isShowTips, fnCallback)
    self.fnCallback = fnCallback

    self.uiElemsBinder.animRoot:Update(0)
    self.uiElemsBinder.tips:SetActive(isShowTips)
    self.buffListView:UpdateListData(buffs)

    self:SetPopViewActive(true)
end

function M:SetPopViewActive(isShow)
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.buffs:SetActive(isShow)
    uiElemsBinder.hideBtn:SetActive(isShow)
    uiElemsBinder.showBtn:SetActive(not isShow)

    uiElemsBinder.mask:SetActive(isShow)
    uiElemsBinder.hideMask:SetActive(not isShow)
end

function M:OnInitBuffItem(itemInfo, params, index)

end

function M:OnUpdateBuffItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    local conf = DropMjGameHelper.Buff_Config[data.buffType]

    elemsBinder.buffNameText.text = i18NStr[conf.buffItemName]

    local desc = nil
    local isMax = data.debuffLayer >= conf.debuffMaxLayer
    if isMax then
        desc = string.format(i18NStr[conf.desc], data.curValue)
    else
        local isEngLan = LocalizationUtil.GetLanguage() == LanguageType.English
        if isEngLan and conf.overturnDescValue then
            desc = string.format(i18NStr[conf.buffItemDesc], data.nextValue, data.curValue)
        else
            desc = string.format(i18NStr[conf.buffItemDesc], data.curValue, data.nextValue)
        end
    end
    self:SetGray(itemInfo.elemsBinder.grayObjs, isMax)
    itemInfo.elemsBinder.buffDescText.text = desc

    UITools.AddSelfClickHandleSafe(self, elemsBinder.getBtn, self.OnClickClose, data)
end

function M:SetGray(objs, isGray)
    for i, v in ipairs(objs) do
        v.material = isGray and self.uiElemsBinder.greyMat or nil
    end
end

function M:OnClickClose(go, data)
    local conf = DropMjGameHelper.Buff_Config[data.buffType]
    if data.debuffLayer >= conf.debuffMaxLayer then
        return
    end

    if self.fnCallback then
        self.fnCallback(data.buffType)
        self.fnCallback = nil
    end
    self:Close()
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.hideBtn, self.OnShowOrHideBtnClick, false)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.showBtn, self.OnShowOrHideBtnClick, true)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnShowOrHideBtnClick(go, isShow)
    self:SetPopViewActive(isShow)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    local isEngLan = LocalizationUtil.GetLanguage() == LanguageType.English
    local sizeIndex = isEngLan and 2 or 1
    self.uiElemsBinder.tipsTrans.sizeDelta = self.uiElemsBinder.tipsBgSize[sizeIndex]
end

return M