--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.room_end_data = nil
end

function M:OnShow(room_end_data)
    self.room_end_data = room_end_data
    SoundManager.PlayWithPath(EResType.Audios_lycorisrecoil, "ly_gameover", SoundType.UIBg)
    self:RefreshTableScore()
end

function M:RefreshTableScore()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game:GetGameTable()
    for k,player_info in pairs(self.room_end_data.user_data or {}) do
        local playerData = game:GetPlayerData(player_info.user_id)
        gameTable:UpdateScore(playerData.position_at + 1, player_info.point_num)
    end
end


--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickMask)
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

function M:OnClickMask()
    Event.Brocast(InternalEvt.on_game_final_click_exit, self.room_end_data)
end

---------------------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.exitTip.text = i18NStr.act_lycoris_game_tip_004    
end

return M
