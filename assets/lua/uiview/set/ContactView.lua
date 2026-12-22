--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/24 10:38:09
    Comment: 联系弹框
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
local contact_mail = "riichicitysupport@mahjong-jp.com"
local social_group_config = {
    discord = {
        icon = "login_help_discord",
       
        url = "https://discord.com/invite/5z3Nw2rPNx",
    },
    facebook = {
        icon = "login_help_fb",
        url = "https://www.facebook.com/Riichi-City-107331518266065",
    },
    line = {
        icon = "login_help_line",
        url = "https://www.mahjong-jp.com/zh/linegroup",
    },
    qq = {
        icon = "login_help_qq",
        data = "1087064542",
    },
    twitter_jp = {
        icon = "login_help_twitter",
        url = "https://twitter.com/riichicity_jp",
    },
    twitter_ko = {
        icon = "login_help_twitter",
        url = "https://twitter.com/RiichiCity_KR",
    },
}

local position_config = {
    [1]={
        Vector3(4.5,211.4,0),
        Vector3(0,-12.839,0),
        Vector3(0,-205.5,0)
    },
    [2]={
        Vector3(4.5,159.9,0),
        Vector3(0,-87,0),
        Vector3(0,-279.661,0)
    }
}

local lan_to_social_group = {
    [LanguageType.Japanese] = {"discord","twitter_jp"},
    [LanguageType.Korean] = {"discord","twitter_ko"},
    [LanguageType.ChineseTraditional] = {"discord","line"},
    [LanguageType.ChineseSimplified] = {"discord","qq"},
    [LanguageType.English] = {"discord","facebook"},
}

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.customerSystemModel  = GameModules.ModelMgr:GetModel(EModelType.CustomerSystemModel)    
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.open_customer = false
end

function M:OnShow(open_customer,title,msg,posType)
    local uiElemsBinder = self.uiElemsBinder
    if posType == nil then
        posType = 1;
    end
    self.open_customer = open_customer
    local lan = LocalizationUtil.GetLanguage();
    local social_group = lan_to_social_group[lan];
    for i, v in pairs(social_group) do
        local social_group_config = social_group_config[v];
        self.uiElemsBinder.socialList[i].sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Login",social_group_config.icon);
    end
    if self.open_customer then
        uiElemsBinder.customerBtn:SetActive(true)
        self.customerSystemModel:csChatInfo()
    else
        uiElemsBinder.customerBtn:SetActive(false)
    end
    
    if title then
        uiElemsBinder.titleTxt.text = title
    else
        uiElemsBinder.titleTxt.text = i18NStr.SETTINGS_FEEDBACK
    end

    if msg then
        uiElemsBinder.title_txt.text = msg
    else
        uiElemsBinder.title_txt.text = i18NStr.FIND_PASSWORD_ERROR_1
    end

    uiElemsBinder.title_txt.transform.localPosition = position_config[posType][1]
    uiElemsBinder.link.localPosition = position_config[posType][2]
    uiElemsBinder.email.localPosition = position_config[posType][3]

    self:OnMsgUnReadUpdate()
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.copyBtn, self.OnClickCopyBtn)
    for i, v in pairs(self.uiElemsBinder.socialList) do
        UITools.AddSelfClickHandle(self, v.gameObject, self.OnClickSocialGroup, i);
    end
    UITools.AddSelfClickHandle(self, uiElemsBinder.customerBtn, self.OnClickCustomer)
    Event.AddSelfListener(self, NetEvt.csChatInfo, self.OnCsChatInfo)
    Event.AddSelfListener(self, NetEvt.msg_unread_update, self.OnMsgUnReadUpdate)
end

function M:OnClickSocialGroup(gameObject,index)
    local lan = LocalizationUtil.GetLanguage();
    local social_group = lan_to_social_group[lan];
    local _social_group_config = social_group_config[social_group[index]];
    if _social_group_config.data ~= nil then
        csharp.NativeBridge.CopyTextToClipboard(_social_group_config.data)
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_BUILD_COPY_SUCCESS_TIPS)
    else
        CommonHelper.OpenURL(_social_group_config.url)
    end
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

function M:OnClickConfirmBtn()
    if self.ok_cb ~= nil then
        self.ok_cb()
    end
    self:OnClickClose()
end

function M:OnClickCopyBtn()
    csharp.NativeBridge.CopyTextToClipboard(contact_mail)
    CommonHelper.ShowTips(i18NStr.CONTACT_COPY_TIPS)
end

function M:OnClickCustomer()
    self:Close()
    UIHelper.ShowView(UIViewDef.CustomerSystem)
    CommonHelper.GameFlowLog("common_online_assistant_icon_click",1)
end

function M:OnCsChatInfo(data,req_data)
    if data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    if data.show then
        uiElemsBinder.tag1:SetActive(true)
        uiElemsBinder.tag2:SetActive(false)
    else
        uiElemsBinder.tag1:SetActive(false)
        uiElemsBinder.tag2:SetActive(true)
    end
end

function M:OnMsgUnReadUpdate(_)
    local unread_count = self.customerSystemModel:GetUnReadMsgCount()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.redPoint:SetActive(unread_count > 0)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_YES
    uiElemsBinder.url_txt.text = i18NStr.FIND_PASSWORD_ERROR2
    uiElemsBinder.customerName.text = i18NStr.ASSISTANT_ENTRANCE_1
end

return M
