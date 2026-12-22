--璀璨天梯赛果详情
local UIViewBase = require "Modules/UIView/UIViewBase"
local LoopScrollSlideCmp = require "UIView/Common/LoopScrollSlideCmp"
local M = class(UIViewBase);

function M:ctor( ... )

end

function M:OnInit(viewGo)
    self.resplendentLadderModel = GameModules.ModelMgr:GetModel(EModelType.ResplendentLadderModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    self.stage1ScrollCmp = LoopScrollSlideCmp.new(self.uiElemsBinder.stage1, {
        itemWidth      = 1145,
        autoInterval   = 0,
        moveTime       = 0.6,
        onRefreshItem  = function(binder, index, data)
            self:RefreshStageItem_1(binder, index, data)
        end,
        onIndexChanged = function(index, data)
            self:RefreshTitle_1(index, data)
        end,
    })
    self.stage2ScrollCmp = LoopScrollSlideCmp.new(self.uiElemsBinder.stage2, {
        itemWidth      = 1167,
        autoInterval   = 0,
        moveTime       = 0.6,
        onRefreshItem  = function(binder, index, data)
            self:RefreshStageItem_2(binder, index, data)
        end,
        onIndexChanged = function(index, data)
            self:RefreshTitle_2(index, data)
        end,
    })
end

function M:OnShow(stageIndex, dayIndex)
    self:ShowUI(stageIndex, dayIndex)
end

function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.btn_close, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.arrowRightBtn, self.OnClickRight)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.arrowLeftBtn, self.OnClickLeft)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnDestroy()
    if self.stage1ScrollCmp then
        self.stage1ScrollCmp:Destroy()
        self.stage1ScrollCmp = nil
    end
    if self.stage2ScrollCmp then
        self.stage2ScrollCmp:Destroy()
        self.stage2ScrollCmp = nil
    end
end

function M:UpdateLanguage()

end

function M:OnClickClose()
    self:Close()
end

function M:OnClickRight()
    if self.isShowStage1 then
        self.stage1ScrollCmp:Next()
    elseif self.isShowStage2 then
        self.stage2ScrollCmp:Next()
    end
end

function M:OnClickLeft()
    if self.isShowStage1 then
        self.stage1ScrollCmp:Prev()
    elseif self.isShowStage2 then
        self.stage2ScrollCmp:Prev()
    end
end

function M:ShowUI(stageIndex, dayIndex)
    local isShowStage1 = stageIndex == 1
    local isShowStage2 = stageIndex == 2
    self.isShowStage1 = isShowStage1
    self.isShowStage2 = isShowStage2

    self.uiElemsBinder.stage1:SetActive(isShowStage1)
    self.uiElemsBinder.stage2:SetActive(isShowStage2)

    self.stage1ScrollCmp:SetActive(isShowStage1)
    self.stage2ScrollCmp:SetActive(isShowStage2)

    if not isShowStage1 and not isShowStage2 then
        error("MatchResultDetail : stageIndex not define : "..stageIndex)
        return
    end
    local pkHistoryInfo = self.resplendentLadderModel:GetPkHistory()
    if not pkHistoryInfo then
        error("MatchResultDetail : pkHistoryInfo is nil")
        return
    end

    self.stageInfoList = {}

    --取指定阶段数据
    for index, value in ipairs(pkHistoryInfo.days) do
        if value.stage == stageIndex then
            table.insert(self.stageInfoList, value)
        end
    end

    if isShowStage1 then
        self.uiElemsBinder.tipText.text = string.format(i18NStr.DAZZLING_DREAMS_POPUP_INFO1, "<color=#FD70FF>"..pkHistoryInfo.awards["1"].win.."</color>")
        self.stage1ScrollCmp:UpdateList(self.stageInfoList)
        self.stage1ScrollCmp:SetIndex(dayIndex, false)
    elseif isShowStage2 then
        self.uiElemsBinder.tipText.text = string.format(i18NStr.DAZZLING_DREAMS_POPUP_INFO2, 
            "<color=#FD70FF>"..pkHistoryInfo.awards["2"].win.."</color>", "<color=#FD70FF>"..pkHistoryInfo.awards["2"].lose.."</color>")
        self.stage2ScrollCmp:UpdateList(self.stageInfoList)
        self.stage2ScrollCmp:SetIndex(dayIndex, false)
    end
end

function M:RefreshTitle_1(index, data)
    if data == nil then
        return
    end
    self.uiElemsBinder.titleText.text = i18NStr.DAZZLING_DREAMS_SOLO.." Day"..data.stageDay
end

function M:RefreshStageItem_1(binder, index, data)
    for i=1, #binder.matchItemList do
        local tempGo = binder.matchItemList[i]
        local tempMatchElemBinder = CommonHelper.GetUIElemBinder(tempGo)
        local matchInfo = data.matches[i]
        local blueRoleID = matchInfo.sideA[1].roleID
        local redRoleID = matchInfo.sideB[1].roleID

        tempMatchElemBinder.blueIcon.sprite = UIHelper.LoadBigHead(blueRoleID,0,0,self.uiResLoaderCmptCache)
        tempMatchElemBinder.redIcon.sprite = UIHelper.LoadBigHead(redRoleID,0,0,self.uiResLoaderCmptCache)

        tempMatchElemBinder.blueNameText.text = i18NStr["role_name_" .. blueRoleID]
        tempMatchElemBinder.redNameText.text = i18NStr["role_name_" .. redRoleID]

        tempMatchElemBinder.blueWin.gameObject:SetActive(matchInfo.result == 1)
        tempMatchElemBinder.redWin.gameObject:SetActive(matchInfo.result == 2)

        tempMatchElemBinder.blueScoreText.text = matchInfo.valueA
        tempMatchElemBinder.redScoreText.text = matchInfo.valueB

        local totalScore = matchInfo.valueA + matchInfo.valueB
        if totalScore == 0 then
            tempMatchElemBinder.pkLineRed.fillAmount = 0.5
        else
            local redRatio = matchInfo.valueB / totalScore
            tempMatchElemBinder.pkLineRed.fillAmount = redRatio
        end

        LocalizationUtil.UpdateUILanguage(tempMatchElemBinder)
    end
end

function M:RefreshTitle_2(index, data)
    if data == nil then
        return
    end
    self.uiElemsBinder.titleText.text = i18NStr.DAZZLING_DREAMS_DUO.." Day"..data.stageDay
end

function M:RefreshStageItem_2(binder, index, data)
    for i=1, #binder.matchItemList do
        local tempGo = binder.matchItemList[i]
        local tempMatchElemBinder = CommonHelper.GetUIElemBinder(tempGo)
        local matchInfo = data.matches[i]
        local blueRoleID_1 = matchInfo.sideA[1].roleID
        local blueRoleID_2 = matchInfo.sideA[2].roleID
        local redRoleID_1 = matchInfo.sideB[1].roleID
        local redRoleID_2 = matchInfo.sideB[2].roleID

        tempMatchElemBinder.blueIcon_1.sprite = UIHelper.LoadBigHead(blueRoleID_1,0,0,self.uiResLoaderCmptCache)
        tempMatchElemBinder.blueIcon_2.sprite = UIHelper.LoadBigHead(blueRoleID_2,0,0,self.uiResLoaderCmptCache)
        tempMatchElemBinder.redIcon_1.sprite = UIHelper.LoadBigHead(redRoleID_1,0,0,self.uiResLoaderCmptCache)
        tempMatchElemBinder.redIcon_2.sprite = UIHelper.LoadBigHead(redRoleID_2,0,0,self.uiResLoaderCmptCache)

        tempMatchElemBinder.blueNameText1.text = i18NStr["role_name_" .. blueRoleID_1]
        tempMatchElemBinder.blueNameText2.text = i18NStr["role_name_" .. blueRoleID_2]
        tempMatchElemBinder.redNameText1.text = i18NStr["role_name_" .. redRoleID_1]
        tempMatchElemBinder.redNameText2.text = i18NStr["role_name_" .. redRoleID_2]

        tempMatchElemBinder.blueWin.gameObject:SetActive(matchInfo.result == 1)
        tempMatchElemBinder.redWin.gameObject:SetActive(matchInfo.result == 2)

        tempMatchElemBinder.blueScoreText.text = matchInfo.valueA
        tempMatchElemBinder.redScoreText.text = matchInfo.valueB

        local totalScore = matchInfo.valueA + matchInfo.valueB
        if totalScore == 0 then
            tempMatchElemBinder.pkLineRed.fillAmount = 0.5
        else
            local redRatio = matchInfo.valueB / totalScore
            tempMatchElemBinder.pkLineRed.fillAmount = redRatio
        end

        LocalizationUtil.UpdateUILanguage(tempMatchElemBinder)
    end
end

return M