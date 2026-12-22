--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/04/23 10:43:08
    Comment:    不间断讨论
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.discuss_game_guide_close  = "discuss_game_guide_close"
InternalEvt.discuss_game_ready_close  = "discuss_game_ready_close"
InternalEvt.discuss_game_rule_close  = "discuss_game_rule_close"
local _instance
--初始化
function M:Init()
    _instance = self
    self.chapter_configs = {}
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:IsFirstEnter()
    local i = csharp.PlayerPrefs.GetInt(PrefsKey.dr_discuss_first_enter, 0)
    return i == 0
end

function M:SetFirstEnterDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.dr_discuss_first_enter, 1)
end

function M:GetConfig(idx)
    local cfg = self.chapter_configs[idx]
    if cfg then
        return cfg
    end
    local tb = {}
    local cfgs = Configuration.discuss_config
    for k,v in pairs(cfgs or {}) do
        if v.ch == idx then
            table.insert(tb,v)
        end
    end
    self.chapter_configs[idx] = tb
    return tb
end


function M:GetRoundConfig(chapter_idx,round_idx)
    local cfg = self:GetConfig(chapter_idx)
    if cfg == nil then
        return
    end
    local round_idx = math.min(round_idx,#cfg)
    return cfg[round_idx]
end

function M:GetShowFireTip()
    local i = csharp.PlayerPrefs.GetInt(PrefsKey.dr_discuss_fire_tip, 0)
    return i == 0
end

function M:SetShowFireTip(flag)
    local val = 0
    if not flag then
        val = 1
    end
    csharp.PlayerPrefs.SetInt(PrefsKey.dr_discuss_fire_tip, val)
end

--endregion--------------------------------------REQ---------------------------


--region-----------------------------------------RSP----------------------------

--endregion--------------------------------------RSP----------------------------
return M


