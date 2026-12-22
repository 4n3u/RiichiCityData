--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/12/22 14:51:39
    Comment: 新年签到
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local NewYearSignStatus = {
    NotSign = 1,        -- 未签到
    SignSmall = 2,      -- 抽到小吉
    SignMedium = 3,     -- 抽到中吉
    SignLarge = 4,      -- 抽到大吉
}

local status_to_resname = {
    [NewYearSignStatus.SignLarge] = "event_draw_title_result_01",
    [NewYearSignStatus.SignMedium] = "event_draw_title_result_02",
    [NewYearSignStatus.SignSmall] = "event_draw_title_result_03",
}

local status_to_idx = {
    [NewYearSignStatus.SignLarge] = 1,
    [NewYearSignStatus.SignMedium] = 2,
    [NewYearSignStatus.SignSmall] = 3,
}

local yearAwardStatus = {
    NotReceive = 0,       -- 不可领取
    CanReceive = 1,       -- 可以领取
    DoneReceive = 2,      -- 已经领取
}

local role_msg_config = {
    [1] = {
        "act_2026newyear_say_01",
        "act_2026newyear_say_02",
    },
    [4] = {
        "act_2026newyear_say_21",
        "act_2026newyear_say_22",
    },
    [3] = {
        "act_2026newyear_say_31",
        "act_2026newyear_say_32",
    },
    [2] = {
        "act_2026newyear_say_41",
        "act_2026newyear_say_42",
        "act_2026newyear_say_43",
        "act_2026newyear_say_44",
    },
    [5] = { --重新进入
        "act_2026newyear_say_11",
        "act_2026newyear_say_12",
        "act_2026newyear_say_13",
        "act_2026newyear_say_14",
    },
    [6] = { --点击角色
        "act_2026newyear_say_51",
        "act_2026newyear_say_52",
        "act_2026newyear_say_53",
        "act_2026newyear_say_54",
        "act_2026newyear_say_55",
    },
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    local drawResultBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.drawResultNode)
    self.drawResultBinder = drawResultBinder
    local sign_binders = {}
    for _, go in ipairs(uiElemsBinder.sign_list) do
        sign_binders[_] = CommonHelper.GetUIElemBinder(go)
    end
    self.sign_binders = sign_binders
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    local uiElemsBinder = self.uiElemsBinder
    --self.timerTable = TimerTable.new()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activityModel = activityModel
    activityModel:getNewYear(activity_data.activityId)
    self:RefreshData()

    uiElemsBinder.activityTime.text = DateUtil.TransLocalTimeByStr(i18NStr.AC_NEWYEAR_ATIME)
    uiElemsBinder.refreshTime.text = DateUtil.TransLocalTimeByStr(i18NStr.AC_NEWYEAR_REFRESH_TIME)
    local data = self.activityModel:GetNewYearData()
    local signStatus
    if data ~= nil then
        signStatus = data.signStatus
    end
    self:RefreshMsg(signStatus, true)
    self.is_init_msg = false
    CommonHelper.GameFlowLog("activity_2024year_display")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.drawBtn, self.OnClickDraw)
    UITools.AddSelfButtonClick(self, uiElemsBinder.roleImg, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.getNewYear, self.OnGetNewYear)
    Event.AddSelfListener(self, NetEvt.newYearSign, self.OnNewYearSign)
    Event.AddSelfListener(self, NetEvt.receiveNewYearAward, self.OnReceiveNewYearAward)
    Event.AddSelfListener(self, InternalEvt.err_code_activity_end, self.OnErrCodeActivityEnd)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    UIHelper.HideView(UIViewDef.ActivityLuckResult)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickDraw()
    self.activityModel:newYearSign(self.activity_data.activityId)
    CommonHelper.GameFlowLog("activity_2024year_btn_roll_click")
end

function M:OnClickRole()
    CommonHelper.GameFlowLog("activity_2024year_role_click")
    self:RefreshMsg(6)
end

function M:OnClickIcon(go, award)
    if award.status == yearAwardStatus.CanReceive then
        CommonHelper.GameFlowLog("activity_2024year_item_claim_click", 1, award.awardID)
        self.activityModel:receiveNewYearAward(self.activity_data.activityId, {award.awardID})
        return
    end
    CommonHelper.GameFlowLog("activity_2024year_item_view_click", 2, award.awardID)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = award.itemID, num = award.itemNum}, go.transform.position)
end

function M:RefreshMsg(signStatus, is_enter)
    if signStatus == nil then
        signStatus = 5 --重新進入
    else
        if is_enter and signStatus ~= 1 then
            if math.random(1, 100) <= 50 then
                signStatus = 5 --重新進入
            end
        end
    end
    local cfg_item = role_msg_config[signStatus]
    local idx = math.random(1, #cfg_item)
    self.uiElemsBinder.msgContent.text = i18NStr[cfg_item[idx]]
end

function M:RefreshData()
    local uiElemsBinder = self.uiElemsBinder
    local data = self.activityModel:GetNewYearData()
    if data == nil then
        return
    end
    uiElemsBinder.drawResultNode:SetActive(false)
    uiElemsBinder.drawNode:SetActive(false)
    if data.signStatus == NewYearSignStatus.NotSign then
        uiElemsBinder.drawNode:SetActive(true)
    else
        uiElemsBinder.drawResultNode:SetActive(true)
        local drawResultBinder = self.drawResultBinder
        drawResultBinder.resultImg.sprite = LocalizationUtil.GetLanSprite(status_to_resname[data.signStatus], "ActivityNewYear", self.uiResLoaderCmptCache)
        drawResultBinder.resultDes.text =  i18NStr["AC_NEWYEAR_2025_" .. data.signLang]
        drawResultBinder.result1_1.text = i18NStr["CARD_NAME_" ..data.luckCard]
        local quan_feng_idx = GameHelper.GetQuanFengIdx(data.luckOrientation)
        local newKey = {
            "CARD_NAME_49",
            "CARD_NAME_65",
            "CARD_NAME_81",
            "CARD_NAME_97",
        }
        drawResultBinder.result2_2.text = i18NStr[newKey[quan_feng_idx]]
    end

    local sign_binders = self.sign_binders
    for idx, award in ipairs(data.awards) do
        local binder = sign_binders[idx]
        local cfg_item = Configuration.item_config[award.itemID]
        binder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        binder.icon:SetNativeSize()
        binder.numTxt.text = string.format(i18NStr.AC_NEWYEAR_SIGN_TIMES, idx)
        binder.select:SetActive(false)
        binder.received:SetActive(false)
        if award.status == yearAwardStatus.CanReceive then
            binder.select:SetActive(true)
        elseif award.status == yearAwardStatus.DoneReceive then
            binder.received:SetActive(true)
        end
        UITools.RemoveSelfClickHandle(self, binder.itemClick)
        UITools.AddSelfClickHandle(self, binder.itemClick, self.OnClickIcon, award)
    end
end

function M:OnGetNewYear(data, req_data)
    self:RefreshData()
    if not self.is_init_msg then
        self.is_init_msg = true
        self:RefreshMsg(data.signStatus, true)
    end
end

function M:OnNewYearSign(data, req_data)
    --刷新下活动tab红点
    self.activityModel:activityList()
    UIHelper.ShowView(UIViewDef.ActivityDrawResult, data, function()
        self:RefreshData()
        self:RefreshMsg(data.signStatus)
        self.activityModel:getNewYear(self.activity_data.activityId)
    end)
end

function M:OnReceiveNewYearAward(data, req_data)
    local data = self.activityModel:GetNewYearData()
    if data ~= nil then
        for _, award in ipairs(data.awards) do
            if award.awardID == req_data.awardIDs[1] then
                CommonHelper.ShowReward({[1] = {itemID = award.itemID, num = award.itemNum}})
                break
            end
        end
    end
    
    self.activityModel:getNewYear(self.activity_data.activityId)
    --刷新下活动tab红点
    self.activityModel:activityList()
    --刷新下活动大厅icon红点
    Event.Brocast(InternalEvt.nurturanceRedUpdate)
end

function M:OnErrCodeActivityEnd(req_data)
    if req_data.activityId == self.activity_data.activityId then
        self:Close()
        UIHelper.HideView(UIViewDef.Activity)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    uiElemsBinder.title.text = i18NStr.AC_NEWYEAR_TITLE
    local drawResultBinder = self.drawResultBinder
    drawResultBinder.result1.text = i18NStr.AC_NEWYEAR_RESULT1
    drawResultBinder.result2.text = i18NStr.AC_NEWYEAR_RESULT2
end

return M
