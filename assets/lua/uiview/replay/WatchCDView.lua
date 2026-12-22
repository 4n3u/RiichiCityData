--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/8/20 16:03:09
    Comment: 觀戰CD界面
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

function M:OnShow(cd_time, roomId,isFLHS)
    self.cd_time = cd_time
    self.roomId = roomId
    --self.timerTable = TimerTable.new()

    self:UpdateCDTime()

    self:StopCDTimer()
    if self.cd_time > 0 then
        self.cd_timer = Timer.New(self.OnCDTimer, 1, self.cd_time, false, self)
        self.cd_timer:Start()
    end
    if isFLHS then
        self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMeeting", "tanchuang_di2")
        self.uiElemsBinder.closeBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMeeting", "tanchuang_guanbi")
    else
        self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonPopup, "common_pop_frame_light")
        self.uiElemsBinder.closeBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonPopup, "common_popup_btn_close_0")
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:StopCDTimer()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickConfirmBtn()
    self:Close()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(0.5)
end

function M:StopCDTimer()
    if self.cd_timer ~= nil then
        self.cd_timer:Stop()
        self.cd_timer = nil
    end
end

function M:OnCDTimer()
    self.cd_time = self.cd_time - 1
    if self.cd_time <= 0 then
        self.cd_time = 0
        local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
        replayModel:getRoomData(true, self.roomId)
        self:Close()
        return
    end
    self:UpdateCDTime()
end

function M:UpdateCDTime()
    self.uiElemsBinder.cd_txt.text = self.cd_time
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.tips_txt.text = i18NStr.WATCH_VIEW_CD_TIPS
    uiElemsBinder.sec_txt.text = i18NStr.COMMON_NAME_SECOND
    uiElemsBinder.title.text = i18NStr.PROMPT_TITLE
    uiElemsBinder.enterTipsText.text = i18NStr.WATCH_VIEW_CD_TIPS_2
end

return M
