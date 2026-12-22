--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/8/19 12:26:35
    Comment: 收藏牌譜界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end
--[[
    is_update为更新牌谱备注
]]
function M:OnShow(paiPuId, is_update,isFLHS,remark)
    self.paiPuId = paiPuId
    self.is_update = is_update
    self:ForceRefreshLayer()
    if isFLHS then
        self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMeeting", "tanchuang_di2")
        self.uiElemsBinder.closeBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMeeting", "tanchuang_guanbi")
    else
        self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonPopup, "common_pop_frame_light")
        self.uiElemsBinder.closeBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonPopup, "common_popup_btn_close_0")
    end
    if remark ~= nil and remark ~= "" then
        self.uiElemsBinder.name_input.text = remark
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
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
    local remark = self.uiElemsBinder.name_input.text
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    if self.is_update then
        replayModel:updateCollectInfo(self.paiPuId, remark)
    else
        replayModel:collectPaiPu(self.paiPuId, false, remark)
    end
    self:OnClickClose()
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.name_placeholder.text = i18NStr.COLLECT_LOG_VIEW_SUB_TITLE
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.title_txt.text = i18NStr.COLLECT_LOG_VIEW_HEADLINE
    uiElemsBinder.sub_title_txt.text = i18NStr.COLLECT_LOG_VIEW_TITLE
end

return M
