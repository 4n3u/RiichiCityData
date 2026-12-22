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

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DreamFoxEndPicViewBinder
---@field closeBtn UnityEngine.GameObject
---@field bg UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type DreamFoxEndPicViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(plotId)
    --self.timerTable = TimerTable.new()
    local coverImgStr = ""
    if plotId == 12 then
        coverImgStr = "plot_end_big_1"
    elseif plotId == 33 then
        coverImgStr = "plot_end_big_2"
    elseif plotId == 29 then
        coverImgStr = "plot_end_big_3"
    elseif plotId == 28 then
        coverImgStr = "plot_end_big_4"
    elseif plotId == 31 then
        coverImgStr = "plot_end_big_5"
    end
    if coverImgStr ~= "" then
        self.uiElemsBinder.plotCoverImg.sprite = LocalizationUtil.GetLanSprite(coverImgStr, "DreamFox", self.uiResLoaderCmptCache)
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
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
