--璀璨天梯对决个人战 item
local M = class()

function M:Init(go, uiResLoaderCmptCache, resplendentLadderModel)
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.resplendentLadderModel = resplendentLadderModel

    UITools.AddSelfClickHandle(self, self.elemsBinder.pKButton_purple, self.OnClickBtn)
end

function M:ShowUI(coStarData, totalScore)
    self.coStarData = coStarData
    self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleHalfImg, coStarData.roleID .. "_0", false, self.elemsBinder.role)
    self.elemsBinder.nameText.text = i18NStr["role_name_" .. coStarData.roleID]
    self.elemsBinder.scoreText.text = coStarData.value
    self.elemsBinder.rank_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ResplendentLadderMatch", "center_stage3_rank"..coStarData.rank)
    self.elemsBinder.rank_img:SetNativeSize()
    self.elemsBinder.icon_support:SetActive(coStarData.supported)

    local pkInfo = self.resplendentLadderModel:GetPkInfo()
    if not pkInfo then return end
    self.isCanVote = (pkInfo.coStarTicket > 0 and pkInfo.coStarRoleID == 0) or (pkInfo.coStarRoleID == 0 or pkInfo.coStarRoleID == coStarData.roleID)
    self.elemsBinder.pKButton_purple:SetActive(self.isCanVote)
end

function M:Close()

end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.elemsBinder)
end

function M:Destory()
    UITools.RemoveSelfClickHandle(self) 
    self.elemsBinder = nil
    self.uiResLoaderCmptCache = nil
end

function M:OnClickBtn(go)
    if not self.isCanVote then
        return
    end
    UIHelper.ShowView(UIViewDef.ResplendentLadderPersonVote, self.coStarData)
end

return M