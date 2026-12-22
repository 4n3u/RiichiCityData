--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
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

local cache_vec3 = Vector3.New(0, 0, 0)

local role_id_radom_map = {
    [1] = 10052,
    [2] = 10053,
    [3] = 10054,
    [4] = 10055,
    [5] = 10056,
}

local role_click_map = {
    [10052] = {
        contentKey = "sound_content_10052_8007",
        soundId = 8007,
    },
    [10053] = {
        contentKey = "sound_content_10053_8007",
        soundId = 8007,
    },
    [10054] = {
        contentKey = "sound_content_10054_8007",
        soundId = 8007,
    },
    [10055] = {
        contentKey = "sound_content_10055_3001",
        soundId = 3001,
    },
    [10056] = {
        contentKey = "sound_content_10056_8006",
        soundId = 8006,
    },
}

local role_enter_map = {
    [10052] = {
        contentKey = "sound_content_10052_5003",
        soundId = 5003,
    },
    [10053] = {
        contentKey = "sound_content_10053_8002",
        soundId = 8002,
    },
    [10054] = {
        contentKey = "sound_content_10054_5002",
        soundId = 5002,
    },
    [10055] = {
        contentKey = "sound_content_10055_5002",
        soundId = 5002,
    },
    [10056] = {
        contentKey = "sound_content_10056_5002",
        soundId = 5002,
    },
}

local role_openbox_map = {
    [10052] = {
        contentKey = "sound_content_10052_8003",
        soundId = 8003,
    },
    [10053] = {
        contentKey = "sound_content_10053_4003",
        soundId = 4003,
    },
    [10054] = {
        contentKey = "sound_content_10054_8005",
        soundId = 8005,
    },
    [10055] = {
        contentKey = "sound_content_10055_7004",
        soundId = 7004,
    },
    [10056] = {
        contentKey = "sound_content_10056_3001",
        soundId = 3001,
    },
}


local role_open_bigreward_map = {
    [10052] = {
        contentKey = "sound_content_10052_8004",
        soundId = 8004,
    },
    [10053] = {
        contentKey = "sound_content_10053_8005",
        soundId = 8005,
    },
    [10054] = {
        contentKey = "sound_content_10054_8004",
        soundId = 8004,
    },
    [10055] = {
        contentKey = "sound_content_10055_8004",
        soundId = 8004,
    },
    [10056] = {
        contentKey = "sound_content_10056_8004",
        soundId = 8004,
    },
}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class GHLycorisBlindBoxViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field homeBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field item UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field nextRoundGrey UnityEngine.GameObject
---@field onKeyOpenGrey UnityEngine.GameObject
---@field nextRoundBtn UnityEngine.GameObject
---@field onKeyOpenBtn UnityEngine.GameObject
---@field infoButton UnityEngine.GameObject
---@field currencyNum UnityEngine.UI.Text
---@field msgContent UnityEngine.UI.Text
---@field currencyViewIcon UnityEngine.UI.Image
---@field closeBtnImg UnityEngine.UI.Image
---@field content UnityEngine.RectTransform
---@field remainTicketNum UnityEngine.UI.Text
---@field bigRewardIcon UnityEngine.UI.Image
---@field roundImg1 UnityEngine.UI.Image
---@field roundImg2 UnityEngine.UI.Image
---@field roundText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type GHLycorisBlindBoxViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type GHLycorisModel
    self.GHLycorisModel = GameModules.ModelMgr:GetModel(EModelType.GHLycorisModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type MiningActivityData
    self.miningActivityData = nil
    self.allRewardIndexs = {}
    self.item_list_view = SimpleListView.new(self.uiElemsBinder.content, self.uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.GHLycorisModel:miningActivityInfo()
    self:RefreshCurrency()
    local radomRoleIndex = math.random(1,5)
    self.showRoleId = role_id_radom_map[radomRoleIndex]
    self:PlayEnterMsg(radomRoleIndex)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHomeBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)
    UITools.AddSelfClickHandle(self, uiElemsBinder.infoButton, self.OnClickInfoButton)
    UITools.AddSelfClickHandle(self, uiElemsBinder.nextRoundBtn, self.OnClickNextRoundBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.onKeyOpenBtn, self.OnClickOnKeyOpenBtn)

    Event.AddSelfListener(self, NetEvt.miningActivityInfo, self.OnMiningActivityInfo)
    Event.AddSelfListener(self, NetEvt.miningActivityDoDig, self.OnMiningActivityDoDig)
    Event.AddSelfListener(self, NetEvt.miningActivityDoDigAll, self.OnMiningActivityDoDigAll)
    Event.AddSelfListener(self, NetEvt.miningActivityDoReset, self.RefreshViewShow)
    Event.AddSelfListener(self, NetEvt.miningActivityHistory, self.OnMiningActivityHistory)
    Event.AddSelfListener(self, NetEvt.miningGetBigReward, self.OnGetRewardMsg)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)

    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

--断线重连回来
function M:OnLoginBack()
    self.GHLycorisModel:miningActivityInfo()
end

function M:OnMiningActivityInfo(data)

    self:RefreshViewShow()
end

function M:OnGetRewardMsg(isBigReward)
    if isBigReward then
        self:PlayOpenBigRewardMsg()
    else
        self:PlayOpenBoxMsg()
    end
end

function M:OnMiningActivityDoDig(data)
    self:OnGetReward(data)
end

function M:OnMiningActivityDoDigAll(allRewardIndexs,allRewards)
    self.allRewardIndexs = allRewardIndexs
    self.isBanClick = true
    self.item_list_view:ReloadDatas()
    self.timerTable:Append(function()
        self.miningActivityData = self.GHLycorisModel:GetMiningActivityData()
        local miningActivityDoDigResultInfo = self.GHLycorisModel:GetMiningActivityDoDigResultInfo()
        if self.miningActivityData.level == 5 and miningActivityDoDigResultInfo.isGetBigReward then
            local storyName = self.GHLycorisModel:GetStroyNameById(2)
            if storyName then
                CommonHelper.PlayStoryByFileName(storyName,function()
                    if #allRewards > 0 then
                        CommonHelper.ShowReward(allRewards)
                        self:OnGetReward(miningActivityDoDigResultInfo)
                    end
                    self.GHLycorisModel:ghActivityInfo()
                end,true)
            end
        else
            if #allRewards > 0 then
                CommonHelper.ShowReward(allRewards)
                self:OnGetReward(miningActivityDoDigResultInfo)
            end
        end
        Event.Brocast(NetEvt.miningGetBigReward,miningActivityDoDigResultInfo.isGetBigReward)
    end,0.6,1)
end

function M:OnGetReward(data)
    self.allRewardIndexs = {}
    if data.data and data.data.isAutoNext then
        self:RefreshViewShow()
    else
        self.GHLycorisModel:miningActivityInfo()
    end
    --[[if self.miningActivityData.level >= 6 then
        if self.isAllRewardGet then
            self:OnClickNextRoundBtn()
        end
    else
        if self.isAllRewardGet and self.isBigRewardGet then
            self:OnClickNextRoundBtn()
        end
    end]]
end

function M:OnMiningActivityDoReset(data)

end

function M:OnMiningActivityHistory(data)
    UIHelper.ShowView(UIViewDef.GHLycorisRewardRule)
end

function M:RefreshViewShow(openBoxIdexs)
    self.isBanClick = false
    self.miningActivityData = self.GHLycorisModel:GetMiningActivityData()
    if self.miningActivityData == nil then
        return
    end
    self.uiElemsBinder.roundText.text = self.miningActivityData.level
    self.uiElemsBinder.roundImg1.gameObject:SetActive(true)
    self.uiElemsBinder.roundImg2.gameObject:SetActive(true)
    self.uiElemsBinder.roundImg1.sprite = LocalizationUtil.GetLanSprite("title_left", "GHLycorisBlindBox", self.uiResLoaderCmptCache)
    self.uiElemsBinder.roundImg2.sprite = LocalizationUtil.GetLanSprite("title_right", "GHLycorisBlindBox", self.uiResLoaderCmptCache)
    self.uiElemsBinder.roundImg1:SetNativeSize()
    self.uiElemsBinder.roundImg2:SetNativeSize()
    if LocalizationUtil.GetLanguage() == LanguageType.Korean then
        self.uiElemsBinder.roundImg1.gameObject:SetActive(false)
    elseif LocalizationUtil.GetLanguage() == LanguageType.Japanese or LocalizationUtil.GetLanguage() == LanguageType.English then
        self.uiElemsBinder.roundImg2.gameObject:SetActive(false)
    end
    local posMapData = {}
    for i,v in pairs(self.miningActivityData.receivedAwards or {}) do
        posMapData[v.index] = v.awards[1]
    end

    self.isBigRewardGet = false
    self.isAllRewardGet = true
    self.boxDatas = {}
    for i=1,20 do
        local boxData = {}
        boxData.index = i
        if posMapData[i] ~= nil then
            boxData.reward = posMapData[i]
            if self.miningActivityData.bonus.awards[1] and self.miningActivityData.bonus.awards[1].itemId == posMapData[i].itemId then
                self.isBigRewardGet = true
            end
        else
            self.isAllRewardGet = false
        end
        table.insert(self.boxDatas,boxData)
    end
    self.item_list_view:UpdateListData(self.boxDatas)

    local isCanNext = self.miningActivityData.canReset
    self.uiElemsBinder.nextRoundGrey:SetActive(not isCanNext)
    self.uiElemsBinder.onKeyOpenGrey:SetActive(self.isAllRewardGet)
    self.uiElemsBinder.mainTips:SetActive(self.miningActivityData.tipsItemLeft > 0)
    if self.miningActivityData.level >= 6 then
        self.uiElemsBinder.bigReward:SetActive(false)
    else
        self.uiElemsBinder.bigReward:SetActive(true)
        local award = self.miningActivityData.bonus.awards[1]
        if award.category == EnumDefine.Category.Title then
            self.uiElemsBinder.bigRewardIcon.sprite = self.uiResLoaderCmptCache:LoadTitle(award.itemId)
        else
            local itemCfg = Configuration.item_config[award.itemId]
            self.uiElemsBinder.bigRewardIcon.sprite = UIHelper.LoadItemIcon(itemCfg, 0, self.uiResLoaderCmptCache)
        end
        self.uiElemsBinder.bigRewardIcon:SetNativeSize()
        self.uiElemsBinder.remainTicketNum.text = string.format(i18NStr.act_gh_text_important_2, self.miningActivityData.tipsItemLeft)
    end
end


function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.itemClick, self.OnClickItem, item_info)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if self.allRewardIndexs[data_idx] and not data.reward then
        elemsBinder.itemAnimRoot:SetActive(true)
    else
        elemsBinder.itemAnimRoot:SetActive(false)
    end

    local bgSprPath = data_idx % 2 == 1 and "center_item10_image" or "center_item11_image"
    elemsBinder.itemBg1.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GHLycorisBlindBox", bgSprPath)
    elemsBinder.itemBg2.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GHLycorisBlindBox", bgSprPath)
    if data.reward then
        elemsBinder.openShow:SetActive(true)
        elemsBinder.notOpenShow:SetActive(false)
        ---@type Award
        local reward = data.reward
        local item_cfg = Configuration.item_config[reward.itemId]
        if reward.category == EnumDefine.Category.Title then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.55, 0.55, 0.55)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(reward.itemId)
            elemsBinder.rewardText.text = ""
        else
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.rewardText.text = reward.count
        end
        elemsBinder.icon:SetNativeSize()
        elemsBinder.getedFlag:SetActive(true)
    else
        elemsBinder.openShow:SetActive(false)
        elemsBinder.notOpenShow:SetActive(true)
        elemsBinder.getedFlag:SetActive(false)
    end
end

function M:OnClickItem(go,item_info)
    local data = item_info.data
    local reward = data.reward
    if reward then
        if reward.category == EnumDefine.Category.Title then
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, reward.itemId, go.transform.position)
        else
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = reward.itemId, num = 1}, go.transform.position)
        end
    else
        if self.isBanClick then
            return
        end
        local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.GHLycorisCoin)
        if currNum < self.miningActivityData.costItemNum then
            CommonHelper.ShowTips(i18NStr.act_gh_tip_insufficient)
            return
        end
        --先播放动画，播放完了再发协议打开
        local binder = item_info.elemsBinder
        binder.itemAnimRoot:SetActive(true)
        self.isBanClick = true
        self.timerTable:Append(function()
            self.GHLycorisModel:miningActivityDoDig(data.index)
        end,0.55,1)
        CommonHelper.GameFlowLog("activity_gh_box_btn_open_click")
    end
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.GHLycorisCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:PlayEnterMsg(radomRoleIndex)
    for i=1,5 do
        local roleGo = self.uiElemsBinder.roleGos[i]
        roleGo:SetActive(radomRoleIndex == i)
    end
    local roleEnterData = role_enter_map[self.showRoleId]
    self:ShowMsgConent(roleEnterData.soundId,roleEnterData.contentKey)
end

function M:PlayOpenBoxMsg()
    local roleEnterData = role_openbox_map[self.showRoleId]
    self:ShowMsgConent(roleEnterData.soundId,roleEnterData.contentKey)
end

function M:PlayOpenBigRewardMsg()
    local roleEnterData = role_open_bigreward_map[self.showRoleId]
    self:ShowMsgConent(roleEnterData.soundId,roleEnterData.contentKey)
end

function M:ShowMsgConent(aimVoiceId,aimConentStrs)
    SoundManager.StopAudioByType(SoundType.Voice)
    local roleId = self.showRoleId
    local voiceId,strConent
    if aimVoiceId and aimConentStrs then
        voiceId = aimVoiceId
        strConent = aimConentStrs
    else
        local roleEnterData = role_click_map[self.showRoleId]
        voiceId = roleEnterData.soundId
        strConent = roleEnterData.contentKey
    end
    local len =  SoundManager.PlayWithRole(roleId,0,0, voiceId, SoundType.Voice)
    local conentStr = i18NStr[strConent]
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    self.hide_msg_timer = self.timerTable:Append(function()
        self.uiElemsBinder.msgBg:SetActive(false)
    end, len, -1)
    local msg_content = conentStr
    if msg_content ~= nil then
        self.uiElemsBinder.msgBg:SetActive(true)
        self.uiElemsBinder.msgContent.text = msg_content
    else
        self.uiElemsBinder.msgContent.text = ""
    end
end

function M:OnClickRole()
    CommonHelper.GameFlowLog("activity_exotic_Shiraha Asuka_click")
    self:ShowMsgConent()
end

function M:OnClickHomeBtn()
    CommonHelper.GameFlowLog("activity_gh_box_btn_home_click")
    self:Close()
    self.GHLycorisModel:CloseAllGHPanel()
end

function M:OnClickCurrencyBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.GHLycorisCoin], pos,"gh_frame_detail",Color.New(163/255,98/255,105/255,1))
end

function M:OnClickRuleBtn()
    CommonHelper.GameFlowLog("activity_gh_box_btn_rule_click")
    UIHelper.ShowView(UIViewDef.GHLycorisRule)
end

function M:OnClickInfoButton()
    CommonHelper.GameFlowLog("activity_gh_box_btn_info_click")
    UIHelper.ShowView(UIViewDef.GHLycorisRewardRule)
end

function M:OnClickNextRoundBtn()
    if self.isBanClick then
        return
    end
    self.miningActivityData = self.GHLycorisModel:GetMiningActivityData()
    if not self.miningActivityData.canReset then
        return
    end
    CommonHelper.GameFlowLog("activity_gh_box_btn_next_click")
    if self.isAllRewardGet then
        self.GHLycorisModel:miningActivityDoReset()
    else
        UIHelper.ShowView(UIViewDef.GHLycorisBlindBoxPop,function()
            self.GHLycorisModel:miningActivityDoReset()
        end)
    end
end

function M:OnClickOnKeyOpenBtn()
    if self.isBanClick then
        return
    end
    CommonHelper.GameFlowLog("activity_gh_box_btn_openAll_click")
    local currNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.GHLycorisCoin)
    if currNum >= self.miningActivityData.costItemNum then
        self.GHLycorisModel:miningActivityDoDigAll()
    else
        CommonHelper.ShowTips(i18NStr.act_gh_tip_insufficient)
    end
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_gh_box_btn_back_click")
    self:Close()
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
end
--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    self.uiElemsBinder.wordText.text = i18NStr.act_gh_text_open
end

return M
