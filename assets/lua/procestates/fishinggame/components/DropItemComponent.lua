--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 2020/8/26 18:32:27
    Comment: 处理房间内道具掉落展销效果
]]
local DOTween = csharp.DOTween
local Ease = csharp.Ease

local TimerTable = require "Common/TimerTable"
local DoTweenTable = require "Common/DOTweenTable"
local EffectTable = require "Common/EffectTable"

local SpriteLoader = require "Modules/Resource/SpriteLoader"
local Configuration = Configuration

local const = const
local cache_vec3 = Vector3.New(0, 0, 0)

local M = class()

function M:Init(owner)
    self.owner = owner

    self.timerTable = TimerTable.new()
    self.effectTable = EffectTable.new()

    self.sprLoader = SpriteLoader.new()
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.ON_RANDOM_DDROP_ITEMS, self.RandomDropItems)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Release()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.effectTable ~= nil then
        self.effectTable:Clear()
        self.effectTable = nil
    end

    if self.sprLoader ~= nil then
        self.sprLoader:UnLoadAll()
        self.sprLoader = nil
    end
end

--[[
    物品动画
    scale_icon_in_topos:移动到目标时候是否是缩放icon图标,默认是缩放根节点(特殊礼包才会)
]]
function M:PropDropAnim(startpos, topos, sprite, prop_start_scale, scale_icon_in_topos)
    local EffectMgr = GameModules.EffectMgr
    local effectID = EffectMgr:PlayEffect(EResType.Effect, "eff_drop_items", EffectType.CombatTop_2D)
    local effectTrans = EffectMgr:GetEffectTrans(effectID)
    self.effectTable:Append(effectID)
    local uiElemsBinder = UITools.GetVarBinderTab(effectTrans.gameObject)

    uiElemsBinder.iconImage.sprite = sprite
    effectTrans.position = startpos + cache_vec3:Set(0, 0.3, 0)
    effectTrans.localScale = prop_start_scale
    local tweenStartPos = effectTrans.position + cache_vec3:Set(0, -0.3, 0)

    --图标从0-1缩放，同时有个-0.3偏移到原位置位移动画
    local iconScaleIn = uiElemsBinder.iconImage.transform:DOScale(Vector3.one, 0.3)
    iconScaleIn:SetEase(Ease.OutSine)
    local moveTween = effectTrans:DOMove(tweenStartPos, 0.3)
    moveTween:SetEase(Ease.InSine)

    local sequence = DOTween.Sequence()
    sequence:SetDelay(1.2)

    --移动到目标点位移动画
    local moveToTween = effectTrans:DOMove(topos, 0.5)
    moveToTween:SetEase(Ease.Linear)
    sequence:Append(moveToTween)

    --移动到目标点的缩放, 与移动动画同时进行
    local moveToScaleTween
    if scale_icon_in_topos then
        moveToScaleTween = uiElemsBinder.iconImage.transform:DOScale(cache_vec3:Set(0.1, 0.1, 0.1), 0.5)
    else
        moveToScaleTween = effectTrans:DOScale(cache_vec3:Set(0.8, 0.8, 0.8), 0.5)
    end
    sequence:Join(moveToScaleTween)
    sequence:PlayForward()

    --icon animator的开始和结束
    self.timerTable:Append(
        function()
            uiElemsBinder.iconAnimator.enabled = false
        end,
        0.4
    )
    self.timerTable:Append(
        function()
            uiElemsBinder.iconAnimator.enabled = false
        end,
        1.2
    )

    --tween动画结束后,禁用特效
    self.timerTable:Append(
        function()
            uiElemsBinder.effect:SetActive(false)
        end,
        1.7
    )

    --展示0.3s后，删除特效
    self.timerTable:Append(
        function()
            self.effectTable:Destroy(effectID)
        end,
        2
    )
end

--[[
    pos: 道具出现的位置
    screen_range:是否扩大的全屏范围，道具数量限制提升到10个
    默认是飞到炮台位置，
    玩家自己的：
        如果是话费券需要飞到话费券图标的位置
        todo:如果是能量鱼掉落也要飞到特殊的位置
        todo:如果是特殊的礼包掉落...
]]
function M:RandomDropItems(uid, items, pos, screen_range)
    local num = 0
    local listObjs = {}
    local listpos = {}
    local listids = {}
    local uiCamera = GameModules.UIMgr:GetCamera()

    local energy_count = 0
    for k, v in pairs(items) do
        if (v.id == const.virtual_item.energy) then
            energy_count = v.quantity
        end
        if v.id == const.virtual_item.diamond then
            --钻石
            Event.Brocast(InternalEvt.ON_PLAY_EFFECT_DIAMOND, uid, v.quantity, pos)
        elseif v.id == const.virtual_item.pay_gold or v.id == const.virtual_item.free_gold then
            --金币
            Event.Brocast(InternalEvt.ON_PLAY_EFFECT_COIN, uid, 6, pos)
        else
            --普通道具上限为8， 特殊的可以扩大到10
            local propnum = v.quantity > 8 and 8 or v.quantity
            if screen_range then
                propnum = v.quantity > 10 and 10 or v.quantity
            end
            for i = 1, propnum do
                -- 龙的掉落范围大
                local newpos
                if not screen_range then
                    local mynum = math.random(0, 60)
                    if (num + i) % 2 == 0 then
                        newpos = pos + cache_vec3:Set((mynum - 30) * 0.02, -(mynum - 30) * 0.008, 0)
                    else
                        newpos = pos + cache_vec3:Set((mynum - 30) * 0.02, (mynum - 30) * 0.008, 0)
                    end
                    newpos = LuaUtil.ChangeToScreenPos(uiCamera, newpos)
                    table.insert(listpos, newpos)
                end
                table.insert(listObjs, v.id)
                if i == 1 then
                    table.insert(listids, {id = v.id, quantity = v.quantity, pos = newpos or Vector3.zero})
                end
            end
            num = num + propnum
        end
    end

    if num == 0 then
        return
    end

    if screen_range then
        listpos = LuaUtil.RandomScreenPos(uiCamera, num)
    end
    -- if not uiDatas.specialgift_id and isSelf then
    --     ShowtipModel.ShowRewardTip(listids)
    -- end

    local gameTable = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local my_info = gameTable:GetSelfInfo()
    local is_self = my_info.uid == uid

    local battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    local fishCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)

    local turrent = battleCtrl:GetTurretByUID(uid)
    if turrent == nil then
        logError(" turrent is nil")
        return
    end

    local turrentpos = turrent:GetTurretBodyPosition()
    local curidx = 0
    self.timerTable:Append(
        function()
            curidx = curidx + 1
            local startpos = listpos[curidx]
            local itemid = listObjs[curidx]
            local topos = turrentpos
            local prop_start_scale
            local ESkillType = EnumDefine.ESkillType
            
            if (itemid >= ESkillType.lock and itemid <= ESkillType.frenzy) or itemid == ESkillType.speed then
                prop_start_scale = Vector3.one
            else
                prop_start_scale = Vector3.one * 1.4
            end
            if itemid == const.virtual_item.lottery and is_self then
                topos = battleCtrl:GetLotteryPos()
            end
            local cfg_item = Configuration.item[itemid]
            if cfg_item ~= nil then
                local sprite = self.sprLoader:Load(EResType.Icon_Item, cfg_item.icon)
                self:PropDropAnim(startpos, topos, sprite, prop_start_scale, false)
            else
                logError("item config not exist %s", itemid)
            end
        end,
        0.05,
        num
    )
end

return M
