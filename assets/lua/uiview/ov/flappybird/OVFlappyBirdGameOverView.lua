local UIViewBase = require "Modules/UIView/UIViewBase"

--#663FBC
--#23212B

local RankColors = {
    Self = Color.New(102 / 255, 63 / 255, 188 / 255),
    Other = Color.New(35 / 255, 33 / 255, 43 / 255),
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self.rankItems = {}
    for i, v in ipairs(self.uiElemsBinder.rankItems) do
        self.rankItems[i] = CommonHelper.GetUIElemBinder(v)
    end

    self.fnOnClose = nil
end

function M:OnShow(data, fnOnClose)
    self.fnOnClose = fnOnClose

    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.scoreText.text = data.score
    uiElemsBinder.moreText.text = string.format(i18NStr.act_ov_game_text_outranked, data.beyondRatio)

    for i, v in ipairs(self.rankItems) do
        self:OnUpdateRankItem(i, data.itemList[i])
    end
end

function M:OnUpdateRankItem(index, data)
    self.uiElemsBinder.rankItems[index].gameObject:SetActive(data ~= nil)
    if data == nil then
        return
    end

    local elemsBinder = self.rankItems[index]

    UIHelper.SetCommNameTagShow(elemsBinder.nickName, self.uiResLoaderCmptCache, data.nickname, data.userTag or 0, EnumDefine.NameTagLayoutType.Mid)

    elemsBinder.scoreText.text = data.score

    local color = data.userId == self.playerModel:GetUserID() and RankColors.Self or RankColors.Other
    for i, v in ipairs(elemsBinder.texts) do
        v.color = color
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnClickClose)
end

function M:OnClickClose()
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.fnOnClose then
        self.fnOnClose()
    end
    self.fnOnClose = nil
    CommonHelper.GameFlowLog("activity_ov_game_again_click")
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M