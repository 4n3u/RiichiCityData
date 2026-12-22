local Const = require "UIView/MiniGame/MemoryMahjong/MemoryMahjongConst"
local LuaDataBinderComp = csharp.LuaDataBinderComp
---@class MemoryMahjongCard
local M = class()
local FaceRotation = Quaternion.Euler(180, 0, 0)
local BackRotation = Quaternion.Euler(0, 0, 0)
local CollectRotation = Quaternion.Euler(0, 0, 0)
local FlipMiddleRotation = Quaternion.Euler(90, 0, 0)

function M:ctor(go, cell, clickOwner, clickHandler)
    self.go = go
    self.transform = go.transform
    self.dataBinder = LuaDataBinderComp.GetOrAdd(go)
    local lightTrans = self.transform:Find("lightGo")
    self.lightGo = lightTrans and lightTrans.gameObject
    self.dataBinder.luaTable = self
    self.dataBinder.eventHandler.luaTable = self
    self.dataBinder.eventHandler.isStaticTrigger = true
    self:SetTouchable(true)
    self.cell = cell
    self.card = 0
    self.baoMap = nil
    self.baoLightGo = nil
    self.state = Const.CardState.Back
    self.selected = false
    self.isFloating = false
    self.floatBasePos = nil
    self.defaultBackTextures = nil
    self.clickOwner = clickOwner
    self.clickHandler = clickHandler
    self:SetSelected(false)
    self:InitDefaultBackTextures()
end

-- 记忆麻将只使用默认牌背；这里按单张牌实例处理，不改普通牌桌的 DeskMatConfig。
function M:InitDefaultBackTextures()
    local cardBackId = Const.DefaultCardBackId
    self.defaultBackTextures = {
        private = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_normal_" .. cardBackId),
        heap = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_heap_" .. cardBackId),
        shadow = GameModules.ResMgr:LoadTexture(EResType.TileTexture, "majinagzi_shadow_" .. cardBackId),
    }
end

-- 切换 LockNode/Private/Heap 材质后，给当前麻将子实例补上默认牌背贴图。
function M:ApplyDefaultBackTexture(node)
    if not self.dataBinder or not self.dataBinder.meshRender or not self.defaultBackTextures then
        return
    end

    local texture = self.defaultBackTextures.private
    if node == EMjTileNode.Heap then
        texture = self.defaultBackTextures.heap
    elseif node == EMjTileNode.Private then
        texture = self.defaultBackTextures.private
    elseif node == EMjTileNode.LockNode then
        texture = self.defaultBackTextures.private
    end

    local material = self.dataBinder.meshRender.material
    if material and texture then
        material.mainTexture = texture
    end
end

-- 打开麻将 prefab 的碰撞盒，并设置为牌桌射线能检测到的 Layer。
function M:SetTouchable(active)
    if self.dataBinder and self.dataBinder.boxCollider then
        self.dataBinder.boxCollider.enabled = active == true
    end
    if active and self.go then
        csharp.Util.SetLayer(self.go, EMjLayer.MjTile)
    end
end

function M:SetCard(card)
    self.card = card or self.card or 0
end

-- 设置当前小局真实宝牌表，牌值变化或明暗变化后会据此刷新扫光。
function M:SetBaoMap(baoMap)
    self.baoMap = baoMap
    self:RefreshBaoLight()
end

-- 判断当前牌是否需要显示宝牌扫光，普通宝牌按指示牌换算结果，赤宝牌沿用牌桌通用判断。
function M:IsNeedBaoLight()
    if self.state ~= Const.CardState.FaceUp or self.card == nil or self.card == 0 then
        return false
    end

    local realFlag = self.card & 0xFF
    if self.baoMap and self.baoMap[realFlag] == true then
        return true
    end
    return GameHelper.IsChiBaoPai ~= nil and GameHelper.IsChiBaoPai(self.card) == true
end

-- 刷新宝牌通用扫光。注意这里不能复用 lightGo，lightGo 是本玩法的预选状态节点。
function M:RefreshBaoLight()
    self:SetBaoLight(self:IsNeedBaoLight())
end

function M:SetBaoLight(active)
    if active then
        if self.baoLightGo == nil then
            self.baoLightGo = GameModules.EffectMgr:GetMJLightGo()
            local parentTrans = self.dataBinder and self.dataBinder.eventHandler and self.dataBinder.eventHandler.transform or self.transform
            local lightTrans = self.baoLightGo.transform
            lightTrans.parent = parentTrans
            lightTrans.localPosition = Vector3.New(0, 0, 0)
            lightTrans.localEulerAngles = Vector3.New(0, 0, 0)
            lightTrans.localScale = Vector3.New(1, 1, 1)
        end
        self.baoLightGo:SetActive(true)
        GameModules.EffectMgr:SyncMJLightAnimatorTime(self.baoLightGo)
    elseif self.baoLightGo ~= nil then
        GameModules.EffectMgr:DestroyMJLightGo(self.baoLightGo)
        self.baoLightGo = nil
    end
end

function M:SetBack(applyRotation)
    self.state = Const.CardState.Back
    self:SetSelected(false)
    self:RefreshBaoLight()
    if self.go then
        self:ShowSceneCard(0)
    end
    if applyRotation ~= false and self.transform then
        self.transform.localRotation = BackRotation
    end
end

function M:SetFace(card, applyRotation)
    self:SetCard(card)
    self.state = Const.CardState.FaceUp
    if self.go and self.card ~= 0 then
        self:ShowSceneCard(self.card)
    end
    self:RefreshBaoLight()
    if applyRotation ~= false and self.transform then
        self.transform.localRotation = FaceRotation
    end
end

function M:ShowSceneCard(flag)
    local dataBinder = self.dataBinder
    if dataBinder.textureCmp then
        if flag == nil or flag == 0 or flag == GameHelper.GetBaiFlag() then
            dataBinder.textureCmp.gameObject:SetActive(false)
        else
            dataBinder.textureCmp.gameObject:SetActive(true)
            dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(flag))
        end
    end
    if dataBinder.smallTextureCmp then
        dataBinder.smallTextureCmp.gameObject:SetActive(false)
    end
    if dataBinder.titleTexWG then
        dataBinder.titleTexWG.gameObject:SetActive(false)
    end
end

function M:SetSelected(active)
    self.selected = active == true
    if self.lightGo then
        if self.selected and self.transform then
            -- lightGo 是 self.transform 的子节点，会继承牌本体当前的翻面旋转（BackRotation/FaceRotation）：
            -- 已经翻开的明牌是 FaceRotation（绕 X 转 180°），发光效果跟着转 180° 后朝向背对摄像机，
            -- 视觉上像没有激活。这里把 lightGo 的本地旋转设成牌当前旋转的逆旋转，
            -- 抵消掉父节点旋转，让发光的世界朝向始终固定，跟牌是正面还是背面无关
            -- （180° 旋转的逆旋转是它自己，所以正面牌上抵消后净旋转和背面牌一致）。
            self.lightGo.transform.localRotation = Quaternion.Inverse(self.transform.localRotation)
        end
        self.lightGo:SetActive(self.selected)
    end
end

function M:SetCollected(active)
    if active then
        self.state = Const.CardState.Collected
    end
    self:SetSelected(false)
    self:RefreshBaoLight()
    self:SetTouchable(active ~= true)
    self.go:SetActive(not active)
end

-- 重置预选光效和悬浮高度，重新开局或重建牌桌时调用。
function M:ResetSelectState()
    if self.transform then
        self.transform:DOKill()
    end
    self:SetSelected(false)
    self.isFloating = false
    self.floatBasePos = nil
end

-- 设置牌桌中间翻牌区显示状态。
function M:SetTableView()
    if self.dataBinder then
        GameHelper.ChangeToLockView(self.dataBinder, false)
        GameHelper.UpdateCardNode(self.dataBinder, EMjTileNode.Heap)
        self:ApplyDefaultBackTexture(EMjTileNode.Heap)
    end
end

-- 设置玩家收牌区显示状态，我方锁定视角节点需要使用 LockMjTile 层和对应材质。
function M:SetCollectView(isSelf)
    if self.dataBinder then
        GameHelper.ChangeToLockView(self.dataBinder, isSelf == true)
        if isSelf then
            GameHelper.UpdateCardNode(self.dataBinder, EMjTileNode.LockNode)
            self:ApplyDefaultBackTexture(EMjTileNode.LockNode)
        else
            GameHelper.UpdateCardNode(self.dataBinder, EMjTileNode.Private)
            self:ApplyDefaultBackTexture(EMjTileNode.Private)
        end
    end
end

function M:PlayFlip(card, cb)
    self:PlayFlipTween(BackRotation, FaceRotation, function()
        self:SetFace(card, false)
    end, cb)
end

function M:PlayFlipBack(cb)
    self:PlayFlipTween(FaceRotation, BackRotation, function()
        self:SetBack(false)
    end, cb)
end

-- 确认选择已明牌时不再翻转，只做浮起表现。
function M:PlayFloatUp(cb)
    if not self.transform then
        if cb then
            cb()
        end
        return
    end

    self:SetSelected(false)
    if not self.isFloating then
        local pos = self.transform.localPosition
        self.floatBasePos = Vector3.New(pos.x, pos.y, pos.z)
    end

    local basePos = self.floatBasePos or self.transform.localPosition
    local toPos = Vector3.New(basePos.x, basePos.y + Const.Anim.SelectFloatY, basePos.z)
    self.isFloating = true
    self.transform:DOLocalMove(toPos, Const.Anim.SelectFloatTime):SetEase(csharp.Ease.OutQuad):OnComplete(function()
        if cb then
            cb()
        end
    end)
end

-- 组成面子/雀头时，牌已经瞬间摆到收牌区"入口"位置（调用方已经 PlayMoveTo 过），
-- 这里只负责从入口滑进最终收牌槽位，复用牌桌"碰牌"同款的移动手感。
function M:PlayGatherTo(localPos, duration, cb)
    if not self.transform then
        if cb then
            cb()
        end
        return
    end

    self.transform:DOKill()
    self.transform:DOLocalMove(localPos, duration):SetEase(csharp.Ease.OutQuad):OnComplete(function()
        if cb then
            cb()
        end
    end)
end

-- 组合失败时，牌需要和翻回表现一起落回原位。
function M:PlayFlipBackAndDrop(cb)
    if not self.transform then
        self:SetBack(false)
        if cb then
            cb()
        end
        return
    end

    local basePos = self.floatBasePos or self.transform.localPosition
    local halfTime = (Const.Anim.FlipTime or 0.24) * 0.5
    self.transform:DOKill()
    self:SetSelected(false)
    SoundManager.Play("se_event_KD_mg_invert", SoundType.UI)
    self.transform:DOLocalMove(basePos, Const.Anim.SelectFloatTime):SetEase(csharp.Ease.OutQuad)
    self.transform.localRotation = FaceRotation
    self.transform:DOLocalRotateQuaternion(FlipMiddleRotation, halfTime):SetEase(csharp.Ease.InQuad):OnComplete(function()
        self:SetBack(false)
        self.transform:DOLocalRotateQuaternion(BackRotation, halfTime):SetEase(csharp.Ease.OutQuad):OnComplete(function()
            self.transform.localRotation = BackRotation
            self.isFloating = false
            self.floatBasePos = nil
            if cb then
                cb()
            end
        end)
    end)
end

-- 组合失败但牌仍保持正面时，只落回原位。
function M:PlayDropDown(cb)
    if not self.transform or not self.isFloating then
        if cb then
            cb()
        end
        return
    end

    local basePos = self.floatBasePos or self.transform.localPosition
    self:SetSelected(false)
    self.transform:DOLocalMove(basePos, Const.Anim.SelectFloatTime):SetEase(csharp.Ease.OutQuad):OnComplete(function()
        self.isFloating = false
        self.floatBasePos = nil
        if cb then
            cb()
        end
    end)
end

function M:PlayFlipTween(fromRotation, toRotation, switchFaceFunc, cb)
    if not self.transform then
        if switchFaceFunc then
            switchFaceFunc()
        end
        if cb then
            cb()
        end
        return
    end

    local halfTime = (Const.Anim.FlipTime or 0.24) * 0.5
    self.transform:DOKill()
    self.transform.localRotation = fromRotation
    SoundManager.Play("se_event_KD_mg_invert", SoundType.UI)
    self.transform:DOLocalRotateQuaternion(FlipMiddleRotation, halfTime):SetEase(csharp.Ease.InQuad):OnComplete(function()
        if switchFaceFunc then
            switchFaceFunc()
        end
        self.transform:DOLocalRotateQuaternion(toRotation, halfTime):SetEase(csharp.Ease.OutQuad):OnComplete(function()
            self.transform.localRotation = toRotation
            if cb then
                cb()
            end
        end)
    end)
end

function M:PlayMoveTo(parentTrans, localPos, cb)
    self.transform:DOKill()
    self:SetSelected(false)
    self.isFloating = false
    self.floatBasePos = nil
    self.transform.parent = parentTrans
    self.transform.localPosition = localPos
    self.transform.localRotation = CollectRotation
    self.transform.localScale = Vector3.New(1, 1, 1)
    self:SetTouchable(false)
    if cb then
        cb()
    end
end

-- 3D 麻将子点击事件由 prefab 上的 EventHandlerComp 转发到这里。
function M:OnClick()
    if self.clickHandler then
        self.clickHandler(self.clickOwner, self.go, self.cell)
    end
end

function M:Release()
    if self.transform then
        self.transform:DOKill()
    end
    if self.dataBinder then
        if self.dataBinder.boxCollider then
            self.dataBinder.boxCollider.enabled = false
        end
        self:SetSelected(false)
        self.dataBinder.luaTable = nil
        self.dataBinder.eventHandler.luaTable = nil
    end
    self:SetBaoLight(false)
    self.go = nil
    self.transform = nil
    self.dataBinder = nil
    self.lightGo = nil
    self.baoMap = nil
    self.baoLightGo = nil
    self.floatBasePos = nil
    self.clickOwner = nil
    self.clickHandler = nil
end

return M
