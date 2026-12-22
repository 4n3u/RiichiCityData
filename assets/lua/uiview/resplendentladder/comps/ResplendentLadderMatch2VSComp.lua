--璀璨天梯对决2v2 item
local M = class()

function M:Init(go, uiResLoaderCmptCache)
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache

    UITools.AddSelfClickHandle(self, self.elemsBinder.pKButton_blue1, self.OnClickBlue1)
    UITools.AddSelfClickHandle(self, self.elemsBinder.pKButton_blue2, self.OnClickBlue2)
    UITools.AddSelfClickHandle(self, self.elemsBinder.pKButton_red1, self.OnClickRed1)
    UITools.AddSelfClickHandle(self, self.elemsBinder.pKButton_red2, self.OnClickRed2)
end

function M:ShowUI(matchData)
    local blueRoleData_1 = matchData.sideA[1]
    local blueRoleData_2 = matchData.sideA[2]
    local redRoleData_1 = matchData.sideB[1]
    local redRoleData_2 = matchData.sideB[2]

    self.blueRoleID_1 = blueRoleData_1.roleID
    self.blueRoleID_2 = blueRoleData_2.roleID
    self.redRoleID_1 = redRoleData_1.roleID
    self.redRoleID_2 = redRoleData_2.roleID

    self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleHalfImg, blueRoleData_1.roleID .. "_0", false, self.elemsBinder.role_blue1)
    self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleHalfImg, blueRoleData_2.roleID .. "_0", false, self.elemsBinder.role_blue2)
    self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleHalfImg, redRoleData_1.roleID .. "_0", false, self.elemsBinder.role_red1)
    self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleHalfImg, redRoleData_2.roleID .. "_0", false, self.elemsBinder.role_red2)

    self.elemsBinder.nameText_blue1.text = i18NStr["role_name_" .. blueRoleData_1.roleID]
    self.elemsBinder.nameText_blue2.text = i18NStr["role_name_" .. blueRoleData_2.roleID]
    self.elemsBinder.nameText_red1.text = i18NStr["role_name_" .. redRoleData_1.roleID]
    self.elemsBinder.nameText_red2.text = i18NStr["role_name_" .. redRoleData_2.roleID]

    self.elemsBinder.icon_support_blue_1:SetActive(blueRoleData_1.supported)
    self.elemsBinder.icon_support_blue_2:SetActive(blueRoleData_2.supported)
    self.elemsBinder.icon_support_red_1:SetActive(redRoleData_1.supported)
    self.elemsBinder.icon_support_red_2:SetActive(redRoleData_2.supported)

    self.elemsBinder.scoreText_blue.text = matchData.valueA
    self.elemsBinder.scoreText_red.text = matchData.valueB

    local total = matchData.valueA + matchData.valueB
    if total == 0 then
        self.elemsBinder.pKline_red.fillAmount = 0.5
    else
        local redRatio = matchData.valueB / total
        self.elemsBinder.pKline_red.fillAmount = redRatio
    end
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

function M:OnClickBlue1(go)
    UIHelper.ShowView(UIViewDef.ResplendentLadderGiveGifts1, self.blueRoleID_1, false)
end

function M:OnClickBlue2(go)
    UIHelper.ShowView(UIViewDef.ResplendentLadderGiveGifts1, self.blueRoleID_2, false)
end

function M:OnClickRed1(go)
    UIHelper.ShowView(UIViewDef.ResplendentLadderGiveGifts1, self.redRoleID_1, true)
end

function M:OnClickRed2(go)
    UIHelper.ShowView(UIViewDef.ResplendentLadderGiveGifts1, self.redRoleID_2, true)
end

return M