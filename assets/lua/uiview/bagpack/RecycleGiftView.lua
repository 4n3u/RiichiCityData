--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/29 14:43:09
    Comment: 礼物回收界面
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

function M:OnShow(num)
    --self.timerTable = TimerTable.new()
    self.uiElemsBinder.getNum.text = num
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnClickCancle)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirm)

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
    self:Close()
end

function M:OnClickCancle()
    self:Close()
end

function M:OnClickConfirm()
    GameModules.ModelMgr:GetModel(EModelType.Bagpack):recycleGift(nil, nil, true)
end

function M:OnRecycleGift(data, req_data)
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_YES
    uiElemsBinder.cancle_txt.text = i18NStr.COMMON_NAME_NO
    uiElemsBinder.recoverGetName.text = i18NStr.ONE_KEY_RECOVER_GET
    uiElemsBinder.tip_txt.text = i18NStr.ONE_KEY_RECOVER_TIPS
end

return M
