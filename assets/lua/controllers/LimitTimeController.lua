--[[
    时间限制功能的按钮管理
]]

local Handle = class()
function Handle:ctor(btnGo, limitType, activity_id)
    self.btnGo = btnGo
    self.limitType = limitType
    self.activity_id = activity_id
    self.elemsBinder = CommonHelper.GetUIElemBinder(btnGo)
    if self.elemsBinder.countDownTxt == nil then
        logError("countDownTxt is nil limitType:%s,activity_id:%s,btnGo:%s", limitType, activity_id, btnGo.name)
    end
    self:Init()
    self:Process()
end

function Handle:Destroy()
    Event.RemoveSelfListener(self)
    if self.end_time_timer ~= nil then
        self.end_time_timer:Stop()
        self.end_time_timer = nil
    end
end

function Handle:OnSvrDataUpdate()
    self:Process()
end

function Handle:OnSecTimer()
    self.left_time = self.left_time - 1
    if self.left_time <= 0 then
        self.end_time_timer:Stop()
        self.end_time_timer = nil
        self.btnGo:SetActive(false)
    end
    self:UpdateTime()
end

function Handle:UpdateTime()
    -- if self.elemsBinder.countDownTxt == nil then
    --     logError("countDownTxt is nil limitType:%s,activity_id:%s,btnGo:%s", self.limitType, self.activity_id, self.btnGo.name)
    -- end
    self.elemsBinder.countDownTxt.text = DateUtil.TimeToStringChina(self.left_time)
end

function Handle:Init()
    if self.limitType ~= nil then
        self:InitWithLimitType()
    elseif self.activity_id ~= nil then
        self:InitWithActivityID()
    else
        logError("limitType and activity_id is nil")
    end
end

function Handle:InitWithLimitType()
    local limitType = self.limitType
    
    --注册各个模块的事件
    if limitType == ELimitTimeType.GrowUp then
        Event.AddSelfListener(self, NetEvt.s2c_push_grow_up_activity, self.OnSvrDataUpdate)
    end
end

function Handle:InitWithActivityID()
    local activity_id = self.activity_id
    if activity_id == const.activity_id.topup_giveup_same then
        --白送50元
    end
end

function Handle:SetEndTime(end_time)
    if self.end_time_timer ~= nil then
        self.end_time_timer:Stop()
        self.end_time_timer = nil
    end
    if end_time == nil then
        self.btnGo:SetActive(false)
        return
    end
    self.end_time = end_time
    if self.end_time > 0 then
        local svrTimeModel = GameModules.ModelMgr:GetModel(EModelType.SrvTime)
        self.svrTimeModel = svrTimeModel
        local left_time = self.end_time - svrTimeModel:GetCurrentTime()
        if left_time > 0 then
            self.left_time = left_time
            self.end_time_timer = Timer.New(self.OnSecTimer, 1, left_time + 1, false, self)
            self.end_time_timer:Start()
            self.btnGo:SetActive(true)
            self:UpdateTime()
        else
            self.btnGo:SetActive(false)
        end
    else
        self.btnGo:SetActive(false)
    end
end

function Handle:Process()
    if self.limitType ~= nil then
        self:ProcessWithLimitType()
    elseif self.activity_id ~= nil then
        self:ProcessWithActivityID()
    else
        logError("limitType and activity_id is nil")
    end
end

function Handle:ProcessWithLimitType()
    local limitType = self.limitType
    local end_time
    if limitType == ELimitTimeType.GrowUp then
        end_time = GameModules.ModelMgr:GetModel(EModelType.ActivityGrowUp):GetEndTime()
    else
        logError("not process limitType:%s", limitType)
    end
    
    self:SetEndTime(end_time)
end

function Handle:ProcessWithActivityID()
    local activity_id = self.activity_id
end


local M = class()

function M:ctor()
    self.handles = {}
end

function M:Regist(btnGo, limitType)
    local handle = self.handles[btnGo]
    if handle ~= nil then
        logError("handle is not nil limitType:%s", limitType)
        return
    end

    handle = Handle.new(btnGo, limitType)
    self.handles[btnGo] = handle

    return handle
end

function M:RegistActivity(btnGo, activity_id)
    local handle = self.handles[btnGo]
    if handle ~= nil then
        logError("RegistActivity is not nil activity_id:%s", activity_id)
        return
    end

    handle = Handle.new(btnGo, nil, activity_id)
    self.handles[btnGo] = handle

    return handle
end

function M:UnRegist(h)
    if h == nil then
        logError("h is nil")
        return
    end
    self.handles[h.btnGo] = nil
    h:Destroy()
end


return M