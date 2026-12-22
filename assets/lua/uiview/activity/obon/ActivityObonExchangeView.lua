--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/7/25 18:15:35
    Comment: 
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(229 / 255, 88 / 255, 82 / 255, 1),
}
local tab_log_flow_key = {
    [1] = {
        tab = "event_2022bon_tab_mahjong_click",
        exchange_btn_yes = "event_2022bon_mahjong_yes_click",
        exchange_btn_no = "event_2022bon_mahjong_no_click",
    },
    [2] = {
        tab = "event_2022bon_tab_frame_click",
        exchange_btn_yes = "event_2022bon_frame_yes_click",
        exchange_btn_no = "event_2022bon_frame_no_click",
    }
}

local award_config = {
    [1] = {
        {itemID = 14023, num = 1},
    },
    [2] = {
       {itemID = 30108, num = 1},
    }
}


function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")

    local uiElemsBinder = self.uiElemsBinder
    self.tab_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 1, tab_clolors, self.OnTabChange, self)
    self.panels = {uiElemsBinder.mjTileRoot, uiElemsBinder.headFrameRoot}
    for _, go in ipairs(self.panels) do
        go:SetActive(false)
    end

    self.mjTileBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.mjTileRoot)
    self.headFrameBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.headFrameRoot)
end

function M:OnShow(activity_data, tab_idx)
    --self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activityModel = activityModel
    if tab_idx ~= nil then
        self.is_auto_select_tab = true
    else
        self.is_auto_select_tab = false
        tab_idx = 1
    end
    
    self.tab_comp:SetSelect(tab_idx)
    self:OnTabChange(tab_idx, nil, true)

    self:UpdateExchangeData()
end

--订阅事件
function M:OnInitEvent()
    local mjTileBinder = self.mjTileBinder
    local headFrameBinder = self.headFrameBinder
    UITools.AddSelfButtonClick(self, mjTileBinder.exchangeBtn, self.OnClickExchangeBtn, 1)
    UITools.AddSelfButtonClick(self, mjTileBinder.bg, self.OnClickMjTile)
    UITools.AddSelfButtonClick(self, headFrameBinder.exchangeBtn, self.OnClickExchangeBtn, 2)
    UITools.AddSelfButtonClick(self, headFrameBinder.bg, self.OnClickHeadFrame)

    Event.AddSelfListener(self, NetEvt.userObonProgress, self.OnUserObonProgress)
    Event.AddSelfListener(self, NetEvt.exchangeObonAward, self.OnExchangeObonAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickExchangeBtn(go, idx)
    local progress_data = self.activityModel:GetProgressData(self.activity_data.activityId)
    if progress_data == nil then
        return
    end
    local data = progress_data.exchangeProgress[idx]
    if data.status == EnumDefine.TaskStatus.Finish then
        --兑换
        self.activityModel:exchangeObonAward(self.activity_data.activityId, idx)
        CommonHelper.GameFlowLog(tab_log_flow_key[idx].exchange_btn_yes)
    else
        --跳转到任务
        UIHelper.ShowView(UIViewDef.ActivityObon, self.activity_data, 2, idx)
        CommonHelper.GameFlowLog(tab_log_flow_key[idx].exchange_btn_no)
    end
end

function M:OnClickMjTile(go)
    UIHelper.ShowView(UIViewDef.ItemTips, award_config[1][1], go.transform.position)
end

function M:OnClickHeadFrame(go)
    UIHelper.ShowView(UIViewDef.ItemTips,  award_config[2][1], go.transform.position)
end

function M:OnTabChange(idx, pre_select_idx, is_from_refresh)
    local uiElemsBinder = self.uiElemsBinder
    if pre_select_idx ~= nil then
        self.panels[pre_select_idx]:SetActive(false)
    end
    self.panels[idx]:SetActive(true)
    if not is_from_refresh then
        CommonHelper.GameFlowLog(tab_log_flow_key[idx].tab)
    end
end

function M:UpdateExchange(data, elemsBinder)
    if data.status == EnumDefine.TaskStatus.Finish then
        elemsBinder.progress.text = string.format("<color=#520b0b>%s</color><color=#520b0b>/%s</color>", data.hasNum, data.needNum)
        elemsBinder.exchangeBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityObon, "ObonLantern_btn_Prayer_satisfy")
    else
        elemsBinder.progress.text = string.format("<color=#de2507>%s</color><color=#520b0b>/%s</color>", data.hasNum, data.needNum)
        elemsBinder.exchangeBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityObon, "ObonLantern_btn_Prayer_Unsatisfied")
    end
    
    elemsBinder.doingNode:SetActive(data.status ~= EnumDefine.TaskStatus.Received)
    elemsBinder.receivedNode:SetActive(data.status == EnumDefine.TaskStatus.Received)
end

function M:UpdateExchangeData()
    local progress_data = self.activityModel:GetProgressData(self.activity_data.activityId)
    if progress_data == nil then
        return
    end
    local mjTileBinder = self.mjTileBinder
    local headFrameBinder = self.headFrameBinder
    local exchangeProgress = progress_data.exchangeProgress
    
    self:UpdateExchange(exchangeProgress[1], mjTileBinder)
    self:UpdateExchange(exchangeProgress[2], headFrameBinder)

    self:RefreshRedDot()
end

function M:RefreshRedDot()
    local progress_data = self.activityModel:GetProgressData(self.activity_data.activityId)
    if progress_data == nil then
        return
    end

    local exchangeProgress = progress_data.exchangeProgress
    for k, v in ipairs(exchangeProgress) do
        local redDot = self.tab_comp.elemsBinders[k].redDot
        if v.status == EnumDefine.TaskStatus.Finish then
            redDot:SetActive(true)
        else
            redDot:SetActive(false)
        end
    end

    if not self.is_auto_select_tab then
        self.is_auto_select_tab = true
        local tab_idx = 1
        if exchangeProgress[1].status == EnumDefine.TaskStatus.Finish then
            tab_idx = 1
        else
            if exchangeProgress[2].status == EnumDefine.TaskStatus.Finish then
                tab_idx = 2
            end
        end
        if tab_idx ~= 1 then
            local pre_select_idx = self.tab_comp:GetSelectIdx()
            self.tab_comp:SetSelect(tab_idx)
            self:OnTabChange(tab_idx, pre_select_idx, true)
        end
    end
end

function M:OnUserObonProgress()
    self:UpdateExchangeData()
end

function M:OnExchangeObonAward(data, req_data)
    --刷新任务
    if req_data.activityId == self.activity_data.activityId then
        CommonHelper.ShowReward(award_config[req_data.id])
    end
     self.activityModel:userObonProgress(self.activity_data.activityId)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)

    self.tab_comp:UpdateName({i18NStr.ACTIVITY_OBON_EXCHANGE_TAB_1, i18NStr.ACTIVITY_OBON_EXCHANGE_TAB_2})

    local mjTileBinder = self.mjTileBinder
    local headFrameBinder = self.headFrameBinder
    LocalizationUtil.UpdateUILanguage(mjTileBinder, self.uiResLoaderCmptCache)
    LocalizationUtil.UpdateUILanguage(headFrameBinder, self.uiResLoaderCmptCache)
    mjTileBinder.awardName.text = i18NStr["item_name_14023"]
    mjTileBinder.tips.text = i18NStr.OBON_MJTILE_TIPS
    mjTileBinder.finishTxt.text = i18NStr.OBON_EXHANGE_FINISH

    headFrameBinder.awardName.text = i18NStr["item_name_30108"]
    headFrameBinder.tips.text = i18NStr.OBON_HEAD_TIPS
    headFrameBinder.finishTxt.text = i18NStr.OBON_EXHANGE_FINISH
end

return M
