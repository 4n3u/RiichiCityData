--[[
    觉醒爆奖动画处理
]]
local GameModules = GameModules
local EffectType = EffectType
local timeline_behaviour_type = typeof(TimelineBehaviour)
local get_component_func = UnityEngine.GameObject.GetComponentInChildren
local M = class()
local SpriteLoader = require "Modules/Resource/SpriteLoader"
local TimerTable = require "Common/TimerTable"

local effect_path = "TimeLine"
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor(owner, id)
    self.owner = owner
    self.id = id
end

function M:Play(fish_net, victim, fish_u3d, fish_cfg_item, cb_fun)
    self.fish_net = fish_net
    self.victim = victim
    self.cb_fun = cb_fun
    self.spriteLoader = SpriteLoader.new()
    self.timerTable = TimerTable.new()
    --local effect_name = "QCLIJ_timeline_die"
    self.fish_cfg_item = fish_cfg_item
    local effect_name = fish_cfg_item.explodeEffect
    local effectMgr = GameModules.EffectMgr
    local effectID = effectMgr:PlayEffect(effect_path, effect_name, EffectType.CombatTop_3D)
    self.effectID = effectID
    local effect_trans = effectMgr:GetEffectTrans(effectID)
    --激活一下特效
    effect_trans.gameObject:SetActive(false)
    effect_trans.gameObject:SetActive(true)
    self.effect_trans = effect_trans
    local timelineBhv = get_component_func(effect_trans.gameObject, timeline_behaviour_type)
    self.timelineBhv = timelineBhv
    local director = timelineBhv.director

    self.total_score = victim.score * fish_net.factor
    if victim.factor_list == nil or #victim.factor_list <= 0 then
        logError("victim.factor_list is nil")
        victim.factor_list = {
            [1] = 1,
            [2] = 2,
            [3] = 3,
            [4] = 4
        }
    end
    local factor_count = #victim.factor_list
    local max_factor = victim.factor_list[factor_count]
    if factor_count < 4 then
        logError("factor_list is %s", factor_count)
        local last
        for i = factor_count, 4 do
            table.insert(victim.factor_list, max_factor)
        end
        factor_count = 4
    elseif factor_count > 4 then
        logError("factor_list is %s", factor_count)
        for i = 1, factor_count - 4 do
            table.remove(victim.factor_list, 1)
        end
        factor_count = 4
    end
    self.factor_count = factor_count
    self.base_score = self.total_score / max_factor
    self.score_idx = 1

    timelineBhv.onGraphStart = function(bhv)
        if bhv.txtMesh ~= nil then
            bhv.txtMesh.text = ""
        end
    end

    -- timelineBhv.timeLineStopped = function()
    --     self:OnEffectEnd()
    -- end
    -- timelineBhv.timeLinePlayed = function()
    --     --logError("timeLinePlayed---------")
    -- end
    -- timelineBhv.timeLinePaused = function()
    --     --logError("timeLinePaused---------")
    -- end


    timelineBhv.onPlayFun = function(funcName, bhv, paramInt, paramStr, paramFloat)
        logWarn("ExplodeHandler %s, %s", funcName, paramInt)
        local func = self[funcName]
        if func ~= nil then
            func(self, bhv, paramInt, paramStr, paramFloat)
        else
            logWarn("ExplodeHander not exist %s", funcName)
        end
    end

    SoundManager.Play(self.fish_cfg_item.dieSound, SoundType.UI)
end

--region ---------动画事件------
function M:UpdateFactor(bhv, paramInt, paramStr, paramFloat)
    bhv.txtMesh.text = "X" .. self.victim.factor_list[paramInt] .."倍"
    SoundManager.Play("ui_reward_" .. paramInt, SoundType.UI)
end

function M:DropItems(txt, paramInt, paramStr, paramFloat)
    local items = self.victim.items
    if items ~= nil and #items > 0 then
        Event.Brocast(InternalEvt.ON_RANDOM_DDROP_ITEMS, self.fish_net.uid, items, Vector3.zero)
    end
end

--[[
    分数滚动
]]
function M:ScrollScore(bhv, paramInt, paramStr, paramFloat)
    local txt = bhv.txtMesh
    if self.score_idx == 1 then
        csharp.Util.SlotTo(0, self.base_score * self.victim.factor_list[self.score_idx], 1, function(x)
            txt.text = math.floor(x)
        end)
    else
        if self.score_idx <= self.factor_count then
            csharp.Util.SlotTo(self.base_score * self.victim.factor_list[self.score_idx - 1], self.base_score * self.victim.factor_list[self.score_idx], 1, function(x)
                txt.text = math.floor(x)
            end)
        end
    end

    self.score_idx = self.score_idx + 1
end

function M:MoveToPlayer(bhv)
    local txt = bhv.txtMesh
    if txt ~= nil then
        txt.text = ""
    end
    local txt2 = bhv.txtMesh2
    if txt2 ~= nil then
        txt2.text = ""
    end

    local battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
    --local dst_pos = battleCtrl:GetLocalChairUIPos(self.seat, EnumDefine.EChairUIPosType.Turret)
    local player_award_nodes = battleCtrl:GetPlayersAwardNodes()
    local dst_pos = player_award_nodes[self.seat].one.position

    local effectMgr = GameModules.EffectMgr
    local result_effect_id = effectMgr:PlayEffect("Effect", "E2D_explode_result", EffectType.CombatTop_2D)
    self.result_effect_id = result_effect_id
    local result_effect_trans = effectMgr:GetEffectTrans(result_effect_id)
    result_effect_trans.localScale = Vector3.one
    result_effect_trans.position = Vector3.zero
    self.result_effect_trans = result_effect_trans

    local elemsBinder = CommonHelper.GetUIElemBinder(result_effect_trans.gameObject)
    elemsBinder.fishIcon.sprite = self.spriteLoader:Load(EResType.Icon_Fish, "ui_fish_" .. self.fish_cfg_item.id)
    elemsBinder.fishIcon:SetNativeSize()
    csharp.Util.SlotTo(0, self.total_score, 1, function(x)
        local s = math.floor(x)
        elemsBinder.scoreTxt.text = s
        elemsBinder.scoreTxt2.text = s
    end)

    --logWarn("dst_pos :%s", dst_pos)
    --self.effect_trans
    result_effect_trans:DOMove(dst_pos, 1)

    --self.effect_trans:DOScale(Vector3.one * 0.4, 2)
    --self.effect_trans:DOMoveY(0, 2)
    self.timerTable:Append(function()
        local checkSound = self.fish_cfg_item.checkSound
        if checkSound ~= nil and checkSound ~= '' then
            SoundManager.Play(checkSound, SoundType.Fish, false)
        end
    end, 1, 1)
    self.timerTable:Append(function()
        self.result_effect_trans:DOScale(cache_vec3:Set(0, 0, 0), 0.5)
        if self.seat <= 2 then
            self.result_effect_trans:DOMoveY(-0.6, 0.5)
        else
            self.result_effect_trans:DOMoveY(0.6, 0.5)
        end
       
    end, 4, 1)

    self.timerTable:Append(function()
        self:OnEffectEnd()
    end, 4.5, 1)

    self:DropItems()
end

function M:HideResult()
    --self.result_effect_trans:DOScale(cache_vec3:Set(0, 0, 0), 0.5)
end

--endregion


function M:OnEffectEnd()
    --logError("OnEffectEnd----------")

    --Event.Brocast(InternalEvt.ON_EXPLOSION_PLATE, self.fish_net.uid, self.victim.id, self.total_score, 0)
    self:Destroy()
    if self.cb_fun ~= nil then
        self.cb_fun(self.owner, self.id)
    end
end

function M:Destroy()
    if self.timelineBhv ~= nil and self.timelineBhv.director then
        self.timelineBhv.director:Stop()
    end
    if self.spriteLoader ~= nil then
        self.spriteLoader:UnLoadAll()
        self.spriteLoader = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.result_effect_id ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.result_effect_id)
        self.result_effect_id = nil
    end
    if self.effectID ~= nil then
        GameModules.EffectMgr:DestroyEffect(self.effectID)
        self.effectID = nil
    end
end

return M