--[[
    %@des
]]
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActCenterMpGuideViewBinder
---@field goButton UnityEngine.GameObject
---@field xbtn UnityEngine.GameObject
---@field youtubebtn UnityEngine.GameObject
---@field discardbtn UnityEngine.GameObject
---@field facebookbtn UnityEngine.GameObject
---@field qqbtn UnityEngine.GameObject
---@field bilibilibtn UnityEngine.GameObject
---@field activityTimeText UnityEngine.UI.Text
---@field goButtonText UnityEngine.UI.Text
---@field activityDescText UnityEngine.UI.Text
---@field guanzhuText UnityEngine.UI.Text
---@field logo UnityEngine.UI.Image
---@field btnImg UnityEngine.UI.Image
---@field itemList table

function M:OnBindVariable()
    ---@type ActCenterMpGuideViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

--服务器下发的social link name -> 面板按钮字段名
local SOCIAL_NAME_2_BTN = {
    X = "xbtn",
    YouTube = "youtubebtn",
    Discord = "discardbtn",
    FB = "facebookbtn",
    BiliBili = "bilibilibtn",
    QQ = "qqbtn",
}

--本地语言 -> 服务器social link用的lang（zh-hk为繁体中文）
local LANGUAGE_2_SERVER_LANG = {
    [LanguageType.English] = "en",
    [LanguageType.Japanese] = "ja",
    [LanguageType.Korean] = "ko",
    [LanguageType.ChineseTraditional] = "zh-hk",
    [LanguageType.ChineseSimplified] = "zh",
}

function M:OnInit(viewGo)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow(activityData)
    self.activityData = activityData
    self.activity_id = activityData and activityData.activityId
    self:RequestMpGuideInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goButton, self.OnClickJoinBtn)
    for _,btnKey in pairs(SOCIAL_NAME_2_BTN) do
        UITools.AddSelfClickHandle(self, uiElemsBinder[btnKey], self.OnClickSocialBtn, btnKey)
    end
    for index,itemGo in pairs(uiElemsBinder.itemList) do
        UITools.AddSelfClickHandle(self, itemGo, self.OnClickItemGo,index)
    end
    Event.AddSelfListener(self, NetEvt.mpGuideInfo, self.OnMpGuideInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RequestMpGuideInfo()
    local lang = LANGUAGE_2_SERVER_LANG[LocalizationUtil.GetLanguage()]
    self.activityModel:mpGuideInfo(self.activity_id, lang)
end

function M:OnMpGuideInfo()
    ---@type MPGuideInfo
    local data = self.activityModel:GetMpGuideInfoData()
    if data == nil then
        return
    end
    self.formUrl = data.formUrl
    self.awards = data.awards
    self:RefreshShareButtons(data.socialLinks)
end

function M:RefreshShareButtons(socialLinks)
    local uiElemsBinder = self.uiElemsBinder
    local curLang = LANGUAGE_2_SERVER_LANG[LocalizationUtil.GetLanguage()]
    self.social_url_map = {}
    for _,link in pairs(socialLinks or {}) do
        --不传lang请求时服务器会返回全部语言的链接，这里再按当前语言过滤一遍
        if link.lang == curLang then
            local btnKey = SOCIAL_NAME_2_BTN[link.name]
            if btnKey and link.url ~= "" then
                self.social_url_map[btnKey] = link.url
            end
        end
    end
    for _,btnKey in pairs(SOCIAL_NAME_2_BTN) do
        uiElemsBinder[btnKey]:SetActive(self.social_url_map[btnKey] ~= nil)
    end
end

function M:OnClickJoinBtn()
    if self.formUrl then
        CommonHelper.OpenURL(self.formUrl)
    end
end

function M:OnClickSocialBtn(go,btnKey)
    local url = self.social_url_map and self.social_url_map[btnKey]
    if url then
        CommonHelper.OpenURL(url)
    end
end

function M:OnClickItemGo(go,index)
    ---@type Award
    local award = self.awards and self.awards[index]
    if award == nil then
        return
    end
    if award.category == EnumDefine.Category.Title then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, award.itemID or award.itemId, go.transform.position)
    else
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = award.itemID or award.itemId, num = award.itemNum or award.count}, go.transform.position)
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_mp_wish_gift_time)
end

return M
