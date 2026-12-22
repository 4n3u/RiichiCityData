--[[
    麻将牌
]]
local csharp = csharp
local GameParam = GameParam
local EMjTileNode = EMjTileNode
local LuaDataBinderComp = csharp.LuaDataBinderComp
local GameHelper = GameHelper
---@class Card
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

local TimerTable = require "Common/TimerTable"
local timer_table = TimerTable.new()
local DOTween = csharp.DOTween
local offset_dis = 0.002
local move_card_time = 0.1

local ShadowPos = 
{
    Front = 1,
    Back = 2,
    Bottom = 3
}

local ColorType = EMjColorType

--[[
    使用小纹理的麻将子
]]
local flag_to_small_tex = GameHelper.GetSamllTexCfg()

--[[
    flag 为0 表示一个空的牌(其他玩家牌 或者牌堆里面的牌)
]]
function M:Init(flag)
    self.flag = flag
    self:Load()
    self.isOper              = false                 --只有自己的手上的牌才可以操作(点击出牌)
    self.pos                 = Vector3.New(0, 0, 0)
    self.netIdx              = 0                     --记录牌山下标
    self.waitLiZhiEffect     = nil                   --等待玩家立直特效
    self.LiZhiStateEffect    = nil                   --进入立直状态特效
    self.upCount             = 0;
    self.moveing             = false
    self.staticLightGo       = nil
    self.show_bao_pai_light  = false
    self.lightGo             = nil
    self.youyou_disable      = false
    self.is_bleed_chong      = false
    self.is_purgatory_chong = false
    self.recommendInfo       = false
    self.filp_done           = false
    self.cur_clip_color_type = false
    self.cur_bind_effect     = nil
    self.cur_point           = 0
    self.cur_id              = 0
end


function M:Load()

    local MjTileResName = GameParam.MjTileResName
    local pool = csharp.ObjPoolMgr:GetPool(MjTileResName)
    if pool == nil then
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Room, MjTileResName)
        pool = csharp.ObjPoolMgr:CreatePool(MjTileResName, 180, prefab)
    end

    self.cardGo = csharp.ObjPoolMgr:Get(MjTileResName)

    self.dataBinder = LuaDataBinderComp.GetOrAdd(self.cardGo)
    self.dataBinder.luaTable = self
    local eventHandler = self.dataBinder.eventHandler
    eventHandler.luaTable = self
    eventHandler.isStaticTrigger = true
    self.cardTrans = self.cardGo.transform
    self.dataBinder.smallTextureCmp.gameObject:SetActive(false)

    if self.flag == 0 or self.flag == GameHelper.GetBaiFlag() then
        --白板不需要贴图
        self.dataBinder.textureCmp.gameObject:SetActive(false)
    else
        self.dataBinder.textureCmp.gameObject:SetActive(true)
        self.dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(self.flag))
    end
    
    self.shadowGos = {}
    self.shadowGos[ShadowPos.Front] = self.dataBinder.shadows[0]
    self.shadowGos[ShadowPos.Back] = self.dataBinder.shadows[1]
    self.shadowGos[ShadowPos.Bottom] = self.dataBinder.shadows[2]
    self:ChangeToLockView(false)
    self:SetDisable(false)
    self:UpdateColor(ColorType.None)
    self:UpdateTileWG()
end

function M:UnLoad()
    self.is_bleed_chong = false
    self.is_purgatory_chong = false
    self.youyou_disable = false
    self.recommendInfo = nil
    if self.cardGo ~= nil then
        local MjTileResName = GameParam.MjTileResName
        self:ClearColors()
        local pool = csharp.ObjPoolMgr:GetPool(MjTileResName)
        if pool ~= nil then
            csharp.ObjPoolMgr:Release(MjTileResName, self.cardGo)
        else
            csharp.GameObject.Destroy(self.cardGo)
        end
        self.cardGo = nil
    end
    if self.lightGo ~= nil then
        GameModules.EffectMgr:DestroyMJLightGo(self.lightGo)
        self.lightGo = nil
    end

    if self.staticLightGo ~= nil then
        GameModules.EffectMgr:DestroyMJStaticLightGo(self.staticLightGo)
        self.staticLightGo = nil
    end


    self:RemoveWaitLiZhiEffect();
    self:RemoveLizhiStateEffect();
    self.upCount = 0;
end

--[[
    游戏结束的时候才调用
]]
function M:ClearColors()
    if self.cardGo ~= nil then
        if self.is_chong_tips or self.is_moqie_tips or self.isSign or self.is_show_bao_card or  (self.youyou_disable == false) then
            self:UpdateColor(ColorType.None)
        end
        self.is_chong_tips = nil
        self.is_moqie_tips = nil
        self.isSign = nil
    end
end

function M:Release()
    self.upCount = 0;
    self:KillTweens()
    self:UnLoad()
    self.moveing = false
    if self.dataBinder ~= nil then
        self.dataBinder.luaTable = nil
        self.dataBinder.eventHandler.luaTable = nil
    end
   
    
end

--播放鸣牌特效
function M:PlayMingpaiEffect( effect_name )
    if effect_name == nil or effect_name == "" then
        return
    end
    if self.waitMingpaiEffect ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.waitMingpaiEffect);
        self.waitMingpaiEffect = nil;
    end
    self.waitMingpaiEffect = GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, effect_name, self.cardGo.transform, -1, nil, Vector3.one)
    local trans = GameModules.EffectMgr:GetEffectTrans(self.waitMingpaiEffect)
    trans.transform.localScale = Vector3.New(0.8, 0.8, 0.8)
    trans.transform.localPosition = Vector3.New(0, 0.018, 0)
    trans.transform.localRotation = Quaternion.identity
end

function M:RemoveMingpaiEffect( ... )
    if self.waitMingpaiEffect ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.waitMingpaiEffect);
        self.waitMingpaiEffect = nil;
    end
end

--(effectPath, effectName, parent, duration, anchoredPosition, localScale)
function M:PlayWaitLizhiEffect( ... )
    if self.waitLiZhiEffect ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.waitLiZhiEffect);
        self.waitLiZhiEffect = nil;
    end
    self.waitLiZhiEffect = GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, "FX_shoupai_common", self.cardGo.transform, -1, nil, Vector3.one)
end

function M:PlayLizhiStateEffect( ... )
    if self.LiZhiStateEffect ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.LiZhiStateEffect);
        self.LiZhiStateEffect = nil;
    end
    self.LiZhiStateEffect = GameModules.EffectMgr:PlayEffectWithParent(EResType.Effect, "FX_shoupai_self", self.cardGo.transform, -1, nil, Vector3.one)
end

function M:RemoveWaitLiZhiEffect( ... )
    if self.waitLiZhiEffect ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.waitLiZhiEffect);
        self.waitLiZhiEffect = nil;
    end
end

function M:RemoveLizhiStateEffect( ... )
    if self.LiZhiStateEffect ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.LiZhiStateEffect);
        self.LiZhiStateEffect = nil;
    end
end

function M:GetFlag()
    return self.flag
end

function M:GetRealFlag()
    return self.flag & 0xFF
end

function M:IsOper()
    return self.isOper
end

function M:SetIsOper(b)
    self.isOper = b
end

--改变flag值，只会改变其他玩家的值
function M:ChangeFlag(toFlag)
    if self.is_heap_card_load then
        if self.flag == toFlag then
            return
        end
        logError("ChangeFlag, self.flag:%s,toFlag:%s", self.flag , toFlag)
    end

    if self.flag ~= 0 then
        logWarn("chagne a already know card %s", self.flag)
    end
    if toFlag == nil then
        logError("toFlag is nil")
    end
    self.flag = toFlag
    self.dataBinder.smallTextureCmp.gameObject:SetActive(false)
    if self.flag == 0 or self.flag == GameHelper.GetBaiFlag() then
        --白板不需要贴图
        self.dataBinder.textureCmp.gameObject:SetActive(false)
    else
        self.dataBinder.textureCmp.gameObject:SetActive(true)
        self.dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(self.flag))
    end
    self:UpdateTileWG()
end

--更新万国纹理
function M:UpdateTileWG()
    if not GameParam.ShowMjTileWG then
        self.dataBinder.titleTexWG.gameObject:SetActive(false)
        return
    end
    if self.flag == 0 or GameHelper.IsHuaCard(self.flag) or GameHelper.IsYouCard(self.flag) or GameHelper.IsUniCard(self.flag) or GameHelper.IsPurgatoryWildCard(self.flag) then
        self.dataBinder.titleTexWG.gameObject:SetActive(false)
    else
        self.dataBinder.titleTexWG.gameObject:SetActive(true)
        self.dataBinder.titleTexWG:SetTexSpriteName(GameHelper.GetTexWGNameByFlag(self.flag))
    end
end

function M:SetParent(p)
    self.parentTrans = p
    self.cardTrans.parent = p
    self.cardTrans.localPosition = Vector3.zero
    self.cardTrans.localScale = Vector3.one
    self.cardTrans.localRotation = Quaternion.identity
end

function M:SetPos(pos)
    self.cardTrans.localPosition = pos
    self.pos:Set(pos.x, pos.y, pos.z)
end

function M:GetPos()
    return self.pos
end

function M:GetWorldPos()
    return self.cardTrans.parent:TransformPoint(self.pos)
end

function M:UpdatePos(pos)
    self.pos:Set(pos.x, pos.y, pos.z)
end

--[[
    出牌后，整理手牌，需要动画表现
]]
function M:MoveToPos(pos, isShow,isLook,isShowHandCard)

    self:KillTweens()
    self.moveing = false
    if isShow then
        --是否横跨n个(对y轴做偏移，避免纹理重叠)
        local is_cross = (math.abs(self.pos.x - pos.x) / GameParam.MjCardW) >= 2
        local start_pos = self.cardTrans.localPosition
        local move_pos = Vector3.New(pos.x,pos.y,pos.z)
        local end_pos = Vector3.New(pos.x,pos.y,pos.z)
        if is_cross then
            if isShowHandCard and (not isLook) then
                start_pos.z = start_pos.z + offset_dis
                move_pos.z = move_pos.z + offset_dis
            else
                move_pos.y = move_pos.y + offset_dis
                start_pos.y = start_pos.y + offset_dis
            end
            self.cardTrans.localPosition = start_pos
        end
        self.moveing = true
        self.cardTrans:DOLocalMove(move_pos, move_card_time):OnComplete(function()
            self.moveing = false
            if is_cross then
                self.cardTrans.localPosition = end_pos
            end
        end)
    else
        self.cardTrans.localPosition = pos
    end
    self.isUp = false
    self.upCount = 0;
    self.pos:Set(pos.x, pos.y, pos.z)
end

function M:SetLocalAngles(rot)
    self.cardTrans.localEulerAngles = rot
end
--[[
    发牌时播放发牌效果
]]
function M:DoDealAnim(t)
    --self.cardTrans:DOLocalRotate(cache_vec3:Set(0, 0, 0), t)
    self.cardTrans:DOLocalRotateQuaternion(Quaternion.Euler(0, 0, 0), t)
end

function M:AddUpCount()
    self.upCount = self.upCount + 1;
end


function M:MoveUp()

    if not self.moveing then
        self.isUp = true
        local posZ = 0
        self.cardTrans:DOLocalMoveZ(posZ + GameParam.TouchMoveUpDis, 0.01)
        self:AddUpCount();
    end
end

function M:MoveDown()
    self.isUp = false
    self.upCount = 0;
    local posZ = 0
    self.cardTrans:DOLocalMoveZ(posZ, 0.01)
end

function M:ResetUpCount()
    self.upCount = 0;
end

function M:SetIndexOfSet(index)
    self.indexOfSet = index
end

function M:GetIndexOfSet()
    return self.indexOfSet
end

function M:OnClick()

    if self.isUp then
        self:MoveDown()
    else
        self:MoveUp()
    end
end

function M:UnSelect()
    if self.isUp then
        self:MoveDown()
    end
end

function M:Select()
    if not self.isUp then
        self:MoveUp()
        self.isUp = true
    end
end

function M:BackToSrcPos(is_disable_anim)
    self.isUp = false
    self.moveing = false
    self:KillTweens()
    if is_disable_anim then
        self.cardTrans.localPosition = self.pos
    else
        self.cardTrans:DOLocalMove(self.pos, 0.2)
    end
    self.upCount = 0;
end

function M:KillTweens()
    self.cardTrans:DOKill()
end

function M:OnBeginDrag()

end

function M:IsSelect()
    return self.isUp
end

function M:ShowShadow(b, idx)
    if b then
        for _, shadowGo in ipairs(self.shadowGos) do
            shadowGo:SetActive(false)
        end
        self.shadowGos[idx]:SetActive(true)
    else
        for _, shadowGo in ipairs(self.shadowGos) do
            shadowGo:SetActive(false)
        end
    end

    self.shadow_idx = idx
end

--[[
    牌放出来后，需要用小的纹理显示，放置纹理出现断层(目前只针对特定的几个麻将子)
]]
function M:ChangeToSmallTex()
    if self.flag == 0 or GameHelper.IsBaiBan(self.flag) then
        return
    end
    if self.is_small_tex then
        return
    end
    if flag_to_small_tex[self.flag] then
        self.dataBinder.textureCmp.gameObject:SetActive(false)
        self.dataBinder.smallTextureCmp.gameObject:SetActive(true)
        self.dataBinder.smallTextureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(self.flag))
        self.is_small_tex = true
    end
end

function M:ChangeToNormalTex()
    if not self.is_small_tex then
        return
    end
    self.is_small_tex = false
    if flag_to_small_tex[self.flag] then
        self.dataBinder.textureCmp.gameObject:SetActive(true)
        self.dataBinder.smallTextureCmp.gameObject:SetActive(false)
        self.dataBinder.textureCmp:SetTexSpriteName(GameHelper.GetTexNameByFlag(self.flag))
    end
end

--[[
    isHeapUp:如果是牌堆， 是否在最上面,如果是public则表示翻过来了
]]
function M:UpdateCardNode(node, isHeapUp)
    self.dataBinder.boxCollider.enabled = false;
    if node == EMjTileNode.LockNode then
        self:ShowShadow(false)
        self.dataBinder.meshRender.sharedMaterial = self.dataBinder.mats[1]
        self.dataBinder.boxCollider.enabled = true;
    elseif node == EMjTileNode.Heap then
        if isHeapUp then
            self:ShowShadow(false)
        else
            self:ShowShadow(true, ShadowPos.Front)
        end
        self.isHeapUp = true
        self.dataBinder.meshRender.sharedMaterial = self.dataBinder.mats[2]
    elseif node == EMjTileNode.Private then
        self:ShowShadow(true, ShadowPos.Bottom)
        self.dataBinder.meshRender.sharedMaterial = self.dataBinder.mats[0]
    else
        --public discard
        if isHeapUp then
            self:ShowShadow(true, ShadowPos.Front)
        else
            self:ShowShadow(true, ShadowPos.Back)
        end
        
        self.dataBinder.meshRender.sharedMaterial = self.dataBinder.mats[1]
    end
end

function M:ShowShadowFront()
    self:ShowShadow(true, ShadowPos.Front)
end

function M:ShowShadowBack()
    self:ShowShadow(true, ShadowPos.Back)
end


function M:ShowShadowBottom()
    self:ShowShadow(true, ShadowPos.Bottom)
end

--local tile_tex_scale = Vector3.New(0.75, 0.9 , 0.8333342)
--local tile_tex_scale = Vector3.New(0.8333333, 1, 0.9259269)
--local tile_tex_scale = Vector3.New(0.7916666, 0.95, 0.8796306)
--整体缩放 1/0.9倍(这个固定缩放不会变)
--local lock_tile_tex_scale = Vector3.New(0.8333333, 1, 0.8333333)
function M:ChangeToLockView(b)
    GameHelper.ChangeToLockView(self.dataBinder, b)
    -- if b then
    --     csharp.Util.SetLayer(self.cardGo, EMjLayer.LockMjTile)
    --     self.dataBinder.smallTextureCmp.transform.localScale = lock_tile_tex_scale
    --     self.dataBinder.textureCmp.transform.localScale = lock_tile_tex_scale
    -- else
    --     csharp.Util.SetLayer(self.cardGo, EMjLayer.MjTile)
    --     self.dataBinder.smallTextureCmp.transform.localScale = tile_tex_scale
    --     self.dataBinder.textureCmp.transform.localScale = tile_tex_scale
    -- end
    self.is_lock_view = b
    self.dataBinder.boxCollider.enabled = self.is_lock_view;
end

--[[
    是否是立直宣言牌（有可能被人碰、杠走）
]]
function M:SetIsLiZhi(b)
    self.isLiZhi = b
    if b then
        self.cardTrans.localEulerAngles = cache_vec3:Set(0, 90, 0)
    else
        self.cardTrans.localEulerAngles = cache_vec3:Set(0, 0, 0)
    end
end

function M:GetIsLiZhi()
    return self.isLiZhi
end

--[[
    是否横放, 附露的牌是有横放，代表方位
]]
function M:SetIsHorizontal(b)
    self.isHorizontal = b
    if b then
        self.cardTrans.localEulerAngles = cache_vec3:Set(0, 90, 0)
    else
        self.cardTrans.localEulerAngles = cache_vec3:Set(0, 0, 0)
    end
end

function M:GetIsHorizontal()
    return self.isHorizontal
end

--[[补杠的牌在public节点不占位置，因为是叠上去的]]
function M:SetIsBuGang(b)
    self.isBuGang = b
end

function M:GetIsBuGang()
    return self.isBuGang
end

--是否放在牌上面
function M:SetOnTop(on_top)
    self.isOnTop = on_top
end

function M:GetIsOnTop()
    return self.isOnTop
end


function M:UpdateColor(colorType)
    --标记为铳牌后不可修改颜色了
    if self.is_bleed_chong or self.is_purgatory_chong then
        return
    end
    GameHelper.UpdateCardColor(self.dataBinder, colorType, self.flag)
end


function M:UpdateClipColor(colorType)
    self.cur_clip_color_type = colorType
    GameHelper.UpdateCardClipColor(self.dataBinder,colorType,self.flag)
end

function M:UpdateCardColor()

    if self.youyou_disable then
        return
    end

    --标记为铳牌后不可修改颜色了
    if self.is_bleed_chong or self.is_purgatory_chong then
        return
    end

    if self.isSign then
        self:UpdateColor(ColorType.Blue)
    elseif self.is_chong_tips then
        self:UpdateColor(ColorType.Red)
    elseif self.is_moqie_tips then
        self:UpdateColor(GameParam.MoQieColorTypeUse)
    elseif self.is_show_heap_in_card then
        self:UpdateColor(ColorType.Yellow)
    elseif  self.is_show_bao_card then
        if self.bao_card_type == EMjBaoCardType.BaoPaiIndicate or self.bao_card_type == EMjBaoCardType.GangBaoIndicate then
            self:UpdateColor(ColorType.Green)
        else
            self:UpdateColor(ColorType.Orange)
        end
    else
        self:UpdateColor(ColorType.None)
    end
end

function M:SetDisable(b)
    self.disable = b
    if b then
        self:UpdateColor(ColorType.Gray)
    else
        self:UpdateColor(ColorType.None)
    end
    if self.is_lock_view and not b then
        self.dataBinder.boxCollider.enabled = not b;
    else
        self.dataBinder.boxCollider.enabled = false
    end
end


function M:SetYouYouDisable(b)
    self.disable = b
    if b then
        self:UpdateColor(ColorType.Gray)        
    else
        self:UpdateColor(ColorType.None)
    end
    if self.is_lock_view and not b then
        self.dataBinder.boxCollider.enabled = not b;
    else
        self.dataBinder.boxCollider.enabled = false
    end
end

function M:SetYouYouDisableDown(b)
    self.disable = b
    if b then
        self:UpdateColor(ColorType.Gray)
    else
        self:UpdateColor(ColorType.None)
    end
    if self.is_lock_view and not b then
        self.dataBinder.boxCollider.enabled = not b;
    else
        self.dataBinder.boxCollider.enabled = false
    end
end

function M:SetYouYouPublicCardDisable(b)
    self.youyou_disable = b
    if b then
        self:UpdateColor(ColorType.Gray)
    else
        --抬起
        self:UpdateColor(ColorType.None)
    end
end


function M:IsDisable()
    return self.disable
end

--[[
    牌在附露和弃牌堆里面，可以显示一些标记(手牌上有相同的牌)
]]
function M:SetIsSign(b)

    --悠悠麻将
    if self.youyou_disable then
        return
    end

    if self.isSign == b then
        return
    end
    --如果没有打开同牌提示
    if b == false and self.isSign then
        --需要关闭
        self.isSign = b
        self:UpdateCardColor()
    else
        if not GameParam.TongPaiTipFlag then
            return
        end
        self.isSign = b
        self:UpdateCardColor()
    end
end

--[[
    宝牌需要显示刷光特效
]]
function M:ShowBaoPaiLight()

    self.show_bao_pai_light = true
    --禁用宝牌刷光
    if self.disable_bao_light then
        return 
    end

    if GameParam.BaoPaiTipType == EMBaoPaiDisplayType.None then

        if self.lightGo ~= nil then
            self.lightGo:SetActive(false)
        end
        if self.staticLightGo ~= nil then
            self.staticLightGo:SetActive(false)
        end
        return
    end

    local aimLightGo = nil
    --静态宝牌提示
    if GameParam.BaoPaiTipType == EMBaoPaiDisplayType.Static then
        if self.lightGo ~= nil then
            self.lightGo:SetActive(false)
        end
        if self.staticLightGo ~= nil then
            self.staticLightGo:SetActive(true)
            return
        end    
        self.staticLightGo = GameModules.EffectMgr:GetMjStaticLightGo()
        aimLightGo = self.staticLightGo
    else
        if self.staticLightGo ~= nil then
            self.staticLightGo:SetActive(false)
        end
        
        if self.lightGo ~= nil then
            self.lightGo:SetActive(true)
            GameModules.EffectMgr:SyncMJLightAnimatorTime(self.lightGo)
            return
        end
        self.lightGo = GameModules.EffectMgr:GetMJLightGo()
        aimLightGo = self.lightGo
    end

    --目标刷光go
    if aimLightGo == nil then
        return
    end

    local lightTrans = aimLightGo.transform
    lightTrans.parent = self.dataBinder.eventHandler.transform
    lightTrans.localPosition = cache_vec3:Set(0, 0, 0)
    lightTrans.localEulerAngles = cache_vec3
    lightTrans.localScale = cache_vec3:Set(1, 1, 1)
    if self.is_lock_view then
        csharp.Util.SetLayer(self.cardGo, EMjLayer.LockMjTile)
    else
        csharp.Util.SetLayer(self.cardGo, EMjLayer.MjTile)
    end
end

function M:HideBaoPaiLight()
    if self.lightGo ~= nil then
        self.lightGo:SetActive(false)
    end
    if self.staticLightGo ~= nil then
        self.staticLightGo:SetActive(false)
    end
end

function M:ShowChongPaiTips(b,force)
    if self.is_chong_tips == b and (not force) then
        return
    end
    self.is_chong_tips = b
    self:UpdateCardColor()
end

--[[
    回看時模切顯示灰色
]]
function M:ShowMoQieTips(b)
    if b then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game ~= nil then
            local gameTable = game:GetGameTable()
            if gameTable ~= nil and gameTable.options ~= nil and (gameTable.options.is_not_hand_fondle or gameTable.options.game_mode == EnumDefine.GameModeType.Seventeen) then
                b = false;
            end
        end
    end
    self.is_moqie_tips = b
    self:UpdateCardColor()
end

--[[
    手牌只有摊开的时候才会显示铳牌提示
]]
function M:UpdateChongPaiTips(isShow)
    if isShow then
        if self.is_chong_tips then
            --self:UpdateColor(ColorType.Red)
            self:UpdateCardColor()
        else
            self:UpdateColor(ColorType.None)
        end
    else
        self:UpdateColor(ColorType.None)
    end
end

function M:ShowCard(b)
    if b then
        self.moveing = false
        self:KillTweens()
    end
    self.cardGo:SetActive(b)
    if b and self.lightGo ~= nil then
        GameModules.EffectMgr:SyncMJLightAnimatorTime(self.lightGo)
    end
end

--是否是寶牌指示牌
function M:SetIsBaoIndicate(b)
    self.is_indicate = b
end

function M:GetIsBaoIndicate()
    return self.is_indicate
end

--[[
    回看時，牌墻裡面已經初始化flag值了
]]
function M:SetIsHeapCardLoad(b)
    self.is_heap_card_load = b
end

--[[
    牌墻裡面牌所屬的chair_id(摸上來)
]]
function M:SetHeapCardChairID(chair_id)
    self.heap_card_chair_id = chair_id
end

function M:GetHeapCardChairID()
    return self.heap_card_chair_id
end

--[[
    EMjBaoCardType
]]
function M:SetBaoCardType(t)
    self.bao_card_type = t
end

function M:GetBaoCardType()
    return self.bao_card_type
end

function M:ShowBaoCard(b)
    if self.bao_card_type == nil then
        return
    end
    self.is_show_bao_card = b

    if not b then
        self.dataBinder.meshRender.sharedMaterial = self.dataBinder.mats[2]
        self:UpdateColor(ColorType.None)
    else
        self.dataBinder.meshRender.sharedMaterial = self.dataBinder.mats[1]
        if self.bao_card_type == EMjBaoCardType.BaoPaiIndicate or self.bao_card_type == EMjBaoCardType.GangBaoIndicate then
            self:UpdateColor(ColorType.Green)
        else
            self:UpdateColor(ColorType.Orange)
        end
    end
end

--[[
    牌堆時，是否是摸上來的牌
]]
function M:ShowHeapInCard(b)
    if self.is_show_heap_in_card == b then
        return
    end

    if self.is_show_heap_in_card == nil and not b then
        return
    end

    self.is_show_heap_in_card = b
    if b then
        self.dataBinder.meshRender.sharedMaterial = self.dataBinder.mats[1]
        self:UpdateColor(ColorType.Yellow)
    else
        self.dataBinder.meshRender.sharedMaterial = self.dataBinder.mats[2]
        self:UpdateColor(ColorType.None)
    end
end

--[[
    摸牌的時候回調
]]
function M:OnDrawCard()
    if self.is_show_heap_in_card then
        self.is_show_heap_in_card = false
        self:UpdateColor(ColorType.None)
    end
end


--让某些牌发光（引导用到）
function M:ShowCardLight(flag)

    if self.lightGo == nil and flag == true then
        self.lightGo = GameModules.EffectMgr:GetMJLightGo()
        local lightTrans = self.lightGo.transform
        lightTrans.parent = self.dataBinder.eventHandler.transform
        lightTrans.localPosition = cache_vec3:Set(0, 0, 0)
        lightTrans.localEulerAngles = cache_vec3
        lightTrans.localScale = cache_vec3:Set(1, 1, 1)
        csharp.Util.SetLayer(self.cardGo, EMjLayer.LockMjTile)

    end
    if self.lightGo then
        if flag then
            self.lightGo:SetActive(true)
            GameModules.EffectMgr:SyncMJLightAnimatorTime(self.lightGo)
        else
            self.lightGo:SetActive(false)
        end
    end
end

--[[
    是否在出牌动画中,（由于动画都是在独立的协程里面处理，可能会有前一个动画结束后显示了当前动画要隐藏的麻将子）
]]
function M:SetIsOutCardAnim(b)
    self.is_out_card_anim = b
end

function M:IsOutCardAnim()
    return self.is_out_card_anim
end

--是否在摸牌动画中
function M:SetIsDrawCardAnim(b)
    self.is_draw_card_anim = b
end

function M:IsDrawCardAnim(b)
    return self.is_draw_card_anim
end

--[[
    打牌时候 记录是否是模切的牌
]]
function M:SetIsMoQie(b)
    self.is_moqie = b
end

function M:GetIsMoQie()
    return self.is_moqie
end

--[[
    是否是已經出了的牌
    防止後續動畫影響
]]
function M:IsOutCard()
    return self.is_out_card
end

function M:RemoveAllEffect( ... )
    self:RemoveWaitLiZhiEffect()
    self:RemoveLizhiStateEffect()
end

function M:SetIsOutCard(b)
    self.is_out_card = b
    if self.is_out_card == true then
        self:RemoveAllEffect()
    end
end

--指令战--翻转牌--
function M:FlipZFormOrigin(flag)
    if flag then
        local src_eulerAngles = self.cardTrans.localEulerAngles
        self.cardTrans.localEulerAngles = cache_vec3:Set(src_eulerAngles.x,src_eulerAngles.y,180)
        self.flipZ = true
        --修改贴图
        self.dataBinder.meshRender.sharedMaterial = self.dataBinder.mats[2]
    end
end

function M:IsHuaFlag()
    local is_hua_flag = GameHelper.IsHuaCard(self.flag)
    return is_hua_flag
end

function M:IsYouFlag()
    local is_you_flag = GameHelper.IsYouCard(self.flag)
    return is_you_flag
end

function M:IsUniFlag()
    local is_uni_flag = GameHelper.IsUniCard(self.flag)
    return is_uni_flag
end

--刷新宝牌显示样式
function M:RefreshBaoLightDisplay()
    if self.show_bao_pai_light then
        self:ShowBaoPaiLight()
    end
end

--牌是否立着
function M:IsStanding()
    local res = Vector3.Dot(self.cardTrans.up, Vector3.up)
    if math.abs(res) > 0.7 then
        return false
    else
        return true
    end
end

--血流铳牌
function M:SetBleedChongDisplay(flag)
        
    if flag then
        self:UpdateColor(ColorType.Red)
    else
        self:UpdateColor(ColorType.None)
    end

    self.is_bleed_chong = flag
end

function M:GetClipColorType()
    return self.cur_clip_color_type
end

function M:SetCurBindEffect(effect_id)

    self.cur_bind_effect = effect_id
end

function M:GetCurBindEffect()
    return self.cur_bind_effect
end

function M:SetPoint(point)
    self.cur_point = point
end

function M:GetPoint()
    return self.cur_point
end

function M:SetId(id)
    self.cur_id = id
end

function M:GetId()
    return self.cur_id
end

-- 设置放铳牌的颜色锁定状态。
function M:SetPurgatoryChongDisplay(flag)
    -- 先解除本玩法颜色锁，取消标记时才能恢复普通颜色。
    self.is_purgatory_chong = false
    if flag then
        self:UpdateColor(ColorType.Red)
    else
        self:UpdateColor(ColorType.None)
    end

    self.is_purgatory_chong = flag
end

return M