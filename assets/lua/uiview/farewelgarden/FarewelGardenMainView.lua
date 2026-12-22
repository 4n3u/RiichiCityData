--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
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

-- 自动生成绑定代码，请勿手动修改--------------------
---@class FarewelGardenMainViewBinder
---@field gameBtn UnityEngine.GameObject
---@field taskBtn UnityEngine.GameObject
---@field shopBtn UnityEngine.GameObject
---@field progressBtn UnityEngine.GameObject
---@field gameRed UnityEngine.GameObject
---@field taskRed UnityEngine.GameObject
---@field shopRed UnityEngine.GameObject
---@field progressRed UnityEngine.GameObject
---@field fireCurrency UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field fireCurrencyCount UnityEngine.UI.Text
---@field activityTimeText UnityEngine.UI.Text
---@field titleImg UnityEngine.UI.Image
---@field gameTitle UnityEngine.UI.Image
---@field taskTitle UnityEngine.UI.Image
---@field shopTitle UnityEngine.UI.Image
---@field progressTitle UnityEngine.UI.Image
---@field dreamFoxKV Spine.Unity.SkeletonGraphic

function M:OnBindVariable()
    ---@type FarewelGardenMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
-- 自动生成绑定代码，请勿手动修改--------------------
function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type FarewelGardenModel
    self.FarewelGardenModel = GameModules.ModelMgr:GetModel(EModelType.FarewelGardenModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end


function M:OnShow()
    self.timerTable = TimerTable.new()
    self.FarewelGardenModel:dbhtActivityInfo()
    self:RefreshCurrency()
    self.FarewelGardenModel:PlayActBgMusic()
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTipBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.gameBtn, self.OnClickGameBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.progressBtn, self.OnClickProgressBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTaskBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShopBtn)

    Event.AddSelfListener(self, NetEvt.dbhtActivityInfo, self.OnMainInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
end

function M:RefershRed()
    self.timerTable:Append(function()
        self.FarewelGardenModel:dbhtActivityInfo()
    end,1,1)
end

function M:OnClickProgressBtn()
    CommonHelper.GameFlowLog("activity_4_5rd_story_display")
    UIHelper.ShowView(UIViewDef.FarewelGardenPlot)
    --self.mainInfo = self.FarewelGardenModel:GetMainInfo()
    --[[ if self.mainInfo and self.mainInfo.redPointMining then
         self.mainInfo.redPointMining = false
         self.uiElemsBinder.boxBtnRed:SetActive(false)
     end]]
end

function M:OnClickTaskBtn()
    CommonHelper.GameFlowLog("activity_4_5rd_task_display")
    UIHelper.ShowView(UIViewDef.FarewelGardenTask)
end


function M:OnClickShopBtn()
    CommonHelper.GameFlowLog("activity_4_5rd_store_display")
    UIHelper.ShowView(UIViewDef.FarewelGardenShop)
    if self.mainInfo.redPointExchange then
        self.timerTable:Append(function()
            self.FarewelGardenModel:dbhtActivityInfo()
            self.activityModel:activityList()
        end,1,1)
    end
end

function M:OnClickGameBtn()
    CommonHelper.GameFlowLog("activity_4_5rd_game_display")
    --[[ local sushiGameModel = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
     sushiGameModel:InitCfg()
     UIHelper.ShowView(UIViewDef.SuShiGameEnter)]]
    UIHelper.ShowView(UIViewDef.HiddenWarGameEnter)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.FarewelGardenCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:OnRefershMainInfo()
    self.FarewelGardenModel:dbhtActivityInfo()
end

function M:OnMainInfo()
    self.mainInfo = self.FarewelGardenModel:GetMainInfo()
    self:RefreshRed()
end

function M:RefreshRed()
    self.mainInfo = self.FarewelGardenModel:GetMainInfo()
    self.uiElemsBinder.gameRed:SetActive(self.mainInfo.redPointGame)
    self.uiElemsBinder.progressRed:SetActive(self.mainInfo.redPointStory)
    self.uiElemsBinder.taskRed:SetActive(self.mainInfo.redPointTask)
    self.uiElemsBinder.shopRed:SetActive(self.mainInfo.redPointExchange)
end


function M:OnClickCurrencyBtn(go)
    --CommonHelper.GameFlowLog("activity_gh_home_btn_token_info_click")
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.FarewelGardenCoin], pos)
end


function M:OnClickTipBtn()
    --UIHelper.ShowView(UIViewDef.GHLycorisGuide)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.FarewelGardenRule)
end

function M:OnClickClose()
    --CommonHelper.GameFlowLog("activity_gh_home_btn_back_click")
    self:Close()
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.activityModel:activityList()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_4_5anniv_time)
end

return M
