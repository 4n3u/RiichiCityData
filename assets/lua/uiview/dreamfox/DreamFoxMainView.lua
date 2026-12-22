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
---@class DreamFoxMainViewBinder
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

function M:OnBindVariable()
    ---@type DreamFoxMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type DreamFoxModel
    self.dreamFoxModel =  GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.dreamFoxModel:anniversary3Info()

    local bg_name = EnumDefine.SoundName.BgmHall3anniv
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.fireCurrency, self.OnClickFireCurrency)
    UITools.AddSelfClickHandle(self, uiElemsBinder.gameBtn, self.OnClickGameBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTaskBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShopBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.progressBtn, self.OnClickProgressBtn)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnFireNumChange)
    Event.AddSelfListener(self, NetEvt.anniversary3Info, self.OnRefershView)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnRefershView()
    self.dreamFoxMainInfo = self.dreamFoxModel:GetDreamFoxMainInfo()

    self.uiElemsBinder.taskRed:SetActive(self.dreamFoxMainInfo.redPointTask)
    self.uiElemsBinder.shopRed:SetActive(self.dreamFoxMainInfo.redPointShop)
    self.uiElemsBinder.gameRed:SetActive(self.dreamFoxMainInfo.redPointGame)
    self.uiElemsBinder.progressRed:SetActive(self.dreamFoxMainInfo.redPointLevel)

    self:OnFireNumChange()
    if self.dreamFoxMainInfo.doneRealEnding then
        self.uiElemsBinder.dreamFoxKV.Skeleton:SetSkin("cai")
    else
        self.uiElemsBinder.dreamFoxKV.Skeleton:SetSkin("shuangzi")
    end
    self.uiElemsBinder.dreamFoxKV.Skeleton:SetSlotsToSetupPose()
end

function M:OnFireNumChange()
    local expTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.DreamFoxFire)
    self.uiElemsBinder.fireCurrencyCount.text = expTextNum --self.dreamFoxModel:GetDreamFoxFireDesc(expTextNum)
end


function M:OnClickClose()


    self:Close()
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.RogueLikeGameGuide)
end

function M:OnClickTipsBtn()
    UIHelper.ShowView(UIViewDef.DreamFoxRule)
end

function M:OnClickFireCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.act_3anniv_help_001, pos)
end

function M:OnClickGameBtn()
    UIHelper.ShowView(UIViewDef.RogueLikeGameEnter)
    --UIHelper.ShowView(UIViewDef.RogueLikeGameGuide)
    UIHelper.ShowView(UIViewDef.RogueLikeGameEnter)
end

function M:OnClickTaskBtn()
    CommonHelper.GameFlowLog("activity_3rd_quests_click")
    UIHelper.ShowView(UIViewDef.DreamFoxTask)
end

function M:OnClickShopBtn()
    CommonHelper.GameFlowLog("activity_3rd_store_click")
    UIHelper.ShowView(UIViewDef.DreamFoxShop)
end

function M:OnClickProgressBtn()
    CommonHelper.GameFlowLog("activity_3rd_story_click")
    UIHelper.ShowView(UIViewDef.DreamFoxPlot)
end

function M:OnClose()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_3anniv_time)
end

return M
