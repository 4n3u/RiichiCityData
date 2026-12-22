--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/5/30 11:50:35
    Comment: 
]]

local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local TaskStatus = EnumDefine.TaskStatus
local min_num_goods = 20
local boss = 2000201
local function get_time_str(timer)

    local hours = math.floor((timer / 60 / 60 % 24))
    local minutes = math.floor((timer  / 60 % 60))
    local seconds = math.floor((timer  % 60))
    return string.format("%.2d:%.2d:%.2d",hours,minutes,seconds)
end

function M:ctor()

end

function M:OnInit(viewGo)
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.showTable = TimerTable.new() 
    self.prefabLoader = self.ParentView:GetPrefabLoader()
    self.activity_data = self.ParentView:GetActivityData()
    --创建老板
    self.roleGo = nil
    self.leftTime = 0
    self.showTimer = nil
    self.ice_doing_timer = nil
    self:CreateBoss()
    self:RefreshShow()
end

function M:CreateBoss()

    local uiElemsBinder = self.uiElemsBinder
    local role_prfab = self.prefabLoader:Load(EResType.Spine, boss)
    if self.roleGo ~= nil then
        UITools.RemoveSelfClickHandle(self, self.roleGo)
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    self.roleGo = FunctionUtil.newObject(role_prfab, uiElemsBinder.roleRtf.transform)
    UITools.AddSelfClickHandle(self, self.roleGo, self.OnClickRoleEvent)
end

function M:RefreshShow()

    self.summerLiveModel:userIceDetail(self.activity_data.activityId)

end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.createBtn,self.OnClickCreate)
    UITools.AddSelfClickHandle(self,uiElemsBinder.fasterBtn,self.OnClickFaster)
    UITools.AddSelfClickHandle(self,uiElemsBinder.doneBtn,self.OnClickDone)
    UITools.AddSelfClickHandle(self,uiElemsBinder.doningBtn,self.OnClickDoing)

    --NET_EVENT
    Event.AddSelfListener(self, InternalEvt.userIceDetail, self.userIceDetail)
    Event.AddSelfListener(self, InternalEvt.makeIce, self.makeIce)
    Event.AddSelfListener(self,InternalEvt.receiveIceAward,self.receiveIceAward)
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

    
    if self.showTable ~= nil then
        self.showTable:Clear()
        self.showTable = nil
    end

    if self.showTimer ~= nil then
        self.showTimer:Stop()
        self.showTimer = nil
    end

    if self.ice_doing_timer ~= nil then
        self.ice_doing_timer:Stop()
        self.ice_doing_timer = nil
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    self.ViewGo:SetActive(false)
    self.uiElemsBinder.welcome:SetActive(false)
    self.uiElemsBinder.doneTip:SetActive(false)
    if self.showTimer ~= nil then
        self.showTimer:Stop()
        self.showTimer = nil
    end
    self.ParentView:ShowMainContent()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivitySummerTip,i18NStr.SUMMER_ACT_RULE_ICE)
end

function M:OnClickCreate()
    local ice_data = self.summerLiveModel:GetIceData()
    if ice_data and ice_data.iceNum < min_num_goods then
        CommonHelper.ShowTips(i18NStr.SUMMER_MAKE_MAT_NO_ENO)
        return 
    end
    UIHelper.ShowView(UIViewDef.IceCreamTip,self.activity_data,ice_data)
end

function M:OnClickFaster()

    local activity_id =  self.activity_data.activityId
    local ice_data = self.summerLiveModel:GetIceData()
    UIHelper.ShowView(UIViewDef.FasterCreateTip,activity_id,ice_data)
end

function M:OnClickDone()
    ---领取这个蛋糕
    local activity_id = self.activity_data.activityId
    self.summerLiveModel:receiveIceAward(activity_id)
end

function M:OnClickDoing()
    self:RefreshTxtTip()
end

function M:OnClickRoleEvent()

end

function M:RefreshTxtTip()
    local uiElemsBinder = self.uiElemsBinder
    local content = ""
    local text_com = nil
    local ice_data = self.summerLiveModel:GetIceData()
    local go = nil
    local status = ice_data.status
    uiElemsBinder.welcome:SetActive(false)
    uiElemsBinder.doneTip:SetActive(false)
    if status == TaskStatus.Doing then
        content = i18NStr.SUMMER_ICE_DOING
        text_com = uiElemsBinder.welcomeContent
        go = uiElemsBinder.welcome
        uiElemsBinder.waiticon:SetActive(true)
    elseif status == TaskStatus.Todo or status == TaskStatus.Received then
        content = i18NStr.SUMMER_ICE_CREAM_WELCOME
        text_com = uiElemsBinder.welcomeContent
        go = uiElemsBinder.welcome
        uiElemsBinder.waiticon:SetActive(false)
    elseif status == TaskStatus.Finish then
        content = i18NStr.SUMMER_ICE_DONE
        text_com = uiElemsBinder.doneContent
        go = uiElemsBinder.doneTip
    end

    text_com.text = content
    go:SetActive(true)
    if self.showTimer ~= nil then
        self.showTimer:Stop()
        self.showTimer = nil
    end
    self.showTimer = self.showTable:Append(function()
        go:SetActive(false)
    end,4,1)  
end

function M:userIceDetail(data,req_data)

    local uiElemsBinder = self.uiElemsBinder
    local ice_data = self.summerLiveModel:GetIceData()
    if ice_data then
        uiElemsBinder.goodsNumTxt.text = ice_data.iceNum
        uiElemsBinder.juanNumTxt.text = ice_data.couponNum
        local status = ice_data.status
        self:CleanCountDownTimer()
        if status == TaskStatus.Todo or status == TaskStatus.Received then
            --没在做
            -- local 冰激凌分粉是否足够
            local is_eno_goods = ice_data.iceNum >= min_num_goods
            uiElemsBinder.arrow:SetActive(is_eno_goods)
            uiElemsBinder.createBtn:SetActive(true)
            uiElemsBinder.fasterBtn:SetActive(false)
            uiElemsBinder.doneBtn:SetActive(false)
            uiElemsBinder.timeNode:SetActive(false)
            uiElemsBinder.doningBtn:SetActive(false)
        elseif status == TaskStatus.Doing then
            --正在制作
            uiElemsBinder.arrow:SetActive(false)
            uiElemsBinder.createBtn:SetActive(false)
     
            if ice_data.couponNum > 0 then
                uiElemsBinder.fasterBtn:SetActive(true)
            else
                uiElemsBinder.fasterBtn:SetActive(false)
            end
            uiElemsBinder.doneBtn:SetActive(false)
            uiElemsBinder.timeNode:SetActive(true)
            uiElemsBinder.doningBtn:SetActive(true)
            --开始计时
            self.leftTime = ice_data.left
            uiElemsBinder.lessTime.text = get_time_str(self.leftTime)
            if self.leftTime > 0 then
                self.ice_doing_timer = self.timerTable:Append(function()
                    if self.leftTime < 0 then
                        self.ice_doing_timer:Stop()
                        --倒计时完成--请求一次
                        self.summerLiveModel:userIceDetail(self.activity_data.activityId)
                        self.summerLiveModel:liveRedPoint(self.activity_data.activityId)
                    end
                    self.leftTime = self.leftTime - 1
                    uiElemsBinder.lessTime.text = get_time_str(self.leftTime)
                end,1,-1)
            end
        elseif status == TaskStatus.Finish then

            uiElemsBinder.doneBtn:SetActive(true)
            uiElemsBinder.arrow:SetActive(false)
            uiElemsBinder.createBtn:SetActive(false)
            uiElemsBinder.fasterBtn:SetActive(false)
            uiElemsBinder.timeNode:SetActive(false)
            uiElemsBinder.doningBtn:SetActive(false)
        end
        self:RefreshTxtTip()
    end
end

function M:CleanCountDownTimer()
 
    if  self.ice_doing_timer ~= nil then
        self.ice_doing_timer:Stop()
        self.ice_doing_timer = nil
    end
end

function M:makeIce(data,req_data)
    --快速创建提示框打开没？
    local is_open_ice_tip = UIHelper.IsViewShow(UIViewDef.IceCreamTip)
    local activity_id = self.activity_data.activityId
    if is_open_ice_tip == false then
        self.summerLiveModel:userIceDetail(self.activity_data.activityId)
    else
        --直接领取不展示蛋糕了
        self.summerLiveModel:receiveIceAward(activity_id)
    end
    self.summerLiveModel:liveRedPoint(activity_id)
end

function M:receiveIceAward(data,req_data)

    local awards = {}
    awards[1] = {itemID = 10015, num = 1, category = 0}
    CommonHelper.ShowReward(awards)
    self.summerLiveModel:userIceDetail(self.activity_data.activityId)
    self.summerLiveModel:liveRedPoint(self.activity_data.activityId)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
