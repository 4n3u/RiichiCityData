--[[
    %@des
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end


local role_enter_map = {
    [1] = {
        contentKey = "sound_content_10050_7001",
        soundId = 7001,
    },
    [2] = {
        contentKey = "sound_content_10050_7009",
        soundId = 7009,
    },
    [3] = {
        contentKey = "sound_content_10050_5008",
        soundId = 5008,
    },
}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ShiningLadderS5ActMainViewBinder
---@field backButton UnityEngine.GameObject
---@field shanyaoButton UnityEngine.GameObject
---@field rewardsButton UnityEngine.GameObject
---@field ruleButton UnityEngine.GameObject
---@field rankItem UnityEngine.GameObject
---@field rewardItem UnityEngine.GameObject
---@field goButton UnityEngine.GameObject
---@field rewardRed UnityEngine.GameObject
---@field rewardRed UnityEngine.GameObject
---@field rankContent UnityEngine.RectTransform
---@field rewardContent UnityEngine.RectTransform
---@field rankTitleText UnityEngine.UI.Text
---@field rankDescText UnityEngine.UI.Text
---@field notRankText UnityEngine.UI.Text
---@field gotoText UnityEngine.UI.Text
---@field guanjunImg UnityEngine.UI.Image
---@field titleImg UnityEngine.UI.Image

function M:OnBindVariable()
    ---@type ShiningLadderS5ActMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.roleRankList =  SimpleListView.new(self.uiElemsBinder.rankContent, self.uiElemsBinder.rankItem, self.OnInitRoleItem, self.OnUpdateRoleItem, self)
    self.rewardList =  SimpleListView.new(self.uiElemsBinder.rewardContent, self.uiElemsBinder.rewardItem, self.OnInitRewardItem, self.OnUpdateRewardItem, self)
    self.roleDetailRankList =  SimpleListView.new(self.uiElemsBinder.rankDetailContent, self.uiElemsBinder.rankDetailitem, self.OnInitDetailRankItem, self.OnUpdateDetailRankItem, self)

    self.activityId = 445001
    ---@type ShiningLadderModel
    self.shiningLadderModel = GameModules.ModelMgr:GetModel(EModelType.ShiningLadderModel)

    ---@type SparkleQualifierInfo
    self.sparkleQualifierInfoData  = nil
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.shiningLadderModel:sparkleQualifierInfo(self.activityId)
    self:PlayAudioRadom()
    self:PlayActMusic()
end


function M:PlayActMusic()
    SoundManager.StopAudioByType(SoundType.back)
    local bg_name = "shining_ladder_bg1"
    if self.shiningLadderModel:HasSettled() then
        bg_name = "shining_ladder_bg2"
    end
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name)
    end
end


function M:PlayAudioRadom()
    local index = math.random(1,3)
    local roleEnterData = role_enter_map[index]
    local roleId = 10050
    local voiceId,strConent
    voiceId = roleEnterData.soundId
    strConent = roleEnterData.contentKey
    local len =  SoundManager.PlayWithRole(roleId,0,0, voiceId, SoundType.Voice)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.backButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.shanyaoButton, self.OnClickShanyaoButton)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.rewardsButton, self.OnClickRewardsButton)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ruleButton, self.OnClickRuleButton)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.goButton, self.OnClickGoButton)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.checkRankBtn, self.OnClickCheckRankBtn)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.guanjunImg.gameObject, self.OnClickGoToShop)

    Event.AddSelfListener(self, NetEvt.sparkleQualifierInfo, self.OnSparkleQualifierInfo)
    Event.AddSelfListener(self, NetEvt.sparkleQualifierSign, self.OnSparkleQualifierSign)
end

function M:OnClickGoToShop()
    local skinId = self.sparkleQualifierInfoData.curSkinId or 1005003
    CommonHelper.GameFlowLog("radiant_vote_outfit",skinId)
    UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.skin,nil,nil,skinId)
end

function M:OnClickGoButton()
    CommonHelper.GameFlowLog("radiant_vote_btn_vote")
    CommonHelper.OpenURL(self.sparkleQualifierInfoData.jumpUrl)
end

function M:OnClickCheckRankBtn()
    CommonHelper.OpenURL(self.sparkleQualifierInfoData.jumpUrl)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickShanyaoButton()
    CommonHelper.GameFlowLog("radiant_vote_hall")
    UIHelper.ShowView(UIViewDef.ShiningLadderCelebrity)
end

function M:OnClickRewardsButton()
    if self.sparkleQualifierInfoData.canSign then
        CommonHelper.GameFlowLog("radiant_vote_rewards")
        self.shiningLadderModel:sparkleQualifierSign(self.activityId)
    else
        CommonHelper.ShowTips(i18NStr.VIP_REWARD_COLLECTED)
    end
end

function M:OnClickRuleButton()
    CommonHelper.GameFlowLog("radiant_vote_rules")
    UIHelper.ShowView(UIViewDef.ShiningLadderS5ActrRule)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnSparkleQualifierSign()
    self.shiningLadderModel:sparkleQualifierInfo(self.activityId)
end

function M:OnSparkleQualifierInfo()
    self.sparkleQualifierInfoData = self.shiningLadderModel:GetSparkleQualifierInfo()
    self:OnRefershShow()
end

function M:OnRefershShow()
    local isToupiao = self.sparkleQualifierInfoData.status == 0
    self.uiElemsBinder.panelState1:SetActive(isToupiao)
    self.uiElemsBinder.panelState2:SetActive(not isToupiao)
    local rankDatas = self.sparkleQualifierInfoData.rankList
    if isToupiao then
        CommonHelper.GameFlowLog("radiant_vote_display1")
        self.uiElemsBinder.rewardsButton:SetActive(true)
        self.winRankNum = self.sparkleQualifierInfoData.accessCount or 14
        self.rankCount = #rankDatas
        self.roleRankList:UpdateListData(rankDatas)
        local rewardDatas = self.sparkleQualifierInfoData.webSignAwards
        self.rewardList:UpdateListData(rewardDatas)
        self.uiElemsBinder.rewardRed.gameObject:SetActive(self.sparkleQualifierInfoData.canSign)
    else
        CommonHelper.GameFlowLog("radiant_vote_display2")
        self.uiElemsBinder.rewardsButton:SetActive(false)
        local realDatas = {}
        for i=1,14 do
            local data = rankDatas[i]
            if data then
                table.insert(realDatas,data)
            end
        end
        self.roleDetailRankList:UpdateListData(realDatas)
    end
end

function M:OnInitDetailRankItem( item_info )
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.itemClick, self.OnClickDetailRankRole, item_info)
end

function M:OnClickDetailRankRole(go, item_info )
    ---@type SparkleQualifierRankEntity
    local data = item_info.data
    UIHelper.ShowView(UIViewDef.Role,data.roleId)
end

function M:OnUpdateDetailRankItem( item_info, data, data_idx )
    ---@type SparkleQualifierRankEntity
    local data = data;
    local elemsBinder = item_info.elemsBinder
    elemsBinder.headImg.sprite = UIHelper.LoadBigHead(data.roleId, 0,0, self.uiResLoaderCmptCache)
    elemsBinder.roleNameText.text = CommonHelper.GetRoleDefaultNickName(data.roleId, 0)
    elemsBinder.rankText.text = "NO."..data.rank
    elemsBinder.ticketText.text = data.point
end

function M:OnInitRoleItem( item_info )
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.headImg.gameObject, self.OnClickRole, item_info)
    --UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnJumpBtn, item_info)
    --UITools.AddSelfClickHandle(self, elemsBinder.icon.gameObject, self.OnClickTaskItem, item_info)
end

function M:OnClickRole(go, item_info )
    ---@type SparkleQualifierRankEntity
    local data = item_info.data
    UIHelper.ShowView(UIViewDef.RoleDes, nil,nil,data.roleId)
end

function M:OnUpdateRoleItem( item_info, data, data_idx )
    ---@type SparkleQualifierRankEntity
    local data = data;
    local elemsBinder = item_info.elemsBinder
    elemsBinder.headImg.sprite = UIHelper.LoadHeadSimple(data.roleId, 0,0, self.uiResLoaderCmptCache)
    elemsBinder.roleNameText.text = CommonHelper.GetRoleDefaultNickName(data.roleId, 0)
    local numFrontColor
    if data_idx <= self.winRankNum then
        numFrontColor = "FEB2EF"
    else
        numFrontColor = "BABBBE"
    end
    elemsBinder.numFrontText.text = string.format("<color=#"..numFrontColor..">NO.%s</color>",data.rank)
    elemsBinder.cor:SetActive(data_idx ~= self.rankCount)
end

function M:OnInitRewardItem( item_info )
    local elemsBinder = item_info.elemsBinder
    elemsBinder.rewardList =  SimpleListView.new(elemsBinder.rewardLayout, elemsBinder.item, self.OnInitDetailRewardItem, self.OnUpdateDetailRewardItem, self)

end

function M:OnUpdateRewardItem( item_info, data, data_idx )
    ---@type Award[]
    local awards = data;
    local elemsBinder = item_info.elemsBinder
    elemsBinder.numIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShiningLadderS5ActMain", "center_reward_item_num_" .. data_idx)
    elemsBinder.numIcon:SetNativeSize()

    if elemsBinder.rewardList then
        elemsBinder.rewardList:UpdateListData(awards)
    end
end


function M:OnInitDetailRewardItem( item_info )
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.itemClick, self.OnClickReward, item_info)
end

function M:OnUpdateDetailRewardItem( item_info, data, data_idx )
    ---@type Award
    local data = data;
    local elemsBinder = item_info.elemsBinder
    if data.category == EnumDefine.Category.Item then
        local itemConfig = Configuration.item_config[data.itemId]
        if itemConfig then
            elemsBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadItem(itemConfig.icon)
            elemsBinder.itemIcon:SetNativeSize()
        end
        elemsBinder.itemIcon.transform.localScale = Vector3.one * 0.65
    elseif data.category == EnumDefine.Category.Title then
        local titleConfig = Configuration.title_config[data.itemId]
        if titleConfig then
            elemsBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadTitle(data.itemId)
            elemsBinder.itemIcon:SetNativeSize()
        end
        elemsBinder.itemIcon.transform.localScale = Vector3.one * 0.48
    end

    elemsBinder.itemCntText.text = data.count
end

function M:OnClickReward(go, item_info )
    ---@type Award
    local award = item_info.data
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = award.itemId}, pos)
end


function M:OnClose()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.littleTittleTime.text = DateUtil.TransLocalTimeByStr(i18NStr.radiant_vote_refresh)
    self.uiElemsBinder.titleTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.radiant_vote_time)
end

return M
