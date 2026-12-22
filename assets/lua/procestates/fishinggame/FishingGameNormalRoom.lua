
local FishingGameBase = require("ProceStates/FishingGame/FishingGameBase")
local FishingGameNormalRoom = class(FishingGameBase)

function FishingGameNormalRoom:Init()
    local tmpBattleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    tmpBattleCtrl:Start()
    tmpBattleCtrl:SetSeatMode(EnumDefine.ESeatModeType.Relative) -- 设置位置模式

    self.super.Init(self)
    self.game_type = EFishingGameType.Normal
    UIHelper.ShowView(UIViewDef.ClassicRoom)
    UIHelper.ShowView(UIViewDef.Skill)
    GameModules.CtrlMgr:GetCtrl(ECtrlType.RoomCTView):ShowView(UIViewDef.RoomMission)

    local tmpGameRoomModel = GameModules.ModelMgr:GetModel(EModelType.GameRoom)

    if tmpGameRoomModel:IsPrivateTable() and tmpGameRoomModel:IsTableCanInvite() then
        UIHelper.ShowView(UIViewDef.PrivateRoomTop)
    end
end

function FishingGameNormalRoom:InitGameComponents()
    self.super.InitGameComponents(self)
end

function FishingGameNormalRoom:Release()
    self.super.Release(self)

    local tmpBattleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    tmpBattleCtrl:Clear()
end

return FishingGameNormalRoom