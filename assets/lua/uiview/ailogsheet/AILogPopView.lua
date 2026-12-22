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
---@class AILogPopViewBinder
---@field mask UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field mounthCardRemainText UnityEngine.UI.Text
---@field curRemainText UnityEngine.UI.Text
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type AILogPopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type AILogModel
    self.AILogModel = GameModules.ModelMgr:GetModel(EModelType.AILogModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.monthTimerTable = TimerTable.new()
    --self:RefershView()
    self.AILogModel:studyHeartConfig()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.ruleBtn,self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipsBtn,self.OnClickTipsBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.exchangeBtn,self.OnClickExchangeBtn)

    UITools.AddSelfClickHandle(self,uiElemsBinder.buyMounthCardBtn,self.OnClickBuyMounthCardBtn)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefershCurrencyShow)
    Event.AddSelfListener(self, NetEvt.specialBag, self.OnSpecialBag)
    Event.AddSelfListener(self, NetEvt.studyHeartConfig, self.RefershView)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnSpecialBag()
    self.AILogModel:studyHeartConfig()
end

function M:RefershCurrencyShow()
    --local hertLimit = self.AILogModel:GetStudyHeartLimit()
    local aiLogCoinNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AiLogCoin)
    local formatColorStr = "<color=#FFE14D>%s</color>"
    self.uiElemsBinder.curRemainText.text = string.format(formatColorStr,aiLogCoinNum)
end

function M:RefershView()
    ---@type StudyHeartConfig
    local studyHeartConfig =  self.AILogModel:GetStudyHeartConfig()
    local nextRefreshTime = studyHeartConfig.nextRefreshTime
    local hertLimit,maxStage = self.AILogModel:GetStudyHeartLimit()
    self:RefershCurrencyShow()
    local remainTime,expiredAt = self.activityModel:GetVIPRemainTime()
    if remainTime > 0 then
        self.uiElemsBinder.limitText.text = i18NStr.ai_study_crtstals_popup_text3
        self.uiElemsBinder.yueKaFlag:SetActive(true)
        self.uiElemsBinder.buyMounthCardBtn:SetActive(false)
        if self.monthTimerTable then
            self.monthTimerTable:Clear()
        end
        self.monthTimerTable:Append(function()
            local remainTime,expiredAt = self.activityModel:GetVIPRemainTime()
            if remainTime > 0 then
                local d,h,m = DateUtil.TimeToDMS(expiredAt)
                self.uiElemsBinder.mounthCardRemainText.text = string.format(i18NStr.ai_study_crtstals_popup_text6,d,h,m)
            else
                if self.monthTimerTable then
                    self.monthTimerTable:Clear()
                end
            end
        end, 60, -1, nil,nil,true)

    else
        self.uiElemsBinder.buyMounthCardBtn:SetActive(true)
        self.uiElemsBinder.yueKaFlag:SetActive(false)
        self.uiElemsBinder.mounthCardRemainText.text = ""
        if maxStage >= 17 then --7段
            self.uiElemsBinder.limitText.text = i18NStr.ai_study_crtstals_popup_text2
        else
            self.uiElemsBinder.limitText.text = i18NStr.ai_study_crtstals_popup_text1
        end
    end
    self.uiElemsBinder.limitNumText.text = hertLimit

    if nextRefreshTime and nextRefreshTime > 0 then
        self.timerTable:Append(function()
            local remainTime = CommonHelper.GetRemainTime(nextRefreshTime)
            if remainTime <= 0 then
                self.timerTable:Clear()
                self.AILogModel:studyHeartConfig()
            end
            self.uiElemsBinder.limitRefershText.text = DateUtil.FormatTime2HMS(remainTime)
        end,1,-1,nil,nil,true)
    end
end

function M:OnBuyProduct(data, req_data)
    if data ~= nil and #data > 0 and req_data.isFromPack ~= true then
        CommonHelper.ShowReward(data)
    end
    UIHelper.HideView(UIViewDef.ShopExchange)
    self:RefershCurrencyShow()
end


--获取到第二日某点的剩余时间 返回秒数
function M:GetReaminSecondsTo(hour)
    local curDate = os.date("*t")
    local toYear = curDate.year
    local toMonth = curDate.month
    local toDay = curDate.day
    local toTime = os.time({year = toYear, month = toMonth, day = toDay  + 1, hour = hour, min = 0, sec = 0})
    --local time = os.time()
    return toTime
end

function M:OnClickRuleBtn()
    local conentDatas = {
        [1] = {titleStr = "ai_study_rule_title5",contentStr = "ai_study_rule_text5"},
    }
    UIHelper.ShowView(UIViewDef.CommSingleRule,conentDatas,"ai_study_popup_title")
end

function M:OnClickBuyMounthCardBtn()
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.VipPay)
end


function M:OnClickTipsBtn(go)
    local str = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_crystal_tips)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, str, go.transform.position,true)
end

function M:OnClickExchangeBtn(go)
    local productInfo = {}
    productInfo.currencyID = 10001
    productInfo.currencyNum = 10
    productInfo.discount = 0
    productInfo.discountBag = {}
    productInfo.exchangeLeft = 1
    productInfo.iconType = 0
    productInfo.isExchangeLimit = false
    productInfo.isLimit = false
    productInfo.itemID = 10501
    productInfo.lablType = 0
    productInfo.leftTime = 0
    productInfo.num = 1
    productInfo.productID = 703
    productInfo.productPrice = 0
    productInfo.productSKU = ""
    productInfo.secondLabel = 0
    UIHelper.ShowView(UIViewDef.ShopExchange, productInfo, EnumDefine.storeFirst.sundryExchange)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.monthTimerTable then
        self.monthTimerTable:Clear()
        self.monthTimerTable = nil
    end
end


--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.refershTipsText.text = DateUtil.TransLocalTimeByStr(i18NStr.ai_study_crtstals_popup_subtitle)
    self.uiElemsBinder.exraTips.text = i18NStr.ai_study_crtstals_popup_text8 or ""
end

return M
