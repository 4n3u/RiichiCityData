--KJ 麻雀破戒录
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

local effectByLanguage = {
    [LanguageType.ChineseSimplified] = "effect_chs",
    [LanguageType.ChineseTraditional] = "effect_cn",
    [LanguageType.English] = "effect_en",
    [LanguageType.Japanese] = "effect_jp",
    [LanguageType.Korean] = "effect_ko",
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.kjModel = GameModules.ModelMgr:GetModel(EModelType.KJModel)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow(activity_data)
    self.activity_id = (activity_data and activity_data.activityId) or self.kjModel.fallback_activity_Id
    self.enteredGame = nil
    self.hasPlayedIntro = false

    self:OnCurrencyChange()
    self:PlayActBGM()
    self.kjModel:Request_KJActivityInfo(self.activity_id, true)
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBtn,self.OnClickCurrency)
    UITools.AddSelfClickHandle(self,uiElemsBinder.shopBtn,self.OnClickShop)
    UITools.AddSelfClickHandle(self,uiElemsBinder.taskBtn,self.OnClickTask)
    UITools.AddSelfClickHandle(self,uiElemsBinder.gameBtn,self.OnClickGame)
    UITools.AddSelfClickHandle(self,uiElemsBinder.backButton,self.OnClickBack)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipButton,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.ruleButton,self.OnClickRule)
    UITools.AddSelfClickHandle(self,uiElemsBinder.storyButton,self.OnClickStory)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
    Event.AddSelfListener(self, NetEvt.kjActivityInfo, self.OnActivityInfoReply)
    Event.AddSelfListener(self, NetEvt.kjPurgatoryGameInfo, self.OnGameInfoReply)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.activityModel:activityList()
    GameHelper.PlayDefaultBGM()
end

function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.text_time.text = DateUtil.TransLocalTimeByStr(i18NStr.act_kj_time)

    local language = LocalizationUtil.GetLanguage()
    if language == LanguageType.Chinese then
        language = LanguageType.ChineseTraditional
    elseif language == LanguageType.Unknown then
        language = LanguageType.Japanese
    end

    local activeEffect = effectByLanguage[language] or effectByLanguage[LanguageType.English]
    for _, effectName in pairs(effectByLanguage) do
        local effect = uiElemsBinder[effectName]
        if effect then
            effect:SetActive(effectName == activeEffect)
        end
    end
end

function M:OnCurrencyChange()
    local uiElemsBinder = self.uiElemsBinder
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.KJActCoin)
    uiElemsBinder.text_number.text = FormatUtil.FormatThreeNum(cnt)
end

function M:OnClickCurrency(go)
    CommonHelper.GameFlowLog("activity_kj_home_btn_token_info_click")
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.KJActCoin], pos)
end

function M:OnClickShop()
    CommonHelper.GameFlowLog("activity_kj_home_btn_shop_click")
    UIHelper.ShowView(UIViewDef.KJActShop, self.activity_id)
end

function M:OnClickTask()
    CommonHelper.GameFlowLog("activity_kj_home_btn_task_click")
    UIHelper.ShowView(UIViewDef.KJActTask, self.activity_id)
end

function M:OnClickGame()
    if self.isPlayingStory then
        return
    end
    if self.enteredGame == nil then
        self.kjModel:Request_KJActivityInfo(self.activity_id, true)
        return
    end

    CommonHelper.GameFlowLog("activity_kj_home_btn_game_click")

    if not self.enteredGame then
        self.isPlayingStory = true
        CommonHelper.PlayStoryByFileName("story_801802", function()
            self.isPlayingStory = false
            UIHelper.ShowView(UIViewDef.KJGameEnter, self.activity_id)
            UIHelper.ShowView(UIViewDef.KJGameGuide)
        end, true, true)
        return
    end

    UIHelper.ShowView(UIViewDef.KJGameEnter, self.activity_id)
end

function M:OnClickBack()
    CommonHelper.GameFlowLog("activity_kj_home_btn_back_click")
    self:Close()
end

function M:OnClickClose()
    self:OnClickBack()
end

function M:OnClickTip()
    CommonHelper.GameFlowLog("activity_kj_home_btn_info_click")
    UIHelper.ShowView(UIViewDef.KJActTip)
end

function M:OnClickRule()
    CommonHelper.GameFlowLog("activity_kj_home_btn_rule_click")
    UIHelper.ShowView(UIViewDef.KJActRule, self.activity_id)
end

function M:OnClickStory()
    if self.isPlayingStory then
        return
    end
    if self.enteredGame == nil then
        self.kjModel:Request_KJActivityInfo(self.activity_id, true)
        return
    end
    CommonHelper.GameFlowLog("activity_kj_home_btn_story_click")
    UIHelper.ShowView(UIViewDef.KJActStory, self.enteredGame)
end

function M:OnActivityInfoReply(data, request)
    if not data or request.activityId ~= self.activity_id then
        return
    end

    -- 同一次打开期间，较早发出的活动请求可能晚于进入小游戏后的刷新返回。
    self.enteredGame = self.enteredGame or data.enteredGame == true

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.taskRed:SetActive(data.redPointTask)
    uiElemsBinder.gameRed:SetActive(data.redPointGame)
    uiElemsBinder.shopRed:SetActive(data.redPointExchange)

    if data.isPop and not self.hasPlayedIntro and not self.isPlayingStory then
        self.hasPlayedIntro = true
        self.isPlayingStory = true
        CommonHelper.PlayStoryByFileName("story_801801", function()
            self.isPlayingStory = false
            self.uiElemsBinder.animator:Play("KJMainPanel_Ru", 0, 0)
        end, true, true)
    end
end

function M:OnGameInfoReply(_, request)
    if request.activityId == self.activity_id and self.enteredGame == false then
        self.kjModel:Request_KJActivityInfo(self.activity_id)
    end
end

function M:PlayActBGM()
    local bg_name = "bgm_event_KJ_actmain"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
        local as = SoundManager.getAudioSourceByAudioName(bg_name)
           local audio_volume = SoundManager.GetVolume(SoundCtrlType.BgMusic)
           csharp.soundMgr:SetSoundVolume(SoundType.back, 0)
           csharp.Util.DOTweenFloatTo(function(x)
            csharp.soundMgr:SetSoundVolume(SoundType.back, x)
        end,0,audio_volume,1.5)
        
    end
end

return M
