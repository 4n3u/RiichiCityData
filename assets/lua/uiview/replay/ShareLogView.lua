--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/8/19 12:26:35
    Comment: 分享牌譜界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(paiPuId, paiPuNotId,isFLHS)
    self.paiPuId = paiPuId
    self.paiPuNotId = paiPuNotId
    if paiPuId == nil or paiPuId == "" then
        self.uiElemsBinder.hide_name:SetActive(false)
        self.is_show_name = false
    else
        self.is_show_name = true
    end
    self.uiElemsBinder.check_img:SetActive(not self.is_show_name)
    self:UpdateURL()
    self:ForceRefreshLayer()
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
    UITools.AddSelfClickHandle(self, uiElemsBinder.copyBtn, self.OnClickCopyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.hide_name, self.OnClickHideName)
end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickCopyBtn()
    local url
    if self.is_show_name then
        url = self.paiPuId
    else
        url = self.paiPuNotId
    end
    csharp.NativeBridge.CopyTextToClipboard(url)
    CommonHelper.ShowTips(i18NStr.SHARE_LOG_VIEW_TIPS_COPY)
    self:OnClickClose()
end

function M:OnClickClose()

    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickHideName()
    self.is_show_name = not self.is_show_name
    self.uiElemsBinder.check_img:SetActive(not self.is_show_name)
    self:UpdateURL()
end

function M:UpdateURL()
    if self.is_show_name then
        self.uiElemsBinder.url_txt.text = self.paiPuId
    else
        self.uiElemsBinder.url_txt.text = self.paiPuNotId
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.winTitle.text = i18NStr.SHARE_LOG_VIEW_HEADLINE 
    uiElemsBinder.check_tips.text = i18NStr.SHARE_LOG_VIEW_TIPS
    uiElemsBinder.content.text = i18NStr.SHARE_LOG_VIEW_TITLE
end

return M
