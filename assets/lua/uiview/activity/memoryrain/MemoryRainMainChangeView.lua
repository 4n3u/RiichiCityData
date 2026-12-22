--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MemoryRainMainChangeViewBinder
---@field contentTxt UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type MemoryRainMainChangeViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self:ShowContent("act_mor_op_jump", self.uiElemsBinder.contentTxt, function()

    end, 0.01)
    self.timerTable:Append(function()
        UIHelper.ShowView(UIViewDef.MemoryRainMain)
        self:Close()
    end,6,1)
end


function M:ShowContent(content_key, contentTxt, on_play_end, eff_delay_t)
    --storyBinder.storyContent.text = i18NStr[content_key]
    contentTxt.text = ""
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
    self.play_story_cor = coroutine.start(self.PrintStoryContent, self, i18NStr[content_key], contentTxt, on_play_end, eff_delay_t)
end

--打字机效果
function M:PrintStoryContent(content, contentTxt, on_play_end, eff_delay_t)
    if eff_delay_t ~= nil and eff_delay_t > 0 then
        coroutine.wait(eff_delay_t)
    end
    local tb = {}
    if not content then
        return
    end
    for char in string.gmatch(content,"[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb,char)
    end
    local str = ""
    for k,v in pairs(tb) do
        str = str..v
        contentTxt.text = str
        coroutine.wait(0.004)
    end
    if on_play_end ~= nil then
        on_play_end()
    end
end


--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear();
        self.timerTable = nil;
    end
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
