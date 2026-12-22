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
---@class ActivityDreamFoxViewBinder
---@field joinBtn UnityEngine.GameObject
---@field timeDesc UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type ActivityDreamFoxViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.joinBtn, self.OnClickJoinBtn)
    for index,itemGo in pairs(uiElemsBinder.itemList) do
        UITools.AddSelfClickHandle(self, itemGo, self.OnClickItemGo,index)
    end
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

function M:OnClickJoinBtn()
    UIHelper.ShowView(UIViewDef.DreamFoxMain)
    --CommonHelper.GameFlowLog("activity_mo_activity_click")
end

function M:OnClickItemGo(go,index)
    local itemIdMap = {10007,10911,15122}
    local itemId = itemIdMap[index]
    if itemId then
        if index == 2 then
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, itemIdMap[index], go.transform.position)
        else
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemId, num = 1}, go.transform.position)
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

    uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.act_3anniv_time)
end



return M
