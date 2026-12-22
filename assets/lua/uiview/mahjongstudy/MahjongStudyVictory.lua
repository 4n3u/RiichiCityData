--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.timerTable = nil
end

function M:OnShow(cfg)

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickOk()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder  = self.uiElemsBinder
    uiElemsBinder.unlockedTxt.text = "Xx和牌练习已解锁！"
    uiElemsBinder.msgContent.text = "太棒啦！"
    uiElemsBinder.msgTitle.text = "100%正确率！请收下Dora的夸夸！"
    uiElemsBinder.infoName.text = "认识麻将子"
    uiElemsBinder.okTxt.text = "好的"
    uiElemsBinder.itemName1.text = "熟练度"
    uiElemsBinder.itemName2.text = "用时"
    uiElemsBinder.itemName3.text = "正确率"
end

return M
