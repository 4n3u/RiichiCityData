InternalEvt.SET_BOSS_BTN_SHOW = "SET_BOSS_BTN_SHOW"
local WorldBossComponent = class()

function WorldBossComponent:Init()
    self.worldBossModelCache = GameModules.ModelMgr:GetModel(EModelType.WorldBoss)
end

function WorldBossComponent:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.NET_CMD_SYNCMULTIPLEROOMPLAYEROUT_PUSH, self.OnNetEvtOnTablePlayerLeave)
    Event.AddSelfListener(self, NetEvt.PUSH_USER_SIDE_EFFECT, self.OnNetEvtPushUserSideEffect)
    Event.AddSelfListener(self, NetEvt.S2C_PUSH_WORLD_BOSS_IN_REWARDS, self.OnNetEvtPushWorldBossInRewards)
end

function WorldBossComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function WorldBossComponent:Release()
    self.worldBossModelCache = nil
end

-- 玩家离开
function WorldBossComponent:OnNetEvtOnTablePlayerLeave(data)
    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    local tmpLocalChairID = tmpGameTableCtrl:ChairID2LocalID(data.chair_id)
    self:ActiveDizzyEffect(tmpLocalChairID, false)
    self:ActiveSlowEffect(tmpLocalChairID, false)

    if self.worldBossModelCache:IsGameTipActive(tmpLocalChairID) then
        self.worldBossModelCache:SetGameTipActive(tmpLocalChairID, false)
        Event.Brocast(InternalEvt.ZHUQUE_HIDEDETAILREWARD, tmpLocalChairID)
    end
end

--S2C_PUSH_WORLD_BOSS_IN_REWARDS 通知同桌玩家处于彩金抽奖状态
function WorldBossComponent:OnNetEvtPushWorldBossInRewards(data)
    local fish = Data.fish.fishDic[self.tag_id]
    if fish and fish.transform.position then
        local CurScene = GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):GetCurScene()
        if CurScene == SceneType.Room then
            logWarn("通知同桌玩家处于彩金抽奖状态3" .. pos)

            Event.Brocast(InternalEvt.ZHUQUE_GETETAILREWARD, fish.transform.position, pos)
        end
    end
end

-- 生成世界BOSS
function WorldBossComponent:OnNetEvtSpawnWorldBoss(data)
    local svrt = data.svr_time
    local fish = data.fishes[1]
    fish.elapsed_time = svrt - fish.time
    fish.repeated = true
    fish.delay = 0
    self.tag_id = fish.tag_id
    table.insert(Data.fish.fishList, fish)
    local endtime = 0
    if data.end_time then
        endtime = data.end_time
    else
        log("data.endtime is nil : %s", fish.id)
    end
end

-- 世界BOSS效果
function WorldBossComponent:OnNetEvtPushWorldBossEffect(data)
    local fish = Data.fish.fishDic[data.tag_id]
    if fish and data.action then
        fish:FishAction(data.action)
    end
end

function WorldBossComponent:OnNetEvtWorldBossEscape(data)
    local behaviour = Data.fish.fishDic[data.tag_id]
    if behaviour then
        if behaviour and behaviour.Escape then
            behaviour.escape = true
            behaviour:Escape()

            Event.Brocast(NetEvt.S2C_SMALL_BOSS_ESCAPE, data.tag_id)
        end
    end
    
    Event.Brocast(InternalEvt.ACTIVE_SHOW_AND_HIDE)
end

function WorldBossComponent:push_world_boss_rewards(data)
    local pos = Data.room.GetSeatIDWithUserID(data.uid)
    local fish = Data.fish.fishDic[self.tag_id]
    --是否是彩金中奖
    if data.is_payoff then
        if data.uid == Data.player.GetUserID() then
            OctopusRewardModel.canOpenExchange = false
            self.award_gold_num = 0
            if Data.room.IsSoulStoneRoom() then
                for k, v in pairs(data.rewards) do
                    if v.id ~= 173 then
                        BagModel.AddAllItem(v.id, v.quantity)
                    else
                        --tmpGold = tmpGold + v.quantity
                        ViewDataMode.ChangeTmpGold(v.quantity)
                        self.award_gold_num = self.award_gold_num + v.quantity
                    end
                end
            else
                for k, v in pairs(data.rewards) do
                    if v.id ~= 3 and v.id ~= 2 then
                        BagModel.AddAllItem(v.id, v.quantity)
                    else
                        --tmpGold = tmpGold + v.quantity
                        ViewDataMode.ChangeTmpGold(v.quantity)
                        self.award_gold_num = self.award_gold_num + v.quantity
                    end
                end
            end

            -- tmpGold = tmpGold + data.gold_grades[data.level]
            if Data.room.IsSoulStoneRoom() then
                Data.player.SetEnergyAndDiamond(data.total_gold, data.total_diamond)
            else
                Data.player.SetGoldAndDiamond(data.total_gold, data.total_diamond)
            end
            self.rewardInfo = data
            Event.Brocast(InternalEvt.CMD_STOP_AUTO, 1)
            -- self.OpenReward()
            self.isGame = true
            if fish and fish.transform.position then
                Event.Brocast(InternalEvt.ZHUQUE_GETETAILREWARD, fish.transform.position, pos, true)
            end
        else
            Event.Brocast(InternalEvt.ZHUQUE_SHOWDETAILREWARD, pos, data)

            self.gameTipData[pos] = false
        end
    else
        if fish and fish.transform.position then
            local num = 0
            local ids = {}
            if Data.room.IsSoulStoneRoom() then
                for k, v in pairs(data.rewards) do
                    if v.id == 173 then
                        table.insert(ids, k)
                        num = num + v.quantity
                    end
                end
            else
                for k, v in pairs(data.rewards) do
                    if v.id == 2 or v.id == 3 then
                        num = num + v.quantity
                        table.insert(ids, k)
                    end
                end
            end
            for k, v in pairs(ids) do
                table.remove(data.rewards, v)
            end
            if data.uid == Data.player.GetUserID() then
                if num > 0 then
                    --todo:需要处理 金币延迟现在问题
                    ViewDataMode.ChangeTmpGold(num)
                    Event.Brocast(InternalEvt.CMD_SHAKE_CAMERA, 2, 0.5)
                    if Data.room.IsSoulStoneRoom() then
                        ExplosionAwardModel.SoulPlayZhuQueBoomEffect(data.level, fish.transform.position, num)
                        Data.player.SetEnergyAndDiamond(data.total_gold, data.total_diamond)
                    else
                        Data.player.SetGoldAndDiamond(data.total_gold, data.total_diamond)
                        ExplosionAwardModel.PlayZhuQueBoomEffect(data.level, fish.transform.position, num)
                    end
                    table.insert(self.listdata, num)
                end
            else
                if self.isGame then
                    return
                end
            end
            if next(data.rewards) then
                Event.Brocast(InternalEvt.CMD_PROP_DROP, data.rewards, pos, fish.transform.position, 1, 1, true)
            end
            if num > 0 then
                local isSelf = data.uid == Data.player.GetUserID()
                local cointxtname = isSelf and "effect_coin_text" or "effect_coin_textsliver"
                local effctname
                if (not Data.room.IsSoulStoneRoom()) then
                    effctname = isSelf and "effect_coin_gold" or "effect_coin_sliver"
                else
                    effctname = isSelf and "effect_coin_energy" or "effect_coin_energy_yin"
                end
                local playerdata = ViewDataMode.PlayersInfo()
                if not playerdata or not playerdata[pos] then
                    logWarn("找不到对应的玩家seat=%d", pos)
                    return
                end
                local param = {
                    seat = pos,
                    isSelf = data.uid == Data.player.GetUserID(),
                    increase = num,
                    srcpos = fish.transform.position,
                    targetpos = playerdata[pos].coinpos,
                    cointxtname = cointxtname,
                    effect_coin_name = effctname,
                    fishid = 1,
                    func_id = 1,
                    is_diamond = false,
                    finish_cb = true, -- self.PlayCoinEffectCallBack,
                    coinCount = 6
                }
                if isSelf then
                    param.cb_func = function()
                        ExplosionAwardModel.UpdatePlayerMoney(self.listdata[1])
                        table.remove(self.listdata, 1)
                    end
                end
                ExplosionAwardModel.CreateNetFishEffect(param)
            end
        end
    end
end

-- 负面效果
function WorldBossComponent:OnNetEvtPushUserSideEffect(data)
    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local tmpGameTableModel = GameModules.ModelMgr:GetModel(EModelType.GameTable)

    if data.uid == tmpPlayerModel:GetUserID() then
        local tmpIsSlow = self.worldBossModelCache:IsInSlowState()
        local tmpIsDizzy = self.worldBossModelCache:IsInDizzyState()
        -- 沉默
        local tmpBattleCtrl = GameModules.CtrlMgr:GetModel(ECtrlType.Battle)
        tmpBattleCtrl:SetForbitShotByWorldBoss(tmpIsDizzy)

        -- 减速
        local tmpTurretid = tmpGameTableModel:GetMyTurretID()
        local spd = Configuration.cannon[tmpTurretid].ShotSpeed
        
        if tmpIsSlow then
            spd = spd * 2
        end

        local tmpBattleOperCtrl = GameModules.CtrlMgr:GetModel(ECtrlType.BattleOper)
        tmpBattleOperCtrl:SetFireInterver(spd)
    end

    local tmpSeatID = tmpGameTableModel:GetSeatByUID(data.uid)
    self:ActiveDizzyEffect(tmpSeatID, data.dizzy_time > 0)
    self:ActiveSlowEffect(tmpSeatID, data.slow_time > 0)
end

-- 沉默特效
function WorldBossComponent:ActiveDizzyEffect(seatID, enable)
    local tmpEffectID = self.seatID2DizzyEffectID[seatID]

    if enable then
        if not tmpEffectID then
            local tmpBattleCtrl = GameModules.CtrlMgr:GetModel(ECtrlType.Battle)
            local tmpParentTrans = nil

            if IsNil(tmpParentTrans) then
                return
            end

            tmpEffectID = GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, "effct_xuanyun_0820", tmpParentTrans)
            self.seatID2DizzyEffectID[seatID] = tmpEffectID
            local tmpEffectTrans =  GameModules.EffectMgr:GetEffectTrans(tmpEffectID)

            if seatID > 2 then
                tmpEffectTrans.localPosition = Vector3(0, -120, 0)
                tmpEffectTrans.localEulerAngles = Vector3(0, 0, 180)
            else
                tmpEffectTrans.localPosition = Vector3(0, 120, 0)
                tmpEffectTrans.localEulerAngles = Vector3.zero
            end

            local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)

            if tmpGameTableCtrl:IsMyLocalChair(seatID) then
                tmpEffectTrans:Find("hand").gameObject:SetActive(true)
            else
                tmpEffectTrans:Find("hand").gameObject:SetActive(false)
            end
        end
    else
        if tmpEffectID then
            GameModules.EffectMgr:DestroyEffect(tmpEffectID)
            self.seatID2DizzyEffectID[seatID] = nil
        end
    end
end

-- 减速特效
function WorldBossComponent:ActiveSlowEffect(seatID, enable)
    local tmpEffectID = self.seatID2SlowEffectID[seatID]

    if enable then
        if not tmpEffectID then
            local tmpBattleCtrl = GameModules.CtrlMgr:GetModel(ECtrlType.Battle)
            local tmpParentTrans = nil

            if IsNil(tmpParentTrans) then
                return
            end

            tmpEffectID = GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, "effect_xuruohuo_0820", tmpParentTrans)
            self.seatID2SlowEffectID[seatID] = tmpEffectID
            local tmpEffectTrans =  GameModules.EffectMgr:GetEffectTrans(tmpEffectID)

            if seatID > 2 then
                tmpEffectTrans.localPosition = Vector3(0, -120, 0)
                tmpEffectTrans.localEulerAngles = Vector3(0, 0, 180)
            else
                tmpEffectTrans.localPosition = Vector3(0, 120, 0)
                tmpEffectTrans.localEulerAngles = Vector3.zero
            end
        end
    else
        if tmpEffectID then
            GameModules.EffectMgr:DestroyEffect(tmpEffectID)
            self.seatID2SlowEffectID[seatID] = nil
        end
    end
end

return WorldBossComponent