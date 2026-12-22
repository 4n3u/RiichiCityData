--[[
    %@des
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.dayEles = {}
    for index,itemGo in pairs(self.uiElemsBinder.rewardItemList) do
        local binder = CommonHelper.GetUIElemBinder(itemGo)
        table.insert(self.dayEles,binder)
    end
    self.actDalModel = GameModules.ModelMgr:GetModel(EModelType.ActDalModel)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activity_id = nil
end

function M:OnShow(activityData)
    self.activityData = activityData
    self.activity_id = activityData.activityId
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.DR_COUNT_DOWN_TIME)
    self:OnLinkSignPage()
    self.actDalModel:linkSignPage(self.activity_id)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    for k,go in pairs(uiElemsBinder.rewardItemList or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickAwardItem,k)
    end
    Event.AddSelfListener(self, NetEvt.linkSignPage, self.OnLinkSignPage)
    Event.AddSelfListener(self, NetEvt.linkSignAward, self.OnLinkSignAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnLinkSignPage(data,req_data)
    local sign_data = self.actDalModel:GetSignData()
    if sign_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    local today = 0
    for k,award in ipairs(sign_data.awards or {}) do
        local ele = self.dayEles[k]
        local state = award.status
        local itemId = award.itemID
        ele.itemNumber.text = award.itemNum
        ele.itemMask:SetActive(state == 2)
        ele.itemRed:SetActive(state == 1)
        if award.status == 1 then
            self.curDayNum = k
        end
        if state == 1 or state == 2 then
            today = k
        end
    end

    local srvTime = CommonHelper.GetCurrSrvTime()
    if srvTime >= sign_data.contdownStartTime then
        uiElemsBinder.readyNode:SetActive(true)
        uiElemsBinder.dayTextImg.gameObject:SetActive(false)
    else
        uiElemsBinder.readyNode:SetActive(false)
        uiElemsBinder.dayTextImg.gameObject:SetActive(true)
        local left_time = self:GetDayNum()      
        local spr_name = "center_bullet_"..left_time
        uiElemsBinder.dayTextImg.sprite = LocalizationUtil.GetLanSprite(spr_name,"DRLinkageSign",self.uiResLoaderCmptCache)
        uiElemsBinder.dayTextImg:SetNativeSize()
    end
end


function M:GetDayNum()
    local d,h,m = DateUtil.TimeToDMS(self.activityData.endTime)
    if h > 0 or m > 0 then
        d = d + 1
    end
    if d > 10 then
        d = 10
    elseif d <= 0 then
        d = 1
    end
    return d
end

function M:OnLinkSignAward(data,req_data,rewards)
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    self.actDalModel:linkSignPage(self.activity_id)
end

function M:OnClickAwardItem(go,idx)

    local isAimActivtyEnd = self.activityModel:CheckCurSignIsActivityEnd(2,true,true,EnumDefine.ActivityType.DRSignNew)
    if isAimActivtyEnd then
        self:OnClickClose()
        return
    end
    local sign_data = self.actDalModel:GetSignData()
    if sign_data == nil then
        return
    end
    local award = sign_data.awards[idx]
    if self.curDayNum ~= idx then
        if award.category == EnumDefine.Category.Title then
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, award.itemID, go.transform.position)
        else
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = award.itemID, num = 1,category = 0}, go.transform.position)
        end
        CommonHelper.GameFlowLog("activity_dr_sign_in_reward_claim_click",idx)
    else
        
        local rewards = {{itemID = award.itemID,category = award.category,num = award.itemNum}}
        if award.category == EnumDefine.Category.Title then
            rewards = {}
        end
        if award.status ~= EnumDefine.TaskStatus.Finish then
            self.actDalModel:linkSignAward(self.activity_id,award.id,0,rewards)
            CommonHelper.GameFlowLog("activity_dr_sign_in_reward_view_click",idx)
        else
            if award.category == EnumDefine.Category.Title then
                UIHelper.ShowView(UIViewDef.TitleTipsPanel, award.itemID, go.transform.position)
            else
                UIHelper.ShowView(UIViewDef.ItemTips, {itemID = award.itemID, num = 1,category = 0}, go.transform.position)
            end
            CommonHelper.GameFlowLog("activity_dr_sign_in_reward_claim_click",idx)
        end
    end    
end

function M:OnClose()

    self.activityModel:activityList()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_DRLinkageSign")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
