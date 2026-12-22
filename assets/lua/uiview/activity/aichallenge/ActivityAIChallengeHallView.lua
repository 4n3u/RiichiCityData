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
--活动奖励
local goods = { 30430, 13020 }

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityAIChallengeHallViewBinder:UIViewBase
---@field mask UnityEngine.GameObject
---@field text UnityEngine.UI.Text
---@field text UnityEngine.UI.Text
---@field title_chs UnityEngine.GameObject
---@field text_01 UnityEngine.GameObject
---@field startTimeTxt UnityEngine.UI.Text
---@field reciveTimeTxt UnityEngine.UI.Text
---@field goButton UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ActivityAIChallengeHallViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow(activity_data)
    --self.timerTable = TimerTable.new()
    CommonHelper.GameFlowLog("activity_aichallenge_activity_display")
    --[[
        if activity_data then
        local time_start = os.date("%Y/%m/%d %H:%M", activity_data.startTime)
        local time_end=os.date("%Y/%m/%d %H:%M", activity_data.endTime)
        local time_receive = os.date("%Y/%m/%d %H:%M", activity_data.receiveEndTime)
        --self.uiElemsBinder.timeTxt.text = string.format("%s ~ %s", time_start, time_close)
        self.uiElemsBinder.startTimeTxt.text=string.format("%s ~ %s", time_start, time_end)
        self.uiElemsBinder.reciveTimeTxt.text=string.format("%s ~ %s", time_end, time_receive)
    end
    ]]
    self.uiElemsBinder.startTimeTxt.text=DateUtil.TransLocalTimeByStr(i18NStr["ai_study_challenge_time1_time"])
    self.uiElemsBinder.reciveTimeTxt.text=DateUtil.TransLocalTimeByStr(i18NStr["ai_study_challenge_time2_time"])
    for k, go in pairs(self.uiElemsBinder.goods or {}) do
        local goodImage=go.transform:Find("itemIcon"):GetComponent("Image")
        local itemId=goods[k]
        local item_cfg = Configuration.item_config[itemId]
        if k ==1 then
            goodImage.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        else
            goodImage.sprite = self.uiResLoaderCmptCache:LoadTitle(itemId)
        end
    end


end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.goButton,self.OnEnterClick)

    for k, go in pairs(self.uiElemsBinder.goods or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickGoods, k)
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end
-----------------------事件-------------------------
function M:OnClickGoods(go,idx)
    local id = goods[idx]
    if id then
        if idx == 1 then
            UIHelper.ShowView(UIViewDef.ItemTips, { itemID = id, num = 1 }, go.transform.position)
        else
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, id, go.transform.position)
        end
    end
end

function M:OnEnterClick()
    CommonHelper.GameFlowLog("activity_aichallenge_activity_click")
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.AIChallenge)
    UIHelper.ShowView(UIViewDef.ActivityAIChallengeMain, activity_data)
end

return M
