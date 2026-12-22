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
local TOTAL_PAGE = 5;
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MuseDashHelpViewBinder
---@field rightButton UnityEngine.GameObject
---@field leftButton UnityEngine.GameObject
---@field closeButton UnityEngine.GameObject
---@field text_title UnityEngine.UI.Text
---@field scrollView PageView

function M:OnBindVariable()
    ---@type MuseDashHelpViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.uiElemsBinder.pageView.OnPageChanged = function(index)
        self.curPage = index;
        self:CheckArrow()
    end
end

function M:CheckArrow()
    if self.curPage <= 0 then
        self.uiElemsBinder.leftButton:SetActive(false)
        self.uiElemsBinder.rightButton:SetActive(true)
    elseif self.curPage >= TOTAL_PAGE-1 then
        self.uiElemsBinder.leftButton:SetActive(true)
        self.uiElemsBinder.rightButton:SetActive(false)
    else
        self.uiElemsBinder.leftButton:SetActive(true)
        self.uiElemsBinder.rightButton:SetActive(true)
    end
    for i = 1, TOTAL_PAGE do
        if i == self.curPage+1 then
            self.uiElemsBinder.points[i]:SetActive(true)
        else
            self.uiElemsBinder.points[i]:SetActive(false)
        end
    end
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.curPage = 0;
    self:CheckArrow();
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.rightButton, self.OnClickRightButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.leftButton, self.OnClickLeftButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeButton, self.OnClickClose)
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
end

return M
