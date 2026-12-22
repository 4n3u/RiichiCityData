local OperComponent = class()
local csharp = csharp
local GameModules = GameModules
local CommonHelper = CommonHelper

function OperComponent:Init()
    local tmpCtrlMgr = GameModules.CtrlMgr
    self.battleOperCtrl = tmpCtrlMgr:GetCtrl(ECtrlType.BattleOper)
    self.battleCtrl = tmpCtrlMgr:GetCtrl(ECtrlType.Battle)
    self.battleOperCtrl:Start()
    self.battleCtrlCache = tmpCtrlMgr:GetCtrl(ECtrlType.Battle)

    self.fish3DCamera = self.battleCtrlCache:GetFish3DCamera()
end

function OperComponent:OnInitEvent()
end

function OperComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function OperComponent:Release()
    self.battleOperCtrl:Clear()
end

function OperComponent:Update()
    self.battleOperCtrl:UpdateAll()
    local tmpIsPress = self.battleOperCtrl:IsPress()

    local tmpFlag = false
    --[[ LGB
    -- 河豚死亡屏蔽屏幕点击事件
    if not HeTunCtrl.HeTunFire then
        return
    end

    local tmpFlag = self:CheckTortoise()

    if tmpFlag then
        return
    end

    tmpFlag = self:CheckYulei()

    if tmpFlag then
        return
    end
    
    if SkillModel.IsSkillPlaying(skillEnum.lock) == true and SkillModel.canlock == false then
        return
    end
    ]]

    tmpFlag = self:CheckSkill()

    if tmpFlag then
        return
    end

    local tmpIsAutomatic = self.battleCtrlCache:GetAutoFire() or self.battleCtrlCache:GetFreeAutoFire()

    -- 是否 有 按 屏幕
    if tmpIsPress or tmpIsAutomatic then
        local tmpIsForbitShot = self.battleCtrlCache:IsForbitShot()

        if tmpIsForbitShot then
            -- 强制屏蔽开炮
            return
        end

        --[[ LGB
        local tmpMiscPart = self.ParentView:GetChildView("RoomViewMiscPart")
        tmpMiscPart:HideMyPosTips()
        ]]

        if tmpIsPress then
            self.touchAngle = self.battleOperCtrl:GetTouchAngle()
            self.battleOperCtrl:MyTurretRotate(self.touchAngle)
        end

        if self.battleOperCtrl:CheckFireEnable() then
            if not self.touchAngle then
                self.touchAngle = 0
            end

            if not self.battleCtrlCache:GetIsFireCost() then
                self:MyTurretFire(self.touchAngle)
            else
                local checknum = self:CheckCost()

                if checknum == 1 then
                    self:MyTurretFire(self.touchAngle)
                elseif checknum == 2 or checknum == 4 then
                    self:ShowCostLimitTips(checknum)
                end
            end
        end
    end
end

-- 检查消耗
function OperComponent:CheckCost()
    local havemoney
    local needmoney
    local tmpBattleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    local tmpMultiple = tmpBattleCtrl:GetMyTurretMultiple()
    local tmpGameRoomModel = GameModules.ModelMgr:GetModel(EModelType.GameRoom)
    local tmpSkillModel = GameModules.ModelMgr:GetModel(EModelType.Skill)
    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    if tmpGameRoomModel:IsSoulStoneRoom() then
        havemoney = tmpPlayerModel:GetEnergy()
        needmoney = tmpMultiple * tmpSkillModel:GetSelfSkillCostFactor()
    else
        havemoney = tmpPlayerModel:GetGold()
        needmoney = tmpMultiple * tmpSkillModel:GetSelfSkillCostFactor()
    end

    local show_money = CommonHelper.GetGoldWithoutVfx(tmpPlayerModel:GetUserID(), havemoney)

    if show_money >= needmoney then
        return 1
    end

    if havemoney >= needmoney then
        return 2
    end

    return self:AotoUpdateTurretsTimes()
end

-- 当金币不够时候判断是否可以降低到合适的跑倍率
function OperComponent:AotoUpdateTurretsTimes()
    local tmpGameRoomModel = GameModules.ModelMgr:GetModel(EModelType.GameRoom)
    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local tmpSkillModel = GameModules.ModelMgr:GetModel(EModelType.Skill)
    local tmpRoomCfgData = tmpGameRoomModel:GetCurrentRoomConfigData()

    if tmpRoomCfgData == nil then
        return 2
    end

    local nGold = (not tmpGameRoomModel:IsSoulStoneRoom()) and tmpPlayerModel:GetGold() or tmpPlayerModel:GetEnergy()

    if nGold < tmpRoomCfgData.minMultLimit then
        return 2
    else
        local ratio = tmpSkillModel:GetSelfSkillCostFactor()
        local configspe

        if tmpGameRoomModel:IsSoulStoneRoom() then
            configspe = Configuration.energymultiple
        else
            configspe = Configuration.cannon_power
        end

        for i = #configspe, 1, -1 do
            local turret = configspe[i]
            local max = tmpGameRoomModel:IsSoulStoneRoom() and tmpRoomCfgData.ELimitUp or tmpRoomCfgData.maxMultLimit
            local min = tmpGameRoomModel:IsSoulStoneRoom() and tmpRoomCfgData.inLimit or tmpRoomCfgData.minMultLimit

            if nGold >= turret.cannonMultiple * ratio and turret.cannonMultiple <= max and turret.cannonMultiple >= min then
                GameModules.ModelMgr:GetModel(EModelType.GameTable):ReqChangeCannonMultiple(turret.cannonMultiple)
                return 3
            end
        end

        return 2
    end
end

-- 自己炮台开炮
function OperComponent:MyTurretFire(touchAngle)
    -- body
    if self.battleOperCtrl:MyTurretFire(touchAngle) then
        local tmpBulletCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet)
        local tmpSkillModel = GameModules.ModelMgr:GetModel(EModelType.Skill)
        local tmpGameRoomModel = GameModules.ModelMgr:GetModel(EModelType.GameRoom)
        local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local tmpBattleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
        local tmpMultiple = tmpBattleCtrl:GetMyTurretMultiple()
        --开炮成功 扣除费用
        local configID = tmpBulletCtrl:GetBulletID(
            tmpSkillModel:IsSelfSkillPlaying(EnumDefine.ESkillType.double),
            tmpSkillModel:IsSelfSkillPlaying(EnumDefine.ESkillType.frenzy)
        )

        if configID <= 6 or configID >= 12 then
            local mygold = tmpGameRoomModel:IsSoulStoneRoom() and tmpPlayerModel:GetEnergy() or tmpPlayerModel:GetGold()
            local needmoney = tmpMultiple * tmpSkillModel:GetSelfSkillCostFactor()
            local gold = mygold - needmoney
            
            if not tmpGameRoomModel:IsSoulStoneRoom() then
                tmpPlayerModel:SetGold(gold)
            else
                tmpPlayerModel:SetEnergyAndDiamond(gold)
            end
        end
    end
end

-- 显示消耗不足提示
function OperComponent:ShowCostLimitTips(showType)
    local tmpGameRoomModel = GameModules.ModelMgr:GetModel(EModelType.GameRoom)

    if showType and showType == 4 then
        if tmpGameRoomModel:IsSoulStoneRoom() then
            CommonHelper.ShowTips("能量炮倍不足", 1)
        else
            CommonHelper.ShowTips("炮倍不足", 1)
        end
    else
        if tmpGameRoomModel:IsSoulStoneRoom() then
            CommonHelper.ShowTips("能量不足", 1)
            -- local bInExperienceRoom = tmpGameRoomModel:IsInSoulExperienceRoom()
            -- local bInExperienceState = SoulExperienceRoomModel.GetInExperienceState()

            -- if (bInExperienceRoom and bInExperienceState) or (Data.player.GetVip() < 3 and Data.room.IsInBossRoom()) then
            --     Event.Brocast(InternalEvt.CMD_OPENUI_GIFT, GiftModel.type.energy_room_xp_gift, false)
            -- else
            --     if OctopusRewardModel.canOpenExchange then
            --         UIManager.ShowView(
            --             PrefabPathName.Room,
            --             "EnergyExchangePanel",
            --             "View/EnergyExchangeView",
            --             UILAYER.MIDLE
            --         )
            --     end
            -- end
        else
            CommonHelper.ShowTips("金币不足", 1)
        end
    end

    Event.Brocast(InternalEvt.SET_AUTO_SHOT, false)
end

--检测技能
function OperComponent:CheckSkill()
    local tmpSkillModel = GameModules.ModelMgr:GetModel(EModelType.Skill)
    local tmpIsLockSkillPlaying = tmpSkillModel:IsSelfSkillPlaying(EnumDefine.ESkillType.lock)

    if not tmpIsLockSkillPlaying then
        return false
    end

    local IsForbitShot = self.battleCtrl:IsForbitShot()

    if IsForbitShot then
        -- 强制屏蔽开炮
        return true
    end

    local isPress = self.battleOperCtrl:IsPress()

    --使用了追踪技能
    if isPress then
        --更新当前追踪的鱼
        local fish = csharp.Util.GetColliderFish(self.fish3DCamera)
        if fish ~= nil then
            local tmpNewLockedFishID = fish.TagID
            tmpSkillModel:SetLockedFishID(tmpNewLockedFishID)
        end
    end

    local tmpLockedFishID = tmpSkillModel:GetLockedFishID()
    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    local tmpFishBehaviour = tmpFishCtrl:GetFishBehaviour(tmpLockedFishID)

    if tmpFishBehaviour then
        if self.battleOperCtrl:CheckFireEnable() then
            local checknum = self:CheckCost()
            local tmpLockFishPos = tmpFishBehaviour:GetRealPosition()
            local tmpUIPos = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle):Pos3DTo2D(tmpLockFishPos)

            if checknum == 1 then
                self.touchAngle = self.battleOperCtrl:GetAngle(tmpUIPos)
                self.battleOperCtrl:MyTurretRotate(self.touchAngle)
                self:MyTurretFire(self.touchAngle)
                self.isLockTip = false
            elseif checknum == 2 or checknum == 4 then
                if not self.isLockTip then
                    self:ShowCostLimitTips(checknum)
                    -- 不弹提示了
                    self.isLockTip = true
                end
            end
        end
    end

    return true
end

return OperComponent