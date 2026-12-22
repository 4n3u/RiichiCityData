--璀璨天梯对决1v1 item
local M = class()

function M:Init(go, uiResLoaderCmptCache)
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache

    UITools.AddSelfClickHandle(self, self.elemsBinder.pKButton_blue, self.OnClickBlue)
    UITools.AddSelfClickHandle(self, self.elemsBinder.pKButton_red, self.OnClickRed)
end

function M:ShowUI(matchData)
    local blueRoleData = matchData.sideA[1]
    local redRoleData = matchData.sideB[1]

    self.blueRoleID = blueRoleData.roleID
    self.redRoleID = redRoleData.roleID

    self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleHalfImg, blueRoleData.roleID .. "_0", false, self.elemsBinder.role_blue)
    self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleHalfImg, redRoleData.roleID .. "_0", false, self.elemsBinder.role_red)

    self.elemsBinder.nameText_blue.text = i18NStr["role_name_" .. blueRoleData.roleID]
    self.elemsBinder.nameText_red.text = i18NStr["role_name_" .. redRoleData.roleID]

    self.elemsBinder.icon_support_blue.gameObject:SetActive(blueRoleData.supported)
    self.elemsBinder.icon_support_red.gameObject:SetActive(redRoleData.supported)

    self.elemsBinder.scoreText_blue.text = matchData.valueA
    self.elemsBinder.scoreText_red.text = matchData.valueB

    local total = matchData.valueA + matchData.valueB
    if total == 0 then
        self.elemsBinder.pKline_red.fillAmount = 0.5
    else
        local redRatio = matchData.valueB / total
        self.elemsBinder.pKline_red.fillAmount = redRatio
    end

    self.elemsBinder.rank1_blue:SetActive(blueRoleData.dailyTop)
    self.elemsBinder.rank1_red:SetActive(redRoleData.dailyTop)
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

function M:OnClickBlue(go)
    UIHelper.ShowView(UIViewDef.ResplendentLadderGiveGifts1, self.blueRoleID, false)
end

function M:OnClickRed(go)
    UIHelper.ShowView(UIViewDef.ResplendentLadderGiveGifts1, self.redRoleID, true)
end

return M