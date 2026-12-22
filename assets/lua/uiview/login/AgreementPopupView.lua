--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/5/9 16:01:58
    Comment: 用户协议弹框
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

function M:OnShow(call_back)
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    --uiElemsBinder.contentText.hyperlinkColor = "#00ff00"
    uiElemsBinder.contentText.fnOnHrefClick = function(funName,paramStr)
        self:OnClickHref(funName);
    end
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local is_first_startup = sdkModel:IsFirstStartUp()
    local title = i18NStr.AGREEMENT_POPUP_TITLE
    local content = i18NStr.AGREEMENT_POPUP_CONTENT
    if is_first_startup then
        title = i18NStr.AGREEMENT_POPUP_TITLE_NEW
        content = i18NStr.AGREEMENT_POPUP_CONTENT_NEW
    end
    content = string.gsub(content, "<a href", "<link")
    content = string.gsub(content, "</a>", "</link>")
    self.call_back = call_back
    uiElemsBinder.contentText.text = content
    uiElemsBinder.titleTxt.text = title
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.btnLeft, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.btnRight, self.OnClickBtnRight)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickBtnRight()
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    sdkModel:SaveAgreementPopup()
    if self.call_back ~= nil then
        self.call_back()
    end
    self:Close()
end

function M:OnClickHref(name)
    log("OnClickHref %s", name)
    if name == "privacy" then
        if AppInfo.Channel == ChannelName.dmm then
            CommonHelper.OpenURL("https://dmg.mahjong-jp.com/privacyPolicy")
            return;
        end
        if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
            CommonHelper.OpenURL("https://www.mahjong-jp.com/privacyPolicy")
        --elseif LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
            --csharp.Application.OpenURL("https://www.mahjong-jp.com/tc/privacyPolicy")
        else
            CommonHelper.OpenURL("https://www.mahjong-jp.com/en/privacyPolicy")
        end
    else
        if AppInfo.Channel == ChannelName.dmm then
            CommonHelper.OpenURL("https://dmg.mahjong-jp.com/termsofService")
            return;
        end
        if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
            CommonHelper.OpenURL("https://www.mahjong-jp.com/termsofService")
        --elseif LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
            --csharp.Application.OpenURL("https://www.mahjong-jp.com/tc/termsofService")
        else
            CommonHelper.OpenURL("https://www.mahjong-jp.com/en/termsofService")
        end
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
