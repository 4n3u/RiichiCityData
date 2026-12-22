
local M = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.lobbyModel           = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.creditSystemModel    = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
    self.switchBinder         = nil
    self.cur_show_idx         = 1
    self.data                 = nil
    self.cur_time             = os.time()
    self.is_show_bubble       = false
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.switchBinder = CommonHelper.GetUIElemBinder(elemsBinder.switchBtn)
    if GameParam.IsOpenTaiWanMatch then
        elemsBinder.switchBtn:SetActive(true)
        self.lobbyModel:readTwStageClassifies(true)
    else
        elemsBinder.switchBtn:SetActive(false)
    end

    self:RefreshRankInfo()
end

function M:RefreshRankInfo()
    local elemsBinder = self.elemsBinder
    local home_data = self.playerModel:GetHomeUserBaseData(4,true)
    if home_data then
        elemsBinder.rankExp.text = string.format("%s/<size=28>%s</size>",home_data.stagePt,home_data.stageNextPt)
        elemsBinder.rankName.text = i18NStr["STAGE_NAME_"..home_data.stageLevel]
        elemsBinder.expProgress.fillAmount = home_data.stagePt / home_data.stageNextPt
        UIHelper.LoadRankedBigIcon(elemsBinder.taiWanRankedIcon,home_data.stageLevel,self.uiResLoaderCmptCache)
    end
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, elemsBinder.matchBtn, self.OnClickMatch)
    UITools.AddSelfClickHandle(self, elemsBinder.switchBtn, self.OnClickSwitch)
    Event.AddSelfListener(self, NetEvt.readTwStageClassifies, self.OnReadTwStageClassifies)
    Event.AddSelfListener(self, NetEvt.startTwStage, self.OnStartTwStage)
    Event.AddSelfListener(self, NetEvt.cancelTwStage, self.OnCancelTwStage)
    Event.AddSelfListener(self, NetEvt.homeUserData, self.OnHomeUserData)
    Event.AddSelfListener(self, NetEvt.cmd_stagematch_run, self.OnUpdateOnLineTw)
    Event.AddSelfListener(self, NetEvt.cmd_stagematch_cancel, self.OnUpdateOnLineTw)
end


function M:OnUpdateOnLineTw(data,is_tw)
    if not is_tw then
        return
    end
    local elemsBinder = self.elemsBinder
    local classiflesData = self.lobbyModel:GetStageTwClassifies()
    if classiflesData == nil then
        return
    end
    local one_data = classiflesData[1]
    if one_data == nil then
        return
    end
    local stage_info = GameModules.ModelMgr:GetModel(EModelType.Broadcast):GetStageMatchInfo(one_data.id)
    if stage_info == nil then
        return        
    end
    one_data.onlinePlayers = stage_info.onlinePlayers
    elemsBinder.onLineCount.text = stage_info.onlinePlayers
end

function M:OnReadTwStageClassifies(data,req_data)
    local elemsBinder = self.elemsBinder
    local classiflesData = self.lobbyModel:GetStageTwClassifies()
    if classiflesData == nil then
        return
    end
    local one_data = classiflesData[1]
    if one_data == nil then
        return
    end
    elemsBinder.onLineCount.text = one_data.onlinePlayers
end

function M:OnStartTwStage(data,req_data)
    local elemsBinder = self.elemsBinder
    elemsBinder.matchTxt.text = i18NStr.TAI_MAHJONG_RANK_MATCH_2
    local classiflesData = self.lobbyModel:GetStageTwClassifies()
    if classiflesData == nil then
        return
    end
    local one_data = classiflesData[1]
    if one_data == nil then
        return
    end
 
end

function M:OnCancelTwStage(data,req_data,is_delay)
    local elemsBinder = self.elemsBinder
    elemsBinder.matchTxt.text = i18NStr.TAI_MAHJONG_RANK_MATCH_1
    
    if is_delay then
        return
    end

  
    local classiflesData = self.lobbyModel:GetStageTwClassifies()
    if classiflesData == nil then
        return
    end
    local one_data = classiflesData[1]
    if one_data == nil then
        return
    end
    one_data.onlinePlayers = math.max(0,one_data.onlinePlayers - 1)
    elemsBinder.onLineCount.text = one_data.onlinePlayers
end

function M:OnHomeUserData()
    self:RefreshRankInfo()
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:OnClickTip()

    UIHelper.ShowView(UIViewDef.MatchingTips,nil,4,true)
end


function M:TryShowBubbleTip()

    if GameParam.IsOpenTaiWanMatch then
        local elemsBinder = self.elemsBinder
        local state = csharp.PlayerPrefs.GetInt(PrefsKey.tw_rank_bubble_tip,1) 
        if state == 1 and self.cur_show_idx == 1 then
            elemsBinder.twTipNode:SetActive(true)
            self.is_show_bubble = true
            csharp.PlayerPrefs.SetInt(PrefsKey.tw_rank_bubble_tip,2)
        end 
    end
   
end

function M:OnClickMatch()

    if os.time() - self.cur_time < 1 then
        return
    end
    
    local classiflesData = self.lobbyModel:GetStageTwClassifies()
    if classiflesData == nil then
        return
    end
    local one_data = classiflesData[1]
    if one_data == nil then
        return
    end
    local cur_coin = self.bagpackModel:GetCoinNum()
    if cur_coin < one_data.lowCoins then
        local tip =  string.format(i18NStr.TAI_MAHJONG_MATCH_TIPS_1,one_data.lowCoins)
        CommonHelper.ShowConfirm(tip,function()
            --跳转到猫头鹰币兑换
            UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin) 
        end)
        return
    end

    local matching_status = self.lobbyModel:GetTwMatchingStatusById(one_data.id)
    if matching_status and matching_status.is_matching then
        self.lobbyModel:cancelTwStage(one_data.id)
        CommonHelper.GameFlowLog("tai_mahjong_rank_match_cancel")
        return
    end

    if not self.creditSystemModel:CanMatch() then
        UIHelper.ShowView(UIViewDef.CreditSystemHangUpBig, one_data.id,nil,true)
        return
    end

    if self.creditSystemModel:GetUserHonorWarningData(EnumDefine.MatchBanType.CreditSystemWarning) then
        UIHelper.ShowView(UIViewDef.CreditSystemPop)
        return
    end

    self.lobbyModel:startTwStage(one_data.id)
    CommonHelper.GameFlowLog("tai_mahjong_rank_match_match")
end

function M:OnClickSwitch(go)
    local switchBinder = self.switchBinder
    local elemsBinder = self.elemsBinder
    local topShowBinder = self.parent.topShowBinder
    self.cur_show_idx = self.cur_show_idx == 1 and 2 or 1 
    if self.cur_show_idx == 2 then
        --台麻
        switchBinder.state1:SetActive(false)
        switchBinder.state2:SetActive(true)
        switchBinder.switchTxt.text = i18NStr.TAI_MAHJONG_RANK_MODEL_SWITCH_1
        elemsBinder.center:SetActive(false)
        elemsBinder.go:SetActive(true)
        topShowBinder.rBg:SetActive(false)
        topShowBinder.stageBg:SetActive(false)
    else
        --日麻
        switchBinder.state1:SetActive(true)
        switchBinder.state2:SetActive(false)
        switchBinder.switchTxt.text = i18NStr.TAI_MAHJONG_RANK_MODEL_SWITCH_2
        elemsBinder.center:SetActive(true)
        elemsBinder.go:SetActive(false)
        topShowBinder.rBg:SetActive(true)
        topShowBinder.stageBg:SetActive(true)
    end
    --刷新显示
    self.parent:OnHomeUserData()
    self.parent:TryPlayGuide(self.cur_show_idx == 2)
    if go then
        if self.is_show_bubble then
            elemsBinder.twTipNode:SetActive(false)
        end
        self:TryShowBubbleTip()
        CommonHelper.GameFlowLog("tai_mahjong_rank_match_change")
    end
end

function M:NormalSelect()
     --日麻
     local elemsBinder = self.elemsBinder
     local switchBinder = self.switchBinder
     local topShowBinder = self.parent.topShowBinder
     switchBinder.state1:SetActive(true)
     switchBinder.state2:SetActive(false)
     switchBinder.switchTxt.text = i18NStr.TAI_MAHJONG_RANK_MODEL_SWITCH_2
     elemsBinder.center:SetActive(true)
     elemsBinder.go:SetActive(false)
     topShowBinder.rBg:SetActive(true)
     topShowBinder.stageBg:SetActive(true)
end


function M:IsSelectTw()
    return self.cur_show_idx == 2
end

function M:Destroy()
    if self.is_show_bubble then
        csharp.PlayerPrefs.SetInt(PrefsKey.tw_rank_bubble_tip,2)
    end
    Event.RemoveSelfListener(self)
end


function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    local switchBinder = self.switchBinder
    elemsBinder.twTip.text = i18NStr.TAI_MAHJONG_RANK_TIPS
    local classiflesData = self.lobbyModel:GetStageTwClassifies()
    if classiflesData == nil then
        elemsBinder.matchTxt.text = i18NStr.TAI_MAHJONG_RANK_MATCH_1
        return
    end
    local one_data = classiflesData[1]
    if one_data == nil then
        elemsBinder.matchTxt.text = i18NStr.TAI_MAHJONG_RANK_MATCH_1
        return
    end
    local matching_status = self.lobbyModel:GetTwMatchingStatusById(one_data.id)
    if matching_status and matching_status.is_matching then
        elemsBinder.matchTxt.text = i18NStr.TAI_MAHJONG_RANK_MATCH_2
    else
        elemsBinder.matchTxt.text = i18NStr.TAI_MAHJONG_RANK_MATCH_1
    end

    if self.cur_show_idx == 2 then
        switchBinder.switchTxt.text =  i18NStr.TAI_MAHJONG_RANK_MODEL_SWITCH_1
    else
        switchBinder.switchTxt.text =  i18NStr.TAI_MAHJONG_RANK_MODEL_SWITCH_2
    end

    local home_data = self.playerModel:GetHomeUserBaseData(4,true)
    if home_data then
        elemsBinder.rankName.text = i18NStr["STAGE_NAME_"..home_data.stageLevel]
    end


end

return M