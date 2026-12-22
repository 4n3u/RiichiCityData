--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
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
---@class AnnualSummerMainViewBinder
---@field tipsBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field videoBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field taskBtn UnityEngine.GameObject
---@field shopBtn UnityEngine.GameObject
---@field moneyText UnityEngine.UI.Text
---@field timeDescText UnityEngine.UI.Text
---@field endTimeText UnityEngine.UI.Text
---@field enterGameBtn UnityEngine.RectTransform

function M:OnBindVariable()
    ---@type AnnualSummerMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type EXTeamPageData
    self.annualSummerInfoData = nil
    ---@type AnnualSummerModel
    self.annualSummerModel = GameModules.ModelMgr:GetModel(EModelType.AnnualSummer)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow()
    self.annualSummerModel:anniversary25ActivityInfo()
    DropMjGameHelper.PlayActivityBgMusic()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.moneyBtn, self.OnClickMoneyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTaskBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShopBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.enterGameBtn, self.OnClickEnterGameBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickHelpBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.videoBtn, self.OnClickVideoBtn)

    Event.AddSelfListener(self, NetEvt.anniversary25ActivityInfo, self.OnAnniversary25ActivityInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, InternalEvt.starActivityMainPlayAnimator, self.OnPlayEnterAnimator)
end

function M:OnPlayEnterAnimator()
    --self.uiElemsBinder.animator:Play("StarActivityPanel",0,0)
end

---@param data
function M:OnAnniversary25ActivityInfo(data,req_data)
    self.annualSummerInfoData = self.annualSummerModel:GetCurAnnualSummeMainInfoData()
    if self.annualSummerInfoData.isPop then
        self:PlayStory(true)
    end
    self:RefershView()
end

function M:PlayStory(isShowRule)
    CommonHelper.PlayStoryByFileName("story_800701",function()
        --1.播放Bgm
        DropMjGameHelper.PlayActivityBgMusic()
        --2.回到大厅
        if isShowRule then
            UIHelper.ShowView(UIViewDef.DropMjGameHelp)
        end
    end,true)
end

function M:RefershView()
    self:OnExpNumChange()
    if self.annualSummerInfoData.redPointTask then
        self.uiElemsBinder.taskRed:SetActive(true)
    else
        self.uiElemsBinder.taskRed:SetActive(false)
    end
    if self.annualSummerInfoData.redPointExchange then
        self.uiElemsBinder.shopRed:SetActive(true)
    else
        self.uiElemsBinder.shopRed:SetActive(false)
    end
    if self.annualSummerInfoData.redPointGame then
        self.uiElemsBinder.enterRed:SetActive(true)
    else
        self.uiElemsBinder.enterRed:SetActive(false)
    end
end

function M:OnExpNumChange()
    local expTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AnnualSummerCoin)
    self.uiElemsBinder.moneyText.text = FormatUtil.FormatAmout7(expTextNum)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickTaskBtn()
    local isTaskEnd = self.annualSummerModel:CheckIsActivityEnd(1,true)
    if isTaskEnd then
        return
    end
    CommonHelper.GameFlowLog("activity_25anniv_quests_click")
    UIHelper.ShowView(UIViewDef.AnnualSummerTask)
end

--[[function M:OnClickShopBtn()
    local isRankEnd = self.annualSummerModel:CheckIsActivityEnd(1,true)
    if isRankEnd then
        return
    end
    CommonHelper.GameFlowLog("activity_25anniv_store_click")
    UIHelper.ShowView(UIViewDef.AnnualSummerShop)
end]]

function M:OnClickMoneyBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.AnnualSummerCoin], pos)
end

function M:OnClickEnterGameBtn()
    CommonHelper.GameFlowLog("activity_25anniv_entrance_click")
    --self.uiElemsBinder.matchReddot:SetActive(false)
    --UIHelper.ShowView(UIViewDef.StarActivityMainMeeting)
    UIHelper.ShowView(UIViewDef.DropMjGameActivity)
end

function M:OnClickHelpBtn()
    --CommonHelper.GameFlowLog("activity_furinkazan_gifting")
    --UIHelper.ShowView(UIViewDef.AnnualSummerRule)
    --引导界面
    UIHelper.ShowView(UIViewDef.DropMjGameHelp)
end

function M:OnClickVideoBtn()
    CommonHelper.GameFlowLog("activity_25anniv_plot_click")
    self:PlayStory()
end

function M:OnClickShopBtn()
    CommonHelper.GameFlowLog("activity_25anniv_store_click")
    self.uiElemsBinder.shopRed:SetActive(false)
    UIHelper.ShowView(UIViewDef.AnnualSummerShop)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.AnnualSummerRule)
end


function M:OnClose()
    GameHelper.PlayDefaultBGM()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.endTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_2_5anniv_end_time)
end
return M
