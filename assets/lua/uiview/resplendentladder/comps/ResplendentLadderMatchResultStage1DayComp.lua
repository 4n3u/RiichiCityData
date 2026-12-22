--璀璨天梯往期回顾1v1阶段Dayitem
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
        local redRoleID_1 = tempMatchInfo.sideB[1].roleID

        tempMatchElemsBinder.blueRole.sprite = UIHelper.LoadBigHead(blueRoleID_1,0,0,self.uiResLoaderCmptCache)
        tempMatchElemsBinder.redRole.sprite = UIHelper.LoadBigHead(redRoleID_1,0,0,self.uiResLoaderCmptCache)

        tempMatchElemsBinder.blueWin:SetActive(tempMatchInfo.result == 1)
        tempMatchElemsBinder.redWin:SetActive(tempMatchInfo.result == 2)

        print("aaa_"..self.dayIndex.."_"..tostring(tempMatchInfo.result))
    end
end

function M:OnClickDetail()
    UIHelper.ShowView(UIViewDef.ResplendentLadderMatchResultDetail, 1, self.dayIndex)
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