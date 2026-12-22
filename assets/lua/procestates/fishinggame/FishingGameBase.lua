
local SimpleComponentEntity = require "Common/SimpleComponentEntity"
local EFishingGameCmptType = require "ProceStates/FishingGame/EFishingGameCmptType"
require "ProceStates/FishingGame/EFishingGameDef"
local FishingGameBase = class(SimpleComponentEntity)

function FishingGameBase:Init()
    GameModules.CtrlMgr:GetCtrl(ECtrlType.VfxGold):Start()
    self:InitGameComponents()

    Event.AddSelfListener(self, InternalEvt.GAME_RESUME_FROM_BACKGROUND, self.OnInnerEvtGameResumeFromBg)
end

function FishingGameBase:InitGameComponents()

    self:AddComponent(EFishingGameCmptType.RootNode)
    self:AddComponent(EFishingGameCmptType.Background)
    self:AddComponent(EFishingGameCmptType.GameTable)
    self:AddComponent(EFishingGameCmptType.Fish)
    self:AddComponent(EFishingGameCmptType.Player)
    self:AddComponent(EFishingGameCmptType.Oper)
    self:AddComponent(EFishingGameCmptType.Bullet)
    self:AddComponent(EFishingGameCmptType.Explosion)
    self:AddComponent(EFishingGameCmptType.Skill)
    self:AddComponent(EFishingGameCmptType.AutoFire)
    self:AddComponent(EFishingGameCmptType.Closeup)
    self:AddComponent(EFishingGameCmptType.PrivateTable)
    self:AddComponent(EFishingGameCmptType.FishDialog)
    self:AddComponent(EFishingGameCmptType.SmallGame)
    self:AddComponent(EFishingGameCmptType.Bankrupt)

    self:AddComponent(EFishingGameCmptType.DropItem)

    self:AddComponent(EFishingGameCmptType.Qipaoyu)
    self:AddComponent(EFishingGameCmptType.TortoiseCaptain)
    self:AddComponent(EFishingGameCmptType.Shandianman)
    self:AddComponent(EFishingGameCmptType.ZhaDanHeTun)
    self:AddComponent(EFishingGameCmptType.HeiDodng)
    self:AddComponent(EFishingGameCmptType.MachineStorm)
end

function FishingGameBase:Release()
    Event.RemoveSelfListener(self)
    self:RemoveAllComponents()
    GameModules.CtrlMgr:GetCtrl(ECtrlType.VfxGold):Clear()

    GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet):Clear()
    GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish):Clear()
    GameModules.EffectMgr:ClearAll()
end

function FishingGameBase:Update()
    if self.isStopUpdate then
        return
    end
    
    self:UpdateComponents()
end

function FishingGameBase:LateUpdate()
    if self.isStopUpdate then
        return
    end
    
    self:LateUpdateComponents()
end


function FishingGameBase:OnInnerEvtGameResumeFromBg(isPause)
    if isPause then
        self:RemoveComponent(EFishingGameCmptType.GameTable)
    else
        GameModules.CtrlMgr:GetCtrl(ECtrlType.Bullet):Clear()
        GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish):Clear()
        self.isStopUpdate = true
        GameModules.ModelMgr:GetModel(EModelType.GameRoom):ReqRoomInfo()
    end
end

return FishingGameBase