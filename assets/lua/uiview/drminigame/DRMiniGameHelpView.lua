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

local M = class(UIViewBase)
local TOTAL_PAGE = 3;
function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRMiniGameHelpViewBinder
---@field closeObj UnityEngine.GameObject
---@field pageView PageView
---@field closeTxt UnityEngine.CanvasRenderer
---@field title1_1 UnityEngine.CanvasRenderer
---@field title1_2Txt UnityEngine.UI.Text
---@field step1Txt UnityEngine.UI.Text
---@field stepDesc1Txt UnityEngine.UI.Text
---@field step2Txt UnityEngine.UI.Text
---@field stepDesc2Txt UnityEngine.UI.Text
---@field step2_descTxt UnityEngine.UI.Text
---@field title2_1Img UnityEngine.UI.Image
---@field sTEPExpore1Txt UnityEngine.UI.Text
---@field sTEPExpore2Txt UnityEngine.UI.Text
---@field title3_1Img UnityEngine.UI.Image
---@field title3_Desc1Txt UnityEngine.UI.Text
---@field step3_1Txt UnityEngine.UI.Text
---@field step3_desc1Txt UnityEngine.UI.Text
---@field step3_2Txt UnityEngine.UI.Text
---@field step3_desc2Txt UnityEngine.UI.Text
---@field step3_3Txt UnityEngine.UI.Text
---@field step3_desc3Txt UnityEngine.UI.Text
---@field left_switch_arrowObj UnityEngine.GameObject
---@field right_switch_arrowObj UnityEngine.GameObject
function M:OnBindVariable()
    ---@type DRMiniGameHelpViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.uiElemsBinder.pageView.OnPageChanged = function(index)
        self.curPage = index;
        self:CheckArrow(index)
    end
end

function M:CheckArrow(index)
    if self.curPage >= TOTAL_PAGE-1 then
        self.uiElemsBinder.left_switch_arrowObj:SetActive(true);
        self.uiElemsBinder.right_switch_arrowObj:SetActive(false);
    elseif self.curPage <=0 then
        self.uiElemsBinder.left_switch_arrowObj:SetActive(false);
        self.uiElemsBinder.right_switch_arrowObj:SetActive(true);
    else
        self.uiElemsBinder.left_switch_arrowObj:SetActive(true);
        self.uiElemsBinder.right_switch_arrowObj:SetActive(true);
    end
    for i, v in pairs(self.uiElemsBinder.tagList) do
        if self.curPage == i-1 then
            v:SetActive(true);
        else
            v:SetActive(false);
        end
    end
end

function M:OnShow(needStart)
    self.curPage = 0;
    self.needStart = needStart;
    --self.timerTable = TimerTable.new()
    self:CheckArrow(self.curPage);
end

function M:OnRight()
    self.curPage = self.curPage + 1;
    if self.curPage >= TOTAL_PAGE-1 then
        self.curPage = TOTAL_PAGE-1;
    end
    self:CheckArrow(self.curPage);
    self.uiElemsBinder.pageView:OnBeginDrag(nil);
    self.uiElemsBinder.scrollView.horizontalNormalizedPosition = (self.curPage)/(TOTAL_PAGE-1);
    self.uiElemsBinder.pageView:OnEndDrag(nil);
end

function M:OnLeft()
    self.curPage = self.curPage - 1;
    if self.curPage < 0 then
        self.curPage = 0;
    end
    self:CheckArrow(self.curPage);
    self.uiElemsBinder.pageView:OnBeginDrag(nil);
    self.uiElemsBinder.scrollView.horizontalNormalizedPosition = (self.curPage)/(TOTAL_PAGE-1);
    self.uiElemsBinder.pageView:OnEndDrag(nil);
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.left_switch_arrowObj,self.OnLeft);
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.right_switch_arrowObj,self.OnRight);
end

function M:OnClickClose()
    self:Close();
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.needStart then
        Event.Brocast(InternalEvt.drMusicGameStart);
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
