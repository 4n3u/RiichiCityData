--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local rank_to_icon = {
    "mingci_1",
    "mingci_2",
    "mingci_3",
    "mingci_4"
}

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class AILogCheckViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field helpBtn UnityEngine.GameObject
---@field analyzeBtn UnityEngine.GameObject
---@field checkBtn UnityEngine.GameObject
---@field btnText2 UnityEngine.UI.Text
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type AILogCheckViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type table<number,boolean>
    self.aiPaiPuUsers = nil
    ---@type AILogModel
    self.AILogModel = GameModules.ModelMgr:GetModel(EModelType.AILogModel)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.itemBidners = {}
    for i,v in pairs(self.uiElemsBinder.playerList) do
        self.itemBidners[i] = CommonHelper.GetUIElemBinder(v)
    end
end

function M:OnShow(roomID,isPaipu)
    self.isPaipu = isPaipu --如果是牌谱内打开的，打开AI分析还要先关掉牌谱
    self.roomID = roomID
    self.AILogModel:aiPaiPuInfo(roomID)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn, self.OnClickHelpBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.analyzeBtn, self.OnClickAnalyzeBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.checkBtn, self.OnClickCheckBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.allBtn, self.OnClickAll)
    for i,binder in pairs(self.itemBidners) do
        UITools.AddSelfClickHandle(self, binder.itemClick, self.OnClickItemClick,i)
    end

    Event.AddSelfListener(self, NetEvt.aiPaiPuInfo, self.OnAIPaiPuInfo)
    Event.AddSelfListener(self, NetEvt.aiPaiPuAnalysis, self.OnAIPaiPuAnalysis)
    Event.AddSelfListener(self, NetEvt.aiPaiPuAnalysisOverview, self.OnAIPaiPuAnalysisOverview)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefershView)
    Event.AddSelfListener(self, NetEvt.cmd_ai_paipu_analysis_result, self.OnCmdAiPaipuAnalysisResult)
end


--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnAIPaiPuAnalysis(data,req_data)
    if data and data.needWait then
        --打开loading页面，10秒后关闭并且申请数据
        UIHelper.ShowView(UIViewDef.AILogAnalyze,self.roomID,self.selectUserId,req_data.isAll)
        self:Close()
    else
        self.AILogModel:aiPaiPuAnalysisOverview(self.roomID,self.selectUserId)
    end
end

function M:OnAIPaiPuAnalysisOverview()

    UIHelper.ShowView(UIViewDef.AILogSheet,self.selectUserId)
    self:Close()
end

function M:OnCmdAiPaipuAnalysisResult()

    self.AILogModel:aiPaiPuInfo(self.roomID)
end

function M:OnAIPaiPuInfo()
    self.aiPaiPuUsers = self.AILogModel:GetCurAIPaiPuUsers()
    local aiPaiPuPlayers = self.AILogModel:GetCurAIPaiPuPlayers()
    local paipuId = self:GetPaiPuID()
    self.uiElemsBinder.paipuText.text = paipuId
    self.selectUserId = nil

    local cacheKey = csharp.PlayerPrefs.GetInt(PrefsKey.ailog_paipu_check_ .. self.roomID, 0)
    if cacheKey ~= 0 then
        self.selectUserId = cacheKey
    else
        ---@type PlayerModel
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local myUiserId = playerModel:GetUserID()
        for i,v in pairs(aiPaiPuPlayers) do
            if v.userID == myUiserId then
                self.selectUserId = v.userID
                break
            end
        end
        if not self.selectUserId then
            self.selectUserId = aiPaiPuPlayers[1].userID
        end
    end
    self:RefershView()
end

function M:RefershView()
    self:OnUpdateAIAnalyItems()
    local isAnalyzed = self.aiPaiPuUsers[self.selectUserId]
    self.uiElemsBinder.analyzeBtn:SetActive(not isAnalyzed)
    self.uiElemsBinder.checkBtn:SetActive(isAnalyzed)
    local aiLogCoinNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AiLogCoin)
    --local hertLimit = self.AILogModel:GetStudyHeartLimit()
    self.uiElemsBinder.btnText2.text = aiLogCoinNum --.. "/" .. hertLimit
end

function M:OnUpdateAIAnalyItems()
    local uiElemsBinder  = self.uiElemsBinder
    self.playerDataMap = {}
    local aiPaiPuPlayers = self.AILogModel:GetCurAIPaiPuPlayers()


    local ald_count = 0
    self.itemBidners[4].go:SetActive(false)
    for _, player_data in ipairs(aiPaiPuPlayers or {}) do
        self.playerDataMap[_] = player_data
        local binder = self.itemBidners[_]
        binder.go:SetActive(true)
        local isSelect = self.selectUserId == player_data.userID
        binder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AILogCheck", rank_to_icon[_])
        UIHelper.LoadRankedIcon(binder.commRankIconStar,player_data.stageLevel, 4,self.uiResLoaderCmptCache)
        binder.rankIcon:SetNativeSize()
        binder.frameIcon:SetNativeSize()
        local normal_color = isSelect and "<color=#ffffff>%s</color>" or "<color=#385E89>%s</color>"

        local name_str = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Log,player_data)
        local title_str = csharp.Util.GetLimitText(binder.name, name_str, 150, "...")
        binder.pointText.text = string.format(normal_color,player_data.endPoints)
        binder.selectBg:SetActive(isSelect)
        binder.selectIcon:SetActive(isSelect)
        -- binder.iconAI:SetActive(self.aiPaiPuUsers[player_data.userID])

        if self.aiPaiPuUsers[player_data.userID] then
            ald_count = ald_count + 1
        end

        local playerName = string.format(normal_color,title_str)
        binder.name.text = playerName
  
        UIHelper.SetCommNameTagShow(binder.commNameShow,self.uiResLoaderCmptCache,playerName,player_data.userTag,EnumDefine.NameTagLayoutType.Left)

        if player_data.aiAnalysisStar and player_data.aiAnalysisStar > -1 then
            binder.recNode:SetActive(true)
            binder.recVal.text = player_data.aiAnalysisStar / 2
        else
            binder.recNode:SetActive(false)
        end

    end
    
    uiElemsBinder.allCost.text = string.format("-%s",#aiPaiPuPlayers - ald_count) 
    uiElemsBinder.allBtn:SetActive(#aiPaiPuPlayers - ald_count > 1)
end

function M:OnClickItemClick(go,index)
    local binder = self.itemBidners[index]
    local playerData = self.playerDataMap[index]
    if self.selectUserId ~= playerData.userID then
        self.selectUserId = playerData.userID
        self:RefershView()
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:GetPaiPuID()
    local paipuId = self.AILogModel:GetCurAIPaiPuId()
    if paipuId == nil or paipuId == "" then
        return ""
    end
    return paipuId
end

function M:OnClickHelpBtn()
    local conentDatas = {
        [1] = {titleStr = "ai_study_rule_title2",contentStr = "ai_study_rule_text2"},
        [2] = {titleStr = "ai_study_rule_title3",contentStr = "ai_study_rule_text3"},
        [3] = {titleStr = "ai_study_rule_title1",contentStr = "ai_study_rule_text1"},
        [4] = {titleStr = "ai_study_rule_title6",contentStr = "ai_study_rule_text6"},
        [5] = {titleStr = "ai_study_rule_title4",contentStr = "ai_study_rule_text4"},
        [6] = {titleStr = "ai_study_rule_title5",contentStr = "ai_study_rule_text5"},
    }
    UIHelper.ShowView(UIViewDef.CommSingleRule,conentDatas,"ai_study_popup_title")
end

function M:OnClickAnalyzeBtn()
    self.AILogModel:SetWatchUserId(self.selectUserId)
    local aiLogCoinNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AiLogCoin)
    if aiLogCoinNum > 0 then
        self.AILogModel:aiPaiPuAnalysis(self.roomID,self.selectUserId,false)
    else
        UIHelper.ShowView(UIViewDef.AILogPop)
    end
end

function M:OnClickCheckBtn()
    self.AILogModel:SetWatchUserId(self.selectUserId)
    self.AILogModel:aiPaiPuAnalysis(self.roomID,self.selectUserId)
    --self.AILogModel:aiPaiPuAnalysisOverview(self.roomID,self.selectUserId)
end

function M:OnClickAll()
    --分析所有人
    self.AILogModel:aiPaiPuAnalysis(self.roomID,self.selectUserId,true)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.allTxt.text = i18NStr.ai_study_review_btn_all
    uiElemsBinder.analyzeBtnText.text = i18NStr.ai_study_review_btn_sellected

end

return M
