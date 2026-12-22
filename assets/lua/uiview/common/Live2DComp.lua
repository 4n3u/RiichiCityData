--[[
--- Created by jack.xiao.
--- DateTime: 2024/1/23 17:43
--- Live2D组件
---]]

---@class Live2DComp
local M = class()

function M:ctor(rootTran, uiResLoaderCmpt, playComplete, selfp)
    self.rootTran = rootTran
    self.uiResLoaderCmpt = uiResLoaderCmpt
    self.playComplete = playComplete
    self.selfp = selfp
end

function M:LoadModel(prefabName, localPos, localScale)
    local prefab = self.uiResLoaderCmpt:LoadPrefab(EResType.Live2D, prefabName)
    self.model = FunctionUtil.newObject(prefab, self.rootTran)
    local tran = self.model.transform
    tran.localScale = localScale or Vector3.one*540
    if localPos ~= nil then
        tran.localPosition = localPos
    end
    self.live2DComp = self.model:AddComponent(typeof(Live2DComp))
    self.live2DComp.playComplete = function(aniName)
        if self.playComplete ~= nil then
            self.playComplete(selfp, aniName)
        end
    end
end

function M:PlayAnimation(animationName)
    self.live2DComp:PlayAnimation(animationName)
end

function M:SetSortOrder(sortingOrder, sortingLayer)
    self.live2DComp:SetSortOrder(sortingOrder, sortingLayer)
end

return M