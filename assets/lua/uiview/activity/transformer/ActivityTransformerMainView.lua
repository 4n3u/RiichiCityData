--[[
    %@des
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

local DifficultyTextColor = {
    Unlock = Color.New(1, 1, 1),
    Lock = Color.New(0.4980392, 0.8588236, 1),
}


--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityTransformerMainViewBinder
---@field mask UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field gameEnterBtn UnityEngine.GameObject
---@field currencyTipBtn UnityEngine.GameObject
---@field currencyBg UnityEngine.GameObject
---@field gameRedPoint UnityEngine.GameObject
---@field ruleTipPanel UnityEngine.GameObject
---@field currencyNum UnityEngine.UI.Text
---@field actTime UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type ActivityTransformerMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type ActivityTransformerModel
    self.activityTransformerModel = GameModules.ModelMgr:GetModel(EModelType.ActivityTransformerModel)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    self.difficultyListView = SimpleListView.new(self.uiElemsBinder.difficultyListViewContent, self.uiElemsBinder.difficultyItem, self.OnInitDifficultyItem, self.OnUpdateDifficultyItem, self)
end

function M:OnShow()
    self.selectedDifficulty = nil
    self.activityTransformerModel:transformerActivityInfo()
    self.transformerCardModel:transformerGameConfig()
    --货币刷新
    self:OnExpNumChange()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBg,self.OnClickCurrencyTipBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.gameEnterBtn,self.OnClickGameEnterBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tuJianBtn,self.OnClicktuJianBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.quanFuRewardBtn,self.OnClickQuanFuRewardBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.shopBtn,self.OnClickShopBtn)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.difficultyButton, self.OnDifficultyButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.diffMask, self.OnMaskClick)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.transformerActivityInfo, self.OnTransformerActivityInfo)
    Event.AddSelfListener(self, NetEvt.transformerGameConfig, self.OnTransformerGameConfig)
    Event.AddSelfListener(self, NetEvt.transformerEndGame, self.OnTransformerEndGame)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnTransformerActivityInfo()
    self:RefershView()
end

function M:RefershView()
    local actData = self.activityTransformerModel:GetTransformerActivityInfo()
    self.uiElemsBinder.tuJianBtnRed:SetActive(actData.redPointHandbook)
    self.uiElemsBinder.quanFuRewardBtnRed:SetActive(actData.redPointProgress)
    self.uiElemsBinder.shopBtnRed:SetActive(actData.redPointExchange)
    self.uiElemsBinder.progressText.text = actData.gameGlobalProgress.."%"
end

function M:OnTransformerEndGame(data)
    self.transformerCardModel:transformerGameConfig()
end

function M:OnTransformerGameConfig(data)
    self.unlockDifficultyInfo = data.unlockDifficultyInfo
    local difficultyList = {}
    for i = data.allMaxDifficulty or 1, 1, -1 do
        table.insert(difficultyList, {
            difficulty = i,
            isLock = i > data.maxDifficulty,
        })
    end
    if not self.selectedDifficulty then
        self:SetDifficulty(data.recentDifficulty)
    end

    self.difficultyListView:UpdateListData(difficultyList)
    self:SetShowDifficultyDropDown(false)
end

function M:OnInitDifficultyItem(itemInfo, params, index)
end

function M:OnUpdateDifficultyItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    elemsBinder.selected:SetActive(data.difficulty == self.selectedDifficulty)
    elemsBinder.lock:SetActive(data.isLock)
    elemsBinder.difficultyText.color = data.isLock and DifficultyTextColor.Lock or DifficultyTextColor.Unlock
    elemsBinder.difficultyText.text = string.format(i18NStr.t_general_difficulty,data.difficulty)

    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnDifficultyItemClick, data)
end

function M:OnDifficultyItemClick(go, data)
    if data.isLock then
        CommonHelper.ShowTips(i18NStr.DR_ACTIVITY_LOCKED)
    else
        self:SetDifficulty(data.difficulty)
    end
end


function M:GetLevelName(mode, node, layer)
    local modeName = mode == EnumDefine.TransformerGameMode.Normal and "同步测试" or "无尽模式"
    return string.format(i18NStr.t_gameplay_info_level, layer, node, modeName)
end

function M:SetDifficulty(difficulty)
    if self.selectedDifficulty == difficulty then
        return
    end
    self.selectedDifficulty = difficulty
    self.uiElemsBinder.difficultyButtonText.text = string.format(i18NStr.t_general_difficulty,difficulty)
    self.difficultyListView:ReloadDatas()
    self:SetShowDifficultyDropDown(false)

    local difficultyInfo = self.unlockDifficultyInfo[difficulty]
    local model = difficultyInfo.maxLayer <= difficultyInfo.normalModeLayer and EnumDefine.TransformerGameMode.Normal or EnumDefine.TransformerGameMode.Endless,difficultyInfo.maxLayerNode
    self.uiElemsBinder.topLvText.text = self:GetLevelName(model,difficultyInfo.maxLayerNode,difficultyInfo.maxLayer)
    self.uiElemsBinder.topScoreText.text = difficultyInfo.maxActionPoint
end

function M:SetShowDifficultyDropDown(isShow)
    local uiElemsBinder = self.uiElemsBinder
    if isShow == nil then
        isShow = not uiElemsBinder.difficultyListView.activeSelf
    end
    uiElemsBinder.difficultyListView:SetActive(isShow)
    uiElemsBinder.difficultyButtonArrow.localScale = Vector3(1, isShow and -1 or 1, 1)
end

function M:OnDifficultyButtonClick()
    self:SetShowDifficultyDropDown()
end

function M:OnMaskClick()
    self:SetShowDifficultyDropDown(false)
end


function M:OnExpNumChange()
    local expTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.TransCard)
    self.uiElemsBinder.currencyNum.text = FormatUtil.FormatAmout7(expTextNum)
end

function M:OnClickGameEnterBtn()
    ---@type TransformerCardModel
    local transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    transformerCardModel:EnterGame()
end

function M:OnClicktuJianBtn()
    UIHelper.ShowView(UIViewDef.ActivityTransformerSkillIcon)
end

function M:OnClickQuanFuRewardBtn()
    UIHelper.ShowView(UIViewDef.ActivityTransformerProgress)
end

function M:OnClickShopBtn()
    UIHelper.ShowView(UIViewDef.ActivityTransformerShop)
end

function M:OnClickCurrencyTipBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.TransCard], pos)
end

function M:OnClickClose()
    --CommonHelper.GameFlowLog("activity_sg_home_btn_back_click")
    self:Close()
end

function M:OnClickTip()
    --CommonHelper.GameFlowLog("activity_sg_home_btn_rule_click")
    --UIHelper.ShowView(UIViewDef.ActivitySgGuide,1)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
