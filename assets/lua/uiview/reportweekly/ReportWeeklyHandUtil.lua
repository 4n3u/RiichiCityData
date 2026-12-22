--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/12/01
    Comment     : 周报内页与分享图共用的高光手牌排列。
]]
local M = {}

function M.BuildCards(data)
    --非空花牌数组就是服务端选定的花胡展示，不再从番型推断。
    if #data.huaCards > 0 then
        local flowers = TableUtil.CloneTable(data.huaCards)
        GameHelper.SortHands(flowers)
        local cards = {}
        for _,flag in ipairs(flowers) do
            cards[#cards + 1] = {flag = flag}
        end
        return cards
    end
    local hands = TableUtil.CloneTable(data.handCards)
    --协议保证末张为和牌张，先取出，再排序剩余手牌。
    local win = table.remove(hands) or 0
    GameHelper.SortHands(hands)
    local cards = {}
    for _,flag in ipairs(hands) do
        cards[#cards + 1] = {flag = flag}
    end
    local groups = TableUtil.CloneTable(data.fuLouList)
    for _,group in ipairs(groups) do
        local action,flags = group.actionType,group.groupCards
        local count = GameHelper.IsActionGang(action) and 4 or 3
        if action == EMjActionType.ActionBuGang and #flags <= 2 then
            flags[#flags + 1] = group.buGangPengCard
        end
        if #flags < count then
            flags[#flags + 1] = group.card
        end
        if GameHelper.IsActionChi(action) then
            GameHelper.SortHands(flags)
        end
        if action == EMjActionType.ActionAnGang then
            for idx,flag in ipairs(flags) do
                if GameHelper.IsChiBaoPai(flag) then
                    flags[2],flags[idx] = flags[idx],flags[2];
                    break
                end
            end
        end
    end
    GameHelper.SortFuLouList(groups)
    for _,group in ipairs(groups) do
        for idx,flag in ipairs(group.groupCards) do
            cards[#cards + 1] = {flag = flag,gap = idx == 1 and 18 or 0,
                covered = group.actionType == EMjActionType.ActionAnGang and (idx == 1 or idx == 4)}
        end
    end
    if win > 0 then
        cards[#cards + 1] = {flag = win,is_win = true,gap = 26}
    end
    return cards
end

return M
