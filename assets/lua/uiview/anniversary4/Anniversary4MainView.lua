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

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class Anniversary4MainViewBinder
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
    ---@type Anniversary4MainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type Anniversary4Model
    self.Anniversary4Model = GameModules.ModelMgr:GetModel(EModelType.Anniversary4Model)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.Anniversary4Model:anniversary4Activity()
    self:RefreshCurrency()
    self.Anniversary4Model:PlayActBgMusic()
end

--订阅事件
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

    Event.AddSelfListener(self, InternalEvt.ghActivityRefershRed, self.RefershRed)
    Event.AddSelfListener(self, NetEvt.anniversary4Activity, self.OnMainInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, NetEvt.anniversary4GameInfo, self.OnRefershMainInfo)
end

function M:RefershRed()
    self.timerTable:Append(function()
        self.Anniversary4Model:anniversary4Activity()
    end,1,1)
end

function M:OnClickProgressBtn()
    CommonHelper.GameFlowLog("activity_4rd_story_display")
    UIHelper.ShowView(UIViewDef.Anniversary4Plot)
    --self.mainInfo = self.Anniversary4Model:GetMainInfo()
   --[[ if self.mainInfo and self.mainInfo.redPointMining then
        self.mainInfo.redPointMining = false
        self.uiElemsBinder.boxBtnRed:SetActive(false)
    end]]
end

function M:OnClickTaskBtn()
    CommonHelper.GameFlowLog("activity_4rd_task_display")
    UIHelper.ShowView(UIViewDef.Anniversary4Task)
end


function M:OnClickShopBtn()
    CommonHelper.GameFlowLog("activity_4rd_store_display")
    UIHelper.ShowView(UIViewDef.Anniversary4Shop)
    if self.mainInfo.exchangeRedPoint then
        self.timerTable:Append(function()
            self.Anniversary4Model:anniversary4Activity()
            self.activityModel:activityList()
        end,1,1)
    end
end

function M:OnClickGameBtn()
    CommonHelper.GameFlowLog("activity_4rd_game_display")
   --[[ local sushiGameModel = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    sushiGameModel:InitCfg()
    UIHelper.ShowView(UIViewDef.SuShiGameEnter)]]
    UIHelper.ShowView(UIViewDef.SkillMahjongGameEnter)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.Anniversary4Coin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:OnRefershMainInfo()
    self.Anniversary4Model:anniversary4Activity()
end

function M:OnMainInfo()
    self.mainInfo = self.Anniversary4Model:GetMainInfo()
    if self.mainInfo.isFirstView then
        self.mainInfo.isFirstView = false
        local storyListDatas = self.mainInfo.levelList
        local data = storyListDatas[1]
        local storyName = self.Anniversary4Model:GetStroyNameById(data.id)
        if storyName then
            CommonHelper.PlayStoryByFileName(storyName,function()
                --4.重新打开界面
                --self.uiElemsBinder.animator:Play("打开动效", 0, 0)
            end,true)
        end
    end

    self:RefreshRed()
end

function M:RefreshRed()
    self.mainInfo = self.Anniversary4Model:GetMainInfo()
    self.uiElemsBinder.gameRed:SetActive(self.mainInfo.redPointGame)
    self.uiElemsBinder.progressRed:SetActive(self.mainInfo.redPointSpecialTask)
    self.uiElemsBinder.taskRed:SetActive(self.mainInfo.redPointTask)
    self.uiElemsBinder.shopRed:SetActive(self.mainInfo.redPointExchange)
end


function M:OnClickCurrencyBtn(go)
    --CommonHelper.GameFlowLog("activity_gh_home_btn_token_info_click")
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.Anniversary4Coin], pos)
end


function M:OnClickTipBtn()
    --UIHelper.ShowView(UIViewDef.GHLycorisGuide)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.Anniversary4Rule)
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

function M:OnDestroy()
end
--界面销毁

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_4anniv_rule_title_003)
end

return M
