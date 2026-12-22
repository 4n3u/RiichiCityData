--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRLinkageDrawViewBinder
---@field closeBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field currencyClick UnityEngine.GameObject
---@field draw5Btn UnityEngine.GameObject
---@field draw1Btn UnityEngine.GameObject
---@field currencyText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type DRLinkageDrawViewBinder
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


    self.itemBinders = {}
    for i,go in pairs(self.uiElemsBinder.giftList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        table.insert(self.itemBinders,binder)
    end
end

function M:OnShow()
    self.DRLinkageModel:CancleDrawRed()
    self.isDrawing = false
    self.timerTable = TimerTable.new()
    self:OnRefershView()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.draw5Btn, self.OnClickDraw5Btn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.draw1Btn, self.OnClickDraw1Btn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyClick, self.OnClickCurrencyClick)

    local skip_type = self.DRLinkageModel:GetSkipCardEffect()
    UIToggleComp.new(uiElemsBinder.skipToggle, skip_type, nil, function(is_select,idx)
        self:OnClickSkipEffectToggle(is_select,idx)
    end,self)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.drDraw, self.OnDraw)

    for index,bindr in pairs(self.itemBinders) do
        UITools.AddSelfClickHandle(self, bindr.itemClick, self.OnClickGiftItem,index)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickSkipEffectToggle(is_select)
    local skip_type = is_select and 1 or 0
    self.DRLinkageModel:SetSkipCardEffectType(skip_type)
end

function M:OnExpNumChange()
    local heiBaiXiongTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.HeiBaiXiongCoin)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatAmout7(heiBaiXiongTextNum)
    self:RefershGiftNum()
end

function M:RefershGiftNum()
    local giftList = self.DRLinkageModel:GetGiftList()
    for index,giftItemId in ipairs(giftList) do
        local itemBinder = self.itemBinders[index]
        itemBinder.giftNum.text = self.bagpackModel:GetItemNum(giftItemId)
    end
end

function M:OnRefershView()

    self:OnExpNumChange()
end

function M:OnDraw(data)
    local isSkip = self.DRLinkageModel:GetSkipCardEffect()
    if isSkip then
        self:ShowDrawRewards(data)
        return
    end
    SoundManager.StopAudioByType(SoundType.UIBg)
    SoundManager.Play("dr_niudan", SoundType.UIBg)
    self.isDrawing = true
    self.uiElemsBinder.explodeAnimRoot:SetActive(true)
    self.uiElemsBinder.DRLinkageDrawAnimator:Play("DRLinkageDrawPanel_Running",0,0)
    self.timerTable:Append(function()
        self.uiElemsBinder.DRLinkageDrawAnimator:Play("DRLinkageDrawPanel_Return",0,0)
        self.isDrawing = false
        self.uiElemsBinder.explodeAnimRoot:SetActive(false)
        self:ShowDrawRewards(data)
    end,5,1)
end

function M:ShowDrawRewards(data)
    ---@type Award[]
    local rewards = data
    local rwardDatas = {}
    for i,v in pairs(rewards) do
        local reward = {itemID = v.itemId, num = v.count}
        table.insert(rwardDatas,reward)
    end
    if rwardDatas and #rwardDatas > 0 then
        CommonHelper.ShowReward(rwardDatas)
    end
end

function M:OnClickDraw5Btn()
    self.uiElemsBinder.draw5BtnAnimator:Play("drawBtn_Click",0,0)
    if self.isDrawing then
        return
    end
    local needNum = 50
    local hasNum = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(10059)
    if hasNum >= needNum then
        self.DRLinkageModel:drDraw(5)
    else
        if hasNum >= 10 and hasNum < 50 then
            CommonHelper.ShowConfirm1(i18NStr.DR_ACTIVITY_MACHINE_TOAST2, function()

            end)
        else
            UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.DR_ACTIVITY_MACHINE_TOAST1, function()
                --前往
                self.DRLinkageModel:CloseAllPanel()
                UIHelper.ShowView(UIViewDef.Matching, false, 4)
            end, function()

            end, nil, i18NStr.COMMON_NAME_OK,i18NStr.COMMON_NAME_NO,nil,true,i18NStr.PROMPT_TITLE)
        end
    end
end

function M:OnClickDraw1Btn()
    self.uiElemsBinder.draw1BtnAnimator:Play("drawBtn_Click",0,0)
    if self.isDrawing then
        return
    end
    local needNum = 10
    local hasNum = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(10059)
    if hasNum >= needNum then
        self.DRLinkageModel:drDraw(1)
    else
        UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.DR_ACTIVITY_MACHINE_TOAST1, function()
            --前往
            --前往
            self.DRLinkageModel:CloseAllPanel()
            UIHelper.ShowView(UIViewDef.Matching, false, 4)
        end, function()

        end, nil, i18NStr.COMMON_NAME_OK,i18NStr.COMMON_NAME_NO,nil,true,i18NStr.PROMPT_TITLE)
    end
end

function M:OnClickGiftItem(go,index)
    local giftList = self.DRLinkageModel:GetGiftList()
    if giftList[index] then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = giftList[index], num = 1}, go.transform.position)
    end
end


function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageGuide)
end

function M:OnClickTipsBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageRule,3)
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
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
