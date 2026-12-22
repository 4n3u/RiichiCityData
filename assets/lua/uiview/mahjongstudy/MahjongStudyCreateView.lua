--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/01 17:27:18
    Comment: 智雀学院验证
]]
local UIViewBase   = require "Modules/UIView/UIViewBase"
local SetItem      = require "UIView/Tournament/SetItem"
local M            = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    local itemGo              = uiElemsBinder.qAItemEX
    local lantype             = LocalizationUtil.GetLanguage() 
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.mo_qie_set = SetItem.new(uiElemsBinder.moQieSet,self)
    self.mo_qie_set:SetName(i18NStr.ai_study_academy_training_AI_actiontime)
    self.mo_qie_set:SetTabValDef({1,2,3,5})
    self.mo_qie_set:SetTabNames({
        "1"..i18NStr.COMMON_NAME_SECOND,
        "2"..i18NStr.COMMON_NAME_SECOND,
        "3"..i18NStr.COMMON_NAME_SECOND,
        "5"..i18NStr.COMMON_NAME_SECOND
    })
    self.think_set = SetItem.new(uiElemsBinder.thinkSet,self)
    self.think_set:SetName(i18NStr.ai_study_academy_training_actiontime)
    self.think_set:SetTabValDef({{operFixedTime = 5,operVarTime = 20},{operFixedTime = 20,operVarTime = 20},{operFixedTime = 60,operVarTime = 0},{operFixedTime = 300,operVarTime = 0}})
    self.think_set:SetTabNames({"5+20"..i18NStr.COMMON_NAME_SECOND,"20+20"..i18NStr.COMMON_NAME_SECOND,"60+0"..i18NStr.COMMON_NAME_SECOND,"300+0"..i18NStr.COMMON_NAME_SECOND})
   
    self.she_pai_tuijian_set = SetItem.new(uiElemsBinder.shePaiTuiJian,self)
    self.she_pai_tuijian_set:SetName(i18NStr.ai_study_shanten_recommend_1..":")
    self.she_pai_tuijian_set:BindToggleChangeCall(function (is_select,elemsBinder)
        if is_select then
            CommonHelper.GameFlowLog("study_academy_practice_setting_recommend_on")
        else
            CommonHelper.GameFlowLog("study_academy_practice_setting_recommend_off")
        end
    end)

    if lantype == LanguageType.English then
        self.she_pai_tuijian_set:SetNameFontSize(30)
    else
        self.she_pai_tuijian_set:SetNameFontSize(42)
    end
    

    self.arg_data = nil
    self.can_edit = true
    self.change_rule = false
end


function M:OnShow(arg_data,change_rule,can_edit,rule_data)
    local uiElemsBinder = self.uiElemsBinder
    self.arg_data = arg_data
    self.can_edit = can_edit
    self.change_rule = change_rule
    if rule_data then        
    end

    if not self.can_edit then
        self.think_set:SetDisable(true)
        self.mo_qie_set:SetDisable(true)
    end

    if change_rule then
        uiElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_BUILD_MODIFY
    end
    if rule_data then
        local tab_vals = self.think_set:GetTabVal()
        for idx ,v in pairs(tab_vals or {}) do
            if v.operFixedTime == rule_data.operFixedTime and v.operVarTime == rule_data.operVarTime then
                self.think_set:SelectTab(idx)
                break
            end
        end
        self.mo_qie_set:SetSelectTabByVal(rule_data.robotOperTime)
        self.she_pai_tuijian_set:SetToggle(rule_data.isDiscardRecommend)
    else
        local cache_rule_data = self.mahjongStudyModel:GetCacheRuleData()
        if cache_rule_data then
            local tab_vals = self.think_set:GetTabVal()
            for idx ,v in pairs(tab_vals or {}) do
                if v.operFixedTime == cache_rule_data.operFixedTime and v.operVarTime == cache_rule_data.operVarTime then
                    self.think_set:SelectTab(idx)
                    break
                end
            end
            self.mo_qie_set:SetSelectTabByVal(cache_rule_data.robotOperTime)
            self.she_pai_tuijian_set:SetToggle(cache_rule_data.isDiscardRecommend)
        end
    end

    if arg_data and arg_data.level >= 3 then
        uiElemsBinder.desc.gameObject:SetActive(true)
    else
        uiElemsBinder.desc.gameObject:SetActive(false)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.resetBtn, self.OnClickReset)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.setTip, self.OnClickTip)
    
    Event.AddSelfListener(self, NetEvt.createPracticeRoom, self.OnCreatePracticeRoom)
    Event.AddSelfListener(self,NetEvt.practiceRoomAction,self.OnPracticeRoomAction)    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnTimeOut()
    
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
   
end

function M:OnClickReset()
    self.mahjongStudyModel:practiceRoomAction(2)
end

function M:OnClickOk()
    local think = self.think_set:GetSelectTabVal()
    local id = self.arg_data.id
    local operFixedTime = think.operFixedTime
    local operVarTime = think.operVarTime
    local robotOperTime = self.mo_qie_set:GetSelectTabVal()
    local isDiscardRecommend = self.she_pai_tuijian_set:GetToggleOn()
    if self.change_rule then
        self.mahjongStudyModel:practiceRoomAction(3,{operFixedTime = operFixedTime,operVarTime = operVarTime,robotOperTime = robotOperTime,isDiscardRecommend = isDiscardRecommend })
    else
        self.mahjongStudyModel:createPracticeRoom(id,{operFixedTime = operFixedTime,operVarTime = operVarTime,robotOperTime = robotOperTime,isDiscardRecommend = isDiscardRecommend  })
    end
end

function M:OnClickTip(go)
    local pos = go.transform.position
    pos.x = pos.x + 0.05
    UIHelper.ShowView(UIViewDef.GameRecommendOutCardTip,pos)
    CommonHelper.GameFlowLog("study_academy_practice_setting_recommend")
end

function M:OnCreatePracticeRoom(data,req_data)
    UIHelper.ShowView(UIViewDef.MahjongStudySimulationReady,data)
    self:Close()
end

function M:OnPracticeRoomAction(data,req_data)
    self:OnClickClose()
end

--界面销毁
function M:OnDestroy()

end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.desc.text = i18NStr.ai_study_academy_training_practice_tips_1
    uiElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_CREATE_OK
    uiElemsBinder.reset_txt.text = i18NStr.BUILD_ROLE_EDIT_RESET_BTN
    uiElemsBinder.title_txt.text = i18NStr.ai_study_academy_training_practice_create
    
end


return M
