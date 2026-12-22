--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/10/11 18:36:04
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.items = nil
    self.num = nil
end

function M:OnShow(num,items)
    self.items = items
    self.num = num
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tip.text = string.format(i18NStr.BAG_BATCH_REC_CF,num) 
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    Event.AddSelfListener(self, NetEvt.recycleGift, self.OnRecycleGift)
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

   self.uiElemsBinder.animator:Play("close_common")
   self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()

 local bagModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
 bagModel:recycleGift(self.items, false)
end

function M:OnRecycleGift(data,req_data)
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.BAG_BATCH_REC_ASK
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_YES
end

return M
