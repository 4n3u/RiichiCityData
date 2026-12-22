--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/8/24 20:14:48
    Comment: 取消收藏牌谱界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(paiPuId,isFLHS)
    self.paiPuId = paiPuId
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
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnClickCancleBtn)
end

--取消订阅时间
function M:OnUnInitEvent()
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

function M:OnClickConfirmBtn()
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    replayModel:collectPaiPu(self.paiPuId, true)
    self:OnClickClose()
end

function M:OnClickCancleBtn()
    self:OnClickClose()
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.winTitle.text = i18NStr.PROMPT_TITLE
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_YES
    uiElemsBinder.cancle_txt.text = i18NStr.COMMON_NAME_NO
    uiElemsBinder.content.text = i18NStr.CANCLE_LOG_VIEW_TITLE
end

return M

