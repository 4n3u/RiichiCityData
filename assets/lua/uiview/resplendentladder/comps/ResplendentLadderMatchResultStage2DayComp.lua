--璀璨天梯往期回顾2v2阶段Dayitem
local M = class()

function M:Init(go, uiResLoaderCmptCache, resplendentLadderModel, index)
    self.go = go
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.resplendentLadderModel = resplendentLadderModel
    self.dayIndex = index

    self.matchElemsBinders = {}
    for i=1, #self.elemsBinder.matchItemList do
        local tempElemsBinder = CommonHelper.GetUIElemBinder(self.elemsBinder.matchItemList[i])
        self.matchElemsBinders[i] = tempElemsBinder
    end

    UITools.AddSelfClickHandle(self, self.elemsBinder.detailBtn, self.OnClickDetail)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.elemsBinder)
    for i=1, #self.matchElemsBinders do
       LocalizationUtil.UpdateUILanguage(self.matchElemsBinders[i])
    end
end

function M:SetActive(state)
    self.go:SetActive(state)
end

function M:ShowUI(dazzlingPkResultDayInfo)
    for i=1, #dazzlingPkResultDayInfo.matches do
        local tempMatchInfo = dazzlingPkResultDayInfo.matches[i]
        local tempMatchElemsBinder = self.matchElemsBinders[i]

        local blueRoleID_1 = tempMatchInfo.sideA[1].roleID
        local blueRoleID_2 = tempMatchInfo.sideA[2].roleID
        local redRoleID_1 = tempMatchInfo.sideB[1].roleID
        local redRoleID_2 = tempMatchInfo.sideB[2].roleID

        -- self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleHalfImg, blueRoleID_1 .. "_0", false, tempMatchElemsBinder.blueRole_1)
        -- self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleHalfImg, blueRoleID_2 .. "_0", false, tempMatchElemsBinder.blueRole_2)
        -- self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleHalfImg, redRoleID_1 .. "_0", false, tempMatchElemsBinder.redRole_1)
        -- self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleHalfImg, redRoleID_2 .. "_0", false, tempMatchElemsBinder.redRole_2)

        tempMatchElemsBinder.blueRole_1.sprite = UIHelper.LoadBigHead(blueRoleID_1,0,0,self.uiResLoaderCmptCache)
        tempMatchElemsBinder.blueRole_2.sprite = UIHelper.LoadBigHead(blueRoleID_2,0,0,self.uiResLoaderCmptCache)
        tempMatchElemsBinder.redRole_1.sprite = UIHelper.LoadBigHead(redRoleID_1,0,0,self.uiResLoaderCmptCache)
        tempMatchElemsBinder.redRole_2.sprite = UIHelper.LoadBigHead(redRoleID_2,0,0,self.uiResLoaderCmptCache)

        tempMatchElemsBinder.blueWin_1:SetActive(tempMatchInfo.result == 1)
        tempMatchElemsBinder.blueWin_2:SetActive(tempMatchInfo.result == 1)
        tempMatchElemsBinder.redWin_1:SetActive(tempMatchInfo.result == 2)
        tempMatchElemsBinder.redWin_2:SetActive(tempMatchInfo.result == 2)
    end
end

function M:OnClickDetail()
    --self.dayIndex
    UIHelper.ShowView(UIViewDef.ResplendentLadderMatchResultDetail, 2, self.dayIndex)
end

function M:Close()

end

function M:Destory()
    UITools.RemoveSelfClickHandle(self) 
    self.go = nil
    self.elemsBinder = nil
    self.uiResLoaderCmptCache = nil
    self.matchElemsBinders = nil
end


return M