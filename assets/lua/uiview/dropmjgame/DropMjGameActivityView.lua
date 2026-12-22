local SimpleListView = require "UIView.Common.SimpleListView"

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local cache_vec3 = Vector3.New(0, 0, 0)

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    ---@type DropMjGameModel
    self.dropMjGameModel = GameModules.ModelMgr:GetModel(EModelType.DropMjGameModel)

    self.rewardBinders = {}
    for i, v in ipairs(self.uiElemsBinder.rewardItems) do
        self.rewardBinders[i] = CommonHelper.GetUIElemBinder(v)
        UITools.AddSelfClickHandle(self, v, self.OnClickReward, i)
    end

    self.perviewElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.rewardPerviewNode)

    self.perviewPerviewRewardListView = SimpleListView.new(self.perviewElemsBinder.rewards, self.perviewElemsBinder.rewardPerviewItemPrefab, self.OnInitRewardPerviewItem, self.OnUpdateRewardPerviewItem, self)
end

function M:OnShow()
    self.uiElemsBinder.animRoot:Update(0)

    self.isClickClose = false

    DropMjGameHelper.PlayActivityBgMusic()
    self:OnPervieCloseClick()
    local lastData = self.dropMjGameModel:GetActivityInfoData()
    if lastData then
        self:OnMjTetrisInfo(lastData)
    end
    self.dropMjGameModel:mjTetrisInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfButtonClick(self, uiElemsBinder.backButton, self.OnCloseClick)
    UITools.AddSelfButtonClick(self, uiElemsBinder.ruleButton, self.OnRuleBtnClick)
    UITools.AddSelfButtonClick(self, uiElemsBinder.imfButton, self.OnImfBtnClick)
    UITools.AddSelfButtonClick(self, uiElemsBinder.starButton, self.OnStartBtnClick)
    UITools.AddSelfButtonClick(self, uiElemsBinder.ranksButton, self.OnRankBtnClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.moneyBtn, self.OnMoneyBtnClick)

    UITools.AddSelfClickHandle(self, self.perviewElemsBinder.closeMask, self.OnPervieCloseClick)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.mjTetrisInfo, self.OnMjTetrisInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnCloseClick()
    self.isClickClose = true

    ---@type AnnualSummerModel
    local annualSummerModel = GameModules.ModelMgr:GetModel(EModelType.AnnualSummer)
    local isAimActivtyEnd = annualSummerModel:CheckIsActivityEnd(2,true,true)
    if not isAimActivtyEnd then
        --CommonHelper.GameFlowLog("activity_dr_sign_in_entry_click")
        UIHelper.ShowView(UIViewDef.AnnualSummerMain)
    end
    annualSummerModel:anniversary25ActivityInfo()
    self:Close()
end

function M:OnPervieCloseClick()
    self.uiElemsBinder.rewardPerviewNode:SetActive(false)
end

function M:OnClickReward(go, index)
    local infoData = self.dropMjGameModel:GetActivityInfoData()

    local data = infoData.progressList[index]
    if data.status == EnumDefine.TaskStatus.Finish then
        self.dropMjGameModel:mjTetrisReceiveTaskAward(data.id)
    else
        self:OpenPerview(index)
    end
end

function M:OnStartBtnClick()
    CommonHelper.GameFlowLog("activity_25anniv_start_click")
    UIHelper.ShowView(UIViewDef.DropMjGame)
end

function M:OnRankBtnClick()
    UIHelper.ShowView(UIViewDef.DropMjGameRank)
end

function M:OnImfBtnClick()
    UIHelper.ShowView(UIViewDef.AnnualSummerRule)
end

function M:OnRuleBtnClick()
    UIHelper.ShowView(UIViewDef.DropMjGameHelp)
end

function M:OnMoneyBtnClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.AnnualSummerCoin], pos)
end

function M:OnMjTetrisInfo(data)
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.scoreText.text = data.score

    local progress = Mathf.Clamp(data.allTimes / data.progressList[#data.progressList].awardTimes, 0, 1)
    uiElemsBinder.progressBar.value = progress
    uiElemsBinder.progressText.text = math.floor(progress * 100) .. "%"

    for i, progressData in ipairs(data.progressList) do
        local rewardBinder = self.rewardBinders[i]

        local iconName = progressData.status == EnumDefine.TaskStatus.Received and "center_bar_rewards_icon_01" or "center_bar_rewards_icon_02"
        rewardBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DropMjGameActivityPanel", iconName)
        rewardBinder.icon:SetNativeSize()
        rewardBinder.redPoint:SetActive(progressData.status == EnumDefine.TaskStatus.Finish)
    end

    self:OnExpNumChange()
end

function M:OnExpNumChange()
    local expTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AnnualSummerCoin)
    self.uiElemsBinder.moneyText.text = FormatUtil.FormatAmout7(expTextNum)
end

function M:OpenPerview(index)
    self.uiElemsBinder.rewardPerviewNode:SetActive(true)

    local infoData = self.dropMjGameModel:GetActivityInfoData()

    local data = infoData.progressList[index]

    self.perviewPerviewRewardListView:UpdateListData(data.awardList)

    local go = self.uiElemsBinder.rewardItems[index]

    self.perviewElemsBinder.progressText.text = math.floor(index / #self.uiElemsBinder.rewardItems * 100) .. "%"
    self.perviewElemsBinder.rewardPerview.position = go.transform.position
end

function M:OnInitRewardPerviewItem(itemInfo)

end

function M:OnUpdateRewardPerviewItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    local cfg_item = Configuration.item_config[data.itemId]

    if cfg_item.type == EnumDefine.ItemType.AvatarFrame then
        if elemsBinder.avatarFrame ~= nil then
            local scale = Vector3.New(0.7,0.7, 0.7)
            CommonHelper.SetAvatarFrame(data.itemId,elemsBinder.avatarFrame.transform,nil,scale)
        end
        elemsBinder.icon.gameObject:SetActive(false)
    else
        elemsBinder.icon.sprite = UIHelper.LoadItemIcon(cfg_item, 0, self.uiResLoaderCmptCache)
        elemsBinder.icon:SetNativeSize()
    end

    elemsBinder.numTxt.text = data.count
    if cfg_item.frame == nil or cfg_item.frame == "" then
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_items")
    else
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg_item.frame)
    end
    -- uiElemsBinder.itemName.text = cfg_item.name

    --处理大小
    local item_type = cfg_item.type
    if item_type == EnumDefine.ItemType.Tablecloth then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    else
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnClose()
    if self.isClickClose then
        return
    end
    GameHelper.PlayDefaultBGM()
end

return M