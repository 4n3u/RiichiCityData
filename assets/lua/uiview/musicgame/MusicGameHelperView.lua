--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local TOTAL_PAGE = 2;
function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MusicGameHelperViewBinder
---@field closeBtn UnityEngine.GameObject
---@field nodeAreaTxt UnityEngine.UI.Text
---@field singleClickTxt UnityEngine.UI.Text
---@field longPressTxt UnityEngine.UI.Text
---@field tipsTxt1 UnityEngine.UI.Text
---@field pCTxt UnityEngine.UI.Text
---@field orTxt UnityEngine.UI.Text
---@field leftButtonObj UnityEngine.GameObject
---@field rightButtonObj UnityEngine.GameObject
---@field scrollView UnityEngine.UI.ScrollRect
---@field pageView PageView
function M:OnBindVariable()
    ---@type MusicGameHelperViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.uiElemsBinder.pageView.OnPageChanged = function(index)
        self.curPage = index;
        self:CheckArrow(index)
    end
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:CheckArrow(index)
    if index > 0 then
        self.uiElemsBinder.leftButtonObj:SetActive(true);
        self.uiElemsBinder.rightButtonObj:SetActive(false);
    else
        self.uiElemsBinder.leftButtonObj:SetActive(false);
        self.uiElemsBinder.rightButtonObj:SetActive(true);
    end
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.curPage = 0;
    self:CheckArrow(self.curPage);
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeBtn,self.OnClickClose);
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose);
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.leftButtonObj,self.OnLeft);
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.rightButtonObj,self.OnRight);
end

function M:OnRight()
    self.curPage = self.curPage + 1;
    if self.curPage >= TOTAL_PAGE-1 then
        self.curPage = TOTAL_PAGE-1;
    end
    self:CheckArrow(self.curPage);
    self.uiElemsBinder.scrollView.horizontalNormalizedPosition = self.curPage/(TOTAL_PAGE-1);
end

function M:OnLeft()
    self.curPage = self.curPage - 1;
    if self.curPage < 0 then
        self.curPage = 0;
    end
    self:CheckArrow(self.curPage);
    self.uiElemsBinder.scrollView.horizontalNormalizedPosition = self.curPage/(TOTAL_PAGE-1);
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close();
end

function M:OnClose()
    Event.Brocast(InternalEvt.Music_Game_GoOn);
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

--界面销毁
function M:OnDestroy()
end

return M
