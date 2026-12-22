local GameResultCheatView = require "UIView/Room/Result/GameResultCheatView"
local M = class(GameResultCheatView)

function M:OnShow()

    local room_data = DropMjGameHelper.GetDropMjGameRoomData()

    self.card_bg_id = self.gameModel:GetMyShowIdByItemTypeData(room_data,EnumDefine.ItemType.CardBack)
    self.card_face_id = self.gameModel:GetMyShowIdByItemTypeData(room_data,EnumDefine.ItemType.CardFace)

    SoundManager.PlayWithPath(EResType.Audios_lycorisrecoil, "ly_error", SoundType.UIBg)
    --add
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color>",i18NStr.COMMON_NAME_OK)
    uiElemsBinder.noWin:SetActive(true)
    uiElemsBinder.noTing:SetActive(false)
    uiElemsBinder.noWinTingFalse:SetActive(false)
    uiElemsBinder.layout.gameObject:SetActive(false)

    uiElemsBinder.dropMjGameTips.gameObject:SetActive(true)
end

return M