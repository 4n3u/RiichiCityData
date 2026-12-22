--[[
    Copyright(c) LanwuGame
    Creator     : lgb
    Date        : 2020/11/2 15:18:46
    Comment: 小游戏组件
]]

local SmallGameComponent = class()

function SmallGameComponent:Init()
    self.legacySmallGameModel = GameModules.ModelMgr:GetModel(EModelType.LegacySmallGame)
    self:StartSmallGame()
end

function SmallGameComponent:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.c2s_req_small_game_start, self.OnNetEvt_c2s_req_small_game_start)
    Event.AddSelfListener(self, InternalEvt.ON_FUNC_FISH_DIE, self.OnFuncFishDie)
end

function SmallGameComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function SmallGameComponent:Release()
    self.legacySmallGameModel = nil
end


function SmallGameComponent:OnNetEvt_c2s_req_small_game_start()
    self:StartSmallGame()
end

function SmallGameComponent:OnFuncFishDie(fish_net, victim, tmpFishBehaviour)
    local func_id = victim.func_id

    if func_id ~= const.all_func_id.small_game then
        return
    end

    local tmpGameTableModel = GameModules.ModelMgr:GetModel(EModelType.GameTable)
    local tmpIsKillerExist = (tmpGameTableModel:GetPlayerInfo(fish_net.uid) ~= nil)
    local tmpSelfInfo = tmpGameTableModel:GetSelfInfo()
    local tmpIsKillBySelf = (tmpSelfInfo.uid == fish_net.uid)
    tmpFishBehaviour:BeKill(true, tmpIsKillBySelf)
                    
    if tmpIsKillerExist then
        tmpFishBehaviour:GetComponent(EFishCmptType.ExDieEffect):PlayEffectMiniReward()
        Event.Brocast(InternalEvt.ON_FISH_NET_VICTIM, fish_net, victim, tmpFishBehaviour)
    end

    if not tmpIsKillBySelf then
        return
    end

    self.legacySmallGameModel:req_small_game_start(victim.func_param, 0)
end


function SmallGameComponent:StartSmallGame()
    local tmpCurrGameInfo = self.legacySmallGameModel:GetCurrentGameInfo()

    if tmpCurrGameInfo == nil then
        return
    end

    -- 砸金蛋
    if tmpCurrGameInfo.id == const.small_game_id.smash_golden_eggs then
        log("触发砸金蛋!")
        -- UIHelper.ShowView(UIViewDef.LuckJoker, tmpCurrGameInfo)
    elseif tmpCurrGameInfo.id == const.small_game_id.ninja then
        UIHelper.ShowView(UIViewDef.NinjaGame)
    end
end

return SmallGameComponent