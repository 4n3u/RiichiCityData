local PrefabLoader = require "Modules/Resource/PrefabLoader"
local RootNodeComponent = class()

function RootNodeComponent:Init()
    self.prefabLoader = PrefabLoader.new()
    local tmpRoomRootPrefab = self.prefabLoader:Load(EResType.Room, "Room_Root")
    self.roomRootGo = newObject(tmpRoomRootPrefab)
    local tmpRoomRootTrans = self.roomRootGo.transform

    self.bgRootTrans = tmpRoomRootTrans:Find("Background")
    self.bg2dGoRootTrans = self.bgRootTrans:Find("Canvas_2D/Bg_Objs")
    self.bg2dCamera = self.bgRootTrans:Find("Camera_2D"):GetComponent("Camera")
    self.bg3dGoRootTrans = self.bgRootTrans:Find("Bg_3D_Objs")
    self.bg3dCamera = self.bgRootTrans:Find("Camera_3D"):GetComponent("Camera")

    self.fishRootTrans = tmpRoomRootTrans:Find("Fish")
    self.fish3dGoRootTrans = self.fishRootTrans:Find("Fish_3D_Objs")
    self.fish3dCamera = self.fishRootTrans:Find("Camera_3D"):GetComponent("Camera")

    self.bulletRootTrans = tmpRoomRootTrans:Find("Bullet")
    self.bullet2dLowRootTrans = self.bulletRootTrans:Find("Canvas_2D/Bullet_Low")
    self.bullet2dNormalRootTrans = self.bulletRootTrans:Find("Canvas_2D/Bullet_Normal")
    self.bullet2dHightRootTrans = self.bulletRootTrans:Find("Canvas_2D/Bullet_Hight")
    self.bullet2dCamera = self.bulletRootTrans:Find("Camera_2D"):GetComponent("Camera")

    self.turretRootTrans = tmpRoomRootTrans:Find("Turret")
    self.turretSeatMode1Trans = self.turretRootTrans:Find("Canvas_2D/SeatMode1")
    self.turretSeatMode2Trans = self.turretRootTrans:Find("Canvas_2D/SeatMode2")

    self.combatTopRootTrans = tmpRoomRootTrans:Find("CombatTop")
    self.combatTop3dGoRootTrans = self.combatTopRootTrans:Find("3D_Objs")
    self.combatTop3dCamera = self.combatTopRootTrans:Find("Camera_3D"):GetComponent("Camera")
    self.combatTop2dGoRootTrans = self.combatTopRootTrans:Find("Canvas_2D/2D_Objs")
    self.combatTop2dCamera = self.combatTopRootTrans:Find("Camera_2D"):GetComponent("Camera")

    local tmpEffectMgr = GameModules.EffectMgr
    tmpEffectMgr:SetEffectLayerAndParentByType(EffectType.Bg_2D, GameLayer.Layer_BG_2D, self.bg2dGoRootTrans)
    tmpEffectMgr:SetEffectLayerAndParentByType(EffectType.Bg_3D, GameLayer.Layer_BG_3D, self.bg3dGoRootTrans)
    tmpEffectMgr:SetEffectLayerAndParentByType(EffectType.Fish_3D, GameLayer.Layer_FISH_3D_NORMAL, self.fish3dGoRootTrans)
    tmpEffectMgr:SetEffectLayerAndParentByType(EffectType.Bullet_Low_2D, GameLayer.Layer_BULLET_2D, self.bullet2dLowRootTrans)
    tmpEffectMgr:SetEffectLayerAndParentByType(EffectType.Bullet_Normal_2D, GameLayer.Layer_BULLET_2D, self.bullet2dNormalRootTrans)
    tmpEffectMgr:SetEffectLayerAndParentByType(EffectType.Bullet_Hight_2D, GameLayer.Layer_BULLET_2D, self.bullet2dHightRootTrans)
    tmpEffectMgr:SetEffectLayerAndParentByType(EffectType.CombatTop_3D, GameLayer.Layer_COMBAT_TOP_3D, self.combatTop3dGoRootTrans)
    tmpEffectMgr:SetEffectLayerAndParentByType(EffectType.CombatTop_2D, GameLayer.Layer_COMBAT_TOP_2D, self.combatTop2dGoRootTrans)

    local tmpBattleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    tmpBattleCtrl:SetFish3DCamera(self.fish3dCamera)
    local tmpFishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    tmpFishCtrl:SetFish3DCamera(self.fish3dCamera)
end

function RootNodeComponent:Release()
    if self.roomRootGo then
        destroy(self.roomRootGo)
        self.roomRootGo = nil
    end
end


function RootNodeComponent:GetBgRootTrans()
    return self.bgRootTrans
end

function RootNodeComponent:GetBg2DRootTrans()
    return self.bg2dGoRootTrans
end

function RootNodeComponent:GetBg3DRootTrans()
    return self.bg3dGoRootTrans
end


function RootNodeComponent:GetFish3DRootTrans()
    return self.fish3dGoRootTrans
end

function RootNodeComponent:GetBg2DCamera()
    return self.bg2dCamera
end

function RootNodeComponent:GetBg3DCamera()
    return self.bg3dCamera
end

function RootNodeComponent:GetFish3dCamera()
    return self.fish3dCamera
end

function RootNodeComponent:GetBullet2DNormalTrans()
    return self.bullet2dNormalRootTrans
end

function RootNodeComponent:GetBullet2DHightTrans()
    return self.bullet2dHightRootTrans
end

function RootNodeComponent:GetBullet2DLowTrans()
    return self.bullet2dLowRootTrans
end

function RootNodeComponent:GetBullet2DCamera()
    return self.bullet2dCamera
end


function RootNodeComponent:GetTurretSeatMode1Trans()
    return self.turretSeatMode1Trans
end

function RootNodeComponent:GetTurretSeatMode2Trans()
    return self.turretSeatMode2Trans
end


function RootNodeComponent:GetCombatTop3DRootTrans()
    return self.combatTop3dGoRootTrans
end

function RootNodeComponent:GetCombatTop3DCamera()
    return self.combatTop3dCamera
end

function RootNodeComponent:GetCombatTop2DRootTrans()
    return self.combatTop2dGoRootTrans
end

return RootNodeComponent