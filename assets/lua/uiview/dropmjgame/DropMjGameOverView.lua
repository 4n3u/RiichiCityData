local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local Self_Color = Color.New(0.3019608,0.4156863,1,1)
local Other_Color = Color.New(0.4313726,0.4156863,0.5372549,1)

function M:OnInit(viewGo)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow(data, isEndless, fnOnBackClick, fnOnRestartClick)
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.animRoot:Update(0)

    uiElemsBinder.scroeText.text = data.score

    for i, itemGo in ipairs(uiElemsBinder.rankItemList) do
        local info = data.rankList[i]
        itemGo:SetActive(info ~= nil)
        if info then
            local color = info.userId == self.playerModel:GetUserID() and Self_Color or Other_Color

            local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
            elemsBinder.nameText.text = info.nickname
            elemsBinder.scoreText.text = info.score
            elemsBinder.roundText.text = info.gameTimes

            elemsBinder.nameText.color = color
            elemsBinder.scoreText.color = color
            elemsBinder.roundText.color = color

            elemsBinder.roundRoot:SetActive(isEndless)
        end
    end

    self.fnOnBackClick = fnOnBackClick
    self.fnOnRestartClick = fnOnRestartClick
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfButtonClick(self, uiElemsBinder.backButton, self.OnBackBtnClick)
    UITools.AddSelfButtonClick(self, uiElemsBinder.againButton, self.OnResetBtnClick)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnBackBtnClick()
    if self.fnOnBackClick then
        self.fnOnBackClick()
        self.fnOnBackClick = nil
    end
    self:Close()
end

function M:OnResetBtnClick()
    if self.fnOnRestartClick then
        self.fnOnRestartClick()
        self.fnOnRestartClick = nil
    end
    self:Close()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M