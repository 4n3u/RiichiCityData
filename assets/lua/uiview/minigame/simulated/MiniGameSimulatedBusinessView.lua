--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/17 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local ProgrammeTable = require "UIView/MiniGame/Simulated/ProgrammeTable"
local AttrStatusToolbar = require "UIView/MiniGame/Simulated/AttrStatusToolbar"
local RealEstateCmp = require "UIView/MiniGame/Simulated/RealEstateCmp"
local ActivityCmp = require "UIView/MiniGame/Simulated/ActivityCmp"
local TravelCmp = require "UIView/MiniGame/Simulated/TravelCmp"
local JobCmp = require "UIView/MiniGame/Simulated/JobCmp"
local AmusementCmp = require "UIView/MiniGame/Simulated/AmusementCmp"
local InvestmentCmp = require "UIView/MiniGame/Simulated/InvestmentCmp"
local StockMarketCmp = require "UIView/MiniGame/Simulated/StockMarketCmp"
local FortuneCmp = require "UIView/MiniGame/Simulated/FortuneCmp"

local M = class(UIViewBase)

--玩法类型
local SimulatedType = {
    Job         = 1,
    Amusement   = 2,
    Investment  = 3,
    StockMarket = 4,
    Fortune     = 5,
    RealEstate  = 6,
    Travel      = 7,
    Activity    = 8,
}

--运筹帷幄 游戏配置
local SGameConfigMake = {
    {
        type = SimulatedType.Job,
        ins = JobCmp,
        root = "jobNode",
    },
    {
        type = SimulatedType.Amusement,
        ins = AmusementCmp,
        root = "amusementNode",
    },
    {
        type = SimulatedType.Investment,
        ins = InvestmentCmp,
        root = "investmentNode",
    },
    {
        type = SimulatedType.StockMarket,
        ins = StockMarketCmp,
        root = "stockMarketNode",
    },
    {
        type = SimulatedType.Fortune,
        ins = FortuneCmp,
        root = "fortuneNode",
    }
}

--混迹社会 游戏配置
local SGameConfigCost = {
    {
        type = SimulatedType.RealEstate,
        ins = RealEstateCmp,
        root = "realEstateNode",
    },
    {
        type = SimulatedType.Travel,
        ins = TravelCmp,
        root = "travelNode",
    },
    {
        type = SimulatedType.Activity,
        ins = ActivityCmp,
        root = "activityNode",
    }
}

local tab_clolors = {
    Color.New(81/255, 86/255, 130/255, 1),
    Color.New(1, 1, 1, 1),
}
local TimerTable = require "Common/TimerTable"

local EventType = nil

local act_bgm_music = "mini_game_main"
local act_bgm_music2 = "magic_realm_bgm"
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.magicRealmModel = GameModules.ModelMgr:GetModel(EModelType.MagicRealmModel)
    self.simulatedModel = GameModules.ModelMgr:GetModel(EModelType.SimulatedModel)
    self.programmeTable = ProgrammeTable.new(uiElemsBinder.programmerNode,self)
    self.attrStatusToolbar = AttrStatusToolbar.new(uiElemsBinder.attrBar,self)
    self.instance_list = {} 
    self.cur_select_make = nil
    self.cur_select_cost = nil
    self.activity_id = nil
    self.root_tabs = MultiToggleComp.new(uiElemsBinder.root_tabs, 1, tab_clolors, self.OnRootTabChange, self)
    self.sub_tabs1 = MultiToggleComp.new(uiElemsBinder.sub_tabs1, 1, tab_clolors, self.OnSubTabChangeMake, self)
    self.sub_tabs2 = MultiToggleComp.new(uiElemsBinder.sub_tabs2, 1, tab_clolors, self.OnSubTabChangeCost, self)
    EventType = self.simulatedModel:GetEventType()
    self.timerTable = nil
    self.showerTable = nil

    --判断是否需要过场
    local need_pass = self.simulatedModel:GetShowPass()
    if need_pass then
        if self.uiElemsBinder.effGo then
            self.uiElemsBinder.effGo:SetActive(true)
        end
    end
    self.simulatedModel:SetNeedPass(false)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.showerTable = TimerTable.new()
    self.programmeTable:Reset()
    self.attrStatusToolbar:Reset()
    self:OnGameSimsUserInfo()
    self:OnGameSimsAdultInfo(nil,nil,true)
    self.simulatedModel:gameSimsUserInfo()
    self.simulatedModel:gameSimsAdultInfo()
    self:PlayActBGM()
    self.showerTable:Append(function ()
        if self.uiElemsBinder.effGo then
            self.uiElemsBinder.effGo:SetActive(false)
        end
    end,2,1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --UI事件
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    --界面状态事件
    Event.AddSelfListener(self, InternalEvt.simulated_day_close, self.OnSimulatedDayClose)
    Event.AddSelfListener(self, InternalEvt.simulated_result_close, self.OnSimulatedResultClose)
    Event.AddSelfListener(self, InternalEvt.simulated_settlement_close, self.OnSimulatedSettlementClose)
    --网络事件
    Event.AddSelfListener(self, InternalEvt.gameSimsUserInfo, self.OnGameSimsUserInfo)
    Event.AddSelfListener(self, InternalEvt.gameSimsAdultInfo, self.OnGameSimsAdultInfo)
    Event.AddSelfListener(self, InternalEvt.gameSimsApplyJob, self.OnGameSimsApplyJob)
    Event.AddSelfListener(self, InternalEvt.gameSimsPastimeCost, self.OnGameSimsPastimeCost)
    Event.AddSelfListener(self, InternalEvt.gameSimsPastimeSelect, self.OnGameSimsPastimeSelect)
    Event.AddSelfListener(self, InternalEvt.gameSimsInvestCost, self.OnGameSimsInvestCost)
    Event.AddSelfListener(self, InternalEvt.gameSimsInvestSelect, self.OnGameSimsInvestSelect)
    Event.AddSelfListener(self, InternalEvt.gameSimsStockOpen, self.OnGameSimsStockOpen)
    Event.AddSelfListener(self, InternalEvt.gameSimsStockTrade, self.OnGameSimsStockTrade)
    Event.AddSelfListener(self, InternalEvt.gameSimsLuckBet, self.OnGameSimsLuckBet)
    Event.AddSelfListener(self, InternalEvt.gameSimsHouseTrade, self.OnGameSimsHouseTrade)
    Event.AddSelfListener(self, InternalEvt.gameSimsVehicleTrade, self.OnGameSimsVehicleTrade)
    Event.AddSelfListener(self, InternalEvt.gameSimsVisitRole, self.OnGameSimsVisitRole)
    Event.AddSelfListener(self, InternalEvt.gameSimsEndToday, self.OnGameSimsEndToday)
    Event.AddSelfListener(self, InternalEvt.gameSimsStartCareer, self.OnGameSimsStartCareer)

    Event.AddSelfListener(self, InternalEvt.simulated_choose_call, self.OnSimulatedChooseCall)
    Event.AddSelfListener(self, NetEvt.cmd_activity_game_sims_attr_change, self.OnAttrValChange)
    Event.AddSelfListener(self, NetEvt.cmd_activity_game_sims_schedule_add, self.OnScheduleAdd)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    Event.Brocast(InternalEvt.simulated_game_close)
end

function M:OnRootTabChange(idx,pre_idx)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.gameNode1:SetActive(idx == 1)
    uiElemsBinder.gameNode2:SetActive(idx == 2)
    if idx == 1 then
        if self.cur_select_make == nil then
            self:OnSubTabChangeMake(1)
            self.sub_tabs1:SetSelect(1)
        end
    end
    if idx == 2 then
        if self.cur_select_cost == nil then
            self:OnSubTabChangeCost(1)
            self.sub_tabs2:SetSelect(1)
        end 
    end
end

function M:OnSubTabChangeMake(idx,pre_idx)
    local cfg = SGameConfigMake[idx]
    local ins = self:GetOrCreateIns(cfg)
    ins:Active()
    if self.cur_select_make then
        self.cur_select_make:DisActive()
    end
    self.cur_select_make = ins
end

function M:OnSubTabChangeCost(idx,pre_idx)
    local cfg = SGameConfigCost[idx]
    local ins = self:GetOrCreateIns(cfg)
    ins:Active()
    if self.cur_select_cost then
        self.cur_select_cost:DisActive()
    end
    self.cur_select_cost = ins
end

--界面销毁
function M:OnDestroy()
    for _,ins in pairs(self.instance_list or {}) do
        ins:Destroy()
    end
    self.instance_list = {}
    self.programmeTable:Destroy()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.showerTable then
        self.showerTable:Clear()
        self.showerTable = nil
    end
end

function M:OnClickClose()
    self:Close()
    self:PlayDefaultBGM()
end

function M:OnClickHome()
    self:Close()
    self:PlayDefaultBGM()
end

function M:PlayDefaultBGM()
    --播放正常bgm
    local bg_name = act_bgm_music2
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_minigame, bg_name, SoundType.back, true)
    end     
end

function M:PlayActBGM()
    local bg_name = act_bgm_music
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_minigame, bg_name, SoundType.back, true)
    end     
end


-----ParentFunc------------------------------------------------------

function M:GetOrCreateIns(cfg)
    --创建或者取得ins
    local ins = self.instance_list[cfg.type]
    if ins == nil then
        --创建一个ins
        local uiElemsBinder = self.uiElemsBinder
        local go = uiElemsBinder[cfg.root]
        ins = cfg.ins.new()
        ins:Create(go,self,cfg.type)
        local aim_data = self:GetAimData(cfg.type)
        if aim_data then
            ins:Init(aim_data)
        end
        self.instance_list[cfg.type] = ins
    end
    return ins
end

function M:GetAimData(ins_type)

    if ins_type == nil then
        return 
    end
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return
    end
    --投资
    if ins_type == SimulatedType.Investment then
        return business_data.invest
    end
    --工作
    if ins_type == SimulatedType.Job then
        return business_data.jobs
    end

    --娱乐
    if ins_type == SimulatedType.Amusement then
        return business_data.pastimes
    end

    --股票
    if ins_type == SimulatedType.StockMarket then
        return business_data.stocks
    end

    --运势
    if ins_type == SimulatedType.Fortune then
        return business_data.luck
    end

    --房产
    if ins_type == SimulatedType.RealEstate then
        return business_data.houses
    end

    --出行
    if ins_type == SimulatedType.Travel then
        return business_data.vehicles
    end

    --活动
    if ins_type == SimulatedType.Activity then
        return business_data.visitActivity
    end 

    return nil
end

function M:GetIns(ins_type)
    local ins = self.instance_list[ins_type]
    return ins
end

function M:GetAttrTypeConfig()
    local cfg = self.simulatedModel:GetAttrTypeConfig()
    return cfg
end

function M:GetAttrType()
    local types = self.simulatedModel:GetAttrType()
    return types
end

function M:GetAttrVal(id)
    local val = self.simulatedModel:GetAttrVal(id)
    return val
end

function M:GetAttrDes(attrs,flag)
    local str = self.simulatedModel:GetAttrDescStr(attrs,flag)
    return str
end

function M:GetRoleHeadSprite(role_id,skin_id,model)
    local spr = UIHelper.LoadBigHead(role_id,skin_id,model,self.uiResLoaderCmptCache)
    return spr 
end

function M:GetCurJobId()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return
    end
    return business_data.jobId
end

function M:GetInvestCost()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return
    end
    return business_data.investCost[1]
end


function M:GetOpenTime()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0 
    end
    return business_data.stockOpenAt
end

--剩余天数
function M:GetLessDay()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return
    end
    return business_data.leftDays
end

--剩余下注次数
function M:GetLessFortuneTimes()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0
    end
    return business_data.leftBetTimes
end

function M:GetMaxFortuneTimes()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0
    end
    return business_data.maxBetTimes
end

--剩余房屋买卖次数
function M:GetLessRealEstateTimes()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0
    end
    return business_data.leftHouseTradeTimes
end

function M:GetMaxRealEstateTimes()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0
    end
    return business_data.maxHouseTradeTimes
end

--剩余交通工具买卖次数
function M:GetLessTravelTimes()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0
    end
    return business_data.leftVehicleTradeTimes
end

function M:GetMaxTravelTimes()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0
    end
    return business_data.maxVehicleTradeTimes
end

--剩余股票交易次数
function M:GetLessStockTimes()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0
    end
    return business_data.leftStockTradeTimes
end

function M:GetMaxStockTimes()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0
    end
    return business_data.maxStockTradeTimes
end

--剩余拜访次数
function M:GetLessVisitTimes()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0
    end
    return business_data.leftVisitTimes
end
function M:GetMaxVisitTimes()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0
    end
    return business_data.maxVisitTimes
end

--剩余应聘次数
function M:GetLessApplyJobTimes()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0
    end
    return business_data.leftApplyTimes
end

function M:GetMaxApplyJobTimes()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0
    end
    return business_data.maxApplyTimes
end

function M:GetAttrName(id)
    local name = self.simulatedModel:GetAttrName(id)
    return name
end

function M:GetRumorId()
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return 0
    end
    return business_data.stockEventId
end

function M:GetRoleAldPlaySound(role_id)
    local flag = self.simulatedModel:GetRoleSoundAldPlay(role_id)
    return flag
end

function M:SetRoleSoundAldPlay(role_id)
    self.simulatedModel:SetRoleSoundAldPlay(role_id)
end

---各种操作--------------------------------------------------
function M:DoStockOpen()
    self.simulatedModel:gameSimsStockOpen()
end

--度过一天
function M:DoEndDayCtrl()
    self.simulatedModel:gameSimsEndToday()
end

--股票操作
function M:DoStockCtrl(stockId,amount,isSell)
    self.simulatedModel:gameSimsStockTrade(stockId,amount,isSell)
end

--房屋买卖
function M:DoHouseCtrl(houseId,isSell)
    self.simulatedModel:gameSimsHouseTrade(houseId,isSell)
end

--交通工具买卖
function M:DoTravelCtrl(vehicleId,isSell)
    self.simulatedModel:gameSimsVehicleTrade(vehicleId,isSell)
end

--朋友拜访
function M:DoVisitCtrl(placeId,roleId)
    self.simulatedModel:gameSimsVisitRole(placeId,roleId)
end

--运势下注
function M:DoFortuneCtrl(luckId)
    self.simulatedModel:gameSimsLuckBet(luckId)
end

--投资操作
function M:DoInvestmentCtrl(investId,actId)
    self.simulatedModel:gameSimsInvestCost(investId,actId)
end

--娱乐操作
function M:DoAmusementCtrl(pastimeId)
    self.simulatedModel:gameSimsPastimeCost(pastimeId)
end

--工作应聘
function M:DoJobCtrl(jobId)
    self.simulatedModel:gameSimsApplyJob(jobId)
end

---属性变化展示
function M:ShowAttrTip(data)
    if data == nil then
        return 
    end
    -- CommonHelper.ShowTips("属性变化提示。。。。")
end

--加载图标
function M:LoadSimulatedIcon(spr_name)
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MiniGameSimulatedIcon", spr_name)
    return spr
end

--加载图片
function M:LoadSprite(floder,spr_name)
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr(floder, spr_name)
    return spr
end

---NetEvent-----------------------------------------------------------

function M:OnGameSimsUserInfo(data,req_data)
    local user_info_data = self.simulatedModel:GetUserInfoDate()
    if user_info_data == nil then
        return
    end
    --刷新所有属性
    self.attrStatusToolbar:Refresh(user_info_data.attrs)
end

function M:OnGameSimsAdultInfo(data,req_data,use_local)
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return
    end
    --日程信息
    if business_data.schedules == nil then
        return 
    end

    if self.cur_select_make == nil then
        self.timerTable:Append(function()
            self.root_tabs:SetSelect(1)
            self:OnRootTabChange(1)
        end,0,1)
    end

    self.programmeTable:Init(business_data.schedules)
    self.attrStatusToolbar:RefreshDay()
    for _,ins in pairs(self.instance_list or {}) do
        ins:RefreshTimes()
    end

    --股票刷新一次
    local stock_ins = self:GetIns(SimulatedType.StockMarket)
    if stock_ins then
        local ins_data = self:GetAimData(SimulatedType.StockMarket)
        stock_ins:Refresh(ins_data)
    end

    --工作刷新
    local job_ins = self:GetIns(SimulatedType.Job)
    if job_ins then
        job_ins:Refresh()
    end
    --
    local aim_event_data = nil
    local aim_event_req = nil
    local aim_type = nil
    if business_data.pastimeId ~= 0 and use_local == nil then
        --是否有未完成的娱乐时间
        local aim_id =  business_data.pastimeId
        local pastimes = business_data.pastimes
        for k,v in pairs(pastimes or {}) do
            if v.pastimeId == aim_id then
                aim_event_data = v.eventList[#v.eventList]
                aim_event_req = {pastimeId = v.pastimeId}
                aim_type = 1
                break
            end
        end
    end

    if business_data.investId ~= 0 and use_local == nil then
        --是否有未完成的投资
        local aim_id = business_data.investId
        local act_id = business_data.investActId
        local invest = business_data.invest
        local is_find = false
        for k,v in pairs(invest or {}) do
            if v.investId == aim_id then
                for k, act in pairs(v.acts or {}) do
                    if act.actId == act_id then
                        aim_event_data = act.eventList[#act.eventList]
                        aim_event_req = {investId = v.investId,actId = act.actId}
                        is_find = true
                        aim_type = 2
                        break
                    end
                end
            end

            if is_find then
                break
            end
        end
    end

    if aim_event_data and aim_event_req then
        if aim_event_data.eventType == EventType.Select then
            UIHelper.ShowView(UIViewDef.MiniGameSimulatedChoose,GameStage.TianHeTravel,aim_event_data,aim_event_req)
        else
            UIHelper.ShowView(UIViewDef.MiniGameSimulatedResult,GameStage.TianHeTravel,aim_event_data,aim_event_req)
        end
        --执行选中
        if aim_type == 1 then
            self.sub_tabs1:SetSelect(2)
            self:OnSubTabChangeMake(2)
        else
            self.sub_tabs1:SetSelect(3)
            self:OnSubTabChangeMake(3)
        end
    end
end

--应聘工作
function M:OnGameSimsApplyJob(data,req_data)
    local job_ins = self:GetIns(SimulatedType.Job)
    job_ins:Refresh()
    self:PlayJobSoundEffect()

end

--娱乐触发事件
function M:OnGameSimsPastimeCost(data,req_data)
    if data and data[1] then
        local aim_data = data[1]
        if aim_data.eventType == EventType.Select then
            UIHelper.ShowView(UIViewDef.MiniGameSimulatedChoose,GameStage.TianHeTravel,aim_data,req_data)
        else
            UIHelper.ShowView(UIViewDef.MiniGameSimulatedResult,GameStage.TianHeTravel,aim_data,req_data)
        end
    end
end

--娱乐触发事件选择
function M:OnGameSimsPastimeSelect(data,req_data)
    UIHelper.HideView(UIViewDef.MiniGameSimulatedChoose)
    UIHelper.HideView(UIViewDef.MiniGameSimulatedResult)
    if data and data[1] then
        local aim_data = data[1]
        if aim_data.eventType == EventType.Select then
            UIHelper.ShowView(UIViewDef.MiniGameSimulatedChoose,GameStage.TianHeTravel,aim_data,req_data)
        else
            UIHelper.ShowView(UIViewDef.MiniGameSimulatedResult,GameStage.TianHeTravel,aim_data,req_data)
        end
    end
end

--投资消费
function M:OnGameSimsInvestCost(event_datas,req_data)
    --触发事件
    if event_datas and #event_datas > 0 then
        local aim_data = event_datas[1]
        if aim_data.eventType == EventType.Select then
            UIHelper.ShowView(UIViewDef.MiniGameSimulatedChoose,GameStage.TianHeTravel,aim_data,req_data)
        else
            UIHelper.ShowView(UIViewDef.MiniGameSimulatedResult,GameStage.TianHeTravel,aim_data,req_data)
        end
    end
end

--投资事件选择
function M:OnGameSimsInvestSelect(data,req_data)
    --属性变化
    UIHelper.HideView(UIViewDef.MiniGameSimulatedChoose)
    UIHelper.HideView(UIViewDef.MiniGameSimulatedResult)
    if data and data[1] then
        local aim_data = data[1]
        if aim_data.eventType == EventType.Select then
            UIHelper.ShowView(UIViewDef.MiniGameSimulatedChoose,GameStage.TianHeTravel,aim_data,req_data)
        else
            UIHelper.ShowView(UIViewDef.MiniGameSimulatedResult,GameStage.TianHeTravel,aim_data,req_data)
        end
    end
end

--开市
function M:OnGameSimsStockOpen(data,req_data)
    --开市
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return
    end
    local stocks_ins = self:GetIns(SimulatedType.StockMarket)
    local stocks_data = business_data.stocks
    if stocks_data then
        stocks_ins:Reset() --先初始化
        stocks_ins:DoStart(stocks_data)
    end
end

--股票交易
function M:OnGameSimsStockTrade(data,req_data)

    local business_data = self.simulatedModel:GetBusinessData()
    local stocks_ins = self:GetIns(SimulatedType.StockMarket)
    local stocks_data = business_data.stocks
    if stocks_data then
        stocks_ins:RefreshDataInfo(stocks_data)
        stocks_ins:InitPrecent()
        stocks_ins:RefreshTimes()
    end
    if req_data and req_data.isSell then
        self:PlayDoneSoundEffect()
    end
end

--运势交易
function M:OnGameSimsLuckBet(is_win,req_data,get_data)
    if is_win and get_data then
        --弹出属性变化
        local str = string.format(i18NStr.act_xmas2023_game_luck_tips_002,get_data.count)
        CommonHelper.ShowTips(str)
        self:PlayDoneSoundEffect()
    end
    
    if not is_win then
        self:PlayLuckFail()
    end
    local fortune_ins = self:GetIns(SimulatedType.Fortune)
    fortune_ins:RefreshTimes()
end

--房屋交易
function M:OnGameSimsHouseTrade(data,req_data,get_data)
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return
    end
    local houses_data = business_data.houses
    local real_estate_ins = self:GetIns(SimulatedType.RealEstate)
    if real_estate_ins and houses_data then
        real_estate_ins:Refresh(houses_data)
    end

    if get_data then
        --这里是各种属性变化
        self:ShowAttrTip(get_data)
    end
    self:PlayDoneSoundEffect()
end

--出行交易
function M:OnGameSimsVehicleTrade(data,req_data,get_data)
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return
    end
    local travel_data = business_data.vehicles 
    local travel_ins = self:GetIns(SimulatedType.Travel)
    if travel_data and travel_ins then
        travel_ins:Refresh(travel_data)
    end
    if get_data then
        self:ShowAttrTip(get_data)
    end
    self:PlayDoneSoundEffect()
end

--活动拜访
function M:OnGameSimsVisitRole(data,req_data,get_data)
    local business_data = self.simulatedModel:GetBusinessData()
    if business_data == nil then
        return
    end
    local visit_data = business_data.visitActivity
    local activity_ins = self:GetIns(SimulatedType.Activity)
    if visit_data and activity_ins then
        activity_ins:Refresh(visit_data)
        self.showerTable:Append(function ()
            activity_ins:ShowSuccessTip(req_data)
        end,0,1)
    end
end

--结束一天了
function M:OnGameSimsEndToday(data,req_data)
    --各个模块执行结束一天操作
    for _,ins in pairs(self.instance_list or {}) do
        ins:PassDay()
    end
    UIHelper.ShowView(UIViewDef.MiniGameSimulatedDayEnd,data)
    self.simulatedModel:gameSimsUserInfo()
    self.simulatedModel:gameSimsAdultInfo()
end

function M:OnGameSimsStartCareer(data,req_data)
    if req_data.stage == GameStage.Settlement then
        self.showerTable:Append(function ()
            self:Close()
            UIHelper.ShowView(UIViewDef.MiniGameSimulatedSettlement)
        end,0,1)
    elseif req_data.stage == GameStage.QueShiTravel then
        self.showerTable:Append(function ()
            self:Close()
            UIHelper.ShowView(UIViewDef.MiniGameSimulatedStory,GameStage.QueShiTravel)
        end,0,1)
    end
end

function M:OnSimulatedChooseCall(stage,event_data,event_id,req_data)
    if stage == GameStage.TianHeTravel then
        if req_data.investId then
            --投资行为
            self.simulatedModel:gameSimsInvestSelect(req_data.investId,req_data.actId,event_id)
        end
        if req_data.pastimeId then
            --娱乐行为
            self.simulatedModel:gameSimsPastimeSelect(req_data.pastimeId,event_id)
        end
    end
end

function M:OnAttrValChange(attrs)
    --刷新所有属性
    local user_info_data = self.simulatedModel:GetUserInfoDate()
    if user_info_data == nil then
        return
    end
    --刷新所有属性值
    self.attrStatusToolbar:Refresh(user_info_data.attrs)
end

function M:OnScheduleAdd(schedules)
    if schedules and #schedules > 0 then
        if self.programmeTable == nil then
            return 
        end
        --加入新通知
        self.programmeTable:PushList(schedules)
    end
end

function M:OnSimulatedDayClose()
    -- 看今天是否结束了
    local end_day_data = self.simulatedModel:GetEndDayData()
    if end_day_data == nil then
        return
    end
    if end_day_data.leftDays <= 0 then
        if end_day_data.canJoinMatch then
            self.simulatedModel:gameSimsStartCareer(GameStage.QueShiTravel)
        else
            self.simulatedModel:gameSimsStartCareer(GameStage.Settlement)
        end
    end
end

function M:OnSimulatedResultClose(stage,event_id,req_data)
    --选择结果界面关闭了
    if req_data and req_data.investId then
        --投资行为
        self.simulatedModel:gameSimsInvestSelect(req_data.investId,req_data.actId,nil)
    end
    if req_data and req_data.pastimeId then
        --娛樂
        self.simulatedModel:gameSimsPastimeSelect(req_data.pastimeId,nil)
    end
end

function M:OnSimulatedSettlementClose()
    self:Close()
end

function M:PlayDoneSoundEffect()
    SoundManager.PlayWithPath(EResType.Audios_minigame,"money",SoundType.UIBg)
end

function M:PlayJobSoundEffect()
    SoundManager.PlayWithPath(EResType.Audios_minigame,"success",SoundType.UIBg)
end

function M:PlayLuckFail()

    SoundManager.PlayWithPath(EResType.Audios_minigame,"tanqi",SoundType.UIBg)
end
----------------------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    for _,ins in pairs(self.instance_list or {}) do
        ins:UpdateLanguage()
    end
    --更新多语言
    self.attrStatusToolbar:UpdateLanguage()
    self.programmeTable:UpdateLanguage()
    local tab_roots = {
        i18NStr.act_xmas2023_game_money_btn,
        i18NStr.act_xmas2023_game_play_btn
    }
    self.root_tabs:UpdateName(tab_roots)
    local tab_names1 = {
        i18NStr.act_xmas2023_game_work_btn,
        i18NStr.act_xmas2023_game_playgame_btn,
        i18NStr.act_xmas2023_game_invest_btn,
        i18NStr.act_xmas2023_game_stock_btn,
        i18NStr.act_xmas2023_game_luck_btn
    }
    local tab_names2 = {
        i18NStr.act_xmas2023_game_house_btn,
        i18NStr.act_xmas2023_game_travel_btn,
        i18NStr.act_xmas2023_game_task_btn
    }
    self.sub_tabs1:UpdateName(tab_names1)
    self.sub_tabs2:UpdateName(tab_names2)
end

return M
