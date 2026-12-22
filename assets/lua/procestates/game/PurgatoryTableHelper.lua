local KJGameConst = require "UIView/KJGame/KJGameConst"

-- 逃杀牌桌的纯数据规则；不读取场外场次，也不修改其他玩法的消息。
local M = {}

-- 判断当前房间是否使用逃杀协议。
---@param roomData table
---@return boolean
function M.IsPurgatoryRoom(roomData)
    return roomData ~= nil and roomData.options.game_play == EnumDefine.GamePlayType.Purgatory
end

-- 四类万能牌和血流旧万能牌保持不同身份。
---@param flag number
---@return boolean
function M.IsWildTile(flag)
    return flag == KJGameConst.WildTile.Wan or flag == KJGameConst.WildTile.Tong
        or flag == KJGameConst.WildTile.Tiao or flag == KJGameConst.WildTile.Zi
end

-- 完整编码计数，红五与普通五不能合并。
---@param cards number[]
---@return table<number, number>
function M.CountCards(cards)
    local counts = {}
    -- Go 的可空切片解码后可能是 cjson.null，只在这个协议边界归一化。
    if type(cards) ~= "table" then
        return counts
    end
    for _, flag in ipairs(cards) do
        counts[flag] = (counts[flag] or 0) + 1
    end
    return counts
end

-- 服务器剩余数量已经扣除庄家第十四张，不再额外减庄家摸牌。
---@param total number 牌山总数
---@param deadWall number 王牌数量
---@param left number 服务端剩余牌山数
---@return number
function M.GetConsumedWallCount(total, deadWall, left)
    return total - deadWall - left
end

-- 同编码的手牌数量必须超过牌组保留数量，才可以打出一张。
---@param hands number[]
---@param deck number[]
---@param flag number
---@return boolean
function M.CanDiscard(hands, deck, flag)
    if M.IsWildTile(flag) then
        return false
    end
    local handCounts = M.CountCards(hands)
    local deckCounts = M.CountCards(deck)
    return (handCounts[flag] or 0) > (deckCounts[flag] or 0)
end

-- 还原听牌协议中的实际弃牌编码，只在红五标志有效时补红牌位。
---@param info InTingInfo
---@return number
function M.GetDiscardFlag(info)
    local flag = info.discard_card
    if info.is_discard_bao and flag < 0x100 then
        flag = flag + 0x100
    end
    return flag
end

-- 房间结果按圈风、场次分组，最终次数需要汇总所有分组。
---@param roomEndData CMDRoomEnd
---@param userId number
---@return number
function M.GetHuTimes(roomEndData, userId)
    local count = 0
    local rounds = roomEndData.purgatory_room_hu_details
    if type(rounds) ~= "table" then
        return count
    end
    for _, round in ipairs(rounds) do
        if type(round.user_hu_details) == "table" then
            for key, detail in pairs(round.user_hu_details) do
                if tonumber(key) == userId and type(detail.hu_info_list) == "table" then
                    count = count + #detail.hu_info_list
                end
            end
        end
    end
    return count
end

-- 仅将两类专用 CPU 视为 CPU 头像，镜像不能按通用 AI 身份误判。
---@param robotType number PurgatoryRobotType
---@return boolean
function M.IsCpu(robotType)
    local types = KJGameConst.PurgatoryRobotType
    return robotType == types.PurgatoryRobotMjCpu or robotType == types.PurgatoryRobotChipCpu
end

-- 将重连记录转为现有和牌记录组件需要的展示数据，显式转换两套类型编码。
---@param records MsgHandPurgatoryHuRecord[]
---@return table[]
function M.MakeHuRecords(records)
    local list = {}
    if type(records) ~= "table" then
        return list
    end
    for _, record in ipairs(records) do
        local item = {users = {}, round = record.round_num, hu_type = 0}
        for _, user in ipairs(record.record) do
            item.users[#item.users + 1] = {user_id = user.user_id, point = user.point, win = user.type ~= 2}
            if user.type == 0 then
                item.hu_type = 1
            end
        end
        list[#list + 1] = item
    end
    return list
end

-- 从真实牌种次数汇总和牌次数；缺少次数表时不构造未知的次数。
---@param info PurgatoryGameWinInfo
---@return number|nil
function M.GetHuCount(info)
    if type(info.hu_card_map) ~= "table" then
        return nil
    end
    local count = 0
    for _, num in pairs(info.hu_card_map) do
        count = count + num
    end
    return count
end

-- 最高和牌缺失不代表未和牌，优先读取已下发的次数、类型和总点数。
---@param info PurgatoryGameWinInfo
---@return boolean
function M.HasHuResult(info)
    if type(info) ~= "table" then
        return false
    end
    local count = M.GetHuCount(info)
    return (count ~= nil and count > 0)
        or (type(info.hu_type_list) == "table" and #info.hu_type_list > 0)
        or (type(info.total_hu_point) == "number" and info.total_hu_point > 0)
        or (type(info.max_hu_info) == "table" and type(info.max_hu_info.hu_card) == "number"
            and info.max_hu_info.hu_card > 0)
end

return M
