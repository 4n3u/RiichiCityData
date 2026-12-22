-- UI中相关资源的加载组件、不用关心资源释放
---@class UIResLoaderComponent
local M = class()

function M:OnInit()
    self.atlasName2RefCount = {}
    self.resType2SprName2RefCount = {}
    self.resType2PrefabName2RefCount = {}

end

function M:OnShow()
end

function M:OnClose()
    local tmpResMgr = GameModules.ResMgr

    for k, v in pairs(self.atlasName2RefCount) do
        tmpResMgr:UnLoadAtlasSprite(k, v)
    end

    for k0, v0 in pairs(self.resType2SprName2RefCount) do
        for k1, v1 in pairs(v0) do
            tmpResMgr:UnLoadSprite(k0, k1, v1)
        end
    end

    for k0, v0 in pairs(self.resType2PrefabName2RefCount) do
        for k1, v1 in pairs(v0) do
            tmpResMgr:UnLoadPrefab(k0, k1, v1)
        end
    end

    self.atlasName2RefCount = {}
    self.resType2SprName2RefCount = {}
    self.resType2PrefabName2RefCount = {}
end

function M:OnDestroy()

end

function M:LoadAtlasSpr(atlasName, sprName, showLoading,callback)
    local tmpCount = self.atlasName2RefCount[atlasName] or 0
    tmpCount = tmpCount + 1
    self.atlasName2RefCount[atlasName] = tmpCount
    return GameModules.ResMgr:LoadAtlasSprite(atlasName, sprName,showLoading,callback)
end

function M:LoadSprite(resType, sprName,showLoading, image)
    local tmpSprName2RefCount = self.resType2SprName2RefCount[resType]

    if tmpSprName2RefCount == nil then
        tmpSprName2RefCount = {}
        self.resType2SprName2RefCount[resType] = tmpSprName2RefCount
    end

    local tmpCount = tmpSprName2RefCount[sprName] or 0
    tmpCount = tmpCount + 1
    tmpSprName2RefCount[sprName] = tmpCount

    return GameModules.ResMgr:LoadSprite(resType, sprName,showLoading, image)
end

function M:LoadSingleSprite(resType, sprName,showLoading,image)
    local bundle_name = resType .. "/" .. sprName
    local tmpSprName2RefCount = self.resType2SprName2RefCount[bundle_name]
    if tmpSprName2RefCount == nil then
        tmpSprName2RefCount = {}
        self.resType2SprName2RefCount[bundle_name] = tmpSprName2RefCount
    end

    local tmpCount = tmpSprName2RefCount[sprName] or 0
    tmpCount = tmpCount + 1
    tmpSprName2RefCount[sprName] = tmpCount

    return GameModules.ResMgr:LoadSingleSprite(resType, sprName,showLoading,image);
end

function M:LoadPrefab(resType, prefabName)
    local tmpPrefabName2RefCount = self.resType2PrefabName2RefCount[resType]
    if tmpPrefabName2RefCount == nil then
        tmpPrefabName2RefCount = {}
        self.resType2PrefabName2RefCount[resType] = tmpPrefabName2RefCount
    end
    local tmpCount = tmpPrefabName2RefCount[prefabName] or 0
    tmpCount = tmpCount + 1
    tmpPrefabName2RefCount[prefabName] = tmpCount
    return GameModules.ResMgr:LoadPrefab(resType, prefabName)
end

--[[
    加载道具图标
]]
function M:LoadItem(sprName)
    if string.find(sprName, "language_") then--若果需要多语言icon
        local sprite_path, prefix = LocalizationUtil.GetLanSpritePath(nil, EResType.Icon_Item);
        local res_name = sprName
        if prefix ~= nil then
            res_name = sprName .. prefix
        end
        return self:LoadSprite(EResType.Icon_Item, res_name)
    end
    return self:LoadSprite(EResType.Icon_Item, sprName)
end

function M:LoadRankedIcon(level, player_count,is_tw)
    if level == nil then
        logError("level is nil")
        level = 1
    end
    if player_count == nil then
        player_count = 4
    end
    local suffix = ""
    if player_count == 3 then
        suffix = "_3p"
    end

    if is_tw then
        suffix = "_tw"
    end

    --做个兼容
    if level > 21 then
        level = 21
    end    
    
    return self:LoadSprite(EResType.Icon_RankedIcon, "ranked_" .. level .. suffix)
end

function M:LoadTitle(id)
    if id == nil then
        id = 0
    end
    local titleIconRes = self:LoadSprite(EResType.Icon_Title, "title_" .. id)
    if titleIconRes == nil or titleIconRes == "" then
        titleIconRes = self:LoadSprite(EResType.Icon_Title, "title_" .. 0)
    end
    return titleIconRes
end

function M:LoadAchievementIcon(id)
    if id == nil then
        id = 10001 
    end
    local achIconRes = self:LoadSprite(EResType.Icon_Achievement, "achieve_icon_" .. id)
    if achIconRes == nil or achIconRes == "" then
        achIconRes = self:LoadSprite(EResType.Icon_Achievement, "achieve_icon_" .. 10001)
    end
    return achIconRes
end

function M:LoadSaySpr(spr_name)
    if spr_name == nil then
        return
    end
    local spr = self:LoadSprite(EResType.Icon_SaySpr, spr_name)
    return spr
end

function M:LoadStoryHead(fileName)
    local icon = self:LoadSprite(EResType.Icon_StoryRoleHead,fileName)
    return icon
end

function M:LoadDirectiveIcon(id)
    local icon = self:LoadSprite(EResType.Icon_Directive,"directive_"..id)
    if icon == nil  then
        icon = self:LoadSprite(EResType.Icon_Directive, "directive_" .. 1001)
    end
    return icon
end

--加载皮肤等级flag ssr ur ...
function M:LoadSkinLevelFlag(skin_id)
    local cfg = Configuration.role_skin_config[skin_id]
    if cfg and cfg.skin_level and cfg.skin_level > 0 then
       local sprite = self:LoadAtlasSpr(EnumDefine.AtlasName.Shop, "shop_skin_level_" .. cfg.skin_level)
       return sprite
    else
        return nil
    end
end

--加载信誉等级icon
function M:LoadCaptainIcon(level)
    local sprite = self:LoadAtlasSpr("CreditSystem", "left_reputation_icon_"..level)
    return sprite
end

---加载客服头像资源
function M:LoadCustomerHead(head_src) 
    local c_head = self:LoadSprite(EResType.Icon_CustomerHead, head_src)    
    return c_head
end

function M:LoadRogueLikeRoleSpr(role_id,spr_name)
    local path =  "Icon/role_"..role_id
    local spr = self:LoadSprite(path, spr_name)    
    return spr
end

--加载道具图标
function M:LoadRogueLikeGoodsIcon(id)
    local spr_name =  "goods_"..id
    local spr = self:LoadSprite(EResType.Icon_RogueLikeAttr, spr_name)    
    return spr
end

--加载属性图标
function M:LoadRogueLikeAttrIcon(id)
    local spr_name =  "attr_"..id
    local spr = self:LoadSprite(EResType.Icon_RogueLikeAttr, spr_name)    
    return spr
end

function M:LoadRogueLikeArmIcon(id)
    
    local spr_name =  "arm_"..id
    local spr = self:LoadSprite(EResType.Icon_RogueLikeAttr, spr_name)    
    return spr
end

function M:LoadSkillMahjongIcon(id)
    local spr_name = "skill_"..id
    local spr = self:LoadSprite(EResType.Icon_SkillMahjong,spr_name)
    return spr
end

function M:LoadSkillMahjongBigFrame(rarity)
    local spr_name = "wupinkuang_"..rarity
    local spr = self:LoadAtlasSpr("SkillMahjongGoods",spr_name)
    return spr
end

function M:LoadSkillMahjongSmallFrame(rarity)
    local spr_name = "center_you_wupin_dikuang_dikuang_"..rarity
    local spr = self:LoadAtlasSpr("SkillMahjongGoods",spr_name)
    return spr
end

function M:LoadSkillMahjongMapFrame(rarity)
    local spr_name = "rarity_"..rarity
    local spr = self:LoadAtlasSpr("SkillMahjongMap",spr_name)
    return spr
end

function M:LoadStarLinkPoster(spr_name)
    local spr = self:LoadSprite(EResType.Icon_StarLinkPoster,spr_name)
    return spr 
end

function M:LoadStarLinkHead(spr_name)
    local spr = self:LoadSprite(EResType.Icon_StarLinkHead,spr_name)
    return spr 
end

function M:LoadStarLinkBg(spr_name)
    local spr = self:LoadSprite(EResType.Icon_StarLinkBg,spr_name)
    return spr 
end

function M:LoadStarChatPoster(spr_name)
    local spr = self:LoadSprite(EResType.Icon_StarLinkBg,spr_name)
    return spr 
end

function M:LoadBigHeadByName(spr_name)
    local spr = self:LoadSprite(EResType.Icon_BigHead,spr_name)
    return spr
end

function M:LoadStarEmoji(emoji_name)
    local spr = self:LoadSprite(EResType.Icon_StarEmoji,emoji_name)
    return spr
end

function M:LoadClubIcon(icon_name)
    icon_name = "club_"..icon_name
    local spr = self:LoadSprite(EResType.Icon_Club,icon_name)
    return spr 
end

function M:LoadClubMedal(icon_name)
    icon_name = "medal_"..icon_name
    local spr = self:LoadSprite(EResType.Icon_ClubMedal,icon_name)
    return spr
end

return M