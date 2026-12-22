--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/7/5 11:51:44
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local itemsMap = {10038,13004,11024}

local normal_color = Color.New(1, 1, 1)
local select_color = Color.New(255 / 255,243 / 255,97 / 255,1)

local light_color = Color.New(240 / 255,145 / 255,22 / 255,1)
local alpha_color = Color.New(240 / 255,145 / 255,22 / 255,0.5)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow(activityData)
    self.timerTable = TimerTable.new()
    self.curActivityData = activityData
    self.activityId = activityData and activityData.activityId
    self.activityModel:activityList()
    --self:RefershData()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.joinBtn, self.OnClickJoinBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.jumpBtn, self.OnClickJumpBtnBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.enterBtn, self.OnClickEnterBtn)
    for index,itemGo in pairs(uiElemsBinder.itemList) do
        UITools.AddSelfClickHandle(self, itemGo, self.OnClickItemGo,index)
    end
    --活动列表
    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.strongestBtlReg, self.OnJoinSucess)
    Event.AddSelfListener(self, NetEvt.enterSelfBuild, self.OnEnterSelfBuild)
    Event.AddSelfListener(self, NetEvt.bindEmail, self.OnBindEmail)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefershData()
    self.curChangciData = self.activityModel:GetMahjongStrongestChangciData()
    --刷新时间显示
    if nil == self.curChangciData then
        --TODO 代表活动已经过期

        return
    end

    self:RefershRaceText()
    self:RefershRaceTime()
    self:RefershJumpBtn()
end

function M:RefershJumpBtn()
    if self.curChangciData then
        if self.curChangciData.hasReg then
            --如果已经报名而且正在比赛中，显示进入比赛
            if self.isRaceing then
                self.uiElemsBinder.enterBtn:SetActive(true)
                self.uiElemsBinder.jumpBtn:SetActive(false)
                self.uiElemsBinder.joinBtn:SetActive(false)

            else
            --如果已经报名不在正在比赛中，显示预览比赛
                self.uiElemsBinder.enterBtn:SetActive(false)
                self.uiElemsBinder.jumpBtn:SetActive(true)
                self.uiElemsBinder.joinBtn:SetActive(false)
                self.uiElemsBinder.jumpDescText.text = i18NStr["ACT_SAIKYOUSEN_BTN_VIEW_TEXT"..self.curChangciData.num]
            end
        else
            self:RefershConditon()
            --如果没有报名，那么显示报名按钮和刷新报名资格状态
            self.uiElemsBinder.enterBtn:SetActive(false)
            self.uiElemsBinder.jumpBtn:SetActive(false)
            self.uiElemsBinder.joinBtn:SetActive(true)
        end
    else
        --已结束了

    end
    --[[self.uiElemsBinder.enterBtn:SetActive(false)
    self.uiElemsBinder.jumpBtn:SetActive(true)
    self.uiElemsBinder.joinBtn:SetActive(false)]]
end

function M:RefershConditon()
    local user_data =  self.playerModel:GetUserData()
    self.isBindEmail = user_data.email ~= ""
    local user_base_data3 = self.playerModel:GetHomeUserBaseData(3)
    local user_base_data4 = self.playerModel:GetHomeUserBaseData(4)
    self.isHaveDuan = user_base_data3.stageLevel >= 11 or user_base_data4.stageLevel >= 11

    self.uiElemsBinder.desc1.text = i18NStr.ACT_SAIKYOUSEN_ELIGIBILITY_1
    self.uiElemsBinder.desc2.text = i18NStr.ACT_SAIKYOUSEN_ELIGIBILITY_2

    self.uiElemsBinder.desc1.color = self.isBindEmail and light_color or alpha_color
    self.uiElemsBinder.desc2.color = self.isHaveDuan and light_color or alpha_color

    self.uiElemsBinder.icon1.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStrongest", self.isBindEmail and "activity_zuiqiangzhan_home_cbox" or "activity_zuiqiangzhan_home_una")
    self.uiElemsBinder.icon2.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStrongest", self.isHaveDuan and "activity_zuiqiangzhan_home_cbox" or "activity_zuiqiangzhan_home_una")
end


function M:RefershRaceText()
    self.uiElemsBinder.raceTextList[1].text = i18NStr.ACT_SAIKYOUSEN_EVENTTIME_1
    self.uiElemsBinder.raceTextList[2].text = i18NStr.ACT_SAIKYOUSEN_EVENTTIME_2
    self.uiElemsBinder.raceTextList[3].text = i18NStr.ACT_SAIKYOUSEN_EVENTTIME_3
    self.uiElemsBinder.raceTextList[1].color = normal_color
    self.uiElemsBinder.raceTextList[2].color = normal_color
    self.uiElemsBinder.raceTextList[3].color = normal_color
    if self.curChangciData then
        self.uiElemsBinder.raceTextList[self.curChangciData.num].color = select_color
        --[[if self.curActivityData.currentTime >= self.curChangciData.startAt and self.curActivityData.currentTime <= self.curChangciData.endAt then

        end]]
    end
end

function M:RefershRaceTime()
    self.isRaceing = false
    if self.curChangciData then
        if self.curActivityData.currentTime < self.curChangciData.startAt then
            self.uiElemsBinder.changciText.text = string.format(i18NStr.ACT_SAIKYOUSEN_COUNTDOWN_TEXT,self.curChangciData.num)
            self.isRaceing = false
            --还未开始
            self.uiElemsBinder.timeGo:SetActive(true)
            self.uiElemsBinder.raceingGo:SetActive(false)
            self.curTime = self.curChangciData.startAt - self.curActivityData.currentTime
            if self.timerTable then
                self.timerTable:Clear()
            end
            self.timerTable:Append(function()
                if self.curTime < 0 then
                    if self.timerTable then
                        self.timerTable:Clear()
                    end
                    --请求活动数据
                    self.activityModel:activityList()
                else
                    self:SetCurTimeShow(self.curTime)
                    self.curTime = self.curTime - 1
                end
            end,1,-1,nil,nil,true)
        else
            self.uiElemsBinder.changciText.text = string.format(i18NStr.ACT_SAIKYOUSEN_ONGOING,self.curChangciData.num)
            self.isRaceing = true
            --已经开始
            self.uiElemsBinder.timeGo:SetActive(false)
            self.uiElemsBinder.raceingGo:SetActive(true)
        end
    end
end

function M:SetCurTimeShow(curTime)
    local date = DateUtil.Sec2DHMS(curTime)  --{day = day, hour = hour, min = min, sec = sec}
    local ge = date.day / 1 % 10
    local shi = date.day / 10 % 10
    self.uiElemsBinder.timeTextList[1].text = shi
    self.uiElemsBinder.timeTextList[2].text = ge
    ge = date.hour / 1 % 10
    shi = date.hour / 10 % 10
    self.uiElemsBinder.timeTextList[3].text = shi
    self.uiElemsBinder.timeTextList[4].text = ge
    ge = date.min / 1 % 10
    shi = date.min / 10 % 10
    self.uiElemsBinder.timeTextList[5].text = shi
    self.uiElemsBinder.timeTextList[6].text = ge
    ge = date.sec / 1 % 10
    shi = date.sec / 10 % 10
    self.uiElemsBinder.timeTextList[7].text = shi
    self.uiElemsBinder.timeTextList[8].text = ge
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickTipsBtn()
    local isEnd = self:CheckActivityEnd()
    if isEnd then
        return
    end
    UIHelper.ShowView(UIViewDef.MahjongStrongestRule)
end

function M:OnClickJumpBtnBtn()
    local isEnd = self:CheckActivityEnd()
    if isEnd then
        return
    end
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    matchModel:enterSelfBuild(self.curChangciData.matchId)
end

function M:OnClickEnterBtn()
    local isEnd = self:CheckActivityEnd()
    if isEnd then
        return
    end
    local playerId = self.playerModel:GetUserID()
    csharp.PlayerPrefs.SetInt(PrefsKey.enter_mahjongstrongest_click..self.curChangciData.num..playerId,1)
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    matchModel:enterSelfBuild(self.curChangciData.matchId)
end

function M:OnClickJoinBtn()
    local isEnd = self:CheckActivityEnd()
    if isEnd then
        return
    end
    --1.判断是否满足条件1，是否绑定邮箱 如不满足，弹出绑定邮箱  如满足：进行条件2判断
    --2.判断是否满足条件2，是否达到初段 如不满足，弹出去升段提示  如满足：进行报名
    local playerId = self.playerModel:GetUserID()
    csharp.PlayerPrefs.SetInt(PrefsKey.clickjoin_mahjongstrongest_click..playerId,1)
    if not self.isBindEmail then
        UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.ACT_SAIKYOUSEN_POPUP_EMAIL, function()
            UIHelper.ShowView(UIViewDef.EmailBind)
        end, nil, nil, i18NStr.ACT_SAIKYOUSEN_POPUP_EMAIL_BTN,nil,nil,true,i18NStr.PROMPT_TITLE)
        return
    end

    if not self.isHaveDuan then
        local des = i18NStr.ACT_SAIKYOUSEN_POPUP_RANK_1.."\n"..i18NStr.ACT_SAIKYOUSEN_POPUP_RANK_2
        UIHelper.ShowView(UIViewDef.CommonConfirm, des, function()
            UIHelper.ShowView(UIViewDef.Matching, false, 4)
        end, nil, nil, i18NStr.ACT_SAIKYOUSEN_POPUP_RANK_BTN,nil,nil,true,i18NStr.PROMPT_TITLE)
        return
    end

    --去报名
    self.activityModel:strongestBtlReg(self.activityId)
end

function M:OnClickItemGo(go,index)
    if index == 2 then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, itemsMap[index], go.transform.position)
    else
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemsMap[index], num = 1}, go.transform.position)
    end
end

function M:CheckActivityEnd()
    local state = self.activityModel:GetMahjongStrongestState()
    if not state or state == 1 then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        UIHelper.HideView(UIViewDef.MahjongStrongestRule)
        self:Close()
        return true
    end
end

function M:OnEnterSelfBuild(data,req_data)
    UIHelper.ShowView(UIViewDef.TournamentBuild,nil,nil,nil,true)
end

function M:OnJoinSucess(data,req_data)
    CommonHelper.ShowTips(i18NStr.ACT_SAIKYOUSEN_BTN_REGISTER_TOAST)
    self.activityModel:activityList()
end

function M:OnBindEmail()
    --self.activityModel:activityList()
    self:RefershData()
end


function M:OnActivityList(data,req_data)
    local aim_act = self.activityModel:GetAimActivity(self.activityId)
    if aim_act then
        self.curActivityData = aim_act
        self.activityId = aim_act.activityId
        self:RefershData()
    end
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
