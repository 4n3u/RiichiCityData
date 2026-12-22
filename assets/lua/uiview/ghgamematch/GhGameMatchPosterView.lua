--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/10/21 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local goods = {13026,33001,10007}

local MaxPage = 6


function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder   = self.uiElemsBinder
    self.activityModel    = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.ghGameMatchModel = GameModules.ModelMgr:GetModel(EModelType.GhGameMatchModel)
    self.playerModel      = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.activity_id      = nil
    self.page_idx         = 1
    self.grayMat          = uiElemsBinder.gray.material
end

function M:OnShow(activity_data)
    local uiElemsBinder = self.uiElemsBinder
    self.activity_id = activity_data.activityId
    self.ghGameMatchModel:ghMatchActivityInfo(self.activity_id)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn, self.OnClickGo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.signBtn, self.OnClickSign)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightBtn, self.OnClickRight)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftBtn, self.OnClickLeft)
    for idx,go in pairs(uiElemsBinder.items or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickGoods,idx)
    end
    Event.AddSelfListener(self, NetEvt.ghMatchActivityInfo, self.OnGhMatchActivityInfo)
    Event.AddSelfListener(self, NetEvt.ghMatchActivitySign,self.OnGhMatchActivitySign)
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

function M:OnClickGo()
    
    local main_data = self.ghGameMatchModel:GetMainData()
    if main_data == nil then
        return
    end
    local currentStage = main_data.currentStage
    if currentStage.matchId ~= 0 then
        UIHelper.ShowView(UIViewDef.TournamentBuildHall,1,false)
    end
end

function M:OnClickSign()

    local main_data = self.ghGameMatchModel:GetMainData()
    if main_data == nil then
        return
    end
    local is_sign = main_data.isSign
    if is_sign then
        return
    end
    local user_data = self.playerModel:GetUserData()
    if user_data and user_data.email == "" then
        CommonHelper.ShowTips(i18NStr.GH_Festival_Activity_Button1_Error2)
        return
    end
    local stage_lv = self.playerModel:GetStageLevelByPlayerCount(4)
    if stage_lv < 11 then
        CommonHelper.ShowTips(i18NStr.GH_Festival_Activity_Button1_Error1)
        return
    end
    UIHelper.ShowView(UIViewDef.GhGameMatchSignUp,self.activity_id)
end

function M:OnClickTip()

    local datas = {
        title = i18NStr.GH_Festival_Activity_Rule_Title,
        tabs = {i18NStr.GH_Festival_Activity_Rule_Tab1,i18NStr.GH_Festival_Activity_Rule_Tab2,i18NStr.GH_Festival_Activity_Rule_Tab3},
        contents = {
            {
                {
                    title = i18NStr.GH_Festival_Activity_Rule_Tab1_Title1,
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab1_Title1_Text)
                },
                {
                  title = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab1_Title2)
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab1_Title2_Text)
                },
                {
                  title = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab1_Title4)
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab1_Title4_Text)
                },
                {
                  title = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab1_Title5)
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab1_Title5_Text)
                },
                {
                    title = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab1_Title6)
                },
                {
                    content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab1_Title6_Text)
                },
                {
                    title = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab1_Title7)
                },
                {
                    content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab1_Title7_Text)
                },
            },
            {
                {
                    title = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab2_Title1)
                },
                {
                    content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab2_Title1_Text)
                },
                {
                    title = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab2_Title2)
                },
                {
                    content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab2_Title2_Text)
                },
                {
                    title = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab2_Title3)
                },
                {
                    content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab2_Title3_Text)
                },
            },
            {
                {
                    title =  DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab3_Title1)
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab3_Title1_Text)
                },
                {
                    title =  DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab3_Title2)
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab3_Title2_Text)
                },
                {
                    title =  DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab3_Title3)
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab3_Title3_Text)
                },
                {
                    title =  DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab3_Title4)
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab3_Title4_Text)
                },
                {
                    title =  DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab3_Title5)
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab3_Title5_Text)
                },
                {
                    title =  DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab3_Title6)
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Rule_Tab3_Title6_Text)
                },
            },
        }
    }
    UIHelper.ShowView(UIViewDef.CommonDisplayRule,datas)
end

function M:OnClickRight()
    
    self.page_idx = self.page_idx + 1
    if self.page_idx > MaxPage then
        self.page_idx = 1
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("")
    uiElemsBinder.animator:Play("GhGameMatchPoster_Forward")
    self:RefreshPage()
end

function M:OnClickLeft()
    self.page_idx = self.page_idx - 1
    if self.page_idx <= 0 then
        self.page_idx = MaxPage
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("")
    uiElemsBinder.animator:Play("GhGameMatchPoster_Backward")
    self:RefreshPage()
end

function M:RefreshPage()
    local uiElemsBinder = self.uiElemsBinder
    for k,go in pairs(uiElemsBinder.bgs or {}) do    
        if k == self.page_idx then
            go:SetActive(true)
        else
            go:SetActive(false)
        end
    end

    local key1 = "GH_Festival_Activity_Match"..self.page_idx
    local key2 = key1.."_Time"
    uiElemsBinder.msgTitle.text = i18NStr[key1]
    uiElemsBinder.msgTime.text  = DateUtil.TransLocalTimeByStr(i18NStr[key2])
end

function M:OnClickGoods(go,idx)
    local id = goods[idx]
    if id then
        if idx == 1 then
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, id, go.transform.position)
        else
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = 1}, go.transform.position)
        end
    end
end

function M:OnGhMatchActivityInfo(data,req_data)
    local main_data = self.ghGameMatchModel:GetMainData()
    if main_data == nil then
        return
    end

    local uiElemsBinder = self.uiElemsBinder
    local is_sign = main_data.isSign

    local is_match_start = false
    local currentStage = main_data.currentStage
    if currentStage.stageType > 1 then
        is_match_start = true
    end

    if is_match_start then
        uiElemsBinder.signBtn:SetActive(false)
        uiElemsBinder.goBtn:SetActive(true)
    else
        if is_sign then
            uiElemsBinder.signBtn:SetActive(true)
            uiElemsBinder.goBtn:SetActive(false)
            uiElemsBinder.goTxt.material = self.grayMat
            uiElemsBinder.signedTxt.gameObject:SetActive(true)
            uiElemsBinder.signedTxt.material = self.grayMat
            uiElemsBinder.goTxt.gameObject:SetActive(false)
            uiElemsBinder.signBtnImg.material = self.grayMat
        else
            uiElemsBinder.goBtn:SetActive(false)
            uiElemsBinder.goTxt.gameObject:SetActive(true)
            uiElemsBinder.signedTxt.gameObject:SetActive(false)
            uiElemsBinder.signBtn:SetActive(true)
        end
    end

   

    local page_idx = 1
    local currentStage = main_data.currentStage
    if currentStage.stageType == 1 then
        page_idx = 1
    elseif currentStage.stageType >= 2 then
        page_idx = currentStage.stageType - 1
    end
    self.page_idx = page_idx 
    self:RefreshPage()
end

function M:OnGhMatchActivitySign(data,req_data)
    self.ghGameMatchModel:ghMatchActivityInfo(self.activity_id)
end

function M:OnEnterSelfBuild()
    UIHelper.HideView(UIViewDef.Activity)
    UIHelper.ShowView(UIViewDef.TournamentBuild,2,UIViewDef.Activity,self.activity_data)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)    
    local time1 = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Time1)
    local time2 = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Time2)
    local time3 = DateUtil.TransLocalTimeByStr(i18NStr.GH_Festival_Activity_Time3)
    uiElemsBinder.actDesc.text = time1.."\n"..time2.."\n"..time3
    uiElemsBinder.rewardTxt.text = i18NStr.ai_study_challenge_activity_rewards
end


return M
