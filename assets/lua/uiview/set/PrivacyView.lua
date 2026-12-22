--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/17 19:32:09
    Comment: 隐私条款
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

local idx_to_url = {
    [1] = "https://mahjong-jp.com/termsofService",
    [2] = "https://mahjong-jp.com/privacyPolicy",
    [3] = "https://mahjong-jp.com/legal1",
    [4] = "https://mahjong-jp.com/legal2",
}

local dmm_idx_to_url = {
    [1] = "https://dmg.mahjong-jp.com/termsofService",
    [2] = "https://dmg.mahjong-jp.com/privacyPolicy",
    [3] = "https://dmg.mahjong-jp.com/legal1",
    [4] = "https://dmg.mahjong-jp.com/legal2",
}

local event_log = {
    [1] ="terms_of_service",
    [2] ="privacy_policy",
    [3] ="specified",
    [4] ="payment",
}

function M:ctor()
    self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    for _, txt in ipairs(uiElemsBinder.content_list) do
        UITools.AddSelfClickHandle(self, txt.gameObject, self.OnClickTxt, _)
    end
    
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    UITools.RemoveSelfClickHandle(self)
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

function M:OnClickTxt(go, idx)
    local urls = AppInfo.Channel == ChannelName.dmm and dmm_idx_to_url or idx_to_url
    csharp.Application.OpenURL(urls[idx])
    local eventStr = UIHelper.CreateEventKey(event_log[idx]);
    CommonHelper.GameFlowLog(eventStr);
    
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    for _, txt in ipairs(uiElemsBinder.content_list) do
        txt.text = i18NStr["SET_PRIVACY_" .. _]
    end
    -- self.uiElemsBinder.contentTxt.text = i18NStr.SET_PRIVACY
    -- --由于组件bug，只能热更修复
    -- local cacheList = self.uiElemsBinder.contentTxt.cacheList
    -- local count = cacheList.Count
    -- local removeGo = cacheList[count - 1].gameObject
    -- cacheList:RemoveAt(count - 1)
    -- FunctionUtil.destroy(removeGo)
end

return M
