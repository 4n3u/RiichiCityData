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
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(title, content, btn_left_txt, btn_mid_txt, btn_right_txt, left_cb, mid_cb, right_cb, close_cb)
    --self.timerTable = TimerTable.new()
    self.left_cb = left_cb
    self.mid_cb = mid_cb
    self.right_cb = right_cb
    self.close_cb = close_cb
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = title
    uiElemsBinder.contentTxt.text = content
    if btn_left_txt ~= nil then
        uiElemsBinder.leftBtnTxt.text = btn_left_txt
    else
        uiElemsBinder.leftBtn.gameObject:SetActive(false)
    end
    if btn_mid_txt ~= nil then
        uiElemsBinder.midBtnTxt.text = btn_mid_txt
    else
        uiElemsBinder.midBtn.gameObject:SetActive(false)
    end
    if btn_right_txt ~= nil then
        uiElemsBinder.rightBtnTxt.text = btn_right_txt
    else
        uiElemsBinder.rightBtn.gameObject:SetActive(false)
    end
    
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.leftBtn, self.OnClickLeft)
    UITools.AddSelfButtonClick(self, uiElemsBinder.rightBtn, self.OnClickRight)
    UITools.AddSelfButtonClick(self, uiElemsBinder.midBtn, self.OnClickMidBtn)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.close_cb ~= nil then
        self.close_cb()
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickLeft()
    if self.left_cb ~= nil then
        self.left_cb()
    end
    self:Close()
end

function M:OnClickRight()
    if self.right_cb ~= nil then
        self.right_cb()
    end
    self:Close()
end

function M:OnClickMidBtn()
    if self.mid_cb ~= nil then
        self.mid_cb()
    end
    self:Close()
end

return M
