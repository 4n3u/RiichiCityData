--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.lycorisRecoilModel = GameModules.ModelMgr:GetModel(EModelType.LycorisRecoilModel)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.my_id = self.playerModel:GetUserID()
    self.room_end_data = nil
    self.enter_room_data = nil
    self.game_start_data = nil
end

function M:OnShow(room_end_data,enter_room_data,game_start_data)
    self.room_end_data = room_end_data
    self.enter_room_data = enter_room_data
    self.game_start_data = game_start_data
    self.uiElemsBinder.progress.text = ""
    self:OnCmdActivityTenHouGameRank()
    SoundManager.PlayWithPath(EResType.Audios_lycorisrecoil, "ly_win", SoundType.UIBg)

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtn, self.OnClickBack)
    UITools.AddSelfClickHandle(self, uiElemsBinder.againBtn, self.OnClickAgain)
    Event.AddSelfListener(self, NetEvt.cmd_activity_ten_hou_game_rank, self.OnCmdActivityTenHouGameRank)
    Event.AddSelfListener(self, InternalEvt.twoPlayerSign, self.OnTwoPlayerSign)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.lycorisRecoilModel:SetServerRankData(nil)
end

--界面销毁
function M:OnDestroy()
    
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    Event.Brocast(InternalEvt.on_game_final_click_exit, self.room_end_data)
end

---------------------------------------------------------------------
function M:OnClickBack()
    self:OnClickClose()
end

function M:OnClickAgain()
    --再来一场
    self.lycorisRecoilModel:twoPlayerSign()
end

function M:OnTwoPlayerSign()
    self:Close()
end

function M:OnCmdActivityTenHouGameRank()
    local rank_data = self.lycorisRecoilModel:GetServerRankData()
    if rank_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    for idx,go in pairs(uiElemsBinder.ranks or {}) do
        local elemsBinder =  CommonHelper.GetUIElemBinder(go)
        local data = rank_data.itemList[idx]
        if data then
            local color_format = "%s"
            if data.userId == self.my_id then
                color_format = "<color=#dd4b82>%s</color>"
            end
            elemsBinder.name.text = string.format(color_format,data.nickname) 
            elemsBinder.time.text = string.format(color_format,DateUtil.FormatTime2HMS(data.playSecs))
            go:SetActive(true)
        else
            go:SetActive(false)
        end
    end
    uiElemsBinder.progress.text = "" --string.format(i18NStr.act_lycoris_game_tip_003,rank_data.beyondRatio.."%")
    uiElemsBinder.passTime.text =  DateUtil.FormatTime2HMS(rank_data.playSecs)
    self.lycorisRecoilModel:SetServerRankData(nil)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.backTxt.text = i18NStr.act_lycoris_game_btn_004
    uiElemsBinder.againTxt.text = i18NStr.act_lycoris_game_btn_005
    uiElemsBinder.timeTxt.text = i18NStr.act_lycoris_game_title_006
end

return M
