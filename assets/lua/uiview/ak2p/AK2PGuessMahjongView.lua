local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local Guess_Cards = {
    0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09,
    0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19,
    0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x29,
    0x31, 0x41, 0x51, 0x61,
    0x71, 0x81, 0x91,
}

---@class GuessMjItem
-----@field cardBg UnityEngine.UI.Image
-----@field cardFlag UnityEngine.UI.Image
-----@field cardWG UnityEngine.UI.Image
-----@field gary UnityEngine.GameObject
-----@field selected UnityEngine.GameObject
-----@field cntText UnityEngine.UI.Text
-----@field cntBg UnityEngine.UI.Image

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    self.gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)

    self.mahjongListView = SimpleListView.new(uiElemsBinder.mahjongListView, uiElemsBinder.mjItem, self.OnInitMjItem, self.OnUpdateMjItem, self)
    self.selectedIndex = nil
    self.isShowMahjongSelect = true

    self.isGuess = false
    self.guessData = nil
    self.dotCnt = 1
    self.dotAnim = nil
end

function M:OnInitMjItem(itemInfo, params, index)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnMjItemClick, index)
end

function M:OnUpdateMjItem(itemInfo, data, index)
    ---@type GuessMjItem
    local elemsBinder = itemInfo.elemsBinder

    local cnt = data.cnt
    local flag = data.flag
    local bgName = cnt > 0 and "Frame_Card_quantity_bg_1" or "Frame_Card_quantity_bg_0"
    elemsBinder.cntBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AK2PGuessMahjong", bgName)
    elemsBinder.cntText.text = math.max(0, cnt)
    elemsBinder.selected:SetActive(self.selectedIndex == index)
    elemsBinder.gary:SetActive(data.isGuessed)

    if flag == 0 then
        UIHelper.ShowCardBack(itemInfo.itemGo, self.uiResLoaderCmptCache, self.card_bg_id)
    else
        UIHelper.ShowCardFlag(itemInfo.itemGo, flag, self.uiResLoaderCmptCache, self.card_bg_id, self.card_face_id)
        elemsBinder.cardWG.gameObject:SetActive(GameParam.ShowMjTileWG)
    end
end

function M:OnMjItemClick(go, index)
    local data = self.guessCards[index]

    if not data.isGuessed then
        self:SelectedMjItem(index)
    end
end

function M:OnShow(enter_room_data)
    self.room_data = enter_room_data
    self.card_bg_id = self.gameModel:GetMyShowIdByItemTypeData(self.room_data, EnumDefine.ItemType.CardBack)
    self.card_face_id = self.gameModel:GetMyShowIdByItemTypeData(self.room_data, EnumDefine.ItemType.CardFace)
end

function M:SelectedMjItem(index)
    if self.selectedIndex == index then
        return
    end

    self.selectedIndex = index
    Event.Brocast(InternalEvt.on_ak_guess_card_select, Guess_Cards[index])
    self.mahjongListView:ReloadDatas()
    self:UpdateOkBtnState()
end

function M:UpdateOkBtnState()
    local iconName = self.selectedIndex ~= nil and "btn_Sure_Card_Selection_1" or "btn_Sure_Card_Selection_0"
    self.uiElemsBinder.okBtnIcon.sprite = LocalizationUtil.GetLanSprite(iconName, "AK2PGuessMahjong", self.uiResLoaderCmptCache)
end

function M:UpdateContentView()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.mahjongSelect:SetActive(self.isShowMahjongSelect)
    uiElemsBinder.roundText.gameObject:SetActive(self.isShowMahjongSelect)
    uiElemsBinder.detailIcon.localRotation = Quaternion.Euler(0, 0, self.isShowMahjongSelect and 180 or 0)
    uiElemsBinder.bg1:SetActive(not self.isShowMahjongSelect)
    uiElemsBinder.bg2:SetActive(self.isShowMahjongSelect)
    Event.Brocast(InternalEvt.on_update_ak2p_guess_mahjong, self.isShowMahjongSelect)
end

function M:ClearGuessData()
    self.isGuess = false
    self.guessData = nil
end

function M:StartDotAnim()
    self:StopDotAnim()
    self.dotAnim = Timer.New(function()
        self.dotCnt = self.dotCnt + 1
        if self.dotCnt > 3 then
            self.dotCnt = 1
        end
        self.uiElemsBinder.tipsDotText.text = string.rep(".", self.dotCnt)
    end,1, -1)
    self.dotAnim:Start()
end

function M:StopDotAnim()
    if self.dotAnim then
        self.dotAnim:Stop()
        self.dotAnim = nil
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    Event.AddSelfListener(self, InternalEvt.on_start_guess_mahjong, self.OnStartGuessMahjong)
    Event.AddSelfListener(self, InternalEvt.on_end_guess_mahjong, self.OnEndGuessMahjong)
    Event.AddSelfListener(self, InternalEvt.ON_CHANGE_TILE_WG, self.OnChangeTileWG)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.detailBtn, self.OnDetailBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.okBtn, self.OnOnBtnClick)

    uiElemsBinder.guessContentEventHelper.onNotArgEvent = function()
        uiElemsBinder.guessContent:SetActive(false)
    end

    uiElemsBinder.guessTipsEventHelper.onNotArgEvent = function()
        uiElemsBinder.guessTips:SetActive(false)
    end
end

function M:OnStartGuessMahjong(isGuess, data)
    local uiElemsBinder = self.uiElemsBinder
    self.isGuess = isGuess
    self.guessData = data

    -- 重置一下动画
    uiElemsBinder.guessContent:SetActive(false)
    uiElemsBinder.guessTips:SetActive(false)

    uiElemsBinder.guessContent:SetActive(isGuess)
    uiElemsBinder.guessTips:SetActive(not isGuess)

    if isGuess then
        self.isShowMahjongSelect = true

        local guessedCardDict = {}
        for i, v in ipairs(data.guessed_cards) do
            guessedCardDict[v] = true
        end

        self.guessCards = {}
        for i, v in ipairs(Guess_Cards) do
            local cnt = data.guess_card_map[tostring(v)] or 0
            table.insert(self.guessCards, {flag = v, cnt = cnt, isGuessed = guessedCardDict[v]})
        end
        uiElemsBinder.roundText.text = string.format(i18NStr.act_ak_2p_guess_text3, data.stage_b_round_num, data.round_action_current_times, data.round_action_max_times)
        self.selectedIndex = nil
        self.mahjongListView:UpdateListData(self.guessCards)
        self:UpdateOkBtnState()
        self:UpdateContentView()
    else
        Event.Brocast(InternalEvt.on_update_ak2p_guess_mahjong, false)
        self:StartDotAnim()
    end
    Event.Brocast(InternalEvt.on_ak_guess_card_select, nil)

    -- 自动猜牌
    if isGuess then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game:IsTableHosting() then
            for i, v in ipairs(self.guessCards) do
                if not v.isGuessed then
                    self.selectedIndex = i
                    self:OnOnBtnClick()
                end
            end
        end
    end
end

function M:OnEndGuessMahjong(noAnim)
    local uiElemsBinder = self.uiElemsBinder

    self:ClearGuessData()
    self:StopDotAnim()

    if not noAnim then
        if uiElemsBinder.guessContent.activeSelf then
            uiElemsBinder.guessContentAnim:Play("GuessContent_close", 0, 0)
        end

        if uiElemsBinder.guessTips.activeSelf then
            uiElemsBinder.guessTipsAnim:Play("GuessTips_Exit", 0, 0)
        end
    else
        uiElemsBinder.guessContent:SetActive(false)
        uiElemsBinder.guessTips:SetActive(false)
    end

    Event.Brocast(InternalEvt.on_ak_guess_card_select, nil)
    Event.Brocast(InternalEvt.on_update_ak2p_guess_mahjong, false)
end

function M:OnChangeTileWG()
    self.mahjongListView:ReloadDatas()
end

function M:OnDetailBtnClick()
    self.isShowMahjongSelect = not self.isShowMahjongSelect
    self:UpdateContentView()
end

function M:OnOnBtnClick()
    if self.selectedIndex == nil then
        return
    end
    self:ClearGuessData()
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqGameOpt(EMjActionType.ActionAK2PGuess, self.guessCards[self.selectedIndex].flag)
    self.uiElemsBinder.guessContent:SetActive(false)
    Event.Brocast(InternalEvt.show_oper_cd_time, false)
    Event.Brocast(InternalEvt.on_update_ak2p_guess_mahjong, false)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.room_data = nil
    self:StopDotAnim()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    if self.isGuess and self.guessData then
        local data = self.guessData
        self.uiElemsBinder.roundText.text = string.format(i18NStr.act_ak_2p_guess_text3, data.stage_b_round_num, data.round_action_current_times, data.round_action_max_times)
    end
end

return M