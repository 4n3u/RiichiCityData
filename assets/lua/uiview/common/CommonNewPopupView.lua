--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/11/3 15:51:53
    Comment: 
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

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(title, content, btn_text,confirm_cb,close_cb)
    self.confirm_cb = confirm_cb
    self.close_cb = close_cb
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = title
    uiElemsBinder.contentTxt.text = content
    if btn_text ~= nil then
        uiElemsBinder.rightBtnTxt.text = btn_text
    else
        uiElemsBinder.rightBtn.gameObject:SetActive(false)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.rightBtn, self.OnClickRight)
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

function M:OnClickClose()
    if self.close_cb ~= nil then
        self.close_cb()
    end
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickRight()
    self:Close()
    if self.confirm_cb ~= nil then
        self.confirm_cb()
    end
end

return M
