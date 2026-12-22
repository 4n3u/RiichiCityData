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
local Util = csharp.Util
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class CommomResourceLoadViewBinder
---@field eventMask UnityEngine.GameObject
---@field contentTxt UnityEngine.UI.Text
---@field progress UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type CommomResourceLoadViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(hotDownloadHandler)
    self.timerTable = TimerTable.new()
    self.hotDownloadHandler = hotDownloadHandler
    self.totalSize = 0;
    self:CalculateTotalSize()
    self.timerTable:Append(self.UpdateProgress,0.1,-1,self);
    self.uiElemsBinder.contentTxt.text = i18NStr.Resource_download_state_4;
    self.isRebuildLayout = false;
end

function M:CalculateTotalSize()
    self.totalSize = 0;
    local count = self.hotDownloadHandler.m_downloadFiles.Count;
    for i = 0, count-1 do
        local file = self.hotDownloadHandler.m_downloadFiles[i];
        self.totalSize = self.totalSize + file.size;
    end
    self.totalSize = Util.ToByteUnitFormat(self.totalSize)
end

function M:UpdateProgress()
    if not FunctionUtil.IsNil(self.hotDownloadHandler) then
        local progress = self.hotDownloadHandler:GetPorgress()
        local loginSlider = self.uiElemsBinder.progress
        loginSlider.fillAmount = progress
        local sizeDesc = string.format(" (%.2fM/%sM)",self.totalSize*progress,self.totalSize);
        self.uiElemsBinder.contentTxt.text = i18NStr.Resource_download_state_4.." "..(math.floor(progress*100)).."%"..sizeDesc;
        if self.isRebuildLayout == false then
            csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.msgBg)
            self.isRebuildLayout = true;
        end
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.hotDownloadHandler = nil;
    if  self.timerTable then
        self.timerTable:Clear();
        self.timerTable = nil;
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
