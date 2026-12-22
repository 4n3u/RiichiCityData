--[[
    %@des
]]
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"

local subViewTab = {
    UISubViewDef.NewbieAreaMajhongUpgradeReward,
    UISubViewDef.NewbieAreaMajhongUpgradeStarted,
    UISubViewDef.NewbieAreaMajhongUpgradeSimulate,
    UISubViewDef.NewbieAreaMajhongUpgradeSimulate,
    UISubViewDef.NewbieAreaMajhongUpgradePractise
}

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class NewbieAreaMajhongUpgrageMainViewBinder
---@field closebutton UnityEngine.GameObject
---@field child UnityEngine.RectTransform

function M:OnBindVariable()
    ---@type NewbieAreaMajhongUpgrageMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.modeToggleComp = MultiToggleComp.new(self.uiElemsBinder.tabs, 1, nil, self.OnClickTogglePage, self)
    ---@type UIViewBase[]
    self.pages = {};
    ---@type NewbieAreaModel
    self.newbieAreaModel = GameModules.ModelMgr:GetModel(EModelType.NewbieAreaModel)
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
end

function M:OnClickTogglePage(idx)
    local subView = subViewTab[idx]
    local curSubView = subViewTab[self.curShowPage]
    if subView.viewName ~= curSubView.viewName then
        if self.pages[curSubView.viewName] then
            self.pages[curSubView.viewName]:Close()
        end
    end
    self.curShowPage = idx
    if self.pages[subView.viewName] == nil then
        self.pages[subView.viewName] = self:ShowChildView(self.uiElemsBinder.child,subView,idx,self.isFirstShow)
        self.pages[subView.viewName].IsDestoryOnClose = false
    else
        self.pages[subView.viewName]:Show(idx,self.isFirstShow);
    end
    self.isFirstShow = false
    CommonHelper.GameFlowLog("newby_main_mahjong_tab", idx-1)
    if idx == 1 then
        self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewbieAreaMajhongUpgradePractise","center_bottom-plate_reward")
    else
        self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewbieAreaMajhongUpgradePractise","center_bottom-plate")
    end
end

function M:GotoPage(pageIdx)
    self.modeToggleComp:SetSelect(pageIdx)
    self:OnClickTogglePage(pageIdx);
end

function M:OnShow(pageIdx)
    self.newbieAreaModel:newerPromoteInfo();
    pageIdx = pageIdx or 1
    self.isFirstShow = true
    self.curShowPage = pageIdx
    self:GotoPage(pageIdx);

    local state = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.NewerBookGuidePoint)
    if state then
        self.guideModel:StartSpecialGuide(4003)
        self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.NewerBookGuidePoint,false)
        self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.NewerBookGuidePoint})
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closebutton, self.OnClickClose)
    Event.AddSelfListener(self,NetEvt.newerPromoteInfo, self.OnNewerPromoteInfo)
    for i, v in pairs(self.uiElemsBinder.redPoints) do
        local name = CommonHelper.GetRedFullName({RedEnumDefine.RedName.NewbieMahjongStudy,i})
        self:RegisterRed(name, v)
    end
end

---@param data NewerPromoteInfo
function M:OnNewerPromoteInfo(data)

end

function M:OnClickClose()
    if self.pages then
        for i, v in pairs(self.pages) do
            v.IsDestoryOnClose = true;
        end
    end
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    Event.Brocast(InternalEvt.newbieAreaAnimationPlay)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.modeToggleComp:UpdateName({i18NStr.newcomer_Mahjong_tab1,i18NStr.newcomer_Mahjong_tab2,i18NStr.newcomer_Mahjong_tab3,i18NStr.newcomer_Mahjong_tab4,i18NStr.newcomer_Mahjong_tab5});
end

return M
