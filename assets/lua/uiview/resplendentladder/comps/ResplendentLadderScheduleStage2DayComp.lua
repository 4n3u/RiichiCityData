--璀璨天梯赛程2v2阶段Dayitem
local M = class()

function M:Init(go, uiResLoaderCmptCache, resplendentLadderModel)
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.resplendentLadderModel = resplendentLadderModel

    self.matchElemsBinders = {}
    for i=1, #self.elemsBinder.matchItemList do
        local tempElemsBinder = CommonHelper.GetUIElemBinder(self.elemsBinder.matchItemList[i])
        self.matchElemsBinders[i] = tempElemsBinder
    end
    
end

function M:ShowUI(dazzlingPkScheduleDayInfo)
    self.elemsBinder.dayText_doing.gameObject:SetActive(dazzlingPkScheduleDayInfo.status == 1)
    self.elemsBinder.dayText_noStart.gameObject:SetActive(dazzlingPkScheduleDayInfo.status == 0)
    self.elemsBinder.dayText_end.gameObject:SetActive(dazzlingPkScheduleDayInfo.status == 2)

    for i=1, #dazzlingPkScheduleDayInfo.matches do
        local dazzlingPkMatchInfo = dazzlingPkScheduleDayInfo.matches[i]
        local tempMatchElemsBinder = self.matchElemsBinders[i]

        local blueRoleID_1 = dazzlingPkMatchInfo.sideA[1].roleID
        local blueRoleID_2 = dazzlingPkMatchInfo.sideA[2].roleID
        local redRoleID_1 = dazzlingPkMatchInfo.sideB[1].roleID
        local redRoleID_2 = dazzlingPkMatchInfo.sideB[2].roleID

        tempMatchElemsBinder.blueIcon_1.sprite = UIHelper.LoadBigHead(blueRoleID_1,0,0,self.uiResLoaderCmptCache);
        tempMatchElemsBinder.blueIcon_2.sprite = UIHelper.LoadBigHead(blueRoleID_2,0,0,self.uiResLoaderCmptCache);
        tempMatchElemsBinder.redIcon_1.sprite = UIHelper.LoadBigHead(redRoleID_1,0,0,self.uiResLoaderCmptCache);
        tempMatchElemsBinder.redIcon_2.sprite = UIHelper.LoadBigHead(redRoleID_2,0,0,self.uiResLoaderCmptCache);

        
        tempMatchElemsBinder.blue1NameText.text = i18NStr["role_name_" .. blueRoleID_1]
        tempMatchElemsBinder.blue2NameText.text = i18NStr["role_name_" .. blueRoleID_2]
        tempMatchElemsBinder.red1NameText.text = i18NStr["role_name_" .. redRoleID_1]
        tempMatchElemsBinder.red2NameText.text = i18NStr["role_name_" .. redRoleID_2]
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
    self.matchElemsBinders = nil
end


return M