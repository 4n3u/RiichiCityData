local BatterySkillComponent = class()

function BatterySkillComponent:Init()
end

function BatterySkillComponent:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.NET_PUSH_TURRETLOCKFISH, self.OnNetEvtTurretLockFish)
end

function BatterySkillComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function BatterySkillComponent:Release()
end

-- 炮台锁定鱼
function BatterySkillComponent:OnNetEvtTurretLockFish(data)
    self:SyncTurretSkillLockFish(data)
end

--有玩家释放炮台技能，锁定或解绑房间里面的某鱼
function BatterySkillComponent:SyncTurretSkillLockFish(data)
    -- local ab

    -- for k, v in pairs(Data.fish.fishDic) do
    --     if v.gameObject and tonumber(v.uuId) == data.tag_id then
    --         ab = v
    --         break
    --     end
    -- end

    -- if data.action == 1 then --锁定
    --     if data.uid == Data.player.GetUserID() then
    --         return
    --     end

    --     if not ab then
    --         logWarn("RoomView.SyncTurretSkillLockFish not find fish action = %s, data.tag_id = %s", data.action, data.tag_id)
    --         return
    --     end

    --     Data.turretskill.SetIsSyncLockStatu(true)
    --     local seat = ViewDataMode.GetSeatByUID(data.uid)
    --     Data.turretskill.PlayerTurretSkillLogo(seat, false)
    --     TurretSkillModel.SetLockFishId(data.tag_id)
    --     Event.Brocast(InternalEvt.CMD_OPENUI_TURRETSKILLPOWER, data.tag_id)
    -- elseif data.action == 2 then --解锁
    --     log("SGQ:::::解锁了==" .. data.path_id)
    --     Data.turretskill.Exit()

    --     if UIManager.IsViewShow("TurretSkillPowerPanel") then
    --         TurretSkillPowerView.Clear()
    --     end

    --     if not ab then
    --         logWarn("RoomView.SyncTurretSkillLockFish not find fish action = %s, data.tag_id = %s", data.action, data.tag_id)
    --         return
    --     end

    --     ab:UnLockToNewPath(data.path_id and data.path_id or 4021)
    -- elseif data.action == 3 then --同房间广播播放技能动画
    --     if data.uid == Data.player.GetUserID() then
    --         return
    --     end

    --     Data.turretskill.SetSyncRealIdx(data.param)
    --     Event.Brocast(InternalEvt.CMD_SYNC_TURRETSKILLPUSHFISH, data.param)
    -- end
end

return BatterySkillComponent