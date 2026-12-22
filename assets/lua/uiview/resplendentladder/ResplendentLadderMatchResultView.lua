--璀璨天梯往期回顾
local UIViewBase = require "Modules/UIView/UIViewBase"
local stage1DayComp = require("UIView/ResplendentLadder/Comps/ResplendentLadderMatchResultStage1DayComp")
local stage2DayComp = require("UIView/ResplendentLadder/Comps/ResplendentLadderMatchResultStage2DayComp")
local M = class(UIViewBase);

function M:ctor( ... )

end

function M:OnInit(viewGo)
    self.resplendentLadderModel = GameModules.ModelMgr:GetModel(EModelType.ResplendentLadderModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self:BindDayItemComp()
end

function M:OnShow()
    self.resplendentLadderModel:dazzlingPkHistory()
end

function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    
    Event.AddSelfListener(self, NetEvt.dazzlingPkHistory, self.OnPkHistoryInfoReply)
    Event.AddSelfListener(self, NetEvt.dazzlingPkInfo, self.OnPkInfoReply)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    for index, value in ipairs(self.stage1DayComps) do
        value:Close()
    end
    for index, value in ipairs(self.stage2DayComps) do
        value:Close()
    end
end

function M:OnDestroy()
    for index, value in ipairs(self.stage1DayComps) do
        value:Destory()
    end
    for index, value in ipairs(self.stage2DayComps) do
        value:Destory()
    end
    self.stage1DayComps = nil
    self.stage2DayComps = nil
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    LocalizationUtil.UpdateUILanguage(self.stage0EleBinder)
    LocalizationUtil.UpdateUILanguage(self.stage1EleBinder)
    LocalizationUtil.UpdateUILanguage(self.stage2EleBinder)
    LocalizationUtil.UpdateUILanguage(self.stage3EleBinder)
    for index, value in ipairs(self.stage1DayComps) do
        value:UpdateLanguage()
    end
    for index, value in ipairs(self.stage2DayComps) do
        value:UpdateLanguage()
    end
end

function M:BindDayItemComp()
    self.stage0EleBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.stage0)
    self.stage1EleBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.stage1)
    self.stage2EleBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.stage2)
    self.stage3EleBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.stage3)

    self.stage1DayComps = {}
    for i=1, #self.stage1EleBinder.dayItemList do
        self.stage1DayComps[i] = stage1DayComp.new()
        self.stage1DayComps[i]:Init(self.stage1EleBinder.dayItemList[i], self.uiResLoaderCmptCache, self.resplendentLadderModel, i)
    end
    self.stage2DayComps = {}
    for i=1, #self.stage2EleBinder.dayItemList do
        self.stage2DayComps[i] = stage2DayComp.new()
        self.stage2DayComps[i]:Init(self.stage2EleBinder.dayItemList[i], self.uiResLoaderCmptCache, self.resplendentLadderModel, i)
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnPkHistoryInfoReply()
    self:ConvertPKHistory()
    self:ShowUI()
end

function M:ConvertPKHistory()
    local pkHistoryInfo = self.resplendentLadderModel:GetPkHistory()
    if not pkHistoryInfo then
        error("ConvertPKHistory : pkHistoryInfo is nil")
        return
    end

    self.stageInfoList_1 = {}
    self.stageInfoList_2 = {}

    --拆分1，2阶段数据
    for index, value in ipairs(pkHistoryInfo.days) do
        if value.stage == 1 then
            table.insert(self.stageInfoList_1, value)
        elseif value.stage == 2 then
            table.insert(self.stageInfoList_2, value)
        end
    end

    self.stageInfoList_3 = pkHistoryInfo.coStarRank
end

function M:OnPkInfoReply()
    self.resplendentLadderModel:dazzlingPkHistory()
end

function M:ShowUI()
    local pkInfo = self.resplendentLadderModel:GetPkInfo()
    if not pkInfo then return end

    local uiBinder = self.uiElemsBinder

    --预告 or 还没出1v1结果
    local isShowEmptyStage = pkInfo.stage == 0 or ( pkInfo.stage == 1 and #self.stageInfoList_1 == 0)
    local isShow1v1Stage = #self.stageInfoList_1 > 0
    local isShow2v2Stage = #self.stageInfoList_2 > 0
    local isShowPersonStage = #self.stageInfoList_3 > 0

    uiBinder.stage0:SetActive(isShowEmptyStage)
    uiBinder.stage1:SetActive(isShow1v1Stage)
    uiBinder.stage2:SetActive(isShow2v2Stage)
    uiBinder.stage3:SetActive(isShowPersonStage)

    if isShowEmptyStage then
        if pkInfo.stage < 1 then
            self.stage0EleBinder.text.text = i18NStr.DAZZLING_DREAMS_SOLO_COUNT_DOWN_TIP4
        else
            self.stage0EleBinder.text.text = i18NStr.DAZZLING_DREAMS_SOLO_COUNT_DOWN_TIP2
        end

    end
    if isShow1v1Stage then
        self:ShowStage1Result()
    end
    if isShow2v2Stage then
        self:ShowStage2Result()
    end
    if isShowPersonStage then
        self:ShowStage3Result()
    end
    
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.content.transform);
end


function M:ShowStage1Result()
    for i=1, #self.stage1DayComps do
        self.stage1DayComps[i]:SetActive(false)
    end
    for i=1, #self.stageInfoList_1 do
        local tempInfo = self.stageInfoList_1[i]
        local dayIndex = tempInfo.stageDay
        local tempDayComp = self.stage1DayComps[dayIndex]
        tempDayComp:SetActive(true)
        tempDayComp:ShowUI(tempInfo)
    end
end

function M:ShowStage2Result()
    for i=1, #self.stage2DayComps do
        self.stage2DayComps[i]:SetActive(false)
    end
    for i=1, #self.stageInfoList_2 do
        local tempInfo = self.stageInfoList_2[i]
        local dayIndex = tempInfo.stageDay
        local tempDayComp = self.stage2DayComps[dayIndex]
        tempDayComp:SetActive(true)
        tempDayComp:ShowUI(tempInfo)
    end
end

function M:ShowStage3Result()
    local roleIconList = self.stage3EleBinder.roleIconList
    local roleNameList = self.stage3EleBinder.roleNameList
    local roleScoreList = self.stage3EleBinder.roleScoreList

    for i=1, #self.stageInfoList_3 do
        local tempInfo = self.stageInfoList_3[i]
        local rankIndex = tempInfo.rank
        local roleID = tempInfo.roleID
        local score = tempInfo.value

        self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleHalfImg, roleID .. "_0", false, roleIconList[rankIndex])

        roleIconList[rankIndex].sprite = UIHelper.LoadBigHead(roleID ,0,0,self.uiResLoaderCmptCache);
        roleNameList[rankIndex].text = i18NStr["role_name_" .. roleID]
        roleScoreList[rankIndex].text = score
    end
end

return M