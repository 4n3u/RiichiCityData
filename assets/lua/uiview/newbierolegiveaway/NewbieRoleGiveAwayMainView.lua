--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local _instance
local function OnAnimationComplete(trackEntry)
    if _instance then
        _instance:OnAnimationComplete(trackEntry)
    end
end
local M = class(UIViewBase)
local randomAudios = {5002,5003,8005,8006,8007}
local story_id = "story_105800"
function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class NewbieRoleGiveAwayMainViewBinder
---@field logo UnityEngine.UI.Image
---@field storeimg UnityEngine.UI.Image
---@field title UnityEngine.UI.Image
---@field cV UnityEngine.UI.Text
---@field name UnityEngine.UI.Text
---@field checkButton UnityEngine.GameObject
---@field yshButton UnityEngine.GameObject
---@field costTotalDesc5 UnityEngine.UI.Text
---@field costTotal5 UnityEngine.UI.Text
---@field ysbButton UnityEngine.GameObject
---@field costTotalDesc UnityEngine.UI.Text
---@field selectToggle UnityEngine.UI.Toggle
---@field toggleTip UnityEngine.UI.Text
---@field ruler1 UnityEngine.UI.Text
---@field ruler2 UnityEngine.UI.Text
---@field ruleButton UnityEngine.GameObject
---@field titleXW UnityEngine.UI.Text
---@field timeLeft UnityEngine.UI.Text
---@field storeButton UnityEngine.GameObject
---@field storeDesc UnityEngine.UI.Text
---@field xwCount UnityEngine.UI.Text
---@field plotButton UnityEngine.GameObject
---@field signinButton UnityEngine.GameObject
---@field cardButton UnityEngine.GameObject
---@field ruleButton UnityEngine.GameObject
---@field backButton UnityEngine.GameObject
function M:OnBindVariable()
    ---@type NewbieRoleGiveAwayMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type NewbieRoleGiveAwayModel
    self.newbieRoleModel = GameModules.ModelMgr:GetModel(EModelType.NewbieRoleGiveAwayModel);
    ---@type BagpackModel
    self.bagPackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack);
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player);
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.curGMCount = 0;
    self.curJJCount = 0;
    self.signRewardBinders = {}
    for i, v in pairs(self.uiElemsBinder.items) do
        self.signRewardBinders[i] = CommonHelper.GetUIElemBinder(v);
    end
    require 'tolua.reflection'
    tolua.loadassembly("spine-unity")

end

function M:OnShow(isJump)
    log("OnShow ",isJump )
    if isJump then
        UIHelper.HideView(UIViewDef.RoleDes)
        UIHelper.HideView(UIViewDef.NewbieRoleGiveAwayExchangeShop)
    end
    self.timerTable = TimerTable.new()
    _instance = self;
    self:UpdateCoinData();
    self:RefreshRoleInfo();
    self:RefreshViewInfo();
    self.uiElemsBinder.timeLeft.text = "";
    self.isPlayedStory  = csharp.PlayerPrefs.GetInt(PrefsKey.rolegiveaway_story_play,0);
    self.isPlayingStory = false;
    self.rewardAlertCall = nil;
    self.isOpenAnim = csharp.PlayerPrefs.GetInt(PrefsKey.rolegiveaway_openanim,1);
    self.effectToggle:SetSelect(self.isOpenAnim==0)
    self:ShowRole();
    self.timerTable:Append(self.UpdateTime,1,-1,self)
    self.drawTimer = nil;
    self:PlayRoleAudio();
    if self.isPlayedStory == 0 then
        self.newbieRoleModel:SetBlockRewardState(true)
        csharp.PlayerPrefs.SetInt(PrefsKey.rolegiveaway_story_play,1);
        SoundManager.StopBgMusic();
        SoundManager.StopAudioByType(SoundType.Voice);
        self.isPlayingStory = true;
        CommonHelper.PlayStoryByFileName(story_id,function()
            self.isPlayingStory = false;
            self:PlayActMusic();
            self.newbieRoleModel:CheckRewardAlert();
        end);
    else
        self.newbieRoleModel:SetBlockRewardState(false)
        self:PlayActMusic();
    end
    self.newbieRoleModel:giftRoleActivity()
    self.getTime = 0;
    self.newbieRoleModel:giftRoleStore()
    CommonHelper.GameFlowLog("kongchan_main")
    self.uiElemsBinder.block:SetActive(false)
end

function M:OnRefresh(isJump)
    if isJump then
        UIHelper.HideView(UIViewDef.RoleDes)
        UIHelper.HideView(UIViewDef.NewbieRoleGiveAwayExchangeShop)
    end
end

function M:PlayActMusic()
    local bg_name = "bgm_act_rolegiveaway"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name)
    end
end

function M:PlayRoleAudio()
    local audioId = randomAudios[math.random(1,#randomAudios)]
    SoundManager.StopAudioByType(SoundType.Voice)
    SoundManager.PlayWithRole(self.newbieRoleModel.exchangeRoleId,0,0,audioId,SoundType.Voice)
end

function M:UpdateTime()
    if self.getTime > 0 then
        local data = self.newbieRoleModel.activityData;
        local leftTime = CommonHelper.GetRemainTime(data.endTime);
        self.uiElemsBinder.timeLeft.text = CommonHelper.GetLeftTime(leftTime,true)
    end
end

function M:ShowRole()

end

function M:OnClickRole()
    self:PlayRoleAudio()
end

function M:OnClickItem(go)
    local pos = go.transform.position;
    pos.y = pos.y - 0.05;
    UIHelper.ShowView(UIViewDef.ItemTips, {itemId=EnumDefine.ItemID.RoleGiveAwayGM,count=1}, pos)
end

function M:OnAnimationComplete(trackEntry)
    local Animation_t = typeof("Spine.Animation")
    local property = tolua.getproperty(Animation_t, "Name")
    local name = property:Get(trackEntry.Animation, nil)
    property:Destroy()
    if name == "IDLE-CHOUKA" then
        self.animation:SetAnimation(0, "IDLE", true)
    end
end

function M:RefreshRoleInfo()
    self.uiElemsBinder.name.text = i18NStr["role_name_"..self.newbieRoleModel.exchangeRoleId];
    self.uiElemsBinder.cV.text = "CV: "..i18NStr["role_cv_name_"..self.newbieRoleModel.exchangeRoleId];
end

function M:UpdateCoinData()
    self.curGMCount = self.bagPackModel:GetItemNum(EnumDefine.ItemID.RoleGiveAwayGM)
    self.curJJCount = self.bagPackModel:GetItemNum(EnumDefine.ItemID.RoleGiveAwayJJ)
    self.uiElemsBinder.xwCount.text = self.curGMCount;
    self:RefreshJJInfo();
end

function M:RefreshViewInfo()
    local data = self.newbieRoleModel.activityData;
    if data then
        for i, v in pairs(data.signTask or {}) do
            local binder = self.signRewardBinders[i]
            binder.done:SetActive(v.status == EnumDefine.TaskStatus.Received)
            binder.count.text = v.award[1].count
        end
        local leftTime = CommonHelper.GetRemainTime(data.endTime);
        self.uiElemsBinder.timeLeft.text = CommonHelper.GetLeftTime(leftTime,true)
        self.uiElemsBinder.eventRedPoint:SetActive(data.redPointStory==true)
        self.uiElemsBinder.storeRedPoint:SetActive(data.redPointExchange==true)
    end
    self.uiElemsBinder.xwCount.text = self.curGMCount;
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backButton,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.dbButton,self.OnClickCurrency)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.ruleButton,self.OnClickRuleButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.ruleButton2,self.OnClickRuleButton,2)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.storeButton,self.OnClickStoreButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.plotButton,self.OnClickPlotButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.signinButton,self.OnClickSigninButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.cardButton,self.OnClickCardButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.checkButton,self.OnClickCheckButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.drawFiveButton,self.OnClickDrawFiveButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.drawOneButton,self.OnClickDrawOneButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.skeleton.gameObject, self.OnClickRole)
    self.animation = self.uiElemsBinder.skeleton.AnimationState;
    self.animation.Complete = self.animation.Complete + OnAnimationComplete

    self.effectToggle = UIToggleComp.new(self.uiElemsBinder.selectToggle, false, nil, function(is_select, idx)
        self:SetToggleSelect(is_select, idx)
    end, self)

    for i, v in pairs(self.signRewardBinders) do
        UITools.AddSelfClickHandle(self,v.go,self.OnClickItem);
    end

    Event.AddSelfListener(self,NetEvt.giftRoleActivity,self.OnGiftRoleActivity)
    Event.AddSelfListener(self,NetEvt.cmd_activity_award,self.OnCMDActivityAward)
    Event.AddSelfListener(self,NetEvt.giftRoleDraw,self.OnGiftDraw)
    Event.AddSelfListener(self,NetEvt.cmd_refresh_currency,self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self,NetEvt.userItemList,self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self,InternalEvt.roleGivaAwayAgainDraw,self.OnAgainDraw)
    Event.AddSelfListener(self,InternalEvt.roleGivaAwaySkipEffect,self.OnClickSkip)
    Event.AddSelfListener(self,NetEvt.giftRoleStore,self.OnGiftRoleStore)
    Event.AddSelfListener(self,NetEvt.getRoleInfo,self.RefreshJJInfo)
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.15;
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.RoleGiveAwayGM], pos)
end

function M:SetToggleSelect(is_select, idx)
    if is_select then
        self.isOpenAnim = 0
        csharp.PlayerPrefs.SetInt(PrefsKey.rolegiveaway_openanim,self.isOpenAnim);
    else
        self.isOpenAnim = 1
        csharp.PlayerPrefs.SetInt(PrefsKey.rolegiveaway_openanim,self.isOpenAnim);
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnGiftRoleActivity()
    self.getTime = os.time();
    self:RefreshViewInfo();
end

function M:RefreshJJInfo()
    local isOwn = self.playerModel:CheckRoleIsOwn(self.newbieRoleModel.exchangeRoleId)
    if isOwn then
        self.uiElemsBinder.storeDesc.text = string.format(i18NStr.freechar_shop_3,self.curJJCount)
    else
        if self.curJJCount >= self.newbieRoleModel.curExchangeRoleCost then
            self.uiElemsBinder.storeDesc.text = string.format(i18NStr.freechar_shop_2,self.curJJCount)
        else
            self.uiElemsBinder.storeDesc.text = string.format(i18NStr.freechar_shop_1,self.curJJCount,self.newbieRoleModel.curExchangeRoleCost-self.curJJCount)
        end
    end
end

function M:OnGiftRoleStore()
    self:RefreshJJInfo();
end

function M:PlayDrawEffect(data)
    UIHelper.ShowView(UIViewDef.NewbieRoleGiveAwayDraw,data);
    if self.isOpenAnim ~= 1 then
        return;
    end
    local delayTime = 3.2;
    if #data > 1 then
        delayTime = 3.5;
    end
    self.uiElemsBinder.block:SetActive(true)
    self.animation:SetAnimation(0, "IDLE-CHOUKA", false)
    self.uiElemsBinder.animator:Play("NewbieRoleGiveAwayMain_Draw",0,0)
    self.drawTimer = self.timerTable:Append(function()
        self.animation:SetAnimation(0, "IDLE", true)
        self.uiElemsBinder.animator:Play("NewbieRoleGiveAwayMain_Into",0,0)
        self.uiElemsBinder.block:SetActive(false)
    end,delayTime,1)
end

function M:OnClickSkip()
    if self.drawTimer then
        self.timerTable:Stop(self.drawTimer);
        self.drawTimer = nil;
    end
    self.animation:SetAnimation(0, "IDLE", true)
    self.uiElemsBinder.animator:Play("NewbieRoleGiveAwayMain_Into",0,0)
    self.uiElemsBinder.block:SetActive(false)
end

function M:OnGiftDraw(data,req_data)
    if req_data.from ~= 1 then
        self:PlayDrawEffect(data);
        self.bagPackModel:userItemList(EnumDefine.ItemType.Currency, {EnumDefine.ItemID.RoleGiveAwayJJ, EnumDefine.ItemID.RoleGiveAwayGM})
    end
end

function M:OnCMDActivityAward(data)
    if self.isPlayingStory then
        self.rewardAlertCall = function()
            CommonHelper.ShowReward(data.itemList);
        end
    else
        CommonHelper.ShowReward(data.itemList);
    end

end

function M:OnCMDRefreshCurrency()
    self:UpdateCoinData();
    self.newbieRoleModel:giftRoleActivity()
end

function M:OnClickRuleButton(go,index)
    UIHelper.ShowView(UIViewDef.NewbieRoleGiveAwayRule)
    if index == 2 then
        CommonHelper.GameFlowLog("kongchan_main_question")
    else
        CommonHelper.GameFlowLog("kongchan_main_rule")
    end
end

function M:OnClickStoreButton()
    CommonHelper.GameFlowLog("kongchan_main_shop")
    UIHelper.ShowView(UIViewDef.NewbieRoleGiveAwayExchangeShop)
end

function M:OnClickPlotButton()
    CommonHelper.GameFlowLog("kongchan_main_line")
    SoundManager.StopBgMusic();
    CommonHelper.PlayStoryByFileName(story_id,function ()
        self:PlayActMusic();
    end)
end

function M:OnClickSigninButton()
    CommonHelper.GameFlowLog("kongchan_main_checkin")
    UIHelper.ShowView(UIViewDef.NewbieRoleGiveAwaySign)
end
function M:OnClickCardButton()
    CommonHelper.GameFlowLog("kongchan_main_event")
    UIHelper.ShowView(UIViewDef.NewbieRoleGiveAwayEvents)
end
function M:OnClickCheckButton()
    UIHelper.ShowView(UIViewDef.RoleDes,nil,nil,self.newbieRoleModel.exchangeRoleId);
    CommonHelper.GameFlowLog("kongchan_main_char")
end

function M:OnClickDrawFiveButton()
    CommonHelper.GameFlowLog("kongchan_main_draw5")
    if self.curGMCount >= self.newbieRoleModel.oneDrawCost*5 then
        self.newbieRoleModel:giftRoleDraw(1)
    else
        CommonHelper.ShowTips(i18NStr.freechar_insufficient_tips)
    end
end

function M:OnClickDrawOneButton()
    CommonHelper.GameFlowLog("kongchan_main_draw1")
    if self.curGMCount >= self.newbieRoleModel.oneDrawCost then
        self.newbieRoleModel:giftRoleDraw(0)
    else
        CommonHelper.ShowTips(i18NStr.freechar_insufficient_tips)
    end
end

function M:OnAgainDraw(type)
    if type == 0 then
        self:OnClickDrawOneButton();
    else
        self:OnClickDrawFiveButton();
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.animation.Complete = self.animation.Complete - OnAnimationComplete
    if self.timerTable then
        self.timerTable:Clear();
        self.timerTable = nil
    end
    self.activityModel:activityList();
    SoundManager.StopAudioByType(SoundType.Voice);
    GameHelper.PlayDefaultBGM()

end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
