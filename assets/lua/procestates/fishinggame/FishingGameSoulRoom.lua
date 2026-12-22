
local FishingGameBase = require("ProceStates/FishingGame/FishingGameBase")
local FishingGameSoulRoom = class(FishingGameBase)

function FishingGameSoulRoom:Init()
    local tmpBattleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    tmpBattleCtrl:Start()
    tmpBattleCtrl:SetSeatMode(EnumDefine.ESeatModeType.Relative) -- 设置位置模式

    self.super.Init(self)
    self.game_type = EFishingGameType.SoulStoneRoom
    UIHelper.ShowView(UIViewDef.SoulRoom)
    UIHelper.ShowView(UIViewDef.Skill)
end

function FishingGameSoulRoom:InitGameComponents()
    self.super.InitGameComponents(self)
end

function FishingGameSoulRoom:Release()
    self.super.Release(self)

    local tmpBattleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    tmpBattleCtrl:Clear()
end

return FishingGameSoulRoom