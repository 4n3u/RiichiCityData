--[[
    Copyright(c) LanwuGame
    Creator     : yinzhuo
    Date        : 2020/8/31 17:59:55
    Comment: 心跳相关处理
]]
local ServerConnecter = require "Network/ServerConnecter"
local TimerTable = require "Common/TimerTable"
InternalEvt.GAME_RESUME_FROM_BACKGROUND = "GAME_RESUME_FROM_BACKGROUND"  -- 游戏从后台恢复
InternalEvt.UPDATE_NET_QUALITY = "UPDATE_NET_QUALITY"
InternalEvt.UPDATE_NET_LINE = "UPDATE_NET_LINE"
local M = class()
local Time = Time
local EnumDefine = EnumDefine

--网络消息
local CMD = {}
--此模块使用到的事件定义

local _instance
local IsRun = false
local ping_timer
local send_elapse_time = 0
--进入后台的补偿时间(可以允许有6分钟时间)
local enter_background_time = 0
--初始化
function M:Init()
    _instance = self
    self.pingDelay = 0
    self.enterBackgroundTime = 0--进入后台的时间
    --發送消息后的超時時間，超過此時間就標識為弱網
    self.heart_timer = Timer.New(self.OnHeartTimer, 1, 1, false, self)
    Event.AddSelfListener(self, InternalEvt.CMD_APPLICATION_PAUSE, self.OnApplicationPause)
end

--清理
function M:Release()
    self:StopHeartBeat()
    _instance = nil
    if self.heart_timer ~= nil then
        self.heart_timer:Stop()
        self.heart_timer = nil
    end
    if self.ping_timer ~= nil then
        self.ping_timer:Stop()
        self.ping_timer = nil
    end

    Event.RemoveSelfListener(self)
end

function M:OnHeartTimer()
    self.pingDelay = self.pingDelay + 0.1
    local quality = self:GetNetQuality()
    if self.netQuality ~= quality then
        self.netQuality = quality
        Event.Brocast(InternalEvt.UPDATE_NET_QUALITY, self.netQuality)
    end
end

function M:OnPingTimer()
    if IsRun == true then
        send_elapse_time = send_elapse_time + 1
        --每隔5s发送一次心跳
        if send_elapse_time > 5 then
            self:SendPing()
            send_elapse_time = 0
        end

        --40s未收到网络包 判断为断线
        local lastRcvTime = MessageManager.GetLastRecvTime()
        local recv_elapse_time = Time.realtimeSinceStartup - lastRcvTime - enter_background_time
        if recv_elapse_time > 12 then
            if UIHelper.IsViewShow(UIViewDef.YiMan) then
                -- 如果当时役满界面处于打开状态则暂时不断线
                -- CommonHelper.ShowTips("yiman opening, not reconnect.") -- 这句话是方便测试验证逻辑的，要删掉
                return
            end

            logWarn(
                "------ recvPk timeout ------- cur = %s, last = %s, enter_background_time = %s",
                Time.realtimeSinceStartup,
                lastRcvTime,
                enter_background_time
            )
            AppInfo.CheckBestIPByAverage(true,function (isSuccess,v,delay,max)
                if ServerConnecter.IsConnecting() == false then
                    if isSuccess or max then
                        ServerConnecter.StopConnect()
                        ServerConnecter.ReconnectGame()
                    end
                end
            end);
            
        end
    end
end

--公用方法
--%@modle_public_fun

function M:SendPing()
    MessageManager.SendData(CMDDef.CMDHeartbeat)
    self.heartBeatSendTime = Time.realtimeSinceStartup
    self.heart_timer:Stop()
    self.heart_timer:Reset(self.OnHeartTimer, 0.1, 10, false, self)
    self.heart_timer:Start()
end

function M:StartPing()
    if self.ping_timer ~= nil then
        self.ping_timer:Stop()
    end
    if self.heart_timer ~= nil then
        self.heart_timer:Stop()
    end
    self.ping_timer = Timer.New(self.OnPingTimer, 1, -1, false, self)
    self.ping_timer:Start()
    self.pingDelay = 0
    self.heartBeatSendTime = 0
    self.heartBeatRecvTime = 0
    self.netQuality = EnumDefine.NetQuality.Good
    MessageManager.ResetLastRecvTime()
    Event.Brocast(InternalEvt.UPDATE_NET_QUALITY, self.netQuality)
end

function M:StartHeartBeat()
    IsRun = true
    send_elapse_time = 0
    enter_background_time = 0
    self:StartPing()
end

function M:StopHeartBeat()
    if self.ping_timer ~= nil then
        self.ping_timer:Stop()
        self.ping_timer = nil
    end
    IsRun = false
    enter_background_time = 0
    send_elapse_time = 0
    self.pingDelay = 0
end

function M:OnApplicationPause(pause)
    if IsRun then
        if pause then
            enter_background_time = 60
            self.enterBackgroundTime = os.time();
        else
            if self.enterBackgroundTime > 0 and (os.time() - self.enterBackgroundTime > 20 or not csharp.networkMgr:IsConnected()) then
                ServerConnecter.StopConnect()
                ServerConnecter.ReconnectGame()
            end
            self.enterBackgroundTime = 0;
            -- 从后台回来超过一定时间后需要 清理一下网络消息，主要是在房间的时候，丢弃掉其他玩家子弹、发网， 和出鱼信息。
            -- local elapse_time = os.time() - Network.last_recv_time

            -- if elapse_time >= 5 then
            --     Event.Brocast(InternalEvt.GAME_RESUME_FROM_BACKGROUND)
            -- end
        end
    end
end

function M:GetNetQuality()

    if csharp.Application.internetReachability == csharp.NetworkReachability.NotReachable then
        return EnumDefine.NetQuality.Invalide
    end

    if self.pingDelay == 0 then
        return EnumDefine.NetQuality.Good
    end

    if self.pingDelay <= 0.15 then
        return EnumDefine.NetQuality.Good
    elseif self.pingDelay <= 0.3 then
        return EnumDefine.NetQuality.Fair
    else
        return EnumDefine.NetQuality.Bad
    end
end

--region-----------------------------------------C2S----------------------------
-- 心跳回包
function CMD.CMDRspHeartbeat(data)
    local self = _instance
    if _instance ~= nil then
        --self.heartBeatSendTime = Time.realtimeSinceStartup
        self.heartBeatRecvTime = Time.realtimeSinceStartup
        self.pingDelay = self.heartBeatRecvTime - self.heartBeatSendTime
        local pingDelay = self.pingDelay
        if pingDelay >= 0.3 and pingDelay < 0.7 then
            log("pingDelay %s", pingDelay)
            CommonHelper.GameFlowLog("event_ping_delay", 300)
        end
        if pingDelay >= 0.7 and pingDelay < 1 then
            log("pingDelay %s", pingDelay)
            CommonHelper.GameFlowLog("event_ping_delay", 700)
        end
        if pingDelay >= 1 then
            log("pingDelay %s", pingDelay)
            CommonHelper.GameFlowLog("event_ping_delay", 1000)
        end

        if self.heart_timer ~= nil then
            self.heart_timer:Stop()
        end
        local quality = self:GetNetQuality()
        if self.netQuality ~= quality then
            self.netQuality = quality
            Event.Brocast(InternalEvt.UPDATE_NET_QUALITY, self.netQuality)
        end
    end
    
    enter_background_time = 0
end
--endregion--------------------------------------C2S----------------------------

--region-----------------------------------------S2C----------------------------

--endregion--------------------------------------S2C----------------------------

MessageManager.RegistCMDByName(CMD)
return M
