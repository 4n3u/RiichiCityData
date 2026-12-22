--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/10/17 17:27:18
    Comment: JD Sign
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel        =  GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.actJdModel           = GameModules.ModelMgr:GetModel(EModelType.ActJD)
    self.activity_data        = nil
    self.activity_id          = nil
    self.dayEles              = {}    
    self.sign_data            = nil
    self.curDayNum            = 0
    for k,go in ipairs(uiElemsBinder.days or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.dayEles,ele)
    end
end

function M:OnShow(activity_data)
    CommonHelper.GameFlowLog("activity_JD_sign_in_display")
    self.activity_data = activity_data
    self.activity_id = activity_data.activityId
    self:OnJdSignPage()
    self.actJdModel:jdSignPage(self.activity_id)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shareBtn, self.OnClickShare)
    local dayEles = self.dayEles 
    for k,ele in pairs(dayEles or {}) do
        UITools.AddSelfClickHandle(self, ele.icon.gameObject, self.OnClickGoods,k)
    end
    Event.AddSelfListener(self, NetEvt.jdSignPage, self.OnJdSignPage)
    Event.AddSelfListener(self, NetEvt.jdSignAward, self.OnJdSignAward)
    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.activityModel:activityList()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("ActivityJDSign_Close")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickShare(go)
    CommonHelper.GameFlowLog("activity_JD_share_entry_click")
    UIHelper.ShowView(UIViewDef.ActivityJDShare,self.activity_id)
end

function M:OnClickGoods(go,idx)

    local isAimActivtyEnd = self.activityModel:CheckCurSignIsActivityEnd(2,true,true,EnumDefine.ActivityType.JDSign)
    if isAimActivtyEnd then
        self:OnClickClose()
        return
    end
    local sign_data = self.actJdModel:GetSignData()
    if sign_data == nil then
        return
    end
    local award = sign_data.awards[idx]
    if self.curDayNum ~= idx then
        CommonHelper.GameFlowLog("activity_JD_sign_in_reward_view_click",idx)
        if award.category == EnumDefine.Category.Title then
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, award.itemID, go.transform.position)
        else
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = award.itemID, num = 1,category = 0}, go.transform.position)
        end
    else
        
        local rewards = {{itemID = award.itemID,category = award.category,num = award.itemNum}}
        if award.category == EnumDefine.Category.Title then
            rewards = {}
        end
        if award.status ~= EnumDefine.TaskStatus.Finish then
            self.actJdModel:jdSignAward(self.activity_id,award.id,0,rewards)
            CommonHelper.GameFlowLog("activity_JD_sign_in_reward_claim_click",idx)
        else
            CommonHelper.GameFlowLog("activity_JD_sign_in_reward_view_click",idx)
            if award.category == EnumDefine.Category.Title then
                UIHelper.ShowView(UIViewDef.TitleTipsPanel, award.itemID, go.transform.position)
            else
                UIHelper.ShowView(UIViewDef.ItemTips, {itemID = award.itemID, num = 1,category = 0}, go.transform.position)
            end
        end
    end    
end

--界面销毁
function M:OnDestroy()

end

function M:OnJdSignPage(data,req_data)
    local sign_data = self.actJdModel:GetSignData()
    if sign_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    for k,award in ipairs(sign_data.awards or {}) do
        local ele = self.dayEles[k]
        local state = award.status
        local itemId = award.itemID
        if award.category == EnumDefine.Category.Title then
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(itemId)
            ele.icon:SetNativeSize()
            ele.itemNum.text = award.itemNum
        else
            local cfg = Configuration.item_config[itemId]
            if cfg then
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg.icon)
                ele.icon:SetNativeSize()
                if itemId == 10002 then
                    ele.icon.transform.localScale = Vector3.New(1,1,1)
                else
                    ele.icon.transform.localScale = Vector3.New(0.7,0.7,0.7)
                end
         
                ele.itemNum.text = award.itemNum
            end
        end

        ele.frame2:SetActive(state == 1)
        ele.mask:SetActive(state == 2)

        if award.status == 1 then
            self.curDayNum = k
        end
    end

    if sign_data.shareAwardsReceived then
        --领取了分享奖励
        uiElemsBinder.shareTip:SetActive(false)
    else
        uiElemsBinder.shareTip:SetActive(true)
        local shareAward = sign_data.shareAwards[1]
        if shareAward then
           
            local item_cfg = Configuration.item_config[shareAward.itemId]
            if item_cfg then
                uiElemsBinder.shareIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                uiElemsBinder.shareIcon.transform.localScale = Vector3.New(0.4,0.4,0.4)
                uiElemsBinder.shareIcon:SetNativeSize()
                uiElemsBinder.shareNum.text = string.format("x%s",shareAward.count)
            end
        end
    end

end

function M:OnJdSignAward(data,req_data,rewards)
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    self.actJdModel:jdSignPage(self.activity_id)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.actTime.text = DateUtil.TransLocalTimeByStr(i18NStr.JD_ST_time or "")
end


return M
