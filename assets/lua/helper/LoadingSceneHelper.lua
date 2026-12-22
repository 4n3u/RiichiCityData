LoadingSceneHelper = {}
local this = LoadingSceneHelper
local csharp = csharp
InternalEvt.LOADING_SCENE_UPDATE_FAIL = "LOADING_SCENE_UPDATE_FAIL"
InternalEvt.CMD_LEVEL_LOADED = "CMD_LEVEL_LOADED"

local scene_name_2_cfg = {
    [SceneType.MusicGame]                = {path = "Scene", name = "MusicGame"},
    [SceneType.NormalGame]               = {path = "Scene", name = "NormalGame"},
    [SceneType.LotteryScene]             = {path = "Scene", name = "paomian"},
    [SceneType.TablePreview]             = {path = "Scene",name = "TablePreview"},
    [SceneType.TournamentMatchingResult] = {path = "Scene",name = "TournamentMatchingResult"},
    [SceneType.DiscussGame]              = {path = "Scene", name = "DiscussGame"},
    [SceneType.DropMjGame]               = {path = "Scene", name = "DropMjGame"},
    [SceneType.PacManGame]               = {path = "Scene", name = "PacManGame"},
    [SceneType.RogueLikeGame]            = {path = "Scene", name = "RogueLikeGame"},
    [SceneType.FlappyBirdGame]           = {path = "Scene", name = "FlappyBirdGame"},
    [SceneType.StoryCity]                = {path = "Scene", name = "StoryCityMap"},
    [SceneType.SkillMahjong]             = {path = "Scene", name = "SkillMahjong"},
    [SceneType.SkillMahjongMap]          = {path = "Scene", name = "SkillMahjongMap"},
    [SceneType.MemoryMahjong]            = {path = "Scene", name = "MemoryMahjong"},

}

function LoadingSceneHelper.LoadScene(nextSceneType)
    --后续的场景都会打成bundle，所以需要先加载bundle
    local cfg = scene_name_2_cfg[nextSceneType]
    if cfg ~= nil then
        GameModules.ResMgr:LoadSceneBundle(cfg.path, cfg.name)
        if not csharp.Application.isEditor or AppInfo.UpdateMode then
            return GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):LoadSceneAsync(nextSceneType)
        else
            return csharp.Util.LoadSceneAsync(cfg.path, cfg.name)
        end
    else
        GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):LoadScene(nextSceneType)
    end
end

function LoadingSceneHelper.LoadSceneByMode(nextSceneType,mode)
    --后续的场景都会打成bundle，所以需要先加载bundle
    local cfg = scene_name_2_cfg[nextSceneType]
    if cfg ~= nil then
        GameModules.ResMgr:LoadSceneBundle(cfg.path, cfg.name)
        return csharp.SceneManager.LoadSceneAsync(cfg.name,mode)
    else
        GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):LoadScene(nextSceneType)
    end
end

function LoadingSceneHelper.LoadPreview(nextSceneType,mode)
    local cfg = scene_name_2_cfg[nextSceneType]
    if cfg ~= nil then
        GameModules.ResMgr:LoadSceneBundle(cfg.path, cfg.name)
        if not csharp.Application.isEditor or AppInfo.UpdateMode then
           return csharp.SceneManager.LoadScene(cfg.name,mode)
        else
            return csharp.Util.LoadSceneAsync(cfg.path, cfg.name)
        end
    else
        GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):LoadScene(nextSceneType)
    end
end

function LoadingSceneHelper.PreLoadScene(nextSceneType, cb, ...)
    if csharp.Application.isEditor and not AppInfo.UpdateMode then
        if cb ~= nil then
            cb(...)
        end
        return
    end
    local cfg = scene_name_2_cfg[nextSceneType]
    if cfg ~= nil then
        return GameModules.ResMgrAsync:LoadSceneBundleAsync(cfg.path, cfg.name, cb, ...)
    end
end

function LoadingSceneHelper.StopPreLoadScene(info)
    if info ~= nil then
        GameModules.ResMgrAsync:StopLoadingInfo(info)
    end
end

return LoadingSceneHelper