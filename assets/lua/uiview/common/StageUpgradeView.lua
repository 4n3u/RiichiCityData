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
    self.settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)

    self.run_cor = nil
    self.is_tw = false
    self.hornorListView = SimpleListView.new(self.uiElemsBinder.contentTran, self.uiElemsBinder.evaluateObj, nil, self.OnUpdateHornorItem, self)
end

function M:OnShow(data,call_back)
    if  data.newLevel > data.oldLevel then
        UIHelper.ShowView(UIViewDef.StageUpgradeAnim, data, function() self:RefreshNextLevelData()  end)
        SoundManager.Play(EnumDefine.SoundName.StageUp, SoundType.UI)
    else
        SoundManager.Play(EnumDefine.SoundName.StageDown, SoundType.UI)
    end
    self.is_tw  = data.is_tw 
    self.call_back = call_back
    self.timerTable = TimerTable.new()
    local playerCount = data.playerCount or 4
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

    self.playerModel:userBaseData(playerId, EnumDefine.GamePlayType.Rank, playerCount)
    self.playerModel:homeUserData()
    self.data = data
    local show_content = ""
    uiElemsBinder.contentExraTxt.gameObject:SetActive(false)

    --地铁模式skin——id为0
    skin_id = CommonHelper.TrySetSubWaySkinId(playerId,skin_id)
    
    UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache, uiElemsBinder.rolePoster,EnumDefine.ShowRolePanel.UpStage)
    --uiElemsBinder.rolePoster.sprite = UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache)
    --uiElemsBinder.rolePoster:SetNativeSize()
    if self.data == nil then
        return 
    end
    uiElemsBinder.contentTxtTw.text = ""
   --当前的段位
    if  data.newLevel > data.oldLevel and data.newLevel == final_level then
        --天下一番
        uiElemsBinder.contentTxt.gameObject:SetActive(true)
        uiElemsBinder.contentTxt.text = i18NStr.STAGE_RANK_TIP_4
        uiElemsBinder.maxExp.text = string.format("/%s",data.oldUpgradePt or 0)
        UIHelper.LoadRankedIcon(uiElemsBinder.curStage,data.oldLevel, data.playerCount,self.uiResLoaderCmptCache,self.is_tw)
        uiElemsBinder.curExp.text = data.oldPt or 0
        self.uiElemsBinder.stageExpPrgress.value = (data.oldPt or 0) / (data.oldUpgradePt or 1)

        if not self.is_tw then
            local txyfKey=playerId..PrefsKey.review_first_tianxiayifan..playerCount
            local fristTxyf = csharp.CryptoPrefs.GetInt(txyfKey, 0)
            csharp.CryptoPrefs.SetInt(txyfKey, fristTxyf+1)
        end
        if self.is_tw then
            local now_pt = data.oldUpgradePt - data.oldPt
            if now_pt ~= data.updatePt then
                local str = string.format(i18NStr.TAI_MAHJONG_RANK_CHANGE_1 or "",data.updatePt,now_pt)
                uiElemsBinder.contentTxtTw.text = str
            end
        end
      
    elseif data.newLevel > data.oldLevel then
        --升段
        --local new_level_name = string.format("<color=#ff7428>%s</color>",i18NStr["STAGE_NAME_"..data.newLevel])
        --if LocalizationUtil.GetLanguage() == LanguageType.English then
        --    show_content = string.format(i18NStr.STAGE_RANK_TIP_1,new_level_name, playerCount)
        --else
        --    show_content = string.format(i18NStr.STAGE_RANK_TIP_1,playerCount, new_level_name) 
        --end
        UIHelper.LoadRankedIcon(uiElemsBinder.curStage,data.oldLevel, data.playerCount,self.uiResLoaderCmptCache,self.is_tw)
        uiElemsBinder.curExp.text = data.oldPt or 0
        uiElemsBinder.maxExp.text = string.format("/%s",data.oldUpgradePt or 0)
        self.uiElemsBinder.stageExpPrgress.value = (data.oldPt or 0) / (data.oldUpgradePt or 1)
        --self:AnimSlider(data.oldPt,data.oldUpgradePt,data.oldUpgradePt,function()
        --    self:AnimSlider(0,data.newPt,data.newUpgradePt)
        --    uiElemsBinder.contentTxt.text = show_content
        --    uiElemsBinder.maxExp.text = string.format("/%s",data.newUpgradePt or 0) 
        --end)
        if not self.is_tw then
            local reviewKey=playerId..PrefsKey.review_first_stage..data.newLevel.."_"..playerCount
            local fristStage = csharp.CryptoPrefs.GetInt(reviewKey, 0)
            csharp.CryptoPrefs.SetInt(reviewKey, fristStage+1)
        end
        if self.is_tw then
            local now_pt = data.oldUpgradePt - data.oldPt
            if now_pt ~= data.updatePt then
                local str = string.format(i18NStr.TAI_MAHJONG_RANK_CHANGE_1 or "",data.updatePt,now_pt)
                uiElemsBinder.contentTxtTw.text = str 
            end
        end
    else
        --降段
        if data.oldLevel == data.newLevel and data.updatePt > 0 then
            show_content = i18NStr.STAGE_RANK_TIP_2
        elseif data.oldLevel == data.newLevel and data.updatePt == 0 then
            show_content = i18NStr.STAGE_RANK_TIP_0
        else
            show_content = i18NStr.STAGE_RANK_TIP_3
        end
        --段位无变化
        if data.oldLevel == data.newLevel then
            if  data.newLevel == final_level then
                self:AnimSlider(data.oldPt,data.newPt,data.newUpgradePt,function()
                    self.uiElemsBinder.rightBottom:SetActive(true)
                end)  
            else
                self:AnimSlider(data.oldPt,data.newPt,data.oldUpgradePt,function()
                    self.uiElemsBinder.rightBottom:SetActive(true)
                end)     
            end
            uiElemsBinder.contentTxt.text = show_content
        else
            self:AnimSlider(data.oldPt,0,data.oldUpgradePt,function()
                uiElemsBinder.maxExp.text = string.format("/%s",data.newUpgradePt or 0)
                uiElemsBinder.contentTxt.text = show_content
                self:AnimSlider(data.newUpgradePt,data.newPt,data.newUpgradePt)
            end)

            if self.is_tw then
                if -data.oldPt ~= data.updatePt then
                    local str = string.format(i18NStr.TAI_MAHJONG_RANK_CHANGE_2 or "",data.updatePt,-data.oldPt)
                    uiElemsBinder.contentTxtTw.text = str
                end
            end
        end
--[[        if data.newLevel  == final_level then
            uiElemsBinder.maxExp.text = ""
            uiElemsBinder.khao1.text = ""
            uiElemsBinder.khao2.text = ""
        else]]
        if data.newLevel >= final_level then
            uiElemsBinder.maxExp.text = string.format("/%s",data.newUpgradePt or 0)
        else
            uiElemsBinder.maxExp.text = string.format("/%s",data.oldUpgradePt or 0)
        end
        UIHelper.LoadRankedIcon(uiElemsBinder.curStage,data.newLevel, data.playerCount,self.uiResLoaderCmptCache,self.is_tw)
        self.uiElemsBinder.rightBottom:SetActive(true)
        uiElemsBinder.curExp.text = data.newPt or 0

     
    end
   

    local pt_add_content = string.format(" %s <color=#ff7428>+%s</color>",i18NStr.SATGE_RANK_PT,data.updatePt)
    if data.updatePt < 0 then
        pt_add_content = string.format(" %s <color=#5ba7ca>%s</color>",i18NStr.SATGE_RANK_PT, tostring(data.updatePt))
    elseif data.updatePt == 0 then
        pt_add_content = string.format(" %s <color=#ff7428>+%s</color>",i18NStr.SATGE_RANK_PT, tostring(data.updatePt))
    end
    uiElemsBinder.ptSocre.text = pt_add_content

    if not DeviceManager.IsSupperSavePhone() then
        uiElemsBinder.photoBtn:SetActive(false)
    end

    if GameModules.ModelMgr:GetModel(EModelType.SDK):IsFirstDayRegist() then
        CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.FirstDayRankUpgrade)
    end

    --防止动画事件没触发
    self.timerTable:Append(function()
        self.uiElemsBinder.rightBottom:SetActive(true)
    end,3,1)
    ---@type CreditSystemModel
    local creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
    local userHonorData = creditSystemModel:GetUserHonorData()
    if userHonorData ~= nil then
        self:cmd_user_honor(userHonorData)
        creditSystemModel:SetUserHonorData(nil)
    end

    self.uiElemsBinder.protectShow:SetActive(data.isProtection and (not self.is_tw))

    if creditSystemModel:GetUserHonorWarningData(EnumDefine.MatchBanType.CreditSystemWarning) then
        UIHelper.ShowView(UIViewDef.CreditSystemPop)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.photoBtn, self.OnClickPhotoBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOkBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.arrowRTran.gameObject, self.OnClickArrorw)
    
    Event.AddSelfListener(self, NetEvt.cmd_user_honor, self.cmd_user_honor)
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
            self:ShowHornorList(false)
            self.uiElemsBinder.animator:Play("StageUpgradeNewPanel_Exit",0,0)
            self.timerTable:Append(function()
                self.call_back()
            end,0.8,1)
        else
            self.call_back()
        end
    else
        self:Close()
    end
end

function M:OnClickArrorw()
    self:ShowHornorList(not self.isShowHornor)
end

function M:RefreshNextLevelData()
    local data = self.data
    local uiElemsBinder = self.uiElemsBinder
    if  data.newLevel >= final_level then    --天下一番
        UIHelper.LoadRankedIcon(uiElemsBinder.curStage,data.newLevel, data.playerCount,self.uiResLoaderCmptCache,self.is_tw)
        if data.oldLevel < final_level then
            uiElemsBinder.maxExp.text = string.format("/%s",data.oldUpgradePt or 0)
            self:AnimSlider(data.oldPt,data.oldUpgradePt,data.oldUpgradePt,function()
                self.uiElemsBinder.stageExpPrgress.value = 0
                self:AnimSlider(0,data.newPt,data.newUpgradePt)
                uiElemsBinder.maxExp.text = string.format("/%s",data.newUpgradePt or 0)
            end)
        else
            uiElemsBinder.maxExp.text = string.format("/%s",data.newUpgradePt or 0)
            self:AnimSlider(0,data.newPt,data.newUpgradePt)
        end

        UIHelper.LoadRankedIcon(uiElemsBinder.finalStage,data.newLevel, data.playerCount,self.uiResLoaderCmptCache,self.is_tw)
    else
        local new_level_name = string.format("<color=#ff7428>%s</color>",i18NStr["STAGE_NAME_"..data.newLevel])
        local show_content
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            if self.is_tw then
                show_content = string.format(i18NStr.TAI_MAHJONG_RANK_UP_TIPS, new_level_name)
            else
                show_content = string.format(i18NStr.STAGE_RANK_TIP_1,new_level_name, data.playerCount)
            end           
        else
            if self.is_tw then
                show_content = string.format(i18NStr.TAI_MAHJONG_RANK_UP_TIPS, new_level_name)
            else
                show_content = string.format(i18NStr.STAGE_RANK_TIP_1,data.playerCount, new_level_name)
            end

        end
        self:AnimSlider(data.oldPt,data.oldUpgradePt,data.oldUpgradePt,function()
            self:AnimSlider(0,data.newPt,data.newUpgradePt)
            uiElemsBinder.contentTxt.text = show_content
            UIHelper.LoadRankedIcon(uiElemsBinder.curStage,data.newLevel, data.playerCount,self.uiResLoaderCmptCache,self.is_tw)
            uiElemsBinder.maxExp.text = string.format("/%s",data.newUpgradePt or 0)
        end)        
    end
end

function M:cmd_user_honor(data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.evaluateInfoObj:SetActive(true)
    --对局评价
    local isAllHide = false
    local levelIconName = self:GetLevelIconName(data.points)
    if data.onHook == false and levelIconName then
        uiElemsBinder.levelIcon.gameObject:SetActive(true)
        uiElemsBinder.levelIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StageUpgrade", levelIconName)
    else
        isAllHide = true
        uiElemsBinder.levelIcon.gameObject:SetActive(false)
    end    
    --台麻段位战隐藏
    if data.onHook or data.medal == 0 or self.is_tw  then
        isAllHide = isAllHide and true
        uiElemsBinder.medalImg.gameObject:SetActive(false)
    else
        uiElemsBinder.medalImg.gameObject:SetActive(true)
        local medalType = math.floor(data.medal/100)
        uiElemsBinder.medalImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StageUpgrade", "medal_bg_"..medalType)
        local colorStr = {'2C6C87', '2C6C87', '885026'}
        uiElemsBinder.medalNameTxt.text = string.format('<color=#%s>%s</color>', colorStr[medalType], i18NStr['reputation_name_'..data.medal])
    end
    if isAllHide then
        --[[local pos = uiElemsBinder.layoutRTran.localPosition
        pos.y = 0
        uiElemsBinder.layoutRTran.localPosition = pos]]
    end
    if data.onHook or data.rate < 0.5 then
        uiElemsBinder.matchTipsTxt.gameObject:SetActive(false)
    else
        uiElemsBinder.matchTipsTxt.text = string.format(i18NStr.reputation_pass, string.format("%.2f", data.rate*100))
    end
    local scoreStr
    if data.level < 5 and data.addPoint >= 0 then
        scoreStr = i18NStr.reputation_hint_001
    elseif not data.onHook and data.addPoint == 0 then
        scoreStr = i18NStr.reputation_add_max
    else
        scoreStr = string.format(i18NStr.reputation_tips_008, data.userPoint, data.maxPoint)
        if data.addPoint >= 0 then
            scoreStr = scoreStr..string.format('  <color=#4DFFFD>+%s</color>', data.addPoint)
        else
            scoreStr = scoreStr..string.format('  <color=#f43131>%s</color>', data.addPoint)
        end
    end

    uiElemsBinder.creditScoreTxt.text = scoreStr
    if data.onHook then
        uiElemsBinder.contentExraTxt.gameObject:SetActive(true)
        uiElemsBinder.contentExraTxt.text = string.format('<color=#FFD667>%s</color>', i18NStr.reputation_tips_009)
    end
    --信誉积分
    isAllHide = not data.onHook
    uiElemsBinder.violationObj:SetActive(data.onHook)
    self.isShowHornor = false
    if data.level == 5 then        
        if data.addPoint == 0 then
            if data.onHook then --显示
                self.isShowHornor = true
            else --周积分达到上限，不显示
                self.isShowHornor = false
            end
        else --显示
            self.isShowHornor = true
        end
    end
    if self.isShowHornor then
        isAllHide = false
        table.sort(data.points, function(a,b)
            return a.point > b.point
        end)
        self.hornorListView:UpdateListData(data.points)
        self:ShowHornorList(true)
    end
    uiElemsBinder.arrowRTran.gameObject:SetActive((not isAllHide))
    if not isAllHide then
        self.isShowHornor = true
        self.timerTable:Append(function()
            self:ShowHornorList(false)
        end,3,1)
    end
end

function M:ShowHornorList(isShow)
    self.isShowHornor = isShow
    self.uiElemsBinder.rightAnimator:Play(isShow and "ScrollViewAnim_Open" or "ScrollViewAnim_Close")
  --[[  self.uiElemsBinder.rightRTran:DOLocalMoveX(isShow and -255 or 255, 0.3):SetRelative(true)
    self.uiElemsBinder.arrowRTran.localScale = Vector3(isShow and -1 or 1, 1, 1)
    self.uiElemsBinder.violationTxt.enabled = isShow]]
    self.hornorListView:ReloadDatas()
end

function M:GetLevelIconName(list)    
    local levelIconName
    for _,v in ipairs(list) do
        if v.action == 4 then
            return 'level_icon_s'
        elseif v.action == 3 and maxGrade ~= 4 then
            levelIconName = 'level_icon_a'
        end
    end
    return levelIconName
end

function M:OnUpdateHornorItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local img_idx = data.point>1 and 0 or 1
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StageUpgrade", "common_evaluate_bg_"..img_idx)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StageUpgrade", "common_icon_evaluate_"..img_idx)
    elemsBinder.icon:SetNativeSize()
    if self.isShowHornor then
        elemsBinder.name.text = i18NStr['reputation_rate_'..data.action]
        local colorStr = (data.point > 1 and "<color=#73570D>%s</color><color=#EA7106>" or "%s<color=#D6E1E6>").."+%s</color>"
        elemsBinder.score.text = string.format(colorStr, i18NStr.reputation_add, data.point)
    else
        elemsBinder.name.text = ''
        elemsBinder.score.text = ''
    end
end

function M:AnimSlider(from ,to,maxExp,call_back)
    if maxExp ~= 0 then --maxExp 是分母
        self.run_cor =  coroutine.start(self.SliderRun,self,from,to,maxExp,call_back)
    else
        self.uiElemsBinder.stageExpPrgress.value = 0
    end 
end

function M:SliderRun(from,to,maxExp,call_back)
    local uiElemsBinder = self.uiElemsBinder
    local step = (to - from) / aim_times
    local cur_val = from
    for i = 1,aim_times do
        if i == aim_times then
            uiElemsBinder.stageExpPrgress.value = to / maxExp
            uiElemsBinder.curExp.text = to
            if call_back then
                call_back()
            end
        else
            cur_val = cur_val + step
            uiElemsBinder.stageExpPrgress.value = cur_val / maxExp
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
