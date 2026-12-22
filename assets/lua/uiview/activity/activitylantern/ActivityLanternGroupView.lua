--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"

local M = class(UIViewBase)

local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityLanternGroupViewBinder
---@field lanternGuessPanel UnityEngine.GameObject
---@field lanternGroupPanel UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject

function M:OnBindVariable()
    ---@type ActivityLanternViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---拼团活动
    ---@type PayModel
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type ActivityLanternModel
    self.activityLanternModel = GameModules.ModelMgr:GetModel(EModelType.ActivityLanternModel)
    self.lanternGroupList = SimpleListView.new(self.uiElemsBinder.lanternLayout, self.uiElemsBinder.lanternItem, self.OnInitLanternGroup, self.OnUpdateLanternGroup, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()

    self.activityLanternModel:lanternGroupInfo()
end

function M:OnRefresh()
    self.activityLanternModel:lanternGroupInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.buyBtn, self.OnClickBuyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rewardClick, self.OnClickRewardClick)
   --[[ UITools.AddSelfClickHandle(self, uiElemsBinder.shareBtn2, self.OnClickShareBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shareBtn, self.OnClickShareBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.inviteBtn, self.OnClickInviteBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.processBtn, self.OnClickProcessBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.getRewardBtn, self.OnClickGetRewardBtn)]]

    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnPayCallback)
    Event.AddSelfListener(self, NetEvt.payCallback, self.OnPayCallback)
    Event.AddSelfListener(self, NetEvt.lanternGroupInfo, self.OnLanternGroupInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:UpdateView()
    self:UpdateGroupView()
    self:UpdateStepView()
end

function M:UpdateStepView()
    ---@type lanternGroupInfo
    local lanternGroupInfo = self.activityLanternModel:GetLanternGroupInfo()
    local groupState = lanternGroupInfo.state
    for i=1,3 do
        self.uiElemsBinder.steplist[i].gameObject:SetActive((groupState + 1) == i)
    end
    if groupState == EnumDefine.LanternGroupUserState.NotJoin then
        self:SetPriceStr(lanternGroupInfo.productInfo and lanternGroupInfo.productInfo.productSKU,self.uiElemsBinder.priceText)
    --[[elseif groupState == EnumDefine.LanternGroupUserState.ToApply then
        self.uiElemsBinder.processBtnRed:SetActive(lanternGroupInfo.applyListRedPoint)]]
    elseif groupState == EnumDefine.LanternGroupUserState.JoinGroup then
        --[[if lanternGroupInfo.applyUserNickname and lanternGroupInfo.applyUserNickname ~= "" then
            self.uiElemsBinder.step3Text.text = string.format(i18NStr.LANTERN_TEAM_UP_DRAW_ACCEPTED_INVITATION,lanternGroupInfo.applyUserNickname)
        elseif lanternGroupInfo.beApplyUserNickname and lanternGroupInfo.beApplyUserNickname ~= "" then
            self.uiElemsBinder.step3Text.text = string.format(i18NStr.LANTERN_TEAM_UP_DRAW_ACCEPT_INVITATION,lanternGroupInfo.beApplyUserNickname)
        end]]
    --[[elseif groupState == EnumDefine.LanternGroupUserState.GroupSuccess then
        if lanternGroupInfo.applyUserNickname and lanternGroupInfo.applyUserNickname ~= "" then
            self.uiElemsBinder.step4Text.text = string.format(i18NStr.LANTERN_TEAM_UP_DRAW_ACCEPTED_INVITATION,lanternGroupInfo.applyUserNickname)
        elseif lanternGroupInfo.beApplyUserNickname and lanternGroupInfo.beApplyUserNickname ~= "" then
            self.uiElemsBinder.step4Text.text = string.format(i18NStr.LANTERN_TEAM_UP_DRAW_ACCEPT_INVITATION,lanternGroupInfo.beApplyUserNickname)
        end]]
    elseif groupState == EnumDefine.LanternGroupUserState.GroupSuccess then
        --[[local awardData = lanternGroupInfo.awards[1]
        if awardData.category == EnumDefine.Category.Role then
            self.uiElemsBinder.rewardIcon.sprite = UIHelper.LoadHeadSimple(awardData.itemId, 0,0, self.uiResLoaderCmptCache)
            self.uiElemsBinder.step5Text.text = string.format(i18NStr.LANTERN_TEAM_UP_DRAW_WON_CHARACTER,i18NStr["role_name_"..awardData.itemId])
            self.uiElemsBinder.rewardIcon.transform.localScale = cache_vec3:Set(1, 1, 1)
            self.uiElemsBinder.step5Text2.gameObject:SetActive(true)
        else
            local cfg = Configuration.item_config[awardData.itemId]
            self.uiElemsBinder.rewardIcon.sprite = UIHelper.LoadItemIcon(cfg, 0, self.uiResLoaderCmptCache)
            self.uiElemsBinder.step5Text.text = string.format(i18NStr.LANTERN_TEAM_UP_DRAW_OBTAINED,i18NStr["item_name_" .. awardData.itemId], awardData.count)
            self.uiElemsBinder.rewardIcon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
            self.uiElemsBinder.step5Text2.gameObject:SetActive(false)
        end
        self.uiElemsBinder.rewardIcon:SetNativeSize()]]
    end
end

function M:SetPriceStr(productSKU,priceTextComponent)
    if nil == productSKU then
        priceTextComponent.text = "$ 4.99"
        return
    end
    local product = self.payModel:GetProductWithID(productSKU)
    if product ~= nil and CommonHelper.IsOtherPay() == false then
        priceTextComponent.text = string.format("%s  %s",product.metadata.isoCurrencyCode,LuaUtil.NumToStr(product.metadata.localizedPrice))
    else
        local currency, price,orinPrice = self.payModel:GetCurCurrency(productSKU)
        if currency == EnumDefine.PayCurrency.USD then
            priceTextComponent.text = string.format("%s  %.2f", currency,price)
        else
            priceTextComponent.text = string.format("%s  %s",currency,math.floor(price))
        end
    end
end

function M:UpdateGroupView()
    ---@type lanternGroupInfo
    local lanternGroupInfo = self.activityLanternModel:GetLanternGroupInfo()
    local isSuccess = lanternGroupInfo.state >= EnumDefine.LanternGroupUserState.JoinGroup
    self.uiElemsBinder.curGroupDesc.text = isSuccess and i18NStr.LANTERN_TEAM_UP_DRAW_TEAM_2 or i18NStr.LANTERN_TEAM_UP_DRAW_TEAM_1
    self.uiElemsBinder.bg:SetActive(not isSuccess)
    self.uiElemsBinder.redBg:SetActive(isSuccess)
    local groupListData = {}
    for i=1,5 do
        if lanternGroupInfo.group[i] then
            table.insert(groupListData,lanternGroupInfo.group[i])
        else
            local newData = {}
            newData.isNone = true
            table.insert(groupListData,newData)
        end
    end
    self.lanternGroupList:UpdateListData(groupListData)
end

function M:OnInitLanternGroup(item_info)
    local elemsBinder = item_info.elemsBinder
    --UITools.AddSelfClickHandle(self, elemsBinder.roleHeadGo, self.OnClickRoleHead, item_info)
end

function M:OnUpdateLanternGroup(item_info,data)
    local elemsBinder = item_info.elemsBinder
    ---@type lanternGroupMember
    local data = item_info.data
    if data.isNone then
        elemsBinder.lanternLight:SetActive(false)
        elemsBinder.lanternGrey:SetActive(true)
        elemsBinder.lanternGreyText.text = i18NStr.LANTERN_TEAM_UP_DRAW_TEAM_EMPTY
    else
        elemsBinder.lanternLight:SetActive(true)
        elemsBinder.lanternGrey:SetActive(false)
        local maskMiddleStr = data.userId
        elemsBinder.lanternNameDark.text = maskMiddleStr
        elemsBinder.lanternNameLight.text = maskMiddleStr
        elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(data.headID,data.roleId, data.skinId,data.model, self.uiResLoaderCmptCache)
        elemsBinder.lanternNameLight.gameObject:SetActive(data.isOwn)
        elemsBinder.lanternNameDark.gameObject:SetActive(not data.isOwn)
        elemsBinder.getRoleFlag:SetActive(data.isGetRole)
        elemsBinder.getRoleText.text = i18NStr.LANTERN_TEAM_UP_DRAW_WINNER
    end
end

-- 替换字符串中间N个字符
function M:MaskMiddleEx(str, symbol, minReplace)
    str = tostring(str)
    symbol = symbol or "*"
    minReplace = minReplace or 3

    local len = #str
    if len <= minReplace then return str end

    local keep = math.ceil((len - minReplace)/2)
    return string.sub(str, 1, keep) .. string.rep(symbol, len - 2*keep) .. string.sub(str, len - keep + 1)
end

function M:OnLanternGroupInfo()
    self:UpdateView()
end

function M:OnClickRewardClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 10039}, pos)
end

function M:OnClickBuyBtn()
    if self.activityLanternModel:CheckSelfActivityEnd() then
        return
    end
    ---@type lanternGroupInfo
    local lanternGroupInfo = self.activityLanternModel:GetLanternGroupInfo()
    if not lanternGroupInfo then
        return
    end
    --直接拉起支付
    CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.ChargeTryFirstDay)
    if CommonHelper.IsOtherPay() then
        if AppInfo.Channel == ChannelName.steam then
            self.payModel:createPaymentOrderByItemData(lanternGroupInfo.productInfo, SteamManager.Instance:GetSteamUserId(), lanternGroupInfo.productInfo.productSKU)
        else
            UIHelper.ShowView(UIViewDef.PcPay,lanternGroupInfo.productInfo)
        end
        return
    else
        self.payModel:IAPPay(lanternGroupInfo.productInfo.productSKU,nil,lanternGroupInfo.productInfo)
    end
end


function M:OnPayCallback()
    --刷新所有信息
    self.activityLanternModel:lanternGroupInfo()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

function M:OnClickShareBtn()
    UIHelper.ShowView(UIViewDef.ActivityLanternShare)
end

function M:OnClickInviteBtn()
    UIHelper.ShowView(UIViewDef.ActivityLanternInvite,1)
end

function M:OnClickProcessBtn()
    self.activityLanternModel:SetLanternGroupRed(false)
    self.uiElemsBinder.processBtnRed:SetActive(false)
    UIHelper.ShowView(UIViewDef.ActivityLanternInvite,2)
end

function M:OnClickGetRewardBtn()
    self.activityLanternModel:lanternGroupReceive()
end

function M:OnLanternGroupReceive(data)

end


function M:OnClickClose()
    self:Close()
end

function M:OnClickTips()
    --UIHelper.ShowView(UIViewDef.AnnualSummerRule)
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
    self.uiElemsBinder.step1DescText.text = i18NStr.LANTERN_TEAM_UP_DRAW_PACK
    self.uiElemsBinder.step2DescText.text = i18NStr.LANTERN_TEAM_UP_DRAW_INVITE_NEW_FRIEND
end

return M
