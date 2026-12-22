local UIViewBase = require "Modules/UIView/UIViewBase"
local PlayerHead = require "UIView/Common/PlayerHead"
local TransformerSkillRenderer = require "UIView/TransformerCard/TransformerSkillRenderer"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self.pages = {
        self.uiElemsBinder.mailPage,
        self.uiElemsBinder.countPage,
        self.uiElemsBinder.scorePage,
    }

    self.mailPageBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.mailPage)
    self.countPageBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.countPage)
    self.scorePageBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.scorePage)

    self.mailPageBinder.playerHead = PlayerHead.new(self.mailPageBinder.playerHead, self.uiResLoaderCmptCache)
    self.countPageBinder.playerHead = PlayerHead.new(self.countPageBinder.playerHead, self.uiResLoaderCmptCache)
    self.scorePageBinder.playerHead = PlayerHead.new(self.scorePageBinder.playerHead, self.uiResLoaderCmptCache)

    self.countPageSkillItemBinders = {}
    self:InitSkillGroup(self.countPageSkillItemBinders, self.countPageBinder.skillItemList)

    self.scorePageSkillItemBinders = {}
    self:InitSkillGroup(self.scorePageSkillItemBinders, self.scorePageBinder.skillItemList)

    self.curIndex = 0
end

function M:InitSkillGroup(binders, goList)
    for i, go in ipairs(goList) do
        local elemBinder = CommonHelper.GetUIElemBinder(go)
        elemBinder.skillItem = TransformerSkillRenderer.new(elemBinder.skillItem, self.uiResLoaderCmptCache)
        table.insert(binders, elemBinder)
    end
end

function M:OnShow(data)
    self.data = data
    self.userBaseData = self.playerModel:GetHomeUserBaseData(4)

    local uiElemsBinder = self.uiElemsBinder
    UIHelper.LoadRoleImg(data.roleInfo.roleId, 0, nil, self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
    local roleInfo = self.playerModel:GetRoleInfoById(data.roleInfo.roleId)
    uiElemsBinder.nameText.text = self.playerModel:GetRoleRealName(roleInfo)

    self:UpdateMailPage()
    self:UpdateCountPage()
    self:UpdateScorePage()

    self:NextPage()
end

function M:UpdateMailPage()
    self:UpdatePlayerInfo(self.mailPageBinder)

    local mail = self.transformerCardModel:GetLanguage("t_result_page1_text")

    local roleInfo = self.playerModel:GetRoleInfoById(self.data.roleInfo.roleId)
    local roleName = self.playerModel:GetRoleRealName(roleInfo)

    local d,h,m,s = DateUtil.TimeTransToDate(self.data.onlineTime)
    h = h + d * 24 -- 避免有天数出现
    local onlineTime = string.format(i18NStr.SHOP_RF_TIME_DES,h,m,s)

    local endTime = DateUtil.FormatServerTime2(self.data.endTime)

    local levelName = self.transformerCardModel:GetLevelName(self.data.layer, self.data.endNodeId, self.data.mode)

    self.mailPageBinder.mailBodyText.text = string.format(mail, roleName, self.data.difficulty, onlineTime, endTime, levelName)
end

function M:UpdateCountPage()
    local countPageBinder = self.countPageBinder
    local data = self.data

    self:UpdatePlayerInfo(countPageBinder)
    self:UpdateSkillInfo(self.countPageSkillItemBinders)

    local eventTimes = data.eventTimes

    countPageBinder.normalCntText.text = eventTimes[tostring(EnumDefine.TransformerMapNodeType.NormalGame)] or 0
    countPageBinder.eliteCntText.text = eventTimes[tostring(EnumDefine.TransformerMapNodeType.EliteGame)] or 0
    countPageBinder.bossCntText.text = eventTimes[tostring(EnumDefine.TransformerMapNodeType.BossGame)] or 0

    countPageBinder.buffCntText.text = eventTimes[tostring(EnumDefine.TransformerMapNodeType.Buff)] or 0
    countPageBinder.effectCntText.text = eventTimes[tostring(EnumDefine.TransformerMapNodeType.Effect)] or 0
    countPageBinder.skillCntText.text = eventTimes[tostring(EnumDefine.TransformerMapNodeType.Rest)] or 0

    countPageBinder.baseScoreText.text = data.syncBasePoint
    countPageBinder.skillRatioText.text = data.skillRatio .. "%"
    countPageBinder.difficultyRatioText.text = data.difficultyRatio .. "%"
    countPageBinder.totalScoreText.text = data.syncPoint
end

function M:UpdateScorePage()
    local scorePageBinder = self.scorePageBinder
    local data = self.data

    self:UpdatePlayerInfo(self.scorePageBinder)
    self:UpdateSkillInfo(self.scorePageSkillItemBinders)

    local levelIsNew = data.layer == data.historyMaxLayer and data.endNodeId == data.historyMaxLayerNode
    scorePageBinder.levelText.text = self.transformerCardModel:GetLevelName(data.layer, data.endNodeId, data.mode)
    scorePageBinder.levelNewTips:SetActive(levelIsNew)
    scorePageBinder.maxLevelText.text = levelIsNew and "" or self.transformerCardModel:GetLevelName(data.historyMaxLayer, data.historyMaxLayerNode, data.mode)

    local roundScoreIsNew = data.maxRoomPoint == data.historyMaxRoomPoint
    scorePageBinder.roundScoreText.text = data.maxRoomPoint
    scorePageBinder.roundScoreNewTips:SetActive(roundScoreIsNew)
    scorePageBinder.maxRoundScoreText.text = roundScoreIsNew and "" or data.historyMaxRoomPoint

    local totalScoreIsNew = data.totalPoint == data.historyMaxPoint
    scorePageBinder.totalScoreText.text = data.totalPoint
    scorePageBinder.totalScoreNewTips:SetActive(totalScoreIsNew)
    scorePageBinder.maxTotalScoreText.text = totalScoreIsNew and "" or data.historyMaxPoint

    scorePageBinder.outCardTimeText.text = data.outCardTimes
    scorePageBinder.huTimeText.text = data.huTimes

    local huInfos = {}
    for type, cnt in pairs(data.huList) do
        table.insert(huInfos, {
            type = type,
            cnt = cnt,
        })
    end

    table.sort(huInfos, function(a, b)
        return a.cnt > b.cnt
    end)

    local maxHudInfo = huInfos[1]
    if maxHudInfo then
        local yiName = self.transformerCardModel:GetLanguage("t_winning_hand_" .. maxHudInfo.type)
        local times = string.format(self.transformerCardModel:GetLanguage("t_result_page3_times"), maxHudInfo.cnt)
        scorePageBinder.maxHudText.text = yiName .. times
    else
        scorePageBinder.maxHudText.text = ""
    end
end

function M:UpdateSkillInfo(binders)
    for i, binder in ipairs(binders) do
        local skillInfo = self.data.skillList[i]
        binder.skillItem:UpdateData(skillInfo, self.data.roleInfo)
        local hasSkill = skillInfo ~= nil
        binder.level:SetActive(hasSkill)
        if hasSkill then
            binder.levelText.text = string.format("Lv.%s", skillInfo.level)
        end
    end
end

function M:UpdatePlayerInfo(binder)
    local userBaseData = self.userBaseData

    binder.playerHead:SetDataByUserBaseData(userBaseData)
    binder.playerNameText.text = userBaseData.nickname
    CommonHelper.LoadTitle(binder.titleImg, userBaseData.titleID, self.uiResLoaderCmptCache)
end

function M:NextPage()
    self.curIndex = self.curIndex + 1

    for i, v in ipairs(self.pages) do
        v:SetActive(i == self.curIndex)
    end

    local uiElemsBinder = self.uiElemsBinder

    local isLast = self.curIndex == #self.pages
    uiElemsBinder.newGameButton:SetActive(isLast)
    uiElemsBinder.closeButton:SetActive(isLast)
    uiElemsBinder.continueButton:SetActive(not isLast)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.cameraButton, self.OnCameraButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.newGameButton, self.OnNewGameButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.continueButton, self.OnContinueButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnCloseButtonClick)

    Event.AddSelfListener(self, InternalEvt.transformer_init_game_data, self.OnTransformerInitGameData)
end

function M:OnCameraButtonClick()
    CommonHelper.CaptureScreenshot()
end

function M:OnNewGameButtonClick()
    self.transformerCardModel:InitGameData()
end

function M:OnContinueButtonClick()
    self:NextPage()
end

function M:OnCloseButtonClick()
    self.transformerCardModel:BackToHome()
end

function M:OnTransformerInitGameData()
    if self.transformerCardModel:IsOnGame() then
        UIHelper.ShowView(UIViewDef.TransformerCardMain)
    else
        UIHelper.ShowView(UIViewDef.TransformerCardRoleSelect)
    end
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
