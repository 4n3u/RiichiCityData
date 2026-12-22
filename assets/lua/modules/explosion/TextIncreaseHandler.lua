--[[
    金币增加表现，在玩家金币栏上方
]]

--Vector3重用
local cache_vec3 = Vector3.New(0, 0, 0)
local cache_color = Color.New(1, 1, 1, 1)
local TimerTable = require "Common/TimerTable"
local timer_table = TimerTable.new()
local GameModules = GameModules
local EResType = EResType
local EffectType = EffectType
local add_coin_text_vfx_chair_1 = "E2D_battle_add_coin_1"
local add_coin_text_vfx_chair_2 = "E2D_battle_add_coin_2"
local IsNil = FunctionUtil.IsNil

--增加金币数字效果缓存
local increase_txt_cache_list = list:new()
local M = class()

--金币源obj
local function GetIncreaseObj()
    local tmpGameTableCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.GameTable)
    local tmpLocalChairID = tmpGameTableCtrl:GetSelfLocalChairID()
    local tmpVfxName = tmpLocalChairID == 1 and add_coin_text_vfx_chair_1 or add_coin_text_vfx_chair_2
    local tmpEffectID = GameModules.EffectMgr:PlayEffect(EResType.Effect, tmpVfxName, EffectType.CombatTop_2D)
    local tmpEffectTrans = GameModules.EffectMgr:GetEffectTrans(tmpEffectID)

    return tmpEffectTrans.gameObject
end

function M:ctor(data)
end

local function OnTimerFun(self)
    self:OnHandleEnd()
end

--[[
    播放金币增加效果
]]
function M:Play(txt_str, src_pos, move_y, move_time, cb_fun, cb_param)
    self.cb_fun = cb_fun
    self.cb_param = cb_param
    local obj = increase_txt_cache_list:pop()
    if obj == nil then
        obj = GetIncreaseObj()
    end
    obj:SetActive(true)

    local obj_trans = obj.transform

    local txt_lbl = obj_trans:Find("Text"):GetComponent("Text")
    txt_lbl.text = txt_str

    obj_trans.position = src_pos
    obj_trans.localEulerAngles = cache_vec3:Set(0, 0, 0)
    obj_trans.localScale = cache_vec3:Set(1, 1, 1)

    self.obj = obj
    self.tween = obj_trans:DOMoveY(obj_trans.position.y + move_y, move_time)

    self.timer = timer_table:Append(OnTimerFun, move_time, 1, self)
end

function M:OnHandleEnd()
    if self.cb_fun ~= nil then
        self.cb_fun(self.cb_param)
    end
    
    self:Destroy()
end

function M:Destroy()
    if self.obj ~= nil then
        if not IsNil(self.obj) then
            self.obj:SetActive(false)
            increase_txt_cache_list:push(self.obj)
        end
        
        self.obj = nil
    end

    if self.tween ~= nil then
        self.tween:Kill()
        self.tween = nil
    end

    if self.timer ~= nil then
        self.timer:Stop()
        self.timer = nil
    end
end

--统一清理缓存资源
local function Clear()
    increase_txt_cache_list:clear()
end
return {new = M.new, Clear = Clear}