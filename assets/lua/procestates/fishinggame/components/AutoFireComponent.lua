InternalEvt.SET_AUTO_SHOT = "SET_AUTO_SHOT"
InternalEvt.SET_FREE_AUTO_SHOT = "SET_FREE_AUTO_SHOT"

local AutoFireComponent = class()

function AutoFireComponent:Init()
    local tmpCtrlMgr = GameModules.CtrlMgr
    self.battleCtrlCache = tmpCtrlMgr:GetCtrl(ECtrlType.Battle)
    self.autoFireModelCache = GameModules.ModelMgr:GetModel(EModelType.AutoFire)
    self.isAutoFireByOper = false
    self.isAutoFire = false
    self.isFreeAutoFireByOper = false
    self.isFreeAutoFire = false
end

function AutoFireComponent:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.c2s_req_start_auto_fire, self.OnNetEvtReqStartAutoFire)
    Event.AddSelfListener(self, NetEvt.c2s_req_stop_auto_fire, self.OnNetEvtReqStopAutoFire)
    Event.AddSelfListener(self, NetEvt.s2c_push_stop_auto_fire, self.OnNetEvtPushStopAutoFire)
    Event.AddSelfListener(self, NetEvt.s2c_push_pay_auto_fire_end, self.OnNetEvt_s2c_push_pay_auto_fire_end)

    Event.AddSelfListener(self, InternalEvt.SET_FREE_AUTO_SHOT, self.OnInnerEvtSetFreeAutoFire)
    Event.AddSelfListener(self, InternalEvt.SET_AUTO_SHOT, self.OnInnerEvtSetAutoFire)
end

function AutoFireComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function AutoFireComponent:Release()
    self.battleCtrlCache = nil
    self.autoFireModelCache = nil

    if self.freeAutoFireCountdownTimer ~= nil then
        self.freeAutoFireCountdownTimer:Stop()
        self.freeAutoFireCountdownTimer = nil
    end
end

function AutoFireComponent:Update()
    -- 是否禁止自动
    local tmpIsForbitAuto = false

    repeat
        if self.battleCtrlCache:IsForbitShot() then
            tmpIsForbitAuto = true
            break
        end

        local tmpSkillModel = GameModules.ModelMgr:GetModel(EModelType.Skill)

        if tmpSkillModel:IsSelfSkillPlaying(EnumDefine.ESkillType.lock) then
            tmpIsForbitAuto = true
            break
        end
    until true

    if tmpIsForbitAuto then
        if self.isAutoFire then
            self:SetAutoFire(false)
        elseif self.isFreeAutoFire then
            self:SetFreeAutoFire(false)
        end
    else
        if self.isAutoFireByOper ~= self.isAutoFire then
            self:SetAutoFire(self.isAutoFireByOper)
        elseif self.isFreeAutoFireByOper ~= self.isFreeAutoFire then
            self:SetFreeAutoFire(self.isFreeAutoFireByOper)
        end
    end
end

function AutoFireComponent:OnInnerEvtSetFreeAutoFire(enable)
    if enable == nil then
        return
    end

    self.isFreeAutoFireByOper = enable
end

function AutoFireComponent:OnInnerEvtSetAutoFire(enable)
    if enable == nil then
        return
    end

    self.isAutoFireByOper = enable
end

function AutoFireComponent:OnNetEvtReqStartAutoFire(data)
    local code = data.error_code

    if GameModules.CheckErrorCodeOK(code) then

    else
        CommonHelper.ShowTips(GameModules.ErrorCodeMsg(code))
        self.isAutoFireByOper = false
        self.isFreeAutoFireByOper = false
    end
end

function AutoFireComponent:OnNetEvtReqStopAutoFire(data)
    local code = data.error_code

    if not GameModules.CheckErrorCodeOK(code) then
    end
end

-- 停止自动开炮(付费到期)
function AutoFireComponent:OnNetEvtPushStopAutoFire(data)
    self.isAutoFireByOper = false
    self.isFreeAutoFireByOper = false
end

-- 推送付费自动发炮时间
function AutoFireComponent:OnNetEvt_s2c_push_pay_auto_fire_end()
    self.isAutoFireByOper = false
end

function AutoFireComponent:SetAutoFire(enable)
    if self.isAutoFire == enable then
        return
    end

    self.isAutoFire = enable
    self.battleCtrlCache:SetAutoFire(enable)

    if enable then
        self.autoFireModelCache:ReqAutoFire()
    else
        self.autoFireModelCache:ReqStopAutoFire()
    end
end

function AutoFireComponent:SetFreeAutoFire(enable)
    if self.isFreeAutoFire == enable then
        return
    end

    self.isFreeAutoFire = enable
    self.battleCtrlCache:SetFreeAutoFire(enable)

    if enable then
        self.autoFireModelCache:ReqAutoFire()
        local tmpRemainTime = self.autoFireModelCache:GetFreeRemainTime()

        self.freeAutoFireCountdownTimer = Timer.New(function()
            tmpRemainTime = tmpRemainTime - 1
            self.autoFireModelCache:SetFreeRemainTime(tmpRemainTime)

            if tmpRemainTime <= 0 then
                self.isFreeAutoFireByOper = false
                self:SetFreeAutoFire(false)
            end
        end, 1, -1):Start()
    else
        self.autoFireModelCache:ReqStopAutoFire()

        if self.freeAutoFireCountdownTimer ~= nil then
            self.freeAutoFireCountdownTimer:Stop()
            self.freeAutoFireCountdownTimer = nil
        end
    end
end

return AutoFireComponent