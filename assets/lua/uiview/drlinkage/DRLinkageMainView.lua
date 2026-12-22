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
---@class DRLinkageMainViewBinder
---@field lunPoBtn UnityEngine.GameObject
---@field jiGuanBtn UnityEngine.GameObject
---@field searchBtn UnityEngine.GameObject
---@field taskBtn UnityEngine.GameObject
---@field plotBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field currencyClick UnityEngine.GameObject
---@field currencyText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type DRLinkageMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)


    ---@type DRLinkageModel
    self.DRLinkageModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow(back_game,story_id,chapterId)
    self.timerTable = TimerTable.new()
    self.DRLinkageModel:drInfo()
    SoundManager.PlayBgMusic(EnumDefine.SoundName.DylinkageBgm)
    if back_game then
        self:OnClickLunPoBtn(nil,story_id,chapterId)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.lunPoBtn, self.OnClickLunPoBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.jiGuanBtn, self.OnClickJiGuanBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.searchBtn, self.OnClickSearchBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTaskBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.plotBtn, self.OnClickPlotBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyClick, self.OnClickCurrencyClick)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.drInfo, self.OndrInfo)
    Event.AddSelfListener(self, InternalEvt.redfershDRRed, self.OnRefershRed)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OndrInfo()
    local drInfoData = self.DRLinkageModel:GetdrInfoData()
    if not drInfoData.doneStartStory then
        drInfoData.doneStartStory = true
        CommonHelper.PlayStoryByFileName("story_800501",function()
            self.DRLinkageModel:drDoneStory(1)
            UIHelper.ShowView(UIViewDef.DRLinkageGuide)
        end,true,nil)
   --[[ elseif not drInfoData.doneEndstory then
        drInfoData.doneEndstory = true
        CommonHelper.PlayStoryByFileName("story_800515",function()
            self.DRLinkageModel:drDoneStory(2)
        end,true)]]
    end
    self:OnRefershView()
end

function M:OnRefershRed()
    local drInfoData = self.DRLinkageModel:GetdrInfoData()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.taskRed:SetActive(drInfoData.redPointTask)
    uiElemsBinder.searchRed:SetActive(drInfoData.redPointBackRoom)
    uiElemsBinder.lunPoRed:SetActive(drInfoData.redPointChapter)
    uiElemsBinder.jiGuanRed:SetActive(drInfoData.redPointGame)
end

function M:OnRefershView()
    self:OnRefershRed()
    self:OnExpNumChange()
end

function M:OnExpNumChange()
    local heiBaiXiongTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.HeiBaiXiongCoin)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatAmout7(heiBaiXiongTextNum)
end

function M:OnClickLunPoBtn(go,story_id,chapterId)
    self.timerTable:Append(function()
        UIHelper.ShowView(UIViewDef.DRLinkageGameDiscuss,nil,story_id,chapterId)
    end,0,1)

end

function M:OnClickJiGuanBtn()
    UIHelper.ShowView(UIViewDef.DRMiniGameEntrance)
end

function M:OnClickSearchBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageSecretRoom)
end

function M:OnClickTaskBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageTask)
end

function M:OnClickPlotBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageBack)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageGuide)
end

function M:OnClickTipsBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageRule)
end

function M:OnClickCurrencyClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..10059], pos)
end

function M:OnClickClose()
    self:Close()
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
    self.uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.DR_ACTIVITY_TIME)
end

return M
