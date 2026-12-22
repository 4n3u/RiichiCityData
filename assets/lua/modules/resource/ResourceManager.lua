EResType = {
    Atlas                = "Atlas",              --atlas的详细定义在EnumDefine.EAtlasName
    Audio                = "Audio",
    Background           = "Background",
    Common               = "Common",
    Effect               = "Effect",
    Icon_Item            = "Icon/Item",
    Icon_SimpleHead      = "Icon/SimpleHead",
    Icon_Head            = "Icon/Head",
    Icon_BigHead         = "Icon/BigHead",
    Icon_RankedIcon      = "Icon/RankedIcon",
    Icon_MiniRankedIcon  = "Icon/RankedIconMini",
    Icon_RankedBigIcon   = "Icon/RankedIconBig",
    Icon_Title           = "Icon/Title",
    Icon_CostIcon        = "Icon/CostIcon",
    Icon_Emoji           = "Icon/Emoji",
    Icon_Gif             = "Atlas/Gif",
    Icon_Skin            = "Icon/Skin",
    Icon_HeadTag         = "Icon/HeadTag",
    Icon_Achievement     = "Icon/Achievement",
    Icon_StoryRoleHead   = "Icon/StoryRoleHead",
    Icon_Directive       = "Icon/Directive",
    Icon_SaySpr          = "Icon/SprWord",
    Icon_CustomerHead    = "Icon/Customer",
    Icon_RogueLike       = "Icon/RogueLike",
    Icon_RogueLikeAttr   = "Icon/RogueLikeAttr",
    Icon_ItemBg          = "Icon/ItemBg",
    Icon_SkillMahjong    = "Icon/SkillMahjongIcon",
    Icon_StarLinkHead    = "Icon/StarLinkHead",
    Icon_StarLinkBg      = "Icon/StarLinkBg",
    Icon_StarLinkPoster  = "Icon/StarLinkPoster",
    Icon_StarEmoji       = "Icon/StarEmoji",
    Icon_Club            = "Icon/Club",
    Icon_ClubMedal       = "Icon/ClubMedal",
    Path                 = "Path",
    UI                   = "UI",
    Misc                 = "Misc",
    Room                 = "Room",
    TimeLine             = "TimeLine",
    Spine                = "Spine",
    NormalSpine          = "NormalSpine",
    Audios               = "Audios",
    Live2D               = "Live2D",
    RoleImg              = "RoleImg",
    RoleHalfImg          = "RoleHalfImg",
    UIBg                 = "UIBg",
    StoryRolePoster      = "StoryRolePoster",
    DeskTexture          = "DeskTexture",
    DeskEdge             = "DeskEdge",
    TileTexture          = "TileTexture",
    Hall                 = "Hall",
    GuideImgs            = "GuideImgs",
    Videos               = "Videos",
    Atlas_Desk           = "Atlas/Desk",
    TaiwanDesk           = "Atlas/TaiwanDesk",
    AvatarFrame          = "AvatarFrame",
    Localization         = "Localization",
    Audios_blazingsoul   = "blazingsoul",
    Audios_halloween     = "halloween",
    Audios_tournament    = "tournament",
    Audios_christmas     = "christmas",
    Audios_annualreport  = "annualreport",
    Audios_whitelover    = "whitelover",
    Audios_summerLive    = "summerLive",
    Audios_cruiseship    = "cruiseship",
    Audios_comeback      = "comeback",
    Audios_lycorisrecoil = "lycorisrecoil",
    Audios_minigame      = "minigame",
    Audios_mo            = "memoriesofrain",
    Audios_storyBgm      = "storyBgm",
    StoryRole            = "StoryRole",
    StoryImg             =  "StoryImg",
    CardPools            = "CardPools",
    DirectiveWar         = "directivewar",
    YiManFlow            = "YiManFlow",
    Gallery = "Gallery",
    RogueLike = "RogueLike",
    camplogo             = "Icon/CampLogo",
    campbg               = "Icon/CampBg",
    theme                = "Icon/Theme",
    storyReelBanner      ="Icon/StoryReelBanner",
    storyReelTitle      ="Icon/StoryReelTitle",
    storyReelBg          ="ReelBg",
    HallBgPrefabs          ="HallBgPrefabs",
    HallBtnPrefabs  = "HallBtnPrefabs",
    Emoticons = "Emoticons",
    StartUpBg = "StartUpBg",
    Title      ="Title",
}

local SpriteLoader = require "Modules/Resource/SpriteLoader"
local csharp = csharp
---@class ResourceManager
local ResourceManager = class()

---@return ResourceLoadModel
function ResourceManager:GetLoadModel()
    if self.resourceLoadModel == nil then
        ---@type ResourceLoadModel
        self.resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
    end
    return self.resourceLoadModel
end

function ResourceManager:LoadPrefab(resType, resName)
    if not resType or not resName then
        logError("ResourceManager LoadPrefab: resType or resName is Nil!")
        return nil
    end

    local tmpPrefab = FunctionUtil.LoadPrefabWithDepGuard(resType, resName)
    return tmpPrefab
end

function ResourceManager:UnLoadPrefab(resType, resName, count)
    if not resType or not resName then
        logError("ResourceManager UnLoadPrefab: resType or resName is Nil!")
        return nil
    end

    FunctionUtil.UnLoadWithDepGuard(resType, resName, count or 1)
end

function ResourceManager:LoadAtlasSprite(atlasName, sprName,showLoading,callback)
    if not atlasName or not sprName then
        logError("ResourceManager LoadAtlasSprite: atlasName or sprName is Nil!")
        return nil
    end

    local tmpPath = EResType.Atlas .. "/" .. atlasName
    local bundle_name = string.lower(tmpPath);
    local loadModel = self:GetLoadModel();
    if loadModel:CheckResNeedLoad(bundle_name) then
        loadModel:LoadBaseRes({bundle_name},callback,showLoading==true);
        return nil;
    end
    local tmpSpr = csharp.ResourceMgr:LoadSprite(tmpPath, sprName, false)

    return tmpSpr
end

function ResourceManager:UnLoadAtlasSprite(atlasName, count)
    if not atlasName then
        logError("ResourceManager UnLoadAtlasSprite: atlasName is Nil!")
        return nil
    end

    local tmpPath = EResType.Atlas .. "/" .. atlasName
    csharp.ResourceMgr:UnLoadWithCount(tmpPath, count or 1)
end

function ResourceManager:LoadSprite(resType, sprName,showLoading,image)
    if not resType or not sprName then
        logError("ResourceManager LoadSprite: resType or sprName is Nil!")
        return nil
    end
    local tmpPath = resType;
    local bundle_name = string.lower(tmpPath);
    local loadModel = self:GetLoadModel();
    if loadModel:CheckResNeedLoad(bundle_name) then
        local callback;
        if not FunctionUtil.IsNil(image) then
            callback = function(success)
                if success then
                    image.sprite = csharp.ResourceMgr:LoadSprite(resType, sprName, false)
                end
            end
        end
        loadModel:LoadBaseRes({bundle_name},callback,showLoading==true);
        return nil;
    end
    local tmpSpr = csharp.ResourceMgr:LoadSprite(resType, sprName, false)
    return tmpSpr
end

function ResourceManager:LoadSingleSprite(resType, sprName,showLoading,image)
    if not resType or not sprName then
        logError("ResourceManager LoadSprite: resType or sprName is Nil!")
        return nil
    end
    local tmpPath = resType .. "/" .. sprName
    local bundle_name = string.lower(tmpPath);
    local loadModel = self:GetLoadModel();
    if loadModel:CheckResNeedLoad(bundle_name) then
        local callback;
        local isNil = FunctionUtil.IsNil(image);
        if not isNil then
            callback = function(success)
                if success then
                    image.sprite = csharp.ResourceMgr:LoadSprite(resType, sprName, true)
                end
            end
        end
        loadModel:LoadBaseRes({bundle_name},callback,showLoading==true);
        if not isNil then
            return image.sprite;
        end
        return nil;
    end
    local tmpSpr = csharp.ResourceMgr:LoadSprite(resType, sprName, true)
    if not FunctionUtil.IsNil(image) and not FunctionUtil.IsNil(tmpSpr) then
        image.sprite = tmpSpr;
    end
    return tmpSpr
end

function ResourceManager:UnLoadSprite(resType, sprName, count)
    if not resType or not sprName then
        logError("ResourceManager UnLoadSprite: resType or sprName is Nil!")
        return nil
    end

    csharp.ResourceMgr:UnLoadWithCount(resType, count or 1)
end

function ResourceManager:LoadTexture(resType, texName,showLoadingUI)
    if not resType or not texName then
        logError("ResourceManager LoadTexture: resType or texName is Nil!")
        return nil
    end
    local tmpPath = resType .. "/" .. texName
    local bundle_name = string.lower(tmpPath);
    local loadModel = self:GetLoadModel();
    if loadModel:CheckResNeedLoad(bundle_name) then
        loadModel:LoadBaseRes({bundle_name},nil,showLoadingUI==true);
        return nil;
    end
    local tmpSpr = csharp.ResourceMgr:LoadTexture(resType, texName)
    return tmpSpr
end

function ResourceManager:UnLoadTexture(resType, texName, count)
    if not resType or not texName then
        logError("ResourceManager UnLoadTexture: resType or texName is Nil!")
        return nil
    end

    local tmpPath = resType .. "/" .. texName
    csharp.ResourceMgr:UnLoadWithCount(tmpPath, count or 1)
end

function ResourceManager:LoadAudio(name,showLoadingUI)
    if not name then
        logError("ResourceManager LoadAudio: name is Nil!")
        return nil
    end
    local tmpPath = EResType.Audio .. "/" .. name
    local bundle_name = string.lower(tmpPath);
    local loadModel = self:GetLoadModel();
    if loadModel:CheckResNeedLoad(bundle_name) then
        loadModel:LoadBaseRes({bundle_name},nil,showLoadingUI==true);
        return nil;
    end
    local tmpAudio = csharp.ResourceMgr:LoadAudioClip(EResType.Audio, name)
    return tmpAudio
end

function ResourceManager:UnLoadAudio(name, count)
    if not name then
        logError("ResourceManager LoadAudio: name is Nil!")
        return nil
    end

    csharp.ResourceMgr:UnLoadWithCount(EResType.Audio, count or 1)
end

function ResourceManager:LoadAudioWithPath(path, name,showLoadingUI)
    if not name or not path then
        logError("ResourceManager LoadRoleAudio: name or path is Nil!")
        return nil
    end
    local tmpPath = EResType.Audios .. "/" .. path
    local bundle_name = string.lower(tmpPath);
    local loadModel = self:GetLoadModel();
    if loadModel:CheckResNeedLoad(bundle_name) then
        loadModel:LoadBaseRes({bundle_name},nil,showLoadingUI);
        return nil;
    end
    local tmpAudio = csharp.ResourceMgr:LoadAudioClip(tmpPath, name, false)
    return tmpAudio
end


function ResourceManager:Load()
    -- body
end

function ResourceManager:LoadSceneBundle(path, name)
    csharp.ResourceMgr:LoadSceneBundle(path, name)
end

function ResourceManager:UILoadAtlasSprite(ui, atlasName, sprName)
    if not atlasName or not sprName then
        logError("ResourceManager UILoadAtlasSprite: atlasName or sprName is Nil!")
        return nil
    end

    local tmpViewPanelName = ui:GetViewPanelName()

    if not tmpViewPanelName then
        logError("ResourceManager UILoadAtlasSprite: ViewPanelName is Nil!")
        return nil
    end

    if not self.uiName2SprLoaders then
        self.uiName2SprLoaders = {}
    end

    local tmpSprLoader = self.uiName2SprLoaders[tmpViewPanelName]

    if not tmpSprLoader then
        tmpSprLoader = SpriteLoader.new()
        self.uiName2SprLoaders[tmpViewPanelName] = tmpSprLoader
    end

    local tmpPath = EResType.Atlas .. "/" .. atlasName
    local tmpSpr = tmpSprLoader:Load(tmpPath, sprName)

    return tmpSpr
end

function ResourceManager:UILoadSprite(ui, resType, sprName)
    if not resType or not sprName then
        logError("ResourceManager LoadSprite: resType or sprName is Nil!")
        return nil
    end

    local tmpViewPanelName = ui:GetViewPanelName()

    if not tmpViewPanelName then
        logError("ResourceManager UILoadSprite: ViewPanelName is Nil!")
        return nil
    end

    if not self.uiName2SprLoaders then
        self.uiName2SprLoaders = {}
    end

    local tmpSprLoader = self.uiName2SprLoaders[tmpViewPanelName]

    if not tmpSprLoader then
        tmpSprLoader = SpriteLoader.new()
        self.uiName2SprLoaders[tmpViewPanelName] = tmpSprLoader
    end

    local tmpSpr = tmpSprLoader:Load(resType, sprName)
    return tmpSpr
end

function ResourceManager:UIUnLoadSprite(ui)
    if not self.uiName2SprLoaders then
        return
    end

    local tmpViewPanelName = ui:GetViewPanelName()

    if not tmpViewPanelName then
        logError("ResourceManager UIUnLoadSprite: ViewPanelName is Nil!")
        return nil
    end

    local tmpSprLoader = self.uiName2SprLoaders[tmpViewPanelName]

    if not tmpSprLoader then
        return
    end

    tmpSprLoader:UnLoadAll()
end

function ResourceManager:LoadVideoClip(path, name)
    return csharp.ResourceMgr:LoadVideoClip(path, name)
end

function ResourceManager:LoadFont(path,name)
    return csharp.ResourceMgr:LoadAsset(path, name)
end

return ResourceManager
