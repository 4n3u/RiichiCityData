--[[
    胡牌特效脚本的取数入口
    ctx 里只放“这次播放的现场对象”，业务数据统一从这里拿，避免每来一个需求就往 ctx 加字段
]]
local M = {}

--本次胡牌的结算信息（番数 all_fang_num / 符数 all_fu / 点数 bash_points / is_big_hu 等）
--预览没有结算数据，返回 nil
function M.GetWinInfo(ctx)
    local component = ctx and ctx.component
    local player = ctx and ctx.player
    if component == nil or player == nil then
        return nil
    end
    local game_end_data = component.game_end_data
    if game_end_data == nil or game_end_data.win_info == nil then
        return nil
    end
    local owner = ctx.componentOwner
    local chair_id = player:GetChairID()
    for _, info in ipairs(game_end_data.win_info) do
        local win_player = owner and owner:GetPlayerByUserID(info.user_id)
        if win_player and win_player:GetChairID() == chair_id then
            return info
        end
    end
    return nil
end

--是否满贯以上（口径同 ShowGameEndCor 里的大胡判定）
--预览取不到结算数据，返回 false
function M.IsBigHu(ctx)
    if ctx and ctx.is_big_hu ~= nil then
        return ctx.is_big_hu == true
    end
    local info = M.GetWinInfo(ctx)
    return info ~= nil and info.is_big_hu == true
end

--番数，取不到返回 0
function M.GetFangNum(ctx)
    local info = M.GetWinInfo(ctx)
    return info and info.all_fang_num or 0
end

return M
