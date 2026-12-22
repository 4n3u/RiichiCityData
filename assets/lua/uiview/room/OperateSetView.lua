--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/5/13 17:57:38
    Comment: 游戏操作设置
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local selectColor = Color.New(169 / 255, 254 / 255, 83 / 255, 1)
local normalColor = Color.New(255 / 255, 255 / 255, 255 / 255, 1)
local event_type = {
    [1]={
            [1] ="a_click",
            [2] ="w_click",
            [3] ="c_click",
            [4] ="d_click"
        },
    [2]={
            [1] ="auto_arrange_click",
            [2] ="auto_call_win_click",
            [3] ="no_chii_pon_kan_click",
            [4] ="auto_draw_discard_click"
        }
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.tipBinders = {}
    for _, go in ipairs(uiElemsBinder.tip_list) do
        self.tipBinders[_] = CommonHelper.GetUIElemBinder(go)
    end
    self.is_mobile = csharp.Application.isMobilePlatform
    uiElemsBinder.mobileEvent:SetActive(self.is_mobile)
    self.is_taiwan_game = false
end

function M:OnShow(room_options)
    self.timerTable = TimerTable.new()
    if CommonHelper.IsWatchingWindow() then
        self.ViewGo:SetActive(false)
    end
    self:UpdateOperateSet()
    if room_options then
        self.is_taiwan_game = room_options.game_mode == EnumDefine.GameModeType.TaiWan
    end
   
    self:UpdateLanguage()
end

function M:UpdateOperateSet()
    self.operateSet = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOperateSet()
    for i = 1, 4 do
        local elemsBinder = self.tipBinders[i]
        if self.operateSet[i] then
            self.uiElemsBinder.operateList[i].color = selectColor
            elemsBinder.label.color = selectColor
        else
            self.uiElemsBinder.operateList[i].color = normalColor
            elemsBinder.label.color = normalColor
        end
        elemsBinder.checkmark:SetActive(self.operateSet[i])
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    for _, txt in ipairs(uiElemsBinder.operateList) do
        UITools.AddSelfClickHandle(self, txt.gameObject, self.OnClickTxt, _)
    end

    for _, binder in ipairs(self.tipBinders) do
        UITools.AddSelfClickHandle(self, uiElemsBinder.tip_list[_], self.OnClickToggle, _)
    end

    UITools.AddSelfButtonClick(self, uiElemsBinder.unPackBtn, self.OnClickUnPackBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.packBtn, self.OnClickPackBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeMask, self.OnClickUnPackBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mobileEvent, self.OnClickMobileEvent)

    Event.AddSelfListener(self, InternalEvt.on_show_baopai_camera_anim, self.OnShowBaoPaiCameraAnim)
    Event.AddSelfListener(self, InternalEvt.hide_operate_btn, self.OnHideOperateView)
    
    Event.AddSelfListener(self, InternalEvt.on_reset_operate_set, self.OnResetOperateSet)
end

function M:OnHideOperateView( state )
    self.ViewGo:SetActive(not state)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    print("OnShowBaoPaiCameraAnim OnClose")
end

--界面销毁
function M:OnDestroy()
end

function M:OnToggleSet(idx)
    self.operateSet[idx] = not self.operateSet[idx]

    local elemsBinder = self.tipBinders[idx]
    if self.operateSet[idx] then
        self.uiElemsBinder.operateList[idx].color = selectColor
        elemsBinder.label.color = selectColor
        if idx == EMjOperateType.Qie then
            GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqAutoDiscard(true)
        end
    else
        self.uiElemsBinder.operateList[idx].color = normalColor
        elemsBinder.label.color = normalColor
        if idx == EMjOperateType.Qie then
            GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqAutoDiscard(false)
        end
    end

    elemsBinder.checkmark:SetActive(self.operateSet[idx])

    if idx == EMjOperateType.Hu then
        local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
        --更新缓存设置
        local room_id = normalGameModel:GetRoomID()
        local chang_ci = nil
        local quan_feng = nil
        local ben_chang_num = nil
        local game_start_data = normalGameModel:GetGameStartData()
        if game_start_data and room_id then
            chang_ci = game_start_data.chang_ci
            quan_feng = game_start_data.quan_feng
            ben_chang_num = game_start_data.ben_chang_num
        end
        normalGameModel:SetTableCatchHuSet(room_id,chang_ci,quan_feng,ben_chang_num,self.operateSet[EMjOperateType.Hu])
        normalGameModel:ReqSendHuAuto(self.operateSet[EMjOperateType.Hu])
    end
    
    Event.Brocast(InternalEvt.update_operate_set, idx)
end

function M:OnClickTxt(go, idx)

    --引导
    if CommonHelper.IsInGuide() then
        return 
    end
    self:OnToggleSet(idx)
    local eventStr = UIHelper.CreateEventKey(event_type[1][idx]);
    CommonHelper.GameFlowLog(eventStr);
end

function M:OnClickToggle(go, idx)
    self:OnToggleSet(idx)
    local eventStr = UIHelper.CreateEventKey(event_type[2][idx]);
    CommonHelper.GameFlowLog(eventStr);
end

function M:OnResetOperateSet()
    self:UpdateOperateSet()
end

function M:OnShowBaoPaiCameraAnim( ... )
    self.ViewGo:SetActive(false)
    self.timerTable:Append(function ( ... )
        self.ViewGo:SetActive(true)
    end,2.6,1);
end

function M:OnClickUnPackBtn()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.closeMask:SetActive(false)
    uiElemsBinder.unPackBtn.gameObject:SetActive(false)
    uiElemsBinder.packBtn.gameObject:SetActive(true)
    uiElemsBinder.bg:SetActive(true)
    uiElemsBinder.tip:SetActive(false)
    uiElemsBinder.leftAnim:Play("OperateSetPanel_Close",0,0)
end

function M:OnClickMobileEvent()

    self:OnClickPackBtn()
   
end

function M:OnClickPackBtn()

    --引导
    if CommonHelper.IsInGuide() then
        return 
    end

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.closeMask:SetActive(true)
    uiElemsBinder.unPackBtn.gameObject:SetActive(true)
    uiElemsBinder.packBtn.gameObject:SetActive(false)
    uiElemsBinder.bg:SetActive(false)
    uiElemsBinder.tip:SetActive(true)
    uiElemsBinder.leftAnim:Play("OperateSetPanel_Into",0,0)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    if self.is_taiwan_game then
        for _, txt in ipairs(uiElemsBinder.operateList) do
            txt.text = i18NStr["TAI_MAHJONG_OPER_SET_" .. _]
        end

        for _, elemsBinder in ipairs(self.tipBinders) do
            elemsBinder.label.text = i18NStr["TAI_MAHJONG_OPER_SET_TIP_".._]
        end
    else
        for _, txt in ipairs(uiElemsBinder.operateList) do
            txt.text = i18NStr["OPER_SET_" .. _]
        end
        for _, elemsBinder in ipairs(self.tipBinders) do
            elemsBinder.label.text = i18NStr["OPER_SET_TIP_".._]
        end
    end

end

return M
