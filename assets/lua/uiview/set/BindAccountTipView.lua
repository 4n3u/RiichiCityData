--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/3/21 19:20:11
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

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.uiElemsBinder.title_txt.text = i18NStr.GUIDE_EMAIL_NEW
    self.uiElemsBinder.confirm_txt.text = i18NStr.BIND_NOW
    self.uiElemsBinder.cancle_txt.text = i18NStr.BIND_WAIT
    self.uiElemsBinder.titleTxt.text = i18NStr.PROMPT_TITLE

    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.Guide then
        CommonHelper.GameFlowLog("guide_welcome_blind_email_popup_display")
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnClickCancleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickConfirmBtn()
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.Guide then
        CommonHelper.GameFlowLog("guide_welcome_link_now_click")
    end
    self:OnClickClose()
    UIHelper.ShowView(UIViewDef.GameSet,4)
end

function M:OnClickCancleBtn()
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.Guide then
        CommonHelper.GameFlowLog("guide_welcome_later_click")
    end
    self:OnClickClose()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

return M
