--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 2020/8/19 16:41:27
    Comment: 黑洞鱼死亡处理
]]
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local CryptoPrefs = csharp.CryptoPrefs
local const = const
local Input = csharp.Input
local Ease = csharp.Ease
local LoopType = csharp.LoopType
local Util = csharp.Util
local PathType = csharp.PathType
local TimerTable = require "Common/TimerTable"
local EVfxGoldSrcType = EnumDefine.EVfxGoldSrcType
local vfx_gold_time = 30

function M:ctor()

end

function M:Init(fish_net, victim, tmpFishBehaviour, is_self, cb_fun)
    self.fish_net = fish_net
    self.victim = victim
    self.fish_heidong = tmpFishBehaviour
    self.is_self = is_self
    self.cb_fun = cb_fun
    self.total_score = 0

    self.fishCamera = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish):GetFish3DCamera()
    self.heidong_pos = self.fish_heidong:GetPosition()
    self.timerTable = TimerTable.new()

    --被吸的列表
    self.attrack_fish_tab = {}
    self.fish_heidong:StopMove(true)
    self.fish_heidong:WaitForDie()

    self:ExeHeidongEffect()
end

function M:Release()
    if self.fish_heidong ~= nil then
        self.fish_heidong:Destroy()
        self.fish_heidong = nil
    end
    self:DestroyXuanWoEffect()

    if self.heidong_cor ~= nil then
        coroutine.stop(self.heidong_cor)
        self.heidong_cor = nil
    end

    CommonHelper.RemoveVfxGoldByUIDAndSrcType(self.fish_net.uid, EVfxGoldSrcType.HeiDong)

    self:InvokeCB()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    self:DestroyAttrackFish()
end

function M:DestroyXuanWoEffect()
    if self.effect_xuanwo_id ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.effect_xuanwo_id)
        self.effect_xuanwo_id = nil
    end
end

function M:InvokeCB()
    if self.cb_fun ~= nil then
        self.cb_fun(self)
        self.cb_fun = nil
    end
end

local function HeidongEffectCor(self)
    local hetun_trans = self.fish_heidong:GetFishTrans()
    local heidong_screen_pos = self.fishCamera:WorldToScreenPoint(self.heidong_pos)

    if self.fish_heidong ~= nil then
        self.fish_heidong:BeKill(true, self.is_self)
        self.fish_heidong = nil
    end

    SoundManager.Play("hdz_dead", SoundType.Fish, false)
    --黑洞旋涡特效
    self.effect_xuanwo_id = GameModules.EffectMgr:PlayEffect(EResType.Effect, "E3D_heidong_001", EffectType.Bg_3D)
    local effect_trans = GameModules.EffectMgr:GetEffectTrans(self.effect_xuanwo_id)
    effect_trans.position = hetun_trans.position
    local tmpLocalPos = effect_trans.localPosition
    tmpLocalPos.z = 0
    effect_trans.localPosition = tmpLocalPos
    
    --1s后开始吸鱼
    coroutine.wait(1)

    local function_penetration_cfg = Configuration.function_penetration[2]
    local penetration_times = function_penetration_cfg.penetration_times
    local penetration_interval = function_penetration_cfg.penetration_interval

    for i = 1, penetration_times do
        if self.is_self then
            self:KillFish(heidong_screen_pos)
        end
        
        if i ~= penetration_times then
            coroutine.wait(penetration_interval)
        end
    end

    --等服务器消息都返回
    coroutine.wait(1)
    self:DestroyXuanWoEffect()

    self.heidong_cor = nil
    CommonHelper.RemoveVfxGoldByUIDAndSrcType(self.fish_net.uid, EVfxGoldSrcType.HeiDong)
end

function M:ExeHeidongEffect()
    self.heidong_cor = coroutine.start(HeidongEffectCor, self)
end

--[[
    黑洞吸鱼 
    heidong_pos:屏幕坐标
]]
function M:KillFish(heidong_pos)
    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    local ScreenBound = DeviceManager.GetScreenBound()
    local fishCamera = self.fishCamera
    local target = {}
    local factor = self.fish_net.factor
    local add = 600

    tmpFishCtrl:LoopFishes(function(v)
        if not v:IsInvalid() and v:GetFishConfig().type == 1 then
            v:PlayHit(true)
            local fish_local_pos = fishCamera:WorldToScreenPoint(v:GetPosition())
            local abc = fish_local_pos.x
            local cdf = fish_local_pos.y
            if heidong_pos.x - add < abc and abc < heidong_pos.x + add then
                if heidong_pos.y - add < cdf and cdf < heidong_pos.y + add then
                    local tmpInfo = {id = v:GetFishConfig().id, tag_id = v:GetFishTagID()}
                    table.insert(target, tmpInfo)
                end
            end
        end
    end)

    local msg = {
        net_type = const.fish_net_type.spec,
        factor = factor,
        fishes = target,
        func_id = self.victim.func_id,
        net_id = self.victim.net_id
    }

    GameModules.ModelMgr:GetModel(EModelType.GameTable):ReqFishNet(msg)
    log("heidong kill fish %s", TableUtil.ToString(msg))
end

--[[
    吸鱼效果
]]
function M:AttractFishEffect(fishBehaviour)
    fishBehaviour:StopMove(true)
    fishBehaviour:WaitForDie()
    local tag_id = fishBehaviour:GetFishTagID()
    local info = {}
    local pos = fishBehaviour:GetPosition()
    local fish_trans = fishBehaviour:GetFishTrans()
    local path = {}
    for i = 1, 16 do
        local rotPos = Util.GetHeiDongPoin(pos, self.heidong_pos, i * 45)
        local disPos =
            Vector3(
            self.heidong_pos.x - (8 / (7 + i * 2)) * rotPos.x,
            self.heidong_pos.y - (8 / (7 + i * 2)) * rotPos.y,
            pos.z
            )
        path[i] = disPos
    end
    local tweenPath = fish_trans:DOPath(path, 3, PathType.CatmullRom)
    tweenPath:SetEase(Ease.InSine)
    local twn2 = fish_trans:DOScale(Vector3.one * 0.05, 3)
    twn2:SetEase(Ease.Linear)
    local rotTween = fish_trans:DORotate(Vector3(0, 0, -360), 0.5)
    rotTween:SetEase(Ease.Linear)
    rotTween:SetLoops(-1, LoopType.Incremental)
    info.tweenPath = tweenPath
    info.rotTween = rotTween
    info.fishBehaviour = fishBehaviour

    tweenPath:OnComplete(function()
        fishBehaviour.animCmpt:Play("Die")
    end)

    --6s后消失
    info.dispear_timer = self.timerTable:Append(function()
        fishBehaviour:Destroy()
        self.attrack_fish_tab[tag_id] = nil
    end, 6)

    self.attrack_fish_tab[tag_id] = info
end

function M:DestroyAttrackFish()
    if self.attrack_fish_tab ~= nil then
        for _, info in pairs(self.attrack_fish_tab) do
            info.fishBehaviour:Destroy()
            info.dispear_timer:Stop()
            info.tweenPath:Kill()
            info.rotTween:Kill()
        end
        self.attrack_fish_tab = nil
    end
end

function M:OnFuncIDFishNet(fish_net)
    log("OnFuncIDFishNet = %s", TableUtil.ToString(fish_net))
    if fish_net.net_id ~= self.victim.net_id then
        return
    end

    local fishes = fish_net.fishes
    local factor = fish_net.factor

    if fishes ~= nil then
        local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
        local total_num = 0
        for i, v in ipairs(fishes) do
            total_num = total_num + (v.score * factor)
            local tmpFish = tmpFishCtrl:GetFishBehaviour(v.tag_id)
            if tmpFish then
                --tmpFish:BeKill(true, self.is_self)
                --Event.Brocast(InternalEvt.ON_PLAY_EFFECT_COIN, fish_net, v, tmpFish)
                self:AttractFishEffect(tmpFish)
            end
        end

        self.total_score = self.total_score + total_num

        --增加临时金币(显示上先扣除)
        if total_num > 0 then
            CommonHelper.AddVfxGold(self.fish_net.uid, EVfxGoldSrcType.HeiDong, total_num, vfx_gold_time)
        end
    end

end

function M:OnPenetraionConn(data)
    if data.fish_tag_id ~= self.victim.tag_id then
        logError("HeiDong OnPenetraionConn tag:%s,%s", data.fish_tag_id, self.victim.tag_id)
    end
    log("heidong OnPenetraionConn score:%s", self.total_score)

    --爆奖
    Event.Brocast(InternalEvt.ON_EXPLOSION_PLATE, self.fish_net.uid, self.victim.id, self.total_score, 0)  
    if self.heidong_cor ~= nil then
        coroutine.stop(self.heidong_cor)
        self.heidong_cor = nil
    end
    self:DestroyAttrackFish()
    self:InvokeCB()
end


return M