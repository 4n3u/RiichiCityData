--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]
local UIViewBase     = require "Modules/UIView/UIViewBase"
local PlayerInfo     = require "UIView/MahjongStudy/PlayerInfo"
local M              = class(UIViewBase)

local ResultType = {
    Lost = 0,
    Win  = 1,
    Same = 2
}

local contenst_titles = {
    [2] = "center_title_winninghand",
    [3] = "center_title_yaku",
    [6] = "center_title_score",
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.playerLeft           = PlayerInfo.new(uiElemsBinder.playerLeft,self.uiResLoaderCmptCache,1,self) --as win player
    self.playerRight          = PlayerInfo.new(uiElemsBinder.playerRight,self.uiResLoaderCmptCache,2,self)
    self.moduleId             = 1
    self.my_user_id           =  GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.data                 = nil
    self.matchId              = nil
    self.cur_time             = 0
end

function M:OnShow(moduleId,matchID,data)
    self.moduleId = moduleId or 1
    local uiElemsBinder = self.uiElemsBinder
    local title = LocalizationUtil.GetLanSprite(contenst_titles[moduleId],"MahjongStudyContestResult",self.uiResLoaderCmptCache)
    uiElemsBinder.title.sprite = title
    uiElemsBinder.title:SetNativeSize()
    self.data = data
    self.matchId = matchID
    CommonHelper.GameFlowLog("study_academy_pk_result_display")
    UIHelper.HideView(UIViewDef.MahjongStudyQA)
    self:OnMjPracticeBattleResult()
    SoundManager.PlayWithPath("mahjongstudy", "contest_result", SoundType.UI)
    self.cur_time = os.time()
    self.mahjongStudyModel:TryPopReward()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reviewBtn, self.OnClickReview)
    Event.AddSelfListener(self,NetEvt.mjPracticeBattleReview,self.OnMjPracticeBattleReview)
    Event.AddSelfListener(self,InternalEvt.mahjong_pk_preview_done,self.OnMahjongPkPreviewDone)
    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
    self.playerRight:Destroy()
    self.playerLeft:Destroy()
end

function M:OnChipSelect(idx,flag)
    local selected = self.chip_cmp:GetSelects()
end

function M:OnClickOk()
    --清空pk数据
    if os.time() - self.cur_time <= 1 then
        return
    end
    self.mahjongStudyModel:CleanPkData()
    Event.Brocast(InternalEvt.check_dora_jump,false,nil,nil,true,true)
    self:Close()
    
    local bg_name = "bgm_newcaptain"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name)
    end
end

function M:OnClickReview()
    --回顾
    CommonHelper.GameFlowLog("study_academy_pk_result_review")
    self.mahjongStudyModel:mjPracticeBattleReview(self.matchId)
end

function M:OnMjPracticeBattleResult()

    local data = self.data
    if data == nil then
        return
    end
    --关闭界面答题
    UIHelper.HideView(UIViewDef.MahjongStudyQA)
    local win_user_data = nil
    local lost_user_data = nil
    local state_a = ResultType.Win
    local state_b = ResultType.Lost

    local me_data = nil
    local other_data = nil

    for k, v in pairs(data.users or {}) do
        if v.result == 1 then
            --赢了
            win_user_data = v
        else
            lost_user_data = v
        end

        if v.base.userID == self.my_user_id then
            me_data = v
        else
            other_data = v
        end
    end

    --没有赢家，判断就是平局
    if win_user_data == nil then
        win_user_data = me_data
        lost_user_data = other_data
        state_a = ResultType.Same
        state_b = ResultType.Same
        self.playerLeft:PlayTagAnim("MjStudyTag_TieScore")
        self.playerRight:PlayTagAnim("MjStudyTag_TieScore")
    else
        self.playerLeft:PlayTagAnim("MjStudyTag_Win")
        self.playerRight:PlayTagAnim("MjStudyTag_Fail")
    end
    self.playerLeft:SetData(win_user_data,state_a,win_user_data.base.userID == self.my_user_id)
    self.playerRight:SetData(lost_user_data,state_b,lost_user_data.base.userID == self.my_user_id)
end

function M:OnMjPracticeBattleReview(data,req_data)
    UIHelper.ShowView(UIViewDef.MahjongStudyQA,false,false,nil,nil,nil,false,true)
end

function M:OnMahjongPkPreviewDone()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("")
    uiElemsBinder.animator:Play("MahjongStudyContestResultPanel")
    self:OnMjPracticeBattleResult()
    SoundManager.PlayWithPath("mahjongstudy", "contest_result", SoundType.UI)
end

function M:UpdateLanguage()
   local uiElemsBinder = self.uiElemsBinder
   self.playerRight:UpdateLanguage()
   self.playerLeft:UpdateLanguage()
   uiElemsBinder.reviewTxt.text = i18NStr.ai_study_academy_pk_review
   uiElemsBinder.okTxt.text = i18NStr.ai_study_academy_pk_confirm
end

return M
