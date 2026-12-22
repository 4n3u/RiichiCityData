local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local idx_to_url = {
    [1] = "https://mahjong-jp.com/termsofService",
    [2] = "https://mahjong-jp.com/privacyPolicy",
    [3] = "https://mahjong-jp.com/legal1",
    [4] = "https://mahjong-jp.com/legal2",
}

local idx_to_url2 = {
    [1] = "https://mahjong-jp.com/en/termsofService",
    [2] = "https://mahjong-jp.com/en/privacyPolicy",
    [3] = "https://mahjong-jp.com/legal1",
    [4] = "https://mahjong-jp.com/legal2",
}

local dmm_idx_to_url = {
    [1] = "https://dmg.mahjong-jp.com/termsofService",
    [2] = "https://dmg.mahjong-jp.com/privacyPolicy",
    [3] = "https://dmg.mahjong-jp.com/legal1",
    [4] = "https://dmg.mahjong-jp.com/legal2",
}

local dmm_menu_text = {
    [1] = [[DMM GAMES Store App]],
    [2] = [[DMM Point Charge]],
    [3] = [[Terms of Service]],
    [4] = [[Inquiry Form]],
}

local event_log = {
    [1] ="terms_of_service",
    [2] ="privacy_policy",
    [3] ="specified",
    [4] ="payment",
}

function M:ctor()

end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(isDMMStoreMenu)
    self.isDMMStoreMenu = isDMMStoreMenu == true
    if self.isDMMStoreMenu then
        self.isShowLastTwoItem = true
        for _, txt in ipairs(self.uiElemsBinder.content_list) do
            txt.gameObject:SetActive(true)
            txt.text = dmm_menu_text[_]
        end
        self.uiElemsBinder.titleTxt.text = "DMM GAMES"
        return
    end

    self.isShowLastTwoItem = true
    local cur_language =  LocalizationUtil.GetLanguage()
    if cur_language ~= LanguageType.Japanese then
        self.isShowLastTwoItem = false
    end
    self.uiElemsBinder.content_list[3].gameObject:SetActive(self.isShowLastTwoItem)
    self.uiElemsBinder.content_list[4].gameObject:SetActive(self.isShowLastTwoItem)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    for _, txt in ipairs(uiElemsBinder.content_list) do
        UITools.AddSelfClickHandle(self, txt.gameObject, self.OnClickTxt, _)
    end
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    UITools.RemoveSelfClickHandle(self)
    --Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
end

function M:OnClickTxt(go, idx)
    if self.isDMMStoreMenu then
        DMMGamesSDKManager.Instance:OpenDMMStoreMenu(idx)
        return
    end

    local url
    if AppInfo.Channel == ChannelName.dmm then
        url = dmm_idx_to_url
    elseif not self.isShowLastTwoItem then
        url = idx_to_url2
    else
        url = idx_to_url
    end
    CommonHelper.OpenURL(url[idx])
    local eventStr = UIHelper.CreateEventKey(event_log[idx]);
    CommonHelper.GameFlowLog(eventStr);

end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    local keyPrefix = AppInfo.Channel == ChannelName.dmm and "DMM_SET_PRIVACY_" or "SET_PRIVACY_"
    for _, txt in ipairs(uiElemsBinder.content_list) do
        txt.text = i18NStr[keyPrefix .. _] or i18NStr["SET_PRIVACY_" .. _]
    end
    uiElemsBinder.titleTxt.text = i18NStr.SETTINGS_TC
end

return M
