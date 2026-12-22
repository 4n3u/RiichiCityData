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
---@class GHLycorisMainViewBinder
---@field closeBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field taskBtn UnityEngine.GameObject
---@field shopBtn UnityEngine.GameObject
---@field gameBtn UnityEngine.GameObject
---@field tips UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field backBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field taskBtnRed UnityEngine.GameObject
---@field shopBtnRed UnityEngine.GameObject
---@field discounBtnRed UnityEngine.GameObject
---@field msgContent UnityEngine.UI.Text
---@field tipsText UnityEngine.UI.Text
---@field currencyNum UnityEngine.UI.Text
---@field activityTimeText UnityEngine.UI.Text
---@field logoImg UnityEngine.UI.Image
---@field disscountBtnImg UnityEngine.UI.Image
---@field shopBtnImg UnityEngine.UI.Image
---@field taskBtnImg UnityEngine.UI.Image
---@field flag UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type GHLycorisMainViewBinder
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
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.GHLycorisModel:ghActivityInfo()
    self:RefreshCurrency()
    self.GHLycorisModel:PlayActBgMusic()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTipBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtn, self.OnClickBackBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.gameBtn, self.OnClickGameBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.boxBtn, self.OnClickBoxBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTaskBtn)

    Event.AddSelfListener(self, InternalEvt.ghActivityRefershRed, self.RefershRed)
    Event.AddSelfListener(self, NetEvt.ghActivityInfo, self.OnMainInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
end

function M:RefershRed()
    self.timerTable:Append(function()
        self.GHLycorisModel:ghActivityInfo()
    end,1,1)
end

function M:OnClickBoxBtn()
    CommonHelper.GameFlowLog("activity_gh_home_btn_box_click")
    UIHelper.ShowView(UIViewDef.GHLycorisBlindBox)
    self.mainInfo = self.GHLycorisModel:GetMainInfo()
    if self.mainInfo and self.mainInfo.redPointMining then
        self.mainInfo.redPointMining = false
        self.uiElemsBinder.boxBtnRed:SetActive(false)
    end
end

function M:OnClickTaskBtn()
    CommonHelper.GameFlowLog("activity_gh_home_btn_task_click")
    UIHelper.ShowView(UIViewDef.GHLycorisTask)
end

function M:OnClickGameBtn()
    CommonHelper.GameFlowLog("activity_gh_home_btn_game_click")
    local sushiGameModel = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    sushiGameModel:InitCfg()
    UIHelper.ShowView(UIViewDef.SuShiGameEnter)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.GHLycorisCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:OnMainInfo()
    self.mainInfo = self.GHLycorisModel:GetMainInfo()
    if self.mainInfo.isFirstView then
        self.mainInfo.isFirstView = false
        local storyListDatas = self.mainInfo.levelList
        local data = storyListDatas[1]
        local storyName = self.GHLycorisModel:GetStroyNameById(data.id)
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
    self.mainInfo = self.GHLycorisModel:GetMainInfo()
    self.uiElemsBinder.gameBtnRed:SetActive(self.mainInfo.redPointGame)
    self.uiElemsBinder.boxBtnRed:SetActive(self.mainInfo.redPointMining)
    self.uiElemsBinder.taskBtnRed:SetActive(self.mainInfo.redPointTask)
end


function M:OnClickCurrencyBtn(go)
    CommonHelper.GameFlowLog("activity_gh_home_btn_token_info_click")
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.GHLycorisCoin], pos,"gh_frame_detail",Color.New(163/255,98/255,105/255,1))
end


function M:OnClickTipBtn()
    UIHelper.ShowView(UIViewDef.GHLycorisGuide)
end

function M:OnClickBackBtn()
    CommonHelper.GameFlowLog("activity_gh_home_btn_story_click")
    UIHelper.ShowView(UIViewDef.GHLycorisBack)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.GHLycorisRule)
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_gh_home_btn_back_click")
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
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_gh_time)
end

return M
