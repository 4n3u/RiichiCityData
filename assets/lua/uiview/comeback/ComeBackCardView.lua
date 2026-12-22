--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/11/1 10:26:33
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
function M:ctor()

end

function M:OnInit(viewGo)
    self.comeBackModel =  GameModules.ModelMgr:GetModel(EModelType.ComeBackModel)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.hallPopModel = GameModules.ModelMgr:GetModel(EModelType.HallPopModel)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.is_from_sys = false
    self.user_nick_name = self.playerModel:GetNickName() or ""
end

function M:OnShow(from_sys)

    local uiElemsBinder = self.uiElemsBinder
    self.is_from_sys = from_sys
    uiElemsBinder.toTxt.text = string.format("To:%s",self.user_nick_name)
    uiElemsBinder.closeBtn:SetActive(not from_sys)
    uiElemsBinder.teamBtn:SetActive(not from_sys)
    uiElemsBinder.backBtn:SetActive(from_sys == true)
    uiElemsBinder.eF2:SetActive(not from_sys)
    uiElemsBinder.eF1:SetActive(not from_sys)
    if self.comeBackModel:GetMainPageData() then
        self:OnReturnPage()
    else
        self.comeBackModel:returnPage()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.teamBtn, self.OnClickTeam)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnCloseSelf)
    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtn, self.OnClickBack)
    
    UITools.AddSelfClickHandle(self, uiElemsBinder.storyBtn, self.OnClickStory)
    Event.AddSelfListener(self, InternalEvt.returnPage, self.OnReturnPage)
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

function M:OnCloseSelf()
    CommonHelper.GameFlowLog("back_card_story_tohome_click")
    self:Close()
    if UIHelper.IsViewShow(UIViewDef.ComeBackMain) then
        UIHelper.HideView(UIViewDef.ComeBackMain)
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickBack()
    self:Close()
end

function M:OnClickStory()
    local tip = i18NStr.back_card_tips_story
    CommonHelper.GameFlowLog("back_card_story_click")
    CommonHelper.ShowConfirm(tip,function()
        CommonHelper.GameFlowLog("back_card_story_yes_click")
        local story_cfg = Configuration.GetStoryConfig("story_900001")
        if story_cfg then
             UIHelper.ShowView(UIViewDef.StoryInterpretation,story_cfg,function ()     
                self:PlayActBGM("bgm_activity_room")
             end)
        end
    end)
end

function M:PlayActBGM(bg_name)
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_comeback, bg_name, SoundType.back, true)
    end     
end

function M:OnClickTeam()
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.ComeBack)
    UIHelper.ShowView(UIViewDef.ComeBackMain,activity_data)
    CommonHelper.GameFlowLog("back_card_story_toback_click")
    self:Close()
end

function M:OnReturnPage()
    local uiElemsBinder = self.uiElemsBinder
    local main_page_data = self.comeBackModel:GetMainPageData()
    if main_page_data then
        local less_time = main_page_data.returnAt - main_page_data.lastLoginAt 
        local day_num = math.ceil(less_time / (60 * 60 * 24))
        uiElemsBinder.tipTxt.text = string.format(i18NStr.back_card_day,day_num)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.teamTxt.text = i18NStr.back_card_btn_back
    uiElemsBinder.closeTxt.text = i18NStr.back_card_btn_home
    uiElemsBinder.storyTxt.text = i18NStr.back_card_btn_story
end
return M
