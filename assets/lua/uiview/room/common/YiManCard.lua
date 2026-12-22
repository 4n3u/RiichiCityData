local csharp = csharp
local GameParam = GameParam
local LuaDataBinderComp = csharp.LuaDataBinderComp
local GameHelper = GameHelper
local flag_to_small_tex = GameHelper.GetSamllTexCfg()

local M = class()

function M:Load(flag, parent)
    local MjTileResName = GameParam.MjTileResName
    local pool = csharp.ObjPoolMgr:GetPool(MjTileResName)
    if pool == nil then
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, MjTileResName)
        pool = csharp.ObjPoolMgr:CreatePool(MjTileResName, 10, prefab)
    end

    self.cardGo = csharp.ObjPoolMgr:Get(MjTileResName)

    local cardTrans = self.cardGo.transform
    cardTrans:SetParent(parent)
    cardTrans.localPosition = Vector3.zero
    cardTrans.localRotation = Quaternion.identity

    local dataBinder = LuaDataBinderComp.GetOrAdd(self.cardGo)
    dataBinder.luaTable = self

    if flag == 0 or flag == GameHelper.GetBaiFlag() then
        --白板不需要贴图
        dataBinder.textureCmp.gameObject:SetActive(false)
        dataBinder.smallTextureCmp.gameObject:SetActive(false)
    else
        if flag_to_small_tex[flag] then
            dataBinder.textureCmp.gameObject:SetActive(false)
            dataBinder.smallTextureCmp.gameObject:SetActive(true)
            dataBinder.smallTextureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
        else
            dataBinder.textureCmp.gameObject:SetActive(true)
            dataBinder.smallTextureCmp.gameObject:SetActive(false)
            dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
        end
    end

    for i = 0, 2 do
        dataBinder.shadows[i]:SetActive(false)
    end
    if flag ~= 0 and GameParam.ShowMjTileWG then
        dataBinder.titleTexWG.gameObject:SetActive(true)
        dataBinder.titleTexWG:SetTexSpriteName(GameHelper.GetTexWGNameByFlag(flag))
    else
        dataBinder.titleTexWG.gameObject:SetActive(false)
    end
    GameHelper.UpdateCardNode(dataBinder, EMjTileNode.LockNode)
end

function M:Unload()
    if self.cardGo ~= nil then
        local MjTileResName = GameParam.MjTileResName
        local pool = csharp.ObjPoolMgr:GetPool(MjTileResName)
        if pool ~= nil then
            csharp.ObjPoolMgr:Release(MjTileResName, self.cardGo)
        else
            csharp.GameObject.Destroy(self.cardGo)
        end
        self.cardGo = nil
    end
end

return M