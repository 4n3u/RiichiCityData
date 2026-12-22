--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/7/17 10:26:33
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.comeBackModel = GameModules.ModelMgr:GetModel(EModelType.ComeBackModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.day_eles = {}
    for _,go in pairs(uiElemsBinder.days or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.day_eles,ele)
    end
    self.re_check = false
end

function M:OnShow()

    self.comeBackModel:returnSignPage()
    self:OnReturnSignPage()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    for idx, ele in pairs(self.day_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickDay,idx)
    end

    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.cmd_cross_day_auto_login, self.OnCmdCrossDayAutoLogin)
    Event.AddSelfListener(self, InternalEvt.returnSignPage, self.OnReturnSignPage)
    Event.AddSelfListener(self, InternalEvt.receiveReturnSignAward, self.OnReceiveReturnSignAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.re_check then
        if not self.comeBackModel:GetIsActEnd() then
            self.comeBackModel:returnPage()
        end 
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()

end

function M:OnClickDay(go,day)

    local check_in_data = self.comeBackModel:GetCheckInData()
    if check_in_data == nil then
        return 
    end
    local data = check_in_data[day]
    local can_rec = data.status == EnumDefine.TaskStatus.Finish
    if can_rec then
        self.comeBackModel:receiveReturnSignAward(day - 1)
        CommonHelper.GameFlowLog("back_sign_get_click",nil,day)
    else
        CommonHelper.GameFlowLog("back_sign_view_click",nil,day)
        local id = data.award.itemId
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = 1}, go.transform.position) 
    end
end
----------------------------------------

function M:RefreshDayInfo(refresh_item)
    local check_in_data = self.comeBackModel:GetCheckInData()
    if check_in_data == nil then
        return 
    end
    for idx,ele in pairs(self.day_eles or {}) do
        local data = check_in_data[idx]
        local is_can_rec = data.status == EnumDefine.TaskStatus.Finish
        local is_done = data.status == EnumDefine.TaskStatus.Received
        if refresh_item then
            local item_cfg = Configuration.item_config[data.award.itemId]
            if item_cfg then
                if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                    ele.icon.gameObject:SetActive(false)
                    ele.avatar:SetActive(true)
                    CommonHelper.SetAvatarFrame(item_cfg.id,ele.avatar)
                else
                    ele.icon.gameObject:SetActive(true)
                    ele.avatar:SetActive(false)
                    ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                end
            end
        end
        local spr = is_can_rec and ( idx >= 7 and "regression_sign_in_di_big_s" or "regression_sign_in_di_small_s") or (idx >=7 and "regression_sign_in_di_big" or "regression_sign_in_di_small")
        local show_state_str = is_can_rec and i18NStr.back_check_tips_click or (is_done and i18NStr.back_check_tips_claimed or i18NStr.back_check_tips_uncheck)
        ele.stateTxt.text = show_state_str
        ele.name.text = string.format("Day %s",idx)
        ele.num.text = string.format("X%s",data.award.count)
        ele.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ComeBackCheckIn",spr)
        ele.bg:SetNativeSize()
        ele.go:SetActive(true)
        ele.done:SetActive(is_done)
    end
end

function M:OnActivityList(data,req_data)
    self.comeBackModel:returnSignPage()
end

--跨天
function M:OnCmdCrossDayAutoLogin()
    self.comeBackModel:returnSignPage()
end

function M:OnReturnSignPage(data,req_data)
    self:RefreshDayInfo(true)
end

function M:OnReceiveReturnSignAward(data,req_data,rewards)
    --领取
    self.re_check = true
    self:RefreshDayInfo()
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.tipTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.back_check_tips_day)
end
return M
