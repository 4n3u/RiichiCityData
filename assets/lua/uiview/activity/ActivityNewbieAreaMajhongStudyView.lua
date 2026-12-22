--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local TOTAL_PAGE = 2;
local M = class(UIViewBase)

---@class ActivityNewbieAreaRewardBinder
-----@field itemName UnityEngine.UI.Text
-----@field taskName UnityEngine.UI.Text
-----@field icon UnityEngine.UI.Image
-----@field done UnityEngine.GameObject
function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityNewbieAreaMajhongStudyViewBinder
---@field select1 UnityEngine.GameObject
---@field select2 UnityEngine.GameObject
---@field go_text UnityEngine.UI.Text
---@field gobutton UnityEngine.GameObject
---@field rightbutton UnityEngine.GameObject
---@field leftbutton UnityEngine.GameObject
---@field logo UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type ActivityNewbieAreaMajhongStudyViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type NewbieAreaModel
    self.newbieAreaModel = GameModules.ModelMgr:GetModel(EModelType.NewbieAreaModel)
    self.uiElemsBinder.pageView.OnPageChanged = function(index)
        self.curPage = index;
        self:CheckArrow()
    end
    self.pageBinder1 = CommonHelper.GetUIElemBinder(self.uiElemsBinder.page1);
    self.pageBinder2 = CommonHelper.GetUIElemBinder(self.uiElemsBinder.page2);
    ---@type ActivityNewbieAreaRewardBinder[]
    self.rewardsBinder1 = {};
    ---@type ActivityNewbieAreaRewardBinder[]
    self.rewardsBinder2 = {};
    for i, v in pairs(self.pageBinder1.task) do
        self.rewardsBinder1[i] = CommonHelper.GetUIElemBinder(v);
    end
    for i, v in pairs(self.pageBinder2.rewards) do
        self.rewardsBinder2[i] = CommonHelper.GetUIElemBinder(v);
    end
end

function M:CheckArrow()
    if self.isAllGet == true then
        self.uiElemsBinder.leftbutton:SetActive(false)
        self.uiElemsBinder.rightbutton:SetActive(false)
        for i = 0, TOTAL_PAGE-1 do
            self.uiElemsBinder["point"..(i+1)]:SetActive(false)
        end
    else
        if self.curPage <= 0 then
            self.uiElemsBinder.leftbutton:SetActive(false)
            self.uiElemsBinder.rightbutton:SetActive(true)
        elseif self.curPage >= TOTAL_PAGE-1 then
            self.uiElemsBinder.leftbutton:SetActive(true)
            self.uiElemsBinder.rightbutton:SetActive(false)
        else
            self.uiElemsBinder.leftbutton:SetActive(true)
            self.uiElemsBinder.rightbutton:SetActive(true)
        end
        for i = 0, TOTAL_PAGE-1 do
            self.uiElemsBinder["point"..(i+1)]:SetActive(true)
            if i == self.curPage then
                self.uiElemsBinder["select"..(i+1)]:SetActive(true)
            else
                self.uiElemsBinder["select"..(i+1)]:SetActive(false)
            end
        end
    end
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.curPage = 0;
    self.isAllGet = false;
    self.newbieAreaModel:newerCollectInfo();
    self:CheckArrow();
    CommonHelper.GameFlowLog("activity_decoration_tab")
    CommonHelper.GameFlowLog("activity_decoration_view")
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.newerCollectInfo, self.ShowNewCollectInfo)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.gobutton, self.OnClickGoButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.rightbutton, self.OnClickRightButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.leftbutton, self.OnClickLeftButton)
    for i, v in pairs(self.pageBinder1.task) do
        UITools.AddSelfClickHandle(self,v, self.OnClickTask,i)
    end
end

function M:OnClickTask(go,index)
    UIHelper.ShowView(UIViewDef.NewbieAreaMajhongUpgrageMain,index+1)
    UIHelper.HideView(UIViewDef.Activity)
    CommonHelper.GameFlowLog("activity_decoration_go1",index)
end

function M:OnClickGoButton()
    if self.curPage == 0 and self.isAllGet ~= true then
        UIHelper.ShowView(UIViewDef.NewbieAreaMajhongUpgrageMain);
        UIHelper.HideView(UIViewDef.Activity);
    else
        UIHelper.ShowView(UIViewDef.MahjongStudyMain);
    end

    CommonHelper.GameFlowLog("activity_decoration_go2")
end

function M:OnClickRightButton()
    self.curPage = self.curPage + 1;
    if self.curPage >= TOTAL_PAGE-1 then
        self.curPage = TOTAL_PAGE-1;
    end
    self:CheckArrow();
    self.uiElemsBinder.pageView:OnBeginDrag(nil);
    self.uiElemsBinder.scrollView.horizontalNormalizedPosition = (self.curPage)/(TOTAL_PAGE-1);
    self.uiElemsBinder.pageView:OnEndDrag(nil);
end
function M:OnClickLeftButton()
    self.curPage = self.curPage - 1;
    if self.curPage < 0 then
        self.curPage = 0;
    end
    self:CheckArrow();
    self.uiElemsBinder.pageView:OnBeginDrag(nil);
    self.uiElemsBinder.scrollView.horizontalNormalizedPosition = (self.curPage)/(TOTAL_PAGE-1);
    self.uiElemsBinder.pageView:OnEndDrag(nil);
end

---@param data NewerCollectInfo
function M:ShowNewCollectInfo(data)
    self.isAllGet = true
    for i, v in pairs(self.rewardsBinder1) do
        local rewardItem = data.newerPromoteAwards[i];
        if rewardItem then
            if rewardItem.status == 2 then
                v.done:SetActive(true)
            else
                v.done:SetActive(false)
                self.isAllGet = false;
            end
            if rewardItem.category == EnumDefine.Category.Item then
                local config = Configuration.item_config[rewardItem.itemId]
                if config then
                    v.icon.sprite = self.uiResLoaderCmptCache:LoadItem(config.icon)
                end
                v.itemName.text = config.name;
            elseif rewardItem.category == EnumDefine.Category.Title then
                local titleConfig = Configuration.title_config[rewardItem.itemId]
                if titleConfig then
                    v.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(rewardItem.itemId)
                end
                v.itemName.text = titleConfig.name;
            end
            v.icon:SetNativeSize();
        end
    end
    self.uiElemsBinder.page1:SetActive(not self.isAllGet);
    self:CheckArrow();
    for i, v in pairs(self.rewardsBinder2) do
        local rewardItem = data.exchangeAwards[i];
        if rewardItem then
            if rewardItem.status == 2 then
                v.done:SetActive(true)
            else
                v.done:SetActive(false)
            end
            if rewardItem.category == EnumDefine.Category.Item then
                local config = Configuration.item_config[rewardItem.itemId]
                if config then
                    v.icon.sprite = self.uiResLoaderCmptCache:LoadItem(config.icon)
                end
                v.itemName.text = config.name;
            elseif rewardItem.category == EnumDefine.Category.Title then
                local titleConfig = Configuration.title_config[rewardItem.itemId]
                if titleConfig then
                    v.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(rewardItem.itemId)
                end
                v.itemName.text = titleConfig.name;
            end
            v.icon:SetNativeSize();
        end
    end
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
    LocalizationUtil.UpdateUILanguage(self.pageBinder2)
    LocalizationUtil.UpdateUILanguage(self.pageBinder1)
end

return M
