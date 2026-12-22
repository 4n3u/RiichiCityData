--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local CheatType = {
    CuoHe = 1, --错和
    CuoHeZhengTing = 2, --错和（振听）
    NoTing = 3,--没有听牌
}


function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.timerTable = nil
    self.game_end_data = nil
    self.game_room_data = nil
    self.game_start_data = nil
end

function M:OnShow(game_end_data,game_room_data,game_start_data)

    self.game_end_data = game_end_data
    self.game_room_data = game_room_data
    self.game_start_data = game_start_data
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function ()
        self:Close()
    end,59,1)
    self:RefreshState()
    SoundManager.PlayWithPath(EResType.Audios_lycorisrecoil, "ly_error", SoundType.UIBg)
end
--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    Event.Brocast(InternalEvt.on_game_result_single_close)
end

--界面销毁
function M:OnDestroy()
    

end
function M:RefreshState()

    local uiElemsBinder = self.uiElemsBinder
    local cheat_info = self.game_end_data.cheat_info_list[1]
    local cards = cheat_info.cards
    local cheat_type = cheat_info.type
    uiElemsBinder.noWin:SetActive(cheat_type == CheatType.CuoHe)
    uiElemsBinder.noTing:SetActive(cheat_type == CheatType.NoTing)
    uiElemsBinder.noWinTingFalse:SetActive(cheat_type == CheatType.CuoHeZhengTing)
    uiElemsBinder.layout.gameObject:SetActive(#cards > 0)

    for idx,card in pairs(cards or {}) do
        local go = uiElemsBinder.tingCard.gameObject
        if idx > 1 then
           go = FunctionUtil.newObject(go, uiElemsBinder.layout)
        end
        go:SetActive(true)
        UIHelper.ShowCardFlag(go, card, self.uiResLoaderCmptCache)
    end
end

function M:OnClickClose()
    self:Close()
end

---------------------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.exitTip.text = i18NStr.act_lycoris_game_tip_004
    
end

return M
