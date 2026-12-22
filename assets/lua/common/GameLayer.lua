local LayerMask = LayerMask

GameLayer = {
    LayerName_Default = "Default",
    LayerName_UI = "UI",
    LayerName_BG_2D = "bg_2d",
    LayerName_BG_3D = "bg_3d",
    LayerName_FISH_3D_NORMAL = "fish_3d_normal",
    LayerName_BULLET_2D = "bullet_2d",
    LayerName_COMBAT_TOP_3D = "combat_top_3d",
    LayerName_COMBAT_TOP_2D = "combat_top_2d",
    LayerName_TURRET = "turret",
}

GameLayer.Layer_Default = LayerMask.NameToLayer(GameLayer.LayerName_Default)
GameLayer.Layer_UI = LayerMask.NameToLayer(GameLayer.LayerName_Default)
GameLayer.Layer_BG_2D = LayerMask.NameToLayer(GameLayer.LayerName_BG_2D)
GameLayer.Layer_BG_3D = LayerMask.NameToLayer(GameLayer.LayerName_BG_3D)
GameLayer.Layer_FISH_3D_NORMAL = LayerMask.NameToLayer(GameLayer.LayerName_FISH_3D_NORMAL)
GameLayer.Layer_BULLET_2D = LayerMask.NameToLayer(GameLayer.LayerName_BULLET_2D)
GameLayer.Layer_COMBAT_TOP_3D = LayerMask.NameToLayer(GameLayer.LayerName_COMBAT_TOP_3D)
GameLayer.Layer_COMBAT_TOP_2D = LayerMask.NameToLayer(GameLayer.LayerName_COMBAT_TOP_2D)
GameLayer.Layer_TURRET = LayerMask.NameToLayer(GameLayer.LayerName_TURRET)

GameLayer.LayerMask_Default = LayerMask.GetMask(GameLayer.Layer_Default)
GameLayer.LayerMask_UI = LayerMask.GetMask(GameLayer.Layer_UI)
GameLayer.LayerMask_BG_2D = LayerMask.GetMask(GameLayer.Layer_BG_2D)
GameLayer.LayerMask_BG_3D = LayerMask.GetMask(GameLayer.Layer_BG_3D)
GameLayer.LayerMask_FISH_3D_NORMAL = LayerMask.GetMask(GameLayer.Layer_FISH_3D_NORMAL)
GameLayer.LayerMask_BULLET_2D = LayerMask.GetMask(GameLayer.Layer_BULLET_2D)
GameLayer.LayerMask_COMBAT_TOP_3D = LayerMask.GetMask(GameLayer.Layer_COMBAT_TOP_3D)
GameLayer.LayerMask_COMBAT_TOP_2D = LayerMask.GetMask(GameLayer.Layer_COMBAT_TOP_2D)
GameLayer.LayerMask_TURRET = LayerMask.GetMask(GameLayer.LayerName_TURRET)