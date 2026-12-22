--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 8/24/2020
    Comment: 机械风暴处理组件
]]
local M = class()
local machine_storm_fishid = 24
local EVfxGoldSrcType = EnumDefine.EVfxGoldSrcType
local vfx_gold_time = 30

function M:Init()
    self.machine_storm_start = false
    --统计机械风暴获得的分数
    self.total_score = 0
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.ON_FUNC_FISH_DIE, self.OnFuncFishDie)
    Event.AddSelfListener(self, InternalEvt.ON_FUNC_ID_FISH_NET, self.OnFuncIDFishNet)

    Event.AddSelfListener(self, NetEvt.S2C_MACHINE_STORM, self.OnMachineStorm)
    Event.AddSelfListener(self, InternalEvt.MACHINE_STORM_START, self.OnMachineStormStart)
    Event.AddSelfListener(self, InternalEvt.MACHINE_STORM_END, self.OnMachineStormEnd)

    --同步其他玩家的
    Event.AddSelfListener(self, NetEvt.s2c_function_timer_start, self.S2CFunctionTimerStart)
    Event.AddSelfListener(self, NetEvt.c2s_function_timer_start, self.C2SFunctionTimerStart)
    Event.AddSelfListener(self, NetEvt.s2c_sync_machine_storm_gold, self.S2CSyncMachineStormGold)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
    if self.is_select_view then
        UIHelper.HideView(UIViewDef.MachinStormSelect)
        self.is_select_view = false
    end
    if self.machine_storm_start then
        UIHelper.HideView(UIViewDef.MachinStormPlaying)
        UIHelper.HideView(UIViewDef.MachinStormTop)
        self.machine_storm_start = false
    end

    if self.is_status_view then
        UIHelper.HideView(UIViewDef.MachinStormPlayerStatus)
        self.is_status_view = false
    end
end

function M:IsProcessFuncID(func_id)
    if true then
        return false
    end
    if func_id ~= const.all_func_id.machine_storm then
        return false
    end

    return true
end

function M:IsProcessFishID(fish_id)
    if true then
        return false
    end
    if fish_id ~= machine_storm_fishid then
        return false
    end

    return true
end

function M:OnFuncFishDie(fish_net, victim, tmpFishBehaviour)
    local func_id = victim.func_id
    local fish_id = victim.id
    if not self:IsProcessFuncID(func_id) then
        return
    end
    if not self:IsProcessFishID(fish_id) then
        return
    end

    local gameTable = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local my_info = gameTable:GetSelfInfo()
    local is_self = my_info.uid == fish_net.uid
    local chair_id = gameTable:GetChairIdByUid(fish_net.uid)
    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    local tmpLocalChairID = tmpGameTableCtrl:ChairID2LocalID(chair_id)
    tmpFishBehaviour:BeKill(true, is_self)

    if not is_self then
        --其他玩家UI显示
        self.is_status_view = true
        UIHelper.ShowView(UIViewDef.MachinStormPlayerStatus, tmpLocalChairID)
    end
end

function M:OnFuncIDFishNet(fish_net)
    local func_id = fish_net.func_id
    if not self:IsProcessFuncID(func_id) then
        return
    end

    local gameTable = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local fishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    local my_info = gameTable:GetSelfInfo()
    local chair_id = gameTable:GetChairIdByUid(fish_net.uid)
    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    local tmpLocalChairID = tmpGameTableCtrl:ChairID2LocalID(chair_id)
    local tmpIsKillerExist = (gameTable:GetPlayerInfo(fish_net.uid) ~= nil)
    local is_self = my_info.uid == fish_net.uid
    local total_score = 0
    local factor = fish_net.factor

    local coin_dst_pos
    if is_self then
        --飘向顶部ui
        coin_dst_pos = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle):GetMachineStromScoreBordPos()
        
    end

    if fish_net.fishes then
        for i, v in ipairs(fish_net.fishes) do
            total_score = total_score + v.score * factor
            local items = v.items
            local tmpFishBehaviour = fishCtrl:GetFishBehaviour(v.tag_id)
            -- 鱼已经放出来了
            if tmpFishBehaviour ~= nil then
                tmpFishBehaviour:BeKill(true, is_self)
                if tmpIsKillerExist then
                    tmpFishBehaviour:GetComponent(EFishCmptType.ExDieEffect):PlayEffectMiniReward()
                    if is_self then
                        Event.Brocast(InternalEvt.ON_FISH_NET_EFFECT_COIN, fish_net, v, tmpFishBehaviour, coin_dst_pos, function()
                            Event.Brocast(InternalEvt.MACHINE_STORM_UPDATE_SCORE, self.total_score + total_score)
                        end)
                    else
                        Event.Brocast(InternalEvt.ON_FISH_NET_EFFECT_COIN, fish_net, v, tmpFishBehaviour)
                    end
                    
                end
            else
                GameModules.ModelMgr:GetModel(EModelType.Fish):RemoveFishByTagID(v.tag_id)
            end

            log("MachineStormComponent.KillFish id-> %s", v.tag_id)
        end
    end

    if is_self then
        self.total_score = self.total_score + total_score
        CommonHelper.AddVfxGold(fish_net.uid, EVfxGoldSrcType.MachineStorm, total_score, vfx_gold_time)
    end
end

function M:OnMachineStorm(data)
    if data.init then
        GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle):SetFishFuncInfo(const.all_func_id.machine_storm, true)
        --显示机械风暴选炮台界面
        UIHelper.ShowView(UIViewDef.MachinStormSelect, data)
        self.is_select_view = true
    end
end

function M:OnMachineStormStart()
    self.machine_storm_start = true
    self.is_select_view = false
    self.total_score = 0
    self.vfxGoldIDList = {}
end

function M:OnMachineStormEnd()
    self.machine_storm_start = false
    UIHelper.HideView(UIViewDef.MachinStormTop)

    local gameTable = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local my_info = gameTable:GetSelfInfo()
    GameModules.ModelMgr:GetModel(EModelType.Func):SendMsg_CrayFinish(self.total_score)
    CommonHelper.RemoveVfxGoldByUIDAndSrcType(my_info.uid, EVfxGoldSrcType.MachineStorm)
    Event.Brocast(InternalEvt.ON_EXPLOSION_PLATE, my_info.uid, machine_storm_fishid, self.total_score, 0)
    self.total_score = 0
    GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle):SetIsFireCost(true)
    GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle):SetFishFuncInfo(const.all_func_id.machine_storm, false)
end

function M:C2SFunctionTimerStart(data)
    if data.func_id ~= const.all_func_id.machine_storm then
        return
    end

    GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle):SetIsFireCost(false)
end

function M:S2CFunctionTimerStart(data)
    if data.func_id ~= const.all_func_id.machine_storm then
        return
    end

    --显示其他玩家状态？
    UIHelper.HideView(UIViewDef.MachinStormPlayerStatus)
    self.is_status_view = false
end

function M:S2CSyncMachineStormGold(data)
    Event.Brocast(InternalEvt.ON_EXPLOSION_PLATE, data.uid, machine_storm_fishid, data.gold, 0)
end

return M
