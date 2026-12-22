local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase);

function M:ctor( ... )

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.resplendentLadderModel = GameModules.ModelMgr:GetModel(EModelType.ResplendentLadderModel)
end

function M:OnShow(coStarData)
    self.coStarData = coStarData
    self:ShowUI(coStarData)
end

function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.addButton, self.OnClickAdd)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.reduceButtom, self.OnClickReduce)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.voteButton, self.OnClickeVote)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnDestroy()

end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickAdd()
    if (self.showNum + 1) > self.ownCoin then
        CommonHelper.ShowTips(i18NStr.DAZZLING_DREAMS_ALLSTAR_CHEERING_TIP4)
    end
    self:ShowSelectNum(self.showNum + 1)
end

function M:OnClickReduce()
    self:ShowSelectNum(self.showNum - 1)
end

function M:OnClickeVote()
    if not self.coStarData then
        return
    end
    if self.showNum > self.ownCoin then
        CommonHelper.ShowTips(i18NStr.DAZZLING_DREAMS_ALLSTAR_CHEERING_TIP4)
        return
    end
    if self.showNum <=0 then
        CommonHelper.ShowTips(i18NStr.DAZZLING_DREAMS_ALLSTAR_CHEERING_TIP4)
        return
    end
    self.resplendentLadderModel:dazzlingCoStarVote(self.coStarData.roleID, self.showNum)
    self:Close()
end

function M:ShowUI(coStarData)
    if not coStarData then
        return
    end
    local uiBinder = self.uiElemsBinder
    uiBinder.roleIcon.sprite = UIHelper.LoadHeadSimple(coStarData.roleID, 0, 0, self.uiResLoaderCmptCache);
    uiBinder.rankText.text = string.format(i18NStr.DAZZLING_DREAMS_ALLSTAR_RANKING, "<size=60><color=#F285FF>"..coStarData.rank.."</color></size>")
    uiBinder.curScoreText.text = string.format(i18NStr.DAZZLING_DREAMS_ALLSTAR_RANKING_PTS, coStarData.value)
    uiBinder.voteRoleText.text = string.format(i18NStr.DAZZLING_DREAMS_ALLSTAR_CHEERING_TIP1, "<color=#F285FF>"..i18NStr["role_name_" .. coStarData.roleID].."</color>")

    local pkInfo = self.resplendentLadderModel:GetPkInfo()
    if not pkInfo then return end

    self.ownCoin = pkInfo.coStarTicket
    self.maxGotCoin = 5
    self.minCoin = 0
    self.maxCoin = math.min(self.ownCoin, self.maxGotCoin)
    self.coStarTicketValue = pkInfo.coStarTicketValue
    uiBinder.coinText.text = self.ownCoin
    self:ShowSelectNum(1)
end

function M:ShowSelectNum(num)
    self.showNum = math.min(num, self.maxCoin)
    self.showNum = math.max(self.showNum, self.minCoin)
    self.uiElemsBinder.selectNumText.text = self.showNum

    self.uiElemsBinder.curNumText.text = self.showNum * self.coStarTicketValue
end

return M