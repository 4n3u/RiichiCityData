--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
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
---@class MuseDashPauseViewBinder
---@field overButton UnityEngine.GameObject
---@field restartButton UnityEngine.GameObject
---@field infoButton UnityEngine.GameObject
---@field goonButton UnityEngine.GameObject
---@field text_title UnityEngine.UI.Image
---@field goOnText UnityEngine.UI.Text
---@field helpText UnityEngine.UI.Text
---@field restartText UnityEngine.UI.Text
---@field text_over UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type MuseDashPauseViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(musicId,mode)
    self.timerTable = TimerTable.new()
    self.CountDownTime = 4;
    self.isCounting = false;
    self.uiElemsBinder.timeImg.gameObject:SetActive(false);
    self.uiElemsBinder.menu:SetActive(true);
    self.musicId = musicId;
    self.mode = mode;
    self.eventKey = self.musicId.."_"..self.mode
    UIHelper.ActiveView(UIViewDef.Hall,true)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.overButton,self.OnOverButton);
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.goonButton,self.OnClickClose);
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.restartButton,self.OnRestart);
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.infoButton,self.OnClickInfo);
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

function M:OnOverButton()
    Event.Brocast(InternalEvt.Music_Game_Exit);
    self:Close();
    CommonHelper.GameFlowLog("activity_dal_musicGame_stop_btn_end_click",self.eventKey)
end

function M:OnClickInfo()
    UIHelper.ShowView(UIViewDef.MuseDashHelp)
    CommonHelper.GameFlowLog("activity_dal_musicGame_stop_btn_info_click",self.eventKey)
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_dal_musicGame_stop_btn_continue_click",self.eventKey)
    if self.isCounting then
        return;
    end
    UIHelper.ActiveView(UIViewDef.Hall,false)
    self.isCounting = true;
    self.uiElemsBinder.timeImg.gameObject:SetActive(true);
    self.uiElemsBinder.menu:SetActive(false);
    self.timerTable:Append(self.CountDown,1,4,self);
    self:CountDown();
    SoundManager.Play("se_event_dal_mg_pauseGo",SoundType.UI);
end

function M:CountDown()
    self.CountDownTime = self.CountDownTime - 1;
    if self.CountDownTime == -1 then
        self:Close();
        Event.Brocast(InternalEvt.Music_Game_GoOn);
        return;
    end
    local res = "center_image_tips_go";
    if self.CountDownTime > 0 then
        res = "center_image_tips_"..self.CountDownTime;
    end
    self.uiElemsBinder.timeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashPause",res);
    self.uiElemsBinder.timeImg:SetNativeSize();
end

function M:OnRestart()
    UIHelper.ActiveView(UIViewDef.Hall,false)
    Event.Brocast(InternalEvt.Music_Game_Restart);
    self:Close();
    CommonHelper.GameFlowLog("activity_dal_musicGame_stop_btn_re_click",self.eventKey)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.isCounting = false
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
