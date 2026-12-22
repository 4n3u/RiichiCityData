local SpriteLoader = class()

function SpriteLoader:ctor()
    self.refCountInfo = {}
end

function SpriteLoader:Load(path, name)
    local tmpPrefab = csharp.ResourceMgr:LoadSprite(path, name, false)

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
    end

    return tmpPrefab
end

function SpriteLoader:UnLoad(path, name)
    local tmpName2RefCount = self.refCountInfo[path]

    if tmpName2RefCount == nil then
        return
    end

    if tmpName2RefCount[name] == nil then
        return
    end

    csharp.ResourceMgr:UnLoadWithCount(path, tmpName2RefCount[name])
    tmpName2RefCount[name] = nil
end

function SpriteLoader:UnLoadAll()
    for k, v in pairs(self.refCountInfo) do
        for k1, v1 in pairs(v) do
            csharp.ResourceMgr:UnLoadWithCount(k, v1)
        end
    end

    self.refCountInfo = {}
end

return SpriteLoader