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

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MusicGameGMViewBinder
---@field exit UnityEngine.GameObject
---@field pefectInputField UnityEngine.UI.InputField
---@field greatInputField UnityEngine.UI.InputField
---@field oKObj UnityEngine.GameObject
---@field comboInputField UnityEngine.UI.InputField
---@field missInputField UnityEngine.UI.InputField
---@field totalNodesTxt UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type MusicGameGMViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(count)
    --self.timerTable = TimerTable.new()
    self.uiElemsBinder.totalNodesTxt.text = string.format("总音符数量 %s 个",count);
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.exit,self.OnClickClose);
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.oKObj,self.OnOK);
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

function M:OnOK()
    local prefectCount = self.uiElemsBinder.pefectInputField.text == "" and 0 or tonumber(self.uiElemsBinder.pefectInputField.text);
    local greatCount = self.uiElemsBinder.greatInputField.text == "" and 0 or tonumber(self.uiElemsBinder.greatInputField.text);
    local comboCount = self.uiElemsBinder.comboInputField.text == "" and 0 or tonumber(self.uiElemsBinder.comboInputField.text);
    local missCount = self.uiElemsBinder.missInputField.text == "" and 0 or tonumber(self.uiElemsBinder.missInputField.text);
    local fullPerfectCount = self.uiElemsBinder.fullPefectInputField.text == "" and 0 or tonumber(self.uiElemsBinder.fullPefectInputField.text);
    local goodCount = self.uiElemsBinder.goodInputField.text == "" and 0 or tonumber(self.uiElemsBinder.goodInputField.text);
    local score = self.uiElemsBinder.scoreInputField.text == "" and 0 or tonumber(self.uiElemsBinder.scoreInputField.text);
    Event.Brocast(InternalEvt.MusicGameGM, {fullPerfectCount=fullPerfectCount,prefectCount = prefectCount, greatCount = greatCount, goodCount=goodCount,comboCount = comboCount, missCount = missCount,score=score});
    self:Close();
end

function M:OnClickClose()
    self:Close();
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

return M
