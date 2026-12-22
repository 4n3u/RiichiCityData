local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"

---@class ActivityCyberpunkGuideView:UIViewBase
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityCyberpunkGuideViewBinder
---@field mask UnityEngine.GameObject
---@field closeButton UnityEngine.GameObject
---@field titleText UnityEngine.UI.Text
---@field listView UnityEngine.UI.ListView
---@field swip UnityEngine.UI.ListViewSwipeHandler
function M:OnBindVariable()
    ---@type ActivityCyberpunkGuideViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.dots = {}
    for _, go in ipairs(self.uiElemsBinder.dots or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.dots, ele)
    end
    self.curIndex = 1
    self.maxIndex = #self.dots
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeButton,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftBtn, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightBtn, self.OnClickRight)

    self.guideList = UIListView.new(uiElemsBinder.listView, self.OnInitGuide, self.OnUpdateGuide, self)
    self.guideList:SetCenterOnFun(uiElemsBinder.swip, self.OnCenterOn)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnShow()
    self.guideList:UpdateListData({ 1, 2, 3 })
    self:RefreshInfo()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

--region 注册事件

function M:OnClickClose()
    self:Close()
end

function M:OnClickLeft()
    if self.curIndex >= 1 then
        self.curIndex = self.curIndex - 1
    end
    self.guideList:SmoothScrollTo(self.curIndex)
    self:RefreshInfo()
end

function M:OnClickRight()
    if self.curIndex < self.maxIndex then
        self.curIndex = self.curIndex + 1
    end
    self.guideList:SmoothScrollTo(self.curIndex)
    self:RefreshInfo()
end

--endregion

function M:OnInitGuide(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    return item_info
end

function M:OnUpdateGuide(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder

    for i, v in ipairs(elemsBinder.infos) do
        v:SetActive(i == data_idx)
    end

    LocalizationUtil.UpdateUILanguage(elemsBinder)
end

function M:OnCenterOn(item_info, idx)
    self.curIndex = idx
    self:RefreshInfo()
end

function M:RefreshInfo()
    local uiElemsBinder = self.uiElemsBinder
    for _, ele in pairs(self.dots or {}) do
        ele.select:SetActive(_ == self.curIndex)
        ele.normal:SetActive(_ ~= self.curIndex)
    end
    uiElemsBinder.titleText.text = string.format(i18NStr.sg_activity_tips_game_title_2, self.curIndex, self.maxIndex)
    uiElemsBinder.leftBtn:SetActive(self.curIndex > 1)
    uiElemsBinder.rightBtn:SetActive(self.curIndex < self.maxIndex)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
