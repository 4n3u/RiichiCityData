local GameResultSingleView = require "UIView/Room/Result/GameResultSingleView"
local M = class(GameResultSingleView)

function M:OnInit(viewGo)
    self.super.OnInit(self, viewGo)

    self:SetUILayer(UIViewDef.DropMjGameGameResult.viewLayer)
end

function M:OnShow(winInfo, gameInfo, huCard)
    local game_end_data = DropMjGameHelper.GetDropMjGameEndData(winInfo, gameInfo, huCard)
    local room_data = DropMjGameHelper.GetDropMjGameRoomData(gameInfo,winInfo)
    local start_data = DropMjGameHelper.GetDropMjGameStartData(gameInfo)
  
    -- 为了不显示倒计时
    self.is_guide = true

    self.game_end_data = game_end_data
    local uiElemsBinder = self.uiElemsBinder
    if game_end_data.end_type == EMjGameEndType.ZiMo then
        uiElemsBinder.huImg.sprite = LocalizationUtil.GetLanSprite("settlement_text_tsumo", "RoomResultSingleNew", self.uiResLoaderCmptCache)
    else
        uiElemsBinder.huImg.sprite = LocalizationUtil.GetLanSprite("settlement_text_ron", "RoomResultSingleNew", self.uiResLoaderCmptCache)
    end

    self.is_zi_mo = game_end_data.end_type == EMjGameEndType.ZiMo

    self.room_data = room_data
    self.start_data = start_data
    self.card_bg_id = self.gameModel:GetMyShowIdByItemTypeData(self.room_data,EnumDefine.ItemType.CardBack)
    self.card_face_id = self.gameModel:GetMyShowIdByItemTypeData(self.room_data,EnumDefine.ItemType.CardFace)

    local player_count = room_data.options.player_count
    self.nameBinder = self.nameBgBinder

    uiElemsBinder.nameBg:SetActive(true)
    uiElemsBinder.nameBg3P:SetActive(false)

    self.player_count = player_count

    local doraElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.doraRoot)
    self.doraElemsBinder = doraElemsBinder
    local idx = GameHelper.GetRoundIdx(start_data.quan_feng, start_data.chang_ci)
    self.quan_feng_idx = GameHelper.GetQuanFengIdx(start_data.quan_feng)
    doraElemsBinder.roundTxt.text = i18NStr["REPLAY_VIEW_GAME_IDX_" .. idx]
    doraElemsBinder.liZhiTxt.text = "x" .. game_end_data.li_zhi_num
    local ben_chang_num = start_data.ben_chang_num or start_data.lian_zhuang_num
    doraElemsBinder.changBangTxt.text = "x" .. ben_chang_num

    doraElemsBinder.liBaoBg.localScale = Vector3(1,1,1)
    doraElemsBinder.baoBg.localScale = Vector3(1,1,1)
    doraElemsBinder.liBaoRoot.localPosition = Vector3(-1006.8,1.9,0)

    uiElemsBinder.okBtn:SetActive(true)
    self.uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color>",i18NStr.COMMON_NAME_OK)

    self.show_win_idx = 1

    self.isAutoNext = false

    if not DeviceManager.IsSupperSavePhone() then
        uiElemsBinder.photoBtn:SetActive(false)
    end


    self:InitScoreElement()
    uiElemsBinder.doraRoot:SetActive(true)
    self:ShowNextWin()



    --Event.Brocast(InternalEvt.on_guide_notice_event,EnumDefine.NoticeGuideEvent.SingleOpen)
end

return M