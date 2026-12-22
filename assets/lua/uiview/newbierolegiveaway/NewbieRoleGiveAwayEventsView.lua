--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local eventConfig = {
    {id=3001,viewTime=-1},
    {id=3002,viewTime=-1},
    {id=3003,viewTime=-1},
    {id=3004,viewTime=-1},
    {id=2001,viewTime=-1},
    {id=2002,viewTime=-1},
    {id=2003,viewTime=-1},
    {id=2004,viewTime=-1},
    {id=2005,viewTime=-1},
    {id=2006,viewTime=-1},
    {id=2007,viewTime=-1},
    {id=2008,viewTime=-1},
    {id=2009,viewTime=-1},
    {id=2010,viewTime=-1},
    {id=2011,viewTime=-1},
    {id=2012,viewTime=-1},
    {id=1001,viewTime=-1},
    {id=1002,viewTime=-1},
    {id=1003,viewTime=-1},
    {id=1004,viewTime=-1},
}
local eventTotal = 20;
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class NewbieRoleGiveAwayEventsViewBinder
---@field unGet UnityEngine.GameObject
---@field get UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field item1 UnityEngine.GameObject
---@field tips UnityEngine.UI.Text
---@field logo UnityEngine.UI.Image
---@field eventProgress UnityEngine.UI.Text
---@field closebutton UnityEngine.GameObject
---@field eventName UnityEngine.UI.Text
---@field icon UnityEngine.UI.Image
---@field eventContent UnityEngine.UI.Text
---@field unGetText UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type NewbieRoleGiveAwayEventsViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type NewbieRoleGiveAwayModel
    self.newbieRoleModel = GameModules.ModelMgr:GetModel(EModelType.NewbieRoleGiveAwayModel);
    ---@type GiftRoleEvent[]
    self.eventListData = eventConfig;
    self.event_list = SimpleListView.new(self.uiElemsBinder.content, self.uiElemsBinder.item1, self.OnInitEventItem, self.OnUpdateEventItem, self)
end

function M:OnShow(event_id)
    --self.timerTable = TimerTable.new()
    self.newbieRoleModel:giftRoleEvents()
    self.forceJumpId = self:GetEventIndex(event_id);
    self.curSelectIndex = -1;
    self:ResetEventState();
    --self:RefreshSelectEvent();
    CommonHelper.GameFlowLog("kongchan_main_event_popup")
end

function M:GetEventIndex(event_id)
    if event_id then
        for i, v in pairs(self.eventListData) do
            if v.id == event_id then
                return i;
            end
        end
    end
    return nil;
end

function M:ResetEventState()
    for i, v in pairs(self.eventListData) do
        v.viewTime = -1;
    end
end

function M:OnInitEventItem(item_info,param,index)
    UITools.AddSelfClickHandleSafe(self,item_info.itemGo,self.OnClickEvent,item_info);
end

function M:OnClickEvent(go,itemInfo)
    if self.curSelectIndex == itemInfo.data_idx then
        return;
    end
    local isNew = itemInfo.data.viewTime == 0;
    if itemInfo.data.viewTime == 0 then
        itemInfo.data.viewTime = os.time();
        --local elemsBinder = itemInfo.elemsBinder
        --elemsBinder.redPoint:SetActive(false)
        self.newbieRoleModel:giftRoleViewEvent(itemInfo.data.id)
        if self:CheckAllEventCheck() then--如果检测完所有事件则 刷新红点
            self.newbieRoleModel:giftRoleActivity()
        end
    end
    self.curSelectIndex = itemInfo.data_idx;
    self.event_list:ReloadDatas();
    self:RefreshSelectEvent(isNew);
end

function M:CheckAllEventCheck()
    for i, v in pairs(self.eventListData) do
        if v.viewTime == 0 then
            return false;
        end
    end
    return true;
end

function M:RefreshSelectEvent(isNew)
    local data = self.eventListData[self.curSelectIndex]
    if data.viewTime == -1 then
        self.uiElemsBinder.unGet:SetActive(true)
        self.uiElemsBinder.get:SetActive(false)
    else
        self.uiElemsBinder.unGet:SetActive(false)
        self.uiElemsBinder.get:SetActive(true)
    end
    if self.play_story_cor then
        self:StopPrintStory();
    end
    if isNew then
        self:ShowStoryContent(data.id)
    else
        self.uiElemsBinder.eventContent.text = i18NStr["freechar_memory_text_"..data.id];
    end
    self.uiElemsBinder.eventName.text = i18NStr["freechar_memory_title_"..data.id];
end

---@param data GiftRoleEvent
function M:OnUpdateEventItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local bg
    if data.viewTime == -1 then--未获得
        if data_idx == self.curSelectIndex then
            bg = "UngetSelect"
        else
            bg = "UngetNormal"
        end
        elemsBinder.name.text = "";
        elemsBinder.redPoint:SetActive(false)
    else
        if data_idx == self.curSelectIndex then
            bg = "GetSelect"
        else
            bg = "GetNormal"
        end
        if data.viewTime == 0 then
            elemsBinder.redPoint:SetActive(true)
        else
            elemsBinder.redPoint:SetActive(false)
        end
        elemsBinder.name.text = i18NStr["freechar_memory_title_"..data.id];
    end
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewbieRoleGiveAwayEvents", bg);
    elemsBinder.bg:SetNativeSize();

    local lv = self.newbieRoleModel:getEventLevel(data.id)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewbieRoleGiveAwayEvents", "eventLv_"..lv);
    elemsBinder.icon:SetNativeSize();
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closebutton,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose)
    Event.AddSelfListener(self,NetEvt.giftRoleEvents,self.OnGiftRoleEvents)
end
---@param data GiftRoleEvent[]
function M:OnGiftRoleEvents(data)
    local curSelectIndex=1;
    for j, item in pairs(self.eventListData) do
        for i, v in pairs(data) do
            if v.id == item.id then
                item.viewTime = v.viewTime;
            end
        end
        if curSelectIndex == 1 and item.viewTime == 0 then
            curSelectIndex = j;
        end
    end
    if self.forceJumpId ~= nil then
        curSelectIndex = self.forceJumpId;
        self.forceJumpId = nil;
    end
    self.uiElemsBinder.eventProgress.text = string.format("（%s/%s）",#data,eventTotal);
    self.event_list:UpdateListData(self.eventListData)
    self:OnClickEvent(nil,{data=self.eventListData[curSelectIndex],data_idx=curSelectIndex})
    coroutine.start(function()
        coroutine.wait(0.01)
        self.event_list:ScrollTo(self.curSelectIndex)
    end)
end

function M:ShowStoryContent(id)
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
    self.cur_play_content = i18NStr["freechar_memory_text_"..id];
    self.play_story_cor = coroutine.start(self.PrintStoryContent, self, self.cur_play_content)
end

function M:StopPrintStory()
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
    self.uiElemsBinder.eventContent.text = self.cur_play_content
end

--打字机效果
function M:PrintStoryContent(content)
    local tb = {}
    for char in string.gmatch(content,"[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb,char)
    end
    self.can_play_next = false
    local str = ""
    for k,v in pairs(tb) do
        str = str..v
        self.uiElemsBinder.eventContent.text = str
        coroutine.wait(0.01)
    end
    self.can_play_next = true
end

function M:OnClickClose()
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
    self.newbieRoleModel:giftRoleActivity()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
