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
    self.timerTable = nil
    self.game_end_data = nil
    self.game_room_data = nil
    self.game_start_data = nil
    self.count_down = 4 
    self.countDownTimer = nil
    ---@type NormalGameModel
    self.gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
end

function M:OnShow(game_end_data,game_room_data,game_start_data)

    self.game_end_data = game_end_data
    self.game_room_data = game_room_data
    self.game_start_data = game_start_data
    self.timerTable = TimerTable.new()
    self.card_bg_id = self.gameModel:GetMyShowIdByItemTypeData(self.game_room_data,EnumDefine.ItemType.CardBack)
    self.card_face_id = self.gameModel:GetMyShowIdByItemTypeData(self.game_room_data,EnumDefine.ItemType.CardFace)
    self:RefreshState()
    SoundManager.PlayWithPath(EResType.Audios_lycorisrecoil, "ly_error", SoundType.UIBg)
    --add 
    local uiElemsBinder = self.uiElemsBinder
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    self.is_replay = game.game_type == EGameType.Replay
    self.is_guide = game.game_type == EGameType.PlayGuide
    self.is_watching = GameModules.ModelMgr:GetModel(EModelType.Replay):GetIsWatching()
    if (self.is_replay or self.is_guide) and not self.is_watching then
        uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color>",i18NStr.COMMON_NAME_OK)
    else
        self.countDownTimer = self.timerTable:Append(self.OnCountDownTimer, 1, self.count_down, self)
        self:OnCountDownTimer()
    end
end
--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOkBtn)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.countDownTimer then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    Event.Brocast(InternalEvt.on_game_result_single_close)
end

function M:OnCountDownTimer()
    self.count_down = self.count_down - 1
    if self.count_down <= 0 then
        self:Close()
    else
        self.uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color> (%ss)", i18NStr.COMMON_NAME_OK, self.count_down)
    end
end

--界面销毁
function M:OnDestroy()

end
function M:RefreshState()

    local uiElemsBinder = self.uiElemsBinder
    local cheat_info = self.game_end_data.cheat_info_list[1]
    local cards = cheat_info.cards
    local cheat_type = cheat_info.type
    uiElemsBinder.noWin:SetActive(cheat_type == EMjGameCheatType.CuoHe)
    uiElemsBinder.noTing:SetActive(cheat_type == EMjGameCheatType.NoTing)
    uiElemsBinder.noWinTingFalse:SetActive(cheat_type == EMjGameCheatType.CuoHeZhengTing)
    uiElemsBinder.layout.gameObject:SetActive(#cards > 0)

    for idx,card in pairs(cards or {}) do
        local go = uiElemsBinder.tingCard.gameObject
        if idx > 1 then
           go = FunctionUtil.newObject(go, uiElemsBinder.layout)
        end
        go:SetActive(true)
        UIHelper.ShowCardFlag(go, card, self.uiResLoaderCmptCache,self.card_bg_id,self.card_face_id)
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickOkBtn()
    self:Close()
end
---------------------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.exitTip.text = i18NStr.act_lycoris_game_tip_004
end

return M
