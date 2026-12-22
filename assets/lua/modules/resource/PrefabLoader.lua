local M = class()

function M:ctor()
    self.refCountInfo = {}
    self.gameObjectList = {};
end

function M:Load(path, name,roleID,skinId,model,resLoad,parent)
    local tmpPrefab;
    if path == EResType.Spine and roleID ~= nil then
        if CommonHelper.CheckRoleSpineExist(name) then
            tmpPrefab = FunctionUtil.LoadPrefabWithDepGuard(path, name)
        end
    else
        tmpPrefab = FunctionUtil.LoadPrefabWithDepGuard(path, name)
    end
    local is2D = false;
    if tmpPrefab ~= nil then
        local tmpName2RefCount = self.refCountInfo[path]

        if tmpName2RefCount == nil then
            tmpName2RefCount = {}
            self.refCountInfo[path] = tmpName2RefCount
        end

        if tmpName2RefCount[name] == nil then
            tmpName2RefCount[name] = 1
        else
            tmpName2RefCount[name] = tmpName2RefCount[name] + 1
        end
    else
        if path == EResType.Spine and roleID ~= nil then
            is2D = true;
            local gameObject = csharp.GameObject.New()
            local transform = gameObject.transform;
            transform.localScale = Vector3(1,1,1);
            local image = LuaUtil.GetOrAddComponent(transform, typeof("UnityEngine.UI.Image"));
            UIHelper.LoadRoleImg(roleID,skinId,model,resLoad,image,EnumDefine.ShowRolePanel.Hall);
            tmpPrefab = gameObject;
            --if parent ~= nil then
            --    tmpPrefab.transform.localScale = Vector3(1/parent.transform.localScale.x,1/parent.transform.localScale.y,1);
            --end
            table.insert(self.gameObjectList,gameObject);
            Event.Brocast(InternalEvt.load_preload_spine,{name});
        end
    end
    return tmpPrefab,is2D
end

function M:UnLoad(path, name)
    local tmpName2RefCount = self.refCountInfo[path]

    if tmpName2RefCount == nil then
        return
    end

    if tmpName2RefCount[name] == nil then
        return
    end

    FunctionUtil.UnLoadWithDepGuard(path, name, tmpName2RefCount[name])
    tmpName2RefCount[name] = nil
end

function M:UnLoadAll()
    if self.gameObjectList ~= nil then
        for i, v in pairs(self.gameObjectList) do
            FunctionUtil.destroy(v);
        end
    end
    self.gameObjectList = {};
    for k, v in pairs(self.refCountInfo) do
        for k1, v1 in pairs(v) do
            FunctionUtil.UnLoadWithDepGuard(k, k1, v1)
        end
    end

    self.refCountInfo = {}
end

return M