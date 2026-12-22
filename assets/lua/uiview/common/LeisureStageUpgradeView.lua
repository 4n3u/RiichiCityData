--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/21 19:58:32
    Comment: 段位升级界面
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local aim_times = 20
local final_level= 21
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.run_cor = nil
end

function M:OnShow(datas,call_back)
    self.call_back = call_back
    self.timerTable = TimerTable.new()
    --local playerCount = data.playerCount or 4
    local playerId = self.playerModel:GetUserID()
    local uiElemsBinder = self.uiElemsBinder

    ---@type NormalGameModel
    local NormalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local role_id,skin_id,model = NormalGameModel:GetCurPlayerInfo(playerId)
    if role_id == nil then
        skin_id = self.playerModel:GetUseSkinID()
        role_id = self.playerModel:GetCurRoleID()
        model = self.playerModel:GetUseModel()
    end

    --self.playerModel:userBaseData(playerId, EnumDefine.GamePlayType.Rank, playerCount)
    --self.playerModel:homeUserData()
    self.voiceRankData = nil
    for gamePlay,data in pairs(datas) do
        local gamePlayTemp = tonumber(gamePlay)
        if gamePlayTemp == EnumDefine.LeisureGameModeType.All then
            self.data = data
        else
            self.voiceRankData = data
            self.voiceRankData.leisureGameModeType = gamePlayTemp
        end
    end

    --地铁模式skin——id为0
    skin_id = CommonHelper.TrySetSubWaySkinId(playerId,skin_id)

    UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache, uiElemsBinder.rolePoster,EnumDefine.ShowRolePanel.UpStage)

    if self.data == nil then
        return
    end

    local data = self.data
    local oldLevel = data.oldLevel
    local newLevel = data.newLevel
    local oldPt = data.oldPt
    local newPt = data.newPt
    local maxExp = data.maxExp
    local minExp = data.minExp
    local preMaxExp = data.preMaxExp
    local preMinExp = data.preMinExp
    local isWin = data.isWin
    local addPt = newPt - oldPt
    SoundManager.Play(EnumDefine.SoundName.StageDown, SoundType.UI)
    --[[if newPt > oldPt then
        SoundManager.Play(EnumDefine.SoundName.StageDown, SoundType.UI)
    elseif newPt < oldPt then
        --SoundManager.Play(EnumDefine.SoundName.StageDown, SoundType.UI)
    end]]
    local show_content = ""
    if newLevel > oldLevel then
        show_content = string.format(i18NStr.Casual_Game_Rank_Up_Text,i18NStr["Casual_Game_Level_"..newLevel])
    elseif newLevel < oldLevel then
        show_content = i18NStr.STAGE_RANK_TIP_3
    else
        if newPt > oldPt then
            show_content = i18NStr.STAGE_RANK_TIP_2
        elseif newPt < oldPt then
            show_content = i18NStr.STAGE_RANK_TIP_3
        end
    end
    if data.dailyLimit then
        show_content = i18NStr.Casual_Game_PT_Toplimit_Text
    end
    uiElemsBinder.contentTxt.text = show_content
    uiElemsBinder.khao1.text = "("
    uiElemsBinder.khao2.text = ")"
    if newLevel > oldLevel then
        --升大段
        uiElemsBinder.maxExp.text = string.format("/%s",preMaxExp or 0)
        UIHelper.LoadLeisureRankedIcon(uiElemsBinder.rankIcon,EnumDefine.LeisureGameModeType.All, oldLevel,self.uiResLoaderCmptCache)
        self:AnimSlider(oldPt,preMaxExp,preMaxExp,preMinExp,function()
            if newLevel >= 10 then
                uiElemsBinder.khao1.text = ""
                uiElemsBinder.khao2.text = ""
                uiElemsBinder.maxExp.text = ""
                self:AnimSlider(preMaxExp,newPt,preMaxExp,preMaxExp,function()
                    self.uiElemsBinder.rightBottom:SetActive(true)
                end)
            else
                uiElemsBinder.maxExp.text = string.format("/%s",maxExp or 0)
                self:AnimSlider(preMaxExp,newPt,maxExp,preMaxExp,function()
                    self.uiElemsBinder.rightBottom:SetActive(true)
                end)
            end
            UIHelper.LoadLeisureRankedIcon(uiElemsBinder.rankIcon,EnumDefine.LeisureGameModeType.All, newLevel,self.uiResLoaderCmptCache)
        end)
    else
        --段位无变化
        if newLevel >= 10 then
            uiElemsBinder.khao1.text = ""
            uiElemsBinder.khao2.text = ""
            uiElemsBinder.maxExp.text = ""
            uiElemsBinder.curExp.text = newPt
            uiElemsBinder.stageExpPrgress.value = 1
        else
            uiElemsBinder.maxExp.text = string.format("/%s",maxExp)
            self:AnimSlider(oldPt,newPt,maxExp,minExp,function()
                self.uiElemsBinder.rightBottom:SetActive(true)
            end)
        end
        UIHelper.LoadLeisureRankedIcon(uiElemsBinder.rankIcon,EnumDefine.LeisureGameModeType.All, newLevel,self.uiResLoaderCmptCache)
    end

    local pt_add_content = string.format(" %s <color=#ff7428>+%s</color>",i18NStr.SATGE_RANK_PT,addPt)
    if addPt < 0 then
        pt_add_content = string.format(" %s <color=#5ba7ca>%s</color>",i18NStr.SATGE_RANK_PT, tostring(addPt))
    elseif addPt == 0 then
        if isWin then
            pt_add_content = string.format(" %s <color=#ff7428>+%s</color>",i18NStr.SATGE_RANK_PT, tostring(addPt))
        else
            pt_add_content = string.format(" %s <color=#ff7428>-%s</color>",i18NStr.SATGE_RANK_PT, tostring(addPt))
        end
    end
    uiElemsBinder.ptSocre.text = pt_add_content

    self:RefershVoiceRank()
    if not DeviceManager.IsSupperSavePhone() then
        uiElemsBinder.photoBtn:SetActive(false)
    end

   --[[ if GameModules.ModelMgr:GetModel(EModelType.SDK):IsFirstDayRegist() then
        CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.FirstDayRankUpgrade)
    end]]

    --防止动画事件没触发
    self.timerTable:Append(function()
        self.uiElemsBinder.rightBottom:SetActive(true)
    end,3,1)
    local curBaseData = self.playerModel:GetMyUserBaseData()
    local playerCount = curBaseData.playerCount
    self.playerModel:userBaseData(playerId, EnumDefine.GamePlayType.Rank, playerCount)
end

function M:RefershVoiceRank()
    local uiElemsBinder = self.uiElemsBinder
    local data = self.voiceRankData
    local oldLevel = data.oldLevel
    local newLevel = data.newLevel
    local oldPt = data.oldPt
    local newPt = data.newPt
    local minExp = data.minExp
    local maxExp = data.maxExp
    local preMaxExp = data.preMaxExp
    local preMinExp = data.preMinExp
    local addPt = newPt - oldPt
    local isWin = data.isWin

    UIHelper.LoadLeisureRankedIcon(uiElemsBinder.littleRankIcon,self.voiceRankData.leisureGameModeType, newLevel,self.uiResLoaderCmptCache)
    if newLevel >= 6 then --最高段位进度条都是满值
        uiElemsBinder.littleSlider.value = 1
        uiElemsBinder.littleStageProgressTxt.text = newPt
    else
        uiElemsBinder.littleStageProgressTxt.text = string.format("%s/%s", newPt, maxExp)
        if maxExp and maxExp > 0 then
            uiElemsBinder.littleSlider.value = (newPt - minExp) / (maxExp - minExp)
        else
            uiElemsBinder.littleSlider.value = 0
        end
    end

    local pt_add_content = string.format(" %s <color=#ff7428>+%s</color>",i18NStr.SATGE_RANK_PT,addPt)
    if addPt < 0 then
        pt_add_content = string.format(" %s <color=#5ba7ca>%s</color>",i18NStr.SATGE_RANK_PT, tostring(addPt))
    elseif addPt == 0 then
        if isWin then
            pt_add_content = string.format(" %s <color=#ff7428>+%s</color>",i18NStr.SATGE_RANK_PT, tostring(addPt))
        else
            pt_add_content = string.format(" %s <color=#ff7428>-%s</color>",i18NStr.SATGE_RANK_PT, tostring(addPt))
        end
    end
    uiElemsBinder.littleAddTxt.text = pt_add_content
    local nameType = self.playerModel:TranslateLeisureType(self.voiceRankData.leisureGameModeType)
    uiElemsBinder.littleRankNameText.text = i18NStr["PERSONAL_RENEWAL_ACHIEVE_NAME_"..nameType]
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.photoBtn, self.OnClickPhotoBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOkBtn)

    Event.AddSelfListener(self, InternalEvt.on_game_resule_upgrade_close, self.ShowCountDown)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
    if self.run_cor then
        coroutine.stop(self.run_cor)
        self.run_cor = nil
    end
end

function M:OnClickPhotoBtn()
    CommonHelper.CaptureScreenshot()
end

function M:OnClickOkBtn()
    if self.call_back then
        ---@type FavorabilitySettlementModel
        local FavorabilitySettlementModel = GameModules.ModelMgr:GetModel(EModelType.FavorabilitySettlement)
        local isPop = FavorabilitySettlementModel:GetIsNeedPop()
        if isPop then
            self.uiElemsBinder.animator:Play("StageUpgradeNewPanel_Exit",0,0)
            self.timerTable:Append(function()
                self.call_back()
                self:Close()
            end,0.8,1)
        else
            self.call_back()
            self:Close()
        end
    else
        self:Close()
    end
end


function M:AnimSlider(from ,to,maxExp,preMaxExp,call_back)
    if maxExp ~= 0 then --maxExp 是分母
        self.run_cor =  coroutine.start(self.SliderRun,self,from,to,maxExp,preMaxExp,call_back)
    else
        self.uiElemsBinder.stageExpPrgress.value = 0
    end
end

function M:SliderRun(from,to,maxExp,preMaxExp,call_back)
    local uiElemsBinder = self.uiElemsBinder
    local step = (to - from) / aim_times
    local cur_val = from
    local isKeepValue = maxExp <= preMaxExp
    for i = 1,aim_times do
        if i == aim_times then
            uiElemsBinder.stageExpPrgress.value = isKeepValue and 1 or (to - preMaxExp) / (maxExp - preMaxExp)
            uiElemsBinder.curExp.text = to
            if call_back then
                call_back()
            end
        else
            cur_val = cur_val + step
            uiElemsBinder.stageExpPrgress.value = isKeepValue and 1 or (cur_val - preMaxExp) / (maxExp - preMaxExp)
            uiElemsBinder.curExp.text = math.floor(cur_val)
        end
        coroutine.wait(0.01)
    end
end

function M:ShowCountDown()
    self.uiElemsBinder.rightBottom:SetActive(true)
    self.uiElemsBinder.countDownTxt.text = string.format("<color=#091659>%s</color>", i18NStr.COMMON_NAME_OK)
    --初段以上
    if self.data.newLevel >= 11 then
        --CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.UpLevel)
    end
end

function M:OnCountDownTimer()
    self.count_down = self.count_down - 1

    if self.count_down < 0 then
        self:Close()
    else
        self.uiElemsBinder.countDownTxt.text = string.format("<color=#091659>%s</color> (%ss)", i18NStr.COMMON_NAME_OK, self.count_down)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.uiElemsBinder.countDownTxt.text = string.format("<color=#091659>%s</color>", i18NStr.COMMON_NAME_OK)
end

return M
