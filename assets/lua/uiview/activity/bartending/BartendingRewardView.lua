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
---@class BartendingRewardViewBinder
---@field mask UnityEngine.GameObject
---@field icon UnityEngine.UI.Image
---@field title UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type BartendingRewardViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(wineId)
    self.wineId = wineId
    if self.wineId then
        self.uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingGameBag", "icon_jiweijiu_"..self.wineId)
        self.uiElemsBinder.drinkNameText.text = i18NStr["activity_bunny_name_"..self.wineId]
        self.uiElemsBinder.drinkTips.text = ""
    else
        self.uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingGameBag", "icon_jiweijiu_10")
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local user_base_data = playerModel:GetHomeUserBaseData(4)
        local show_nick_name = user_base_data.nickname
        self.uiElemsBinder.drinkNameText.text = string.format(i18NStr.activity_bunny_name_1010,show_nick_name)
        self.uiElemsBinder.drinkTips.text = string.format(i18NStr.activity_bunny_tip_017,show_nick_name)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    UIHelper.HideView(UIViewDef.BartendingGame)
    self:Close()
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
