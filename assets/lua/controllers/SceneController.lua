local SceneController = class()

function SceneController:Init()
    self.CurScene = SceneType.Main
end

function SceneController:LoadScene(sceneName, hasLoading)
    csharp.SceneManager.LoadScene(sceneName)
end

function SceneController:LoadSceneAsync(sceneName)
    return csharp.SceneManager.LoadSceneAsync(sceneName)
end

function SceneController:GetCurScene()
    return self.CurScene
end

function SceneController:OnLevelLoaded(level, sceneName)
	self.CurScene = sceneName
    --GameFrame.Util.ClearMemory();
    UnityEngine.Resources.UnloadUnusedAssets();
    Event.Brocast(InternalEvt.CMD_LEVEL_LOADED, sceneName)
    -- if sceneName ~= SceneType.NormalGame then
    --     Event.Brocast(InternalEvt.CMD_LEVEL_LOADED, sceneName)
    -- end
end

function SceneController:Release()

end

return SceneController