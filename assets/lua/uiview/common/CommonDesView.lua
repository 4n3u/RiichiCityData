--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/7/26 17:27:18
    Comment: 通用的规则描述框(多用于活动说明)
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
local contentPos = {
    Vector3.New(-22.9, -56.3, 0),
    Vector3.New(-22.9, 7, 0)
};

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(title_key, content_key)
    --self.timerTable = TimerTable.new()
    self.title_key = title_key
    self.content_key = content_key
    local uiElemsBinder = self.uiElemsBinder
    if title_key ~= nil and title_key ~= "" then
        uiElemsBinder.title.text = i18NStr[title_key]
    else
        uiElemsBinder.title.gameObject:SetActive(false);
        uiElemsBinder.scrollView.localPosition = contentPos[2];
        uiElemsBinder.scrollView.sizeDelta = Vector2.New(1062,550);
    end
    if content_key == "VIP_TIPS_CONTENT" then
        uiElemsBinder.content.text = DateUtil.TransLocalTimeByStr(i18NStr[content_key])
    else
        uiElemsBinder.content.text = i18NStr[content_key]
    end


    uiElemsBinder.scrollViewRt.verticalNormalizedPosition = 1

end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

--界面销毁
function M:OnDestroy()
end


return M
