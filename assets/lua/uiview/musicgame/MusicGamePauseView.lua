--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MusicGamePauseViewBinder
---@field restart UnityEngine.GameObject
---@field exit UnityEngine.GameObject
---@field goOn UnityEngine.GameObject
---@field timeImg UnityEngine.UI.Image
---@field menu UnityEngine.GameObject
function M:OnBindVariable()
    ---@type MusicGamePauseViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.CountDownTime = 4;
    self.uiElemsBinder.timeImg.gameObject:SetActive(false);
    self.uiElemsBinder.menu:SetActive(true);
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.exit,self.OnClickClose);
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.goOn,self.OnGoOn);
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.restart,self.OnRestart);
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

function M:OnClickClose()
    Event.Brocast(InternalEvt.Music_Game_Exit);
    self:Close();
end

function M:OnGoOn()
    self.uiElemsBinder.timeImg.gameObject:SetActive(true);
    self.uiElemsBinder.menu:SetActive(false);
    self.timerTable:Append(self.CountDown,1,4,self);
    self:CountDown();
end

function M:CountDown()
    self.CountDownTime = self.CountDownTime - 1;
    if self.CountDownTime == -1 then
        self:Close();
        Event.Brocast(InternalEvt.Music_Game_GoOn);
        return;
    end
    local res = "zanting_4";
    if self.CountDownTime > 0 then
        res = "zanting_"..self.CountDownTime;
    end
    self.uiElemsBinder.timeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGamePause",res);
    self.uiElemsBinder.timeImg:SetNativeSize();
end

function M:OnRestart()
    Event.Brocast(InternalEvt.Music_Game_Restart);
    self:Close();
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear();
        self.timerTable = nil;
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

--界面销毁
function M:OnDestroy()
end

return M
