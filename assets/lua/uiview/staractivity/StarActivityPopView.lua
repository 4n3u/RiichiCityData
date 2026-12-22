--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/10/9 15:04:38
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
end

function M:OnShow(state)
    for i,imgGo in pairs(self.uiElemsBinder.popList) do
        imgGo:SetActive(false)
    end
    if not state then
        self:Close()
        return
    end
    if state ~= EnumDefine.FLHSPopType.NotMatchGet then
        self.uiElemsBinder.vFXnode:SetActive(true)
        SoundManager.Play(EnumDefine.SoundName.JinJiChengGong, SoundType.UIBg)
    end
    self.uiElemsBinder.popList[state]:SetActive(true)
    if state == EnumDefine.FLHSPopType.MatchRaceXX then
        local data = self.starActivityModel:GetTeamMatchPlayerData()
        self.uiElemsBinder.finalRankNumImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMainMeeting", "center_zuizhongpaiming_"..data.rank)
    end
    self.starActivityModel:ClearTeamMatchPlayerData()
    self.curState = state
    ---刷新一下主界面
    local matchPageData = self.starActivityModel:GetTeamMatchPage()
    if matchPageData  then
        self.starActivityModel:teamMatchPage(matchPageData.stage,matchPageData.month)
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
end

function M:OnClickClose()
    if self.curState == 1then
        local matchPageData = self.starActivityModel:GetTeamMatchPage()
        csharp.CryptoPrefs.SetInt("isPopHaveEligibility"..matchPageData.month, 1)
    end
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
