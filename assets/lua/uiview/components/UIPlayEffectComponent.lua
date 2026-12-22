-- UI播放特效组件、不用关心层级
---@class UIPlayEffectComponent
local UIPlayEffectComponent = class()

function UIPlayEffectComponent:OnInit(UIEntity)
    self.uiEntityCache = UIEntity
end

function UIPlayEffectComponent:OnClose()
    self:ClearAllEffect()
end

function UIPlayEffectComponent:OnDestroy()
    self:ClearAllEffect()
end

function UIPlayEffectComponent:PlayEffect(effectPath, effectName, duration, parent, pos)
    local tmpLayerID = parent.gameObject.layer
    local tmpSortingLayerID = UIViewHelper.GetLayerIDByUILayer(self.uiEntityCache:GetUILayer())
    local tmpSortOrder = self.uiEntityCache:GetViewTopOrder() + 1
    local tmpEffectID

    if pos then
        tmpEffectID = GameModules.EffectMgr:PlayUIEffect2(effectPath, effectName, duration, parent, pos, tmpLayerID, tmpSortingLayerID, tmpSortOrder)
    else
        tmpEffectID = GameModules.EffectMgr:PlayUIEffect1(effectPath, effectName, duration, parent, tmpLayerID, tmpSortingLayerID, tmpSortOrder)
    end

    if duration <= 0 then
        if not self.effectsID then
            self.effectsID = {}
        end
        
        table.insert(self.effectsID, tmpEffectID)
    end

    return tmpEffectID
end

function UIPlayEffectComponent:PlayEffectWithParent(effectPath, effectName, parent, duration)
    local tmpEffectID = GameModules.EffectMgr:PlayEffectWithParent(effectPath, effectName, parent, duration)
    if duration <= 0 then
        if not self.effectsID then
            self.effectsID = {}
        end
        
        table.insert(self.effectsID, tmpEffectID)
    end

    return tmpEffectID
end

function UIPlayEffectComponent:GetEffectTrans(effectID)
    return GameModules.EffectMgr:GetEffectTrans(effectID)
end

function UIPlayEffectComponent:DestroyEffect(effectID)
    GameModules.EffectMgr:DestroyEffect(effectID)
    if self.effectsID ~= nil then
        for _, id in ipairs(self.effectsID) do
            if id == effectID then
                table.remove(self.effectsID, _)
                break
            end
        end
    end
end

function UIPlayEffectComponent:ClearAllEffect()
    if self.effectsID then
        local tmpEffectMgr = GameModules.EffectMgr

        for k, v in pairs(self.effectsID) do
            tmpEffectMgr:DestroyEffect(v)
        end
        self.effectsID = nil
    end
end

return UIPlayEffectComponent