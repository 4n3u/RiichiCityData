--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2022/10/14 11:12:10
    Comment: 社群邀请活动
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

local social_group_config = {
    discord = {
        icon = "invitation_icon_discord",
        name = "ACTIVITY_SOCIAL_GROUP_INVITE_DISCORD",
        btn_name = "ACTIVITY_SOCIAL_GROUP_BTN_JOIN",
        url = "https://discord.com/invite/5z3Nw2rPNx",
    },
    facebook = {
        icon = "invitation_icon_fb",
        name = "ACTIVITY_SOCIAL_GROUP_INVITE_FACEBOOK",
        btn_name = "ACTIVITY_SOCIAL_GROUP_BTN_FOLLOW",
        url = "https://www.facebook.com/Riichi-City-107331518266065",
    },
    line = {
        icon = "invitation_icon_line",
        name = "ACTIVITY_SOCIAL_GROUP_INVITE_LINE",
        btn_name = "ACTIVITY_SOCIAL_GROUP_BTN_JOIN",
        url = "https://www.mahjong-jp.com/zh/linegroup",
    },
    qq = {
        icon = "invitation_icon_qq",
        name = "ACTIVITY_SOCIAL_GROUP_INVITE_QQ",
        btn_name = "ACTIVITY_SOCIAL_GROUP_BTN_COPY",
        url = "",
        data = "1087064542",
    },
    twitter_jp = {
        icon = "invitation_icon_twitter",
        name = "ACTIVITY_SOCIAL_GROUP_INVITE_TWITTER",
        btn_name = "ACTIVITY_SOCIAL_GROUP_BTN_FOLLOW",
        url = "https://twitter.com/riichicity_jp",
    },
    twitter_ko = {
        icon = "invitation_icon_twitter",
        name = "ACTIVITY_SOCIAL_GROUP_INVITE_TWITTER",
        btn_name = "ACTIVITY_SOCIAL_GROUP_BTN_FOLLOW",
        url = "https://twitter.com/RiichiCity_KR",
    },
}

local lan_to_social_group = {
    [LanguageType.Japanese] = "twitter_jp",
    [LanguageType.Korean] = "twitter_ko",
    [LanguageType.ChineseTraditional] = "line",
    [LanguageType.ChineseSimplified] = "qq",
    [LanguageType.English] = "facebook",
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.discordNodeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.discordNode)
    self.otherNodeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.otherNode)
end

function M:OnShow(activity_data)
    --self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activityModel = activityModel
    activityModel:joinCommunityTaskProgress(activity_data.activityId)
    self:UpdateActivityData()
end

--订阅事件
function M:OnInitEvent()
    local discordNodeBinder = self.discordNodeBinder
    UITools.AddSelfButtonClick(self, discordNodeBinder.inviteBtn, self.OnClickInvite1)
    UITools.AddSelfClickHandle(self, discordNodeBinder.goodsItem, self.OnClickAward1)

    local otherNodeBinder = self.otherNodeBinder
    UITools.AddSelfButtonClick(self, otherNodeBinder.inviteBtn, self.OnClickInvite2)
    UITools.AddSelfClickHandle(self, otherNodeBinder.goodsItem, self.OnClickAward2)

    Event.AddSelfListener(self, NetEvt.joinCommunityTaskProgress, self.OnJoinCommunityTaskProgress)
    Event.AddSelfListener(self, NetEvt.joinCommunityReceiveTaskAward, self.OnJoinCommunityReceiveTaskAward)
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

function M:OnClickInvite1()
    CommonHelper.OpenURL(social_group_config.discord.url)
    if self.progress_data[1].status ~= EnumDefine.TaskStatus.Received then
        self.activityModel:joinCommunityReceiveTaskAward(self.activity_data.activityId, self.progress_data[1].id)
    end
end

function M:OnClickInvite2()
    local cfg = self:GetCurLanGroupCfg()
    if cfg.url ~= "" then
        CommonHelper.OpenURL(cfg.url)
    elseif cfg.data ~= nil then
        csharp.NativeBridge.CopyTextToClipboard(cfg.data)
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_BUILD_COPY_SUCCESS_TIPS)
    end
    if self.progress_data[2].status ~= EnumDefine.TaskStatus.Received then
        self.activityModel:joinCommunityReceiveTaskAward(self.activity_data.activityId, self.progress_data[2].id)
    end
end

function M:OnClickAward1(go)
    if self.progress_data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ItemTips, self.progress_data[1].award[1], go.transform.position)
end

function M:OnClickAward2(go)
    if self.progress_data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ItemTips, self.progress_data[2].award[1], go.transform.position)
end

function M:UpdateNode(binder, social_cfg_item, task_progress)
    if binder.icon ~= nil then
        binder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivitySocialGroup, social_cfg_item.icon)
    end
    binder.name.text = i18NStr[social_cfg_item.name]
    binder.btnTxt.text = i18NStr[social_cfg_item.btn_name]
    local goodsBinder = CommonHelper.GetUIElemBinder(binder.goodsItem)
    local award = task_progress.award[1]
    if award.category == nil or award.category == EnumDefine.Category.Item then
        local cfg_item =  Configuration.item_config[award.itemId]
        if cfg_item.type == EnumDefine.ItemType.AvatarFrame or cfg_item.type == EnumDefine.ItemType.PersonalHead then
            ItemHelper.UpdateItemData(goodsBinder, award, self.uiResLoaderCmptCache)
        else
            goodsBinder.nameTxt.text = cfg_item.name
            goodsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
            goodsBinder.icon:SetNativeSize()
        end
    else
        ItemHelper.UpdateItemData(goodsBinder, award, self.uiResLoaderCmptCache)
    end
    
    goodsBinder.received:SetActive(task_progress.status == EnumDefine.TaskStatus.Received)
end

function M:UpdateActivityData()
    local progress_data = self.activityModel:GetProgressData(self.activity_data.activityId)
    if progress_data == nil then
        return
    end
    self.progress_data = progress_data
    self:UpdateNode(self.discordNodeBinder, social_group_config.discord, progress_data[1])

    self:UpdateNode(self.otherNodeBinder, self:GetCurLanGroupCfg(), progress_data[2])
end

function M:GetCurLanGroupCfg()
    local cur_language = LocalizationUtil.GetLanguage()
    local group_name = lan_to_social_group[cur_language]
    return social_group_config[group_name]
end

function M:OnJoinCommunityTaskProgress(data, req_data)
    self:UpdateActivityData()
end

function M:OnJoinCommunityReceiveTaskAward(data, req_data)
    if req_data.id ~= nil and self.progress_data ~= nil then
        for _, progress in ipairs(self.progress_data) do
            if progress.id == req_data.id then
                CommonHelper.ShowReward(progress.award)
                break
            end
        end
    end
    self.activityModel:joinCommunityTaskProgress(self.activity_data.activityId)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    uiElemsBinder.des.text = i18NStr.ACTIVITY_SOCIAL_GROUP_DES
end

return M
