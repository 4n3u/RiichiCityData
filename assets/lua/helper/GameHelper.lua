--[[
    游戏内的帮助方法
]]
GameHelper = {}
local M = GameHelper

local flagToWord = {
    [0x00] = "p",-- "tong_",
    [0x10] = "s",--"tiao_",
    [0x20] = "m",--"wan_",
    [0x31] = "1z",--"east",
    [0x41] = "2z",--"south",
    [0x51] = "3z",--"west",
    [0x61] = "4z",--"north",
    [0x71] = "5z",--"white",
    [0x81] = "6z",--"fa",
    [0x91] = "7z",--"zhong",
}

local wordsToBaopai=
{
    ["p"]=0x105,
    ["s"]=0x115,
    ["m"]=0x125,
}

local wordToFlag = {
    ["p"]=0x00,
    ["s"]=0x10,
    ["m"]=0x20,
    ["1z"]=0x31,
    ["2z"]=0x41,
    ["3z"]=0x51,
    ["4z"]=0x61,
    ["5z"]=0x71,
    ["6z"]=0x81,
    ["7z"]=0x91,
}

local wordToTai = {
    ["1f"] = 0xa1,
    ["2f"] = 0xa3,
    ["3f"] = 0xa5,
    ["4f"] = 0xa7,
    ["5f"] = 0xa9,
    ["6f"] = 0xab,
    ["7f"] = 0xad,
    ["8f"] = 0xaf,
}

--宝牌为0x105,0x115,0x125
local allCards = {
    0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09,       --筒
    0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09,
    0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09,
    0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09,
    
    0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19,       --条
    0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19,
    0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19,
    0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19,

    0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x29,       --万
    0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x29,
    0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x29,
    0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x29,

    0x31, 0x41, 0x51, 0x61,         --风 东南西北
    0x31, 0x41, 0x51, 0x61,         
    0x31, 0x41, 0x51, 0x61,       
    0x31, 0x41, 0x51, 0x61,      

    0x71, 0x81, 0x91,               --箭 白發中
    0x71, 0x81, 0x91,
    0x71, 0x81, 0x91,
    0x71, 0x81, 0x91,
}

local cardsTable = {
    0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09,
    0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19, 
    0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x29,
    0x31, 0x41, 0x51, 0x61,
    0x71, 0x81, 0x91, 
    0x105, 0x115, 0x125, --宝牌
    0xa1,--春
    0xa3,--夏
    0xa5,--秋
    0xa7,--冬
    0xa9,--梅
    0xab,--兰
    0xad,--菊
    0xaf,--竹
    0xb1,--悠牌
    0xc1,--万能牌
}

--[[
  根据类型排序的映射
  筒、条、万、东、南、西、北、白、发、中
]]

local sortTypeTable = {
    [1] = {0xc0,0x20, 0x00, 0x10, 0x30, 0x40, 0x50, 0x60, 0x70, 0x80, 0x90,0xa0,0xb0},--wan/tong/tiao
    [2] = {0xc0,0x20, 0x10, 0x00, 0x40, 0x30, 0x50, 0x60, 0x70, 0x80, 0x90,0xa0,0xb0},
    [3] = {0xc0,0x10, 0x20, 0x00, 0x40, 0x30, 0x50, 0x60, 0x70, 0x80, 0x90,0xa0,0xb0},
    [4] = {0xc0,0x00, 0x10, 0x20, 0x30, 0x40, 0x50, 0x60, 0x70, 0x80, 0x90,0xa0,0xb0},
}

local sortTypeIdxTable = {}
for _, typeTable in ipairs(sortTypeTable) do
    local t = {}
    for __, f in ipairs(typeTable) do
        t[f] = __ << 4
    end
    sortTypeIdxTable[_] = t
end

local MAX_CARD_INDEX = 34
local normal_cards = {
    0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09,
    0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19, 
    0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x29,
    0x31, 0x41, 0x51, 0x61,
    0x71, 0x81, 0x91,
}

local taiwan_cards =  {
    0xa1,--春
    0xa3,--夏
    0xa5,--秋
    0xa7,--冬
    0xa9,--梅
    0xab,--兰
    0xad,--菊
    0xaf,--竹
}

local hua_flag_cards = nil

local flagToTexName = {
    [0x00] = "tong_",
    [0x10] = "tiao_",
    [0x20] = "wan_",
    [0x31] = "east",
    [0x41] = "south",
    [0x51] = "west",
    [0x61] = "north",
    [0x71] = "white",
    [0x81] = "fa",
    [0x91] = "zhong",
    [0xa1] = "chun",  --春
    [0xa3] = "xia",   --夏
    [0xa5] = "qiu",   --秋
    [0xa7] = "dong",  --冬
    [0xa9] = "mei",   --梅
    [0xab] = "lan",   --兰
    [0xad] = "ju",   --菊
    [0xaf] = "zhu",  --竹
    [0xb1] = "you",  --悠
    [0xc1] = "uni",  --万能牌
    [0xd1] = "uni1",  --万能牌万(详细版)
    [0xd2] = "uni2",  --万能牌筒(详细版)
    [0xd3] = "uni3",  --万能牌条(详细版)
    [0xd4] = "uni4",  --万能牌字(详细版)
}

local flagToCardName = {
    [0x00] = "筒",
    [0x10] = "条",
    [0x20] = "万",
    [0x31] = "东",
    [0x41] = "南",
    [0x51] = "西",
    [0x61] = "北",
    [0x71] = "白",
    [0x81] = "发",
    [0x91] = "中",
    [0xa1] = "春",  --春
    [0xa3] = "夏",   --夏
    [0xa5] = "秋",   --秋
    [0xa7] = "冬",  --冬
    [0xa9] = "梅",   --梅
    [0xab] = "兰",   --兰
    [0xad] = "菊",   --菊
    [0xaf] = "竹",  --竹
    [0xb1] = "悠牌",  --悠
    [0xc1] = "万能牌",  --万能牌
    [0xd1] = "万能牌万",  --万能牌万(详细版)
    [0xd2] = "万能牌筒",  --万能牌筒(详细版)
    [0xd3] = "万能牌条",  --万能牌条(详细版)
    [0xd4] = "万能牌字",  --万能牌字(详细版)
}



--[[
    使用小纹理的麻将子
]]
local flag_to_small_tex = {
    [0x01] = true,
    [0x02] = true,
    [0x03] = true,
    [0x04] = true,
    [0x05] = true,
    [0x06] = true,
    [0x07] = true,
    [0x08] = true,
    [0x09] = true,
    [0x11] = true,
    [0x105] = true,
}

--牌的类型
local CardType = {
    TongZi = 1, --筒子
    TiaoZi = 2, --索子
    WanZi  = 3, --万子
    Word   = 4, --字牌
}

function M.GetSamllTexCfg()
    return flag_to_small_tex
end

function M.GetBaiFlag()
    return 0x71
end

function M.GetFlagValue(flag)
    return flag & 0x0F
end

function M.IsChiBaoPai(flag)
    return flag & 0x100 == 0x100
end

function M.IsBaiBan(flag)
    return 0x71 == flag
end

function M.GetNorth()
    return 0x61
end

function M.GetYou()
    return 0xb1
end

function M.GetUni()
    return 0xc1
end

--只有 万条筒才存在顺子
function M.HasShunZi(flag)
    flag = flag & 0xFF
    if flag < 0x31 then
        return true
    else
        return false
    end
end

function M.GetTexNameByFlag(flag)

    local t = 0xF0 & flag
    local flag_name
    local prefix = flagToTexName[t]
    if prefix == nil then
        flag_name = flagToTexName[flag]
    else
        local num = 0x0F & flag
        if M.IsChiBaoPai(flag) then
            flag_name = "bao_" .. prefix .. num
        else
            flag_name = prefix .. num
        end
    end
    return flag_name
end

function M.ConvertSimpleNameToFlag(tag)
    local flag = string.sub(tag, 1, 1);
    local afterPrix = string.sub(tag, 2);
    local result;
    if afterPrix == "p" or afterPrix == "s" or afterPrix == "m" then
        if flag == "0" then
            result = wordsToBaopai[afterPrix]
        else
            afterPrix = wordToFlag[afterPrix]
            result = afterPrix | flag
        end
    elseif afterPrix == "f" then
         --春夏秋冬....
         result = wordToTai[tag]
    else
        result = wordToFlag[tag]
    end
    return result
end


function M.GetTexWGNameByFlag(flag)
    local t = 0xF0 & flag
    if t < 0x30 then
        return 0x0F & flag
    end
    if M.IsHuaCard(flag) then
        return "white"
    end
    return flagToTexName[flag]
end

function M.GetCardsTab()
    return cardsTable
end

function M.GetAllCards()
    return allCards
end

--[[
    玩家排序的映射
]]
local sortType2SortMap = {}
function M.GetSortTable(sortType)
    local sortMap = sortType2SortMap[sortType]
    if sortMap ~= nil then
        return sortMap
    end
    sortMap = {}
    sortType2SortMap[sortType] = sortMap
    local typeMapTable = sortTypeIdxTable[sortType]

    for _, flag in pairs(cardsTable) do
        local highSort = flag & 0xF0

        --local highIdex = highSort >> 4
        local num = flag & 0x0F
        --log("flag:%s, highSort:%s, highIdex:%s, num:%s", flag, highSort, highIdex, num)
        --highIdex = highIdex + 1
        --赤宝牌需要排前面
        local chiNum = 1
        if (flag & 0xF00) ~= 0 then
            chiNum = 0
        end
        local mapFlag = (typeMapTable[highSort] + num) * 10 + chiNum
        sortMap[flag] = mapFlag      
    end

    -- 逃杀万能牌排在对应牌组的最前面。
    sortMap[0xd1] = typeMapTable[0x20] * 10
    sortMap[0xd2] = typeMapTable[0x00] * 10
    sortMap[0xd3] = typeMapTable[0x10] * 10
    sortMap[0xd4] = math.min(typeMapTable[0x30], typeMapTable[0x40]) * 10
    return sortMap
end


-- local playerType2SeatType = {}
-- function M.PlayerTypeToSeatType(myPlayerType, playerType)
--     local tmpTbl = playerType2SeatType[myPlayerType]
--     if tmpTbl ~= nil then
--         return tmpTbl[playerType]
--     end
--     tmpTbl = {}
--     playerType2SeatType[myPlayerType] = tmpTbl
--     if myPlayerType == EPlayerType.East then
--         tmpTbl[EPlayerType.East] = EMjSeatType.MST_OWNER
--         tmpTbl[EPlayerType.South] = EMjSeatType.MST_FORMER
--         tmpTbl[EPlayerType.West] = EMjSeatType.MST_OPPOSITE
--         tmpTbl[EPlayerType.North] = EMjSeatType.MST_LATTER
--     elseif myPlayerType == EPlayerType.South then
--         tmpTbl[EPlayerType.East] = EMjSeatType.MST_LATTER
--         tmpTbl[EPlayerType.South] = EMjSeatType.MST_OWNER
--         tmpTbl[EPlayerType.West] = EMjSeatType.MST_FORMER
--         tmpTbl[EPlayerType.North] = EMjSeatType.MST_OPPOSITE
--     elseif myPlayerType == EPlayerType.West then
--         tmpTbl[EPlayerType.East] = EMjSeatType.MST_OPPOSITE
--         tmpTbl[EPlayerType.South] = EMjSeatType.MST_LATTER
--         tmpTbl[EPlayerType.West] = EMjSeatType.MST_OWNER
--         tmpTbl[EPlayerType.North] = EMjSeatType.MST_FORMER
--     else
--         tmpTbl[EPlayerType.East] = EMjSeatType.MST_FORMER
--         tmpTbl[EPlayerType.South] = EMjSeatType.MST_OPPOSITE
--         tmpTbl[EPlayerType.West] = EMjSeatType.MST_LATTER
--         tmpTbl[EPlayerType.North] = EMjSeatType.MST_OWNER
--     end
--     return tmpTbl[playerType]
-- end

-- local seatType2PlayerType = {}
-- function M.SeatTypeToPlayerType(myPlayerType, seatType)
--     local tmpTbl = seatType2PlayerType[myPlayerType]
--     if tmpTbl ~= nil then
--         return tmpTbl[seatType]
--     end
--     tmpTbl = {}
--     seatType2PlayerType[myPlayerType] = tmpTbl
--     if myPlayerType == EPlayerType.East then
--         tmpTbl[EMjSeatType.MST_OWNER] = EPlayerType.East
--         tmpTbl[EMjSeatType.MST_FORMER] = EPlayerType.South
--         tmpTbl[EMjSeatType.MST_OPPOSITE] = EPlayerType.West
--         tmpTbl[EMjSeatType.MST_LATTER] = EPlayerType.North
--     elseif myPlayerType == EPlayerType.South then
--         tmpTbl[EMjSeatType.MST_LATTER] = EPlayerType.East
--         tmpTbl[EMjSeatType.MST_OWNER] = EPlayerType.South
--         tmpTbl[EMjSeatType.MST_FORMER] = EPlayerType.West
--         tmpTbl[EMjSeatType.MST_OPPOSITE] = EPlayerType.North
--     elseif myPlayerType == EPlayerType.West then
--         tmpTbl[EMjSeatType.MST_OPPOSITE] = EPlayerType.East
--         tmpTbl[EMjSeatType.MST_LATTER] = EPlayerType.South
--         tmpTbl[EMjSeatType.MST_OWNER] = EPlayerType.West
--         tmpTbl[EMjSeatType.MST_FORMER] = EPlayerType.North
--     else
--         tmpTbl[EMjSeatType.MST_FORMER] = EPlayerType.East
--         tmpTbl[EMjSeatType.MST_OPPOSITE] = EPlayerType.South
--         tmpTbl[EMjSeatType.MST_LATTER] = EPlayerType.West
--         tmpTbl[EMjSeatType.MST_OWNER] = EPlayerType.North
--     end
--     return tmpTbl[seatType]
-- end

--[[
    东家的chair_id 1/2/3/4
]]
-- local chairdId2PlayerType = {}
-- function M.ChairIDToPlayerType(banker, chair_id)
--     local tmpTbl = chairdId2PlayerType[banker]
--     if tmpTbl ~= nil then
--         return tmpTbl[chair_id]
--     end
--     tmpTbl = {}
--     chairdId2PlayerType[banker] = tmpTbl
--     if banker == 1 then
--         tmpTbl[1] = EPlayerType.East
--         tmpTbl[2] = EPlayerType.South
--         tmpTbl[3] = EPlayerType.West
--         tmpTbl[4] = EPlayerType.North
--     elseif banker == 2 then
--         tmpTbl[2] = EPlayerType.East
--         tmpTbl[3] = EPlayerType.South
--         tmpTbl[4] = EPlayerType.West
--         tmpTbl[1] = EPlayerType.North
--     elseif banker == 3 then
--         tmpTbl[3] = EPlayerType.East
--         tmpTbl[4] = EPlayerType.South
--         tmpTbl[1] = EPlayerType.West
--         tmpTbl[2] = EPlayerType.North
--     else
--         tmpTbl[4] = EPlayerType.East
--         tmpTbl[1] = EPlayerType.South
--         tmpTbl[2] = EPlayerType.West
--         tmpTbl[3] = EPlayerType.North
--     end
--     return tmpTbl[chair_id]
-- end

local chairdId2PlayerIdx = {}
--[[
    三麻情况下 索引不同
]]
function M.ChairIDToPlayerType(banker, chair_id, player_count)
    player_count = player_count or 4
    local player_count_tbl = chairdId2PlayerIdx[player_count]
    if player_count_tbl == nil then
        player_count_tbl = {}
        chairdId2PlayerIdx[player_count] = player_count_tbl
    end
    local tmpTbl = player_count_tbl[banker]
    if tmpTbl ~= nil then
        return tmpTbl[chair_id]
    end
    tmpTbl = {}
    player_count_tbl[banker] = tmpTbl
    if player_count == 3 then
        if banker == 1 then
            tmpTbl[1] = EPlayerType.East
            tmpTbl[2] = EPlayerType.South
            tmpTbl[3] = EPlayerType.West
        elseif banker == 2 then
            tmpTbl[2] = EPlayerType.East
            tmpTbl[3] = EPlayerType.South
            tmpTbl[1] = EPlayerType.West
        elseif banker == 3 then
            tmpTbl[3] = EPlayerType.East
            tmpTbl[1] = EPlayerType.South
            tmpTbl[2] = EPlayerType.West
        end
    elseif player_count == 2 then
        if banker == 1 then
            tmpTbl[1] = EPlayerType.East
            tmpTbl[2] = EPlayerType.West
        elseif banker == 2 then
            tmpTbl[2] = EPlayerType.East
            tmpTbl[1] = EPlayerType.West
        end
    else
        if banker == 1 then
            tmpTbl[1] = EPlayerType.East
            tmpTbl[2] = EPlayerType.South
            tmpTbl[3] = EPlayerType.West
            tmpTbl[4] = EPlayerType.North
        elseif banker == 2 then
            tmpTbl[2] = EPlayerType.East
            tmpTbl[3] = EPlayerType.South
            tmpTbl[4] = EPlayerType.West
            tmpTbl[1] = EPlayerType.North
        elseif banker == 3 then
            tmpTbl[3] = EPlayerType.East
            tmpTbl[4] = EPlayerType.South
            tmpTbl[1] = EPlayerType.West
            tmpTbl[2] = EPlayerType.North
        else
            tmpTbl[4] = EPlayerType.East
            tmpTbl[1] = EPlayerType.South
            tmpTbl[2] = EPlayerType.West
            tmpTbl[3] = EPlayerType.North
        end
    end
    
    return tmpTbl[chair_id]
end

--[[
    3人麻将的位置需要特殊处理
    首局玩家的PlayerType决定坐的位置
]]
local look_player_type_to_pos_idx = {
    [EPlayerType.East] = {
            [1] = 1,
            [2] = 2,
            [3] = 3,
    },
    [EPlayerType.South] = {
        [1] = 1,
        [2] = 2,
        [3] = 4,
    },
    [EPlayerType.West] = {
        [1] = 1,
        [2] = 3,
        [3] = 4,
    }
}
function M.ChairIDToPosIdx(look_chair_id, chair_id, player_count)
    local idx
    if player_count ~= nil and player_count == 3 then
        local playerType = M.ChairIDToPlayerType(GameParam.FirstBanker, look_chair_id, player_count)
        local idx_trans_tab = look_player_type_to_pos_idx[playerType]
        if idx_trans_tab == nil then
            idx_trans_tab = look_player_type_to_pos_idx[EPlayerType.East]
            logError("idx_trans_tab is nil playerType%s, look_chair_id:%s,chair_id:%s", playerType, look_chair_id, chair_id)
        end
        if chair_id == look_chair_id then
            idx = 1
        elseif chair_id < look_chair_id  then
            idx = chair_id - look_chair_id + 3 + 1
        else
            idx = chair_id - look_chair_id + 1
        end
        idx = idx_trans_tab[idx]
    elseif player_count == 2 then
        if chair_id == look_chair_id then
            idx = 1
        else
            idx = 3
        end
    else
        if chair_id == look_chair_id then
            idx = 1
        elseif chair_id < look_chair_id  then
            idx = chair_id - look_chair_id + 4 + 1
        else
            idx = chair_id - look_chair_id + 1
        end
    end

    return idx
end

local pos_idx_to_chair_id = {
    [4] = {
        [1] = {
            [1] = 1,
            [2] = 2,
            [3] = 3,
            [4] = 4,
        },
        [2] = {
            [1] = 4,
            [2] = 1,
            [3] = 2,
            [4] = 3,
        },
        [3] = {
            [1] = 3,
            [2] = 4,
            [3] = 1,
            [4] = 2,
        },
        [4] = {
            [1] = 2,
            [2] = 3,
            [3] = 4,
            [4] = 1,
        }
    },
    [3] = 
    {
        [1] = {
            [1] = 1,
            [2] = 2,
            [3] = 3,
        },
        [2] = {

        }
    }
    
}
function M.PosIdxToChairID(look_chair_id, pos_idx, player_count)
    local chair_id
    player_count = player_count or 4
    if pos_idx == look_chair_id then
        chair_id = 1
    elseif pos_idx < look_chair_id  then
        chair_id = chair_id - look_chair_id + player_count + 1
    else
        chair_id = chair_id - look_chair_id + 1
    end
    return chair_id
end

function M.PosIdxToSeatType(my_chair_id, chair_id)
    if chair_id > my_chair_id then
        return EMjSeatType.MST_OWNER + chair_id - my_chair_id
    elseif chair_id == my_chair_id then
        return EMjSeatType.MST_OWNER
    else
        return EMjSeatType.MST_OWNER + EMjSeatType.MST_FORMER + chair_id - my_chair_id
    end
end

function M.SeatTypeToChairID(my_chair_id, seatType)
    local chair_id = my_chair_id + seatType - 1
    if chair_id > 4 then
        chair_id = chair_id - 4
    end
    return chair_id
end

--[[
    座位类型-》操作牌排的位置
]]
function M.SeatTypeToGangIdx(seatType)
    if seatType == EMjSeatType.MST_FORMER then
        return 1
    elseif seatType == EMjSeatType.MST_LATTER then
        return 4
    elseif seatType == EMjSeatType.MST_OPPOSITE then
        return 2
    else
        return 1
    end
end


--region------------牌action 相关-------------

local function AddNum(card_num_t, flag)
    local num = card_num_t[flag]
    if num == nil then
        num = 1
    else
        num = num + 1
    end
    card_num_t[flag] = num
end

local function RemainNum(card_num_t)
    local sum = 0
    for i, num in pairs(card_num_t) do
        sum = sum + num
    end
    return sum
end

local function GetCardsNumTable(hands)
    local card_num_t = {}
    for _, flag in ipairs(hands) do
        AddNum(card_num_t, flag & 0xFF)
    end
    return card_num_t
end

function M.GetCardsNumTable(hands)
    return GetCardsNumTable(hands)
end

--[[
    七对子、国士无双(必须门清)，不需要符合普通胡牌的公式,不需要将牌
]]
function M.IsQiDuiZi(hands)
    --必须门清
    if #hands < 14 then
        return false
    end
    local card_num_t = GetCardsNumTable(hands)
    local duiZiNum = 0
    for flag, num in pairs(card_num_t) do
        if num == 2 then
            duiZiNum = duiZiNum + 1
        end
    end

    if duiZiNum >= 7 then
        return true
    end
end

--[[
    东南西北中发白各一张，1.9万、条、筒各一张、 + 以上13张任何一张
]]
local guoshiwushuang_cards = 
{
    0x01, 0x09, 0x11, 0x19, 0x21, 0x29, 0x31, 0x41, 0x51, 0x61, 0x71, 0x81, 0x91
}

local guoshiwushuang_cards_num = {}
for _, flag in ipairs(guoshiwushuang_cards) do
    guoshiwushuang_cards_num[flag] = 1
end

function M.IsGuoShiWuShuang(hands)
    --必须门清
    if #hands < 14 then
        return false
    end
    local card_num_t = GetCardsNumTable(hands)
    local typeNum = 0
    for flag, num in pairs(card_num_t) do
        if guoshiwushuang_cards_num[flag] == nil then
            return false
        else
            typeNum = typeNum + 1
        end
    end
    if typeNum == 13 then
        return true
    else
        return false
    end
end

function M.CanHu(hands)
    if M.IsQiDuiZi(hands) then
        return true, EMjHuType.QiDui
    end
    if M.IsGuoShiWuShuang(hands) then
        return true, EMjHuType.GuoShiWuShuang
    end
    local jiang = 0

    local card_num_t = GetCardsNumTable(hands)

    local function NormalHu()
        if RemainNum(card_num_t) == 0 then
            return true
        end

        for flag, num in pairs(card_num_t) do
            if num > 0 then
                 --刻子
                if card_num_t[flag] >= 3 then
                    card_num_t[flag] = card_num_t[flag] - 3
                    if NormalHu() then
                        return true
                    end
                    card_num_t[flag] = card_num_t[flag] + 3
                end

                --对子
                if jiang == 0 and card_num_t[flag] == 2 then
                    jiang = 1
                    card_num_t[flag] = card_num_t[flag] - 2
                    if NormalHu() then
                        return true
                    end
                    card_num_t[flag] = card_num_t[flag] + 2
                    jiang = 0
                end

                local flagValue = M.GetFlagValue(flag)
                --顺子
                if M.HasShunZi(flag) and flagValue ~= 8 and flagValue ~= 9 then
                    local groupFlag = card_num_t[flag + 1]
                    local groupFlag2 = card_num_t[flag + 2]
                    if groupFlag ~= nil and groupFlag2 ~= nil and groupFlag > 0 and groupFlag2 > 0 then
                        card_num_t[flag] = card_num_t[flag] - 1
                        card_num_t[flag + 1] = card_num_t[flag + 1] - 1
                        card_num_t[flag + 2] = card_num_t[flag + 2] - 1
                        if NormalHu() then
                            return true
                        end
                        card_num_t[flag] = card_num_t[flag] + 1
                        card_num_t[flag + 1] = card_num_t[flag + 1] + 1
                        card_num_t[flag + 2] = card_num_t[flag + 2] + 1
                    end
                end
            end
           
        end
    end

    if NormalHu() then
        return true, EMjHuType.PingHu
    else
        return false
    end
end

function M.CanPeng(chair_id, hands, lastFlag, lastChairId)
    if chair_id == lastChairId then
        return false
    end
    local card_num_t = GetCardsNumTable(hands)

    local num = card_num_t[lastFlag]
    if num ~= nil and num >= 2 and num < 4 then
        return true
    else
        return false
    end
end

function M.CanGang(chair_id, hands, lastFlag, lastChairId)
    local card_num_t = GetCardsNumTable(hands)
    local num = card_num_t[lastFlag]
    if num ~= nil and num == 3 then
        return true
    else
        return false
    end
end

function M.CanMingGang(chair_id, hands, lastFlag, lastChairId)
    if chair_id == lastChairId then
        return false
    end
    local card_num_t = GetCardsNumTable(hands)
    local num = card_num_t[lastFlag]
    if num ~= nil and num == 3 then
        return true
    else
        return false
    end
end

function M.CanBuGang(chair_id, publics, lastFlag)
    local card_num_t = GetCardsNumTable(publics)
    local num = card_num_t[lastFlag]
    if num ~= nil and num == 3 then
        return true
    else
        return false
    end
end

function M.GetGangByHands(hands)
    local card_num_t = GetCardsNumTable(hands)
    local ret
    for flag, num in pairs(card_num_t) do
        if num >= 4 then
            if ret == nil then
                ret = {}
            end
            table.insert(ret, flag)
        end
    end

    if ret ~= nil then
        return true, ret
    else
        return false
    end
end

function M.CanChi(chair_id, hands, lastFlag, lastChairId)
    if chair_id == 1 then
        if lastChairId ~= 4 then
            return false
        end
    else
        if (chair_id - 1) ~= lastChairId then
            return false
        end
    end

    if not M.HasShunZi(lastFlag) then
        return false
    end

    local card_num_t = GetCardsNumTable(hands)

    local ret
    if card_num_t[lastFlag - 2] and card_num_t[lastFlag - 1] then
        if ret == nil then
            ret = {}
        end
        ret[1] = {EMjActionType.ActionYouChi, {lastFlag - 2, lastFlag - 1}}
    end
    if card_num_t[lastFlag + 1] and card_num_t[lastFlag + 2] then
        if ret == nil then
            ret = {}
        end
        table.insert(ret, {EMjActionType.ActionZuoChi, {lastFlag + 1, lastFlag + 2}})
    end
    if card_num_t[lastFlag - 1] and card_num_t[lastFlag + 1] then
        if ret == nil then
            ret = {}
        end
        table.insert(ret, {EMjActionType.ActionZhongChi, {lastFlag - 1, lastFlag + 1}})
    end
    if ret == nil then
        return false
    else
        return true, ret
    end
end

--[[
    能否听牌
    is_out:出牌听
]]
function M.IsTing(hands)
    local handsCount = #hands
    local test_hands = {}
    --胡牌的操作集合
    local opt_tab = {}
    for _, flag in ipairs(hands) do
        table.insert(test_hands, flag & 0xFF)        
    end

    --把手上的每一张牌都替换掉一次，判断是否能胡牌
    local checked_card = {}
    for i = 1, handsCount do
        local flag = test_hands[i]
        if checked_card[flag] == nil then
            checked_card[flag] = flag
            local hu_cards = {}
            for j = 1, MAX_CARD_INDEX do
                test_hands[i] = normal_cards[j]
                local isHu, huType = M.CanHu(test_hands)
                if isHu then
                    table.insert(hu_cards, {ting_card = normal_cards[j], huType = huType})
                end
            end
            test_hands[i] = hands[i]
            if #hu_cards > 0 then
                table.insert(opt_tab, {discard_card = hands[i], ting_list = hu_cards})
            end
        end 
    end

    return opt_tab
end

--[[
    开局时候判断手牌只有13张情况下
]]
function M.GetCurTing(hands)
    local handsCount = #hands
    local test_hands = {}
    --胡牌的操作集合
    local opt_tab = {}
    for _, flag in ipairs(hands) do
        table.insert(test_hands, flag & 0xFF)        
    end

    --把手上的每一张牌都替换掉一次，判断是否能胡牌
    local hu_cards = {}
    for j = 1, MAX_CARD_INDEX do
        test_hands[14] = normal_cards[j]
        local isHu, huType = M.CanHu(test_hands)
        if isHu then
            table.insert(hu_cards, {ting_card = normal_cards[j], huType = huType})
        end
    end
    return hu_cards
end

function M.IsActionGang(action)
    if action == nil then
        return false
    end
    if action == EMjActionType.ActionAnGang or action == EMjActionType.ActionMingGang or action == EMjActionType.ActionBuGang then
        return true
    end

    return false
end

function M.IsActionChi(action)
    if action == nil then
        return false
    end
    if action == EMjActionType.ActionZuoChi or action == EMjActionType.ActionZhongChi or action == EMjActionType.ActionYouChi then
        return true
    end

    return false
end

--[[
    指示牌 -》 宝牌
    4人规则下是同花色下的1---9---1，东---南---西---北---东，白---发---中---白，3人规则下的万字则是1和9互为对应
]]
function M.IndicateToBaoPai(flag, player_count, game_mode)
    if player_count == nil then
        player_count = 4
    end
    local value = 0x0F & flag
    local color = 0xF0 & flag

    if M.IsYouCard(flag) then
        return flag
    end
    
    --1---9---1
    if color <= 0x20 then
        --local chiBaoFlag = 0xF00 & flag
        --三麻少了2-8万
        if color == 0x20 and player_count == 3 and game_mode ~= EnumDefine.GameModeType.Seventeen and game_mode ~= EnumDefine.GameModeType.YouYou then
            if value == 9 then
                value = 1
            else
                value = 9
            end
        else
            value = value + 1
            if value > 9 then
                value = 1
            end
        end
        
        return  color | value
    else
        --东---南---西---北
        if color >= 0x30 and color <= 0x60 then
            color = color + 0x10
            if color > 0x60 then
                color = 0x30
            end
            return color | value
        else
            --白---发---中---白
            color = color + 0x10
            if color > 0x90 then
                color = 0x70
            end
            return color | value
        end
    end
end

--[[
    EMjActionType.ActionZuoChi..
]]
function M.GetJinPai(flag, actionType)
    local realFlag = flag & 0xFF
    if realFlag >= 0x31 then
        logError("GetJingPai is error flag = %s", flag)
        return
    end
    if actionType == EMjActionType.ActionZhongChi then
        return flag
    end
    local value = 0x0F & flag
    local color = 0xF0 & flag
    if actionType == EMjActionType.ActionZuoChi then
        if value + 3 <= 9 then
            return color | (value + 3)
        end
    elseif actionType == EMjActionType.ActionYouChi then
        if value - 3 > 0 then
            return color | (value - 3)
        end
    else
        logError("GetJinPai unhandle actiontType:%s,flag:%s", actionType, flag)
    end
end

--[[
    0x31, 0x41, 0x51, 0x61
]]
function M.GetRoundIdx(quan_feng, chang_ci)
    quan_feng = (quan_feng & 0xF0) >> 4
    quan_feng = quan_feng - 2

    local idx = (quan_feng - 1) * 4 + chang_ci
    return idx
end

function M.GetQuanFengIdx(quan_feng)
    quan_feng = (quan_feng & 0xF0) >> 4
    quan_feng = quan_feng - 2
    return quan_feng
end

local default_sortmap = M.GetSortTable(1)
local function SortHandFun(a, b)
    local aValue = default_sortmap[a]
    local bValue = default_sortmap[b]
    if aValue > bValue then
        return false
    elseif aValue < bValue then
        return true
    else
        return false
    end
end

function M.SortHands(hands)
    if hands == nil then
        logError("SortHands hands is nil")
        return
    end
    table.sort(hands, SortHandFun)
end


local function SortCardFun(a, b, sortMap)
    local aValue = sortMap[a.flag]
    local bValue = sortMap[b.flag]
    if aValue > bValue then
        return false
    elseif aValue < bValue then
        return true
    else
        --相同按照索引排序
        if a.indexOfSet < b.indexOfSet then
            return true
        elseif a.indexOfSet > b.indexOfSet then
            return false
        else
            return false
        end
    end
end
--[[
    Card类的列表
]]
function M.SortCards(cards)
    local sortMap = M.GetSortTable(1)
    table.sort(cards, 
        function(a, b)
             return SortCardFun(a, b, sortMap)
        end)
end

local group_sort_key
local function GroupSortFun(info_a, info_b)
    local a = info_a[group_sort_key]
    local b = info_b[group_sort_key]
    a = a & 0xFF
    b = b & 0xFF
    if a < b then
        return true
    elseif a > b then
        return false
    else
        return false
    end
end

function M.GroupSort(group_cards, key)
    group_sort_key = key
    table.sort(group_cards, GroupSortFun)
end

local sortTableKey
local function SortCardByKey(a, b)
    local aValue = default_sortmap[a[sortTableKey]]
    local bValue = default_sortmap[b[sortTableKey]]
    if aValue > bValue then
        return false
    elseif aValue < bValue then
        return true
    else
        return false
    end
end

function M.SortTableCards(table_cards, key)
    if table_cards == nil then
        logError("SortTableCards table_cards is nil")
        return
    end
    if key == nil then
        logError("SortTableCards key is nil")
        return
    end

    sortTableKey = key
    table.sort(table_cards, SortCardByKey)
end

local function SortFuLouFun(a, b)
    local aValue = default_sortmap[a.groupCards[1]]
    local bValue = default_sortmap[b.groupCards[1]]
    if aValue > bValue then
        return false
    elseif aValue < bValue then
        return true
    else
        return false
    end
end

function M.SortFuLouList(fulou_list)
    table.sort(fulou_list, SortFuLouFun)
end

local function SortFuLouFun2(a, b)
    local aValue = default_sortmap[a.group_cards[1]]
    local bValue = default_sortmap[b.group_cards[1]]
    if aValue > bValue then
        return false
    elseif aValue < bValue then
        return true
    else
        return false
    end
end

function M.SortFuLouList2(fulou_list)
    table.sort(fulou_list, SortFuLouFun2)
end

local function SortPlayerFuLouFun(a, b)
    local aValue = default_sortmap[a.cards[1]:GetFlag()]
    local bValue = default_sortmap[b.cards[1]:GetFlag()]
    if aValue > bValue then
        return false
    elseif aValue < bValue then
        return true
    else
        return false
    end
end

function M.SortPlayerFuLou(fulou_list)
    table.sort(fulou_list, SortPlayerFuLouFun)
end

--[[
    番型排序
    立直 -> 一发 -> 番型小->大 -> 宝牌、赤宝牌、里宝牌
]]
local EMjFangType = EMjFangType
local fang_type_sort_default = 4
local fang_type_to_sort_num = 
{
    [EMjFangType.fangTypeLiZhi] = 1,
    [EMjFangType.fangTypeShuangLiZhi] = 2,
    [EMjFangType.fangTypeYiFa] = 3,
    --其他番型为4，

    [EMjFangType.fangTypeBaoPai] = 5,
    [EMjFangType.fangTypeQiBaoPai] = 6,
    [EMjFangType.fangTypeLiBaoPai] = 7

}
local function FangSortFun(a, b)
    local a_fang_type_num = fang_type_to_sort_num[a.fang_type]
    local b_fang_type_num = fang_type_to_sort_num[b.fang_type]
    if a_fang_type_num == nil then
        a_fang_type_num = fang_type_sort_default
    end
    if b_fang_type_num == nil then
        b_fang_type_num = fang_type_sort_default
    end

    if a_fang_type_num > b_fang_type_num then
        return false
    elseif a_fang_type_num < b_fang_type_num then
        return true
    else
        if a.fang_num > b.fang_num then
            return false
        elseif a.fang_num < b.fang_num then
            return true
        else
            return false
        end
    end
end
function M.SortFangInfos(fang_info)
    table.sort(fang_info, FangSortFun)
end

function M.GetPreChairID(chair_id)
    if chair_id == 1 then
        return 4
    else
        return chair_id - 1
    end
end

function M.GetPlayerData(players, user_id)
    if players == nil then
        logError("GetPlayerData players is nil")
        return
    end
    local curplayer
    for _, player in ipairs(players) do
        if player.user.user_id == user_id then
            curplayer = player
            break
        end
    end
    return curplayer
end

--[[
    胡牌役种判断
    hands:--手牌
    groups:public堆得牌(吃、碰、杠后的牌)
    ziMo:是否自摸
]]
 
--役满

--红色(放铳的牌, 回看)
local red_color = Color.New(240 / 255, 72 / 255, 72 / 255, 0.5)
local yellow_color = Color.New(243 / 255, 231 / 255, 47 / 255, 0.5)
local gray_color = Color.New(100 / 255, 101 / 255, 104 / 255, 0.5)
local blue_color = Color.New(17 / 255, 97 / 255, 172 / 255, 0.5)
local orange_color = Color.New(236 / 255, 135 / 255, 27 / 255, 0.5)
local green_color = Color.New(36 / 255, 149 / 255, 6 / 255, 0.5)
local purple_color = Color.New(108 / 255, 87 / 255, 161 / 255, 0.5)
local azure_color = Color.New(83 / 255, 173 / 255, 168 / 255, 0.5)

local red_color2 = Color.New(240/1.3 / 255, 72/1.3 / 255, 72/1.3 / 255, 1)
local yellow_color2 = Color.New(255 / 255, 250 / 255, 160 / 255, 1)
local yellow_color3 = Color.New(171 / 255, 167 / 255, 88 / 255, 1)
local gray_color2 = Color.New(152/ 255, 149 / 255, 149/ 255, 1)
local blue_color2 = Color.New(17/1.3 / 255, 97/1.3 / 255, 172/1.3 / 255, 1)
local orange_color2 = Color.New(255/ 255, 202 / 255, 146 / 255, 1)
local green_color2 = Color.New(181 / 255, 250 / 255, 162/1.3 / 255, 1)

local black_color = Color.New(0,0,0,0)

--"_blendColor", "_Color"
local normal_color = Color.New(0, 0, 0, 0)
local normal_color2 = Color.New(1, 1, 1, 1)

function M.Update2DCardColor(dataBinder, colorType, flag)
    local isBaiBan = flag == 0 or flag == M.GetBaiFlag()
    local color = normal_color2;
    if colorType == EMjColor2Type.None then
        color = normal_color2;
    elseif colorType == EMjColor2Type.Gray then
        color = gray_color2;
    elseif colorType ==  EMjColor2Type.Red then
        color = red_color;
    elseif colorType == EMjColor2Type.Yellow1 then
        color = yellow_color3;
    elseif colorType == EMjColor2Type.Yellow2 then
        color = yellow_color2;
    elseif colorType == EMjColor2Type.Blue then
        color = blue_color;
    elseif colorType == EMjColor2Type.Orange then
        color = orange_color2;
    elseif colorType == EMjColor2Type.Green then
        color = green_color2;
    else
        logError("UpdateColor unhandle type %s", colorType)
    end
    color.a = 1;
    dataBinder.cardBg.color = color;
    dataBinder.cardFlag.color = color;
    dataBinder.cardWG.color = color;
end

--[[
    EMjColorType
]]
function M.UpdateCardColor(dataBinder, colorType, flag)
    local isBaiBan = flag == 0 or flag == M.GetBaiFlag() 
    if colorType == EMjColorType.None then
        dataBinder:SetInstanceColor(dataBinder.meshRender, normal_color, "_blendColor")
        if not isBaiBan then
            dataBinder.textureCmp:SetAlpha(1)
            dataBinder.smallTextureCmp:SetAlpha(1)
        end
    elseif colorType == EMjColorType.Gray then
        dataBinder:SetInstanceColor(dataBinder.meshRender, gray_color, "_blendColor")
        if not isBaiBan then
            dataBinder.textureCmp:SetAlpha(0.5)
            dataBinder.smallTextureCmp:SetAlpha(0.5)
        end
    elseif colorType == EMjColorType.Purple then
        dataBinder:SetInstanceColor(dataBinder.meshRender, purple_color, "_blendColor")
        if not isBaiBan then
            dataBinder.textureCmp:SetAlpha(0.5)
            dataBinder.smallTextureCmp:SetAlpha(0.5)
        end

    elseif colorType == EMjColorType.Azure then
        dataBinder:SetInstanceColor(dataBinder.meshRender, azure_color, "_blendColor")
        if not isBaiBan then
            dataBinder.textureCmp:SetAlpha(0.5)
            dataBinder.smallTextureCmp:SetAlpha(0.5)
        end
    elseif colorType ==  EMjColorType.Red then
        dataBinder:SetInstanceColor(dataBinder.meshRender, red_color, "_blendColor")
        if not isBaiBan then
            dataBinder.textureCmp:SetAlpha(0.5)
            dataBinder.smallTextureCmp:SetAlpha(0.5)
        end
    elseif colorType == EMjColorType.Yellow then
        dataBinder:SetInstanceColor(dataBinder.meshRender, yellow_color, "_blendColor")
        if not isBaiBan then
            dataBinder.textureCmp:SetAlpha(0.5)
            dataBinder.smallTextureCmp:SetAlpha(0.5)
        end
    elseif colorType == EMjColorType.Blue then
        dataBinder:SetInstanceColor(dataBinder.meshRender, blue_color, "_blendColor")
        if not isBaiBan then
            dataBinder.textureCmp:SetAlpha(0.5)
            dataBinder.smallTextureCmp:SetAlpha(0.5)
        end
    elseif colorType == EMjColorType.Orange then
        dataBinder:SetInstanceColor(dataBinder.meshRender, orange_color, "_blendColor")
        if not isBaiBan then
            dataBinder.textureCmp:SetAlpha(0.5)
            dataBinder.smallTextureCmp:SetAlpha(0.5)
        end
    elseif colorType == EMjColorType.Green then
        dataBinder:SetInstanceColor(dataBinder.meshRender, green_color, "_blendColor")
        if not isBaiBan then
            dataBinder.textureCmp:SetAlpha(0.5)
            dataBinder.smallTextureCmp:SetAlpha(0.5)
        end
    else
        logError("UpdateColor unhandle type %s", colorType)
    end
end


function M.UpdateCardClipColor(dataBinder, colorType, flag)
    
    if colorType == EmjClipColorType.None then
        dataBinder:SetInstanceColor(dataBinder.meshRender, black_color, "_clipColor")
    else
        dataBinder:SetInstanceColor(dataBinder.meshRender, green_color, "_clipColor")
    end
end


local tile_tex_scale = Vector3.New(0.7916666, 0.95, 0.8796306)
--整体缩放 1/0.9倍(这个固定缩放不会变)
local lock_tile_tex_scale = Vector3.New(0.8333333, 1, 0.8333333)
function M.ChangeToLockView(dataBinder, b)
    if b then
        csharp.Util.SetLayer(dataBinder.gameObject, EMjLayer.LockMjTile)
        dataBinder.smallTextureCmp.transform.localScale = lock_tile_tex_scale
        dataBinder.textureCmp.transform.localScale = lock_tile_tex_scale
    else
        csharp.Util.SetLayer(dataBinder.gameObject, EMjLayer.MjTile)
        dataBinder.smallTextureCmp.transform.localScale = tile_tex_scale
        dataBinder.textureCmp.transform.localScale = tile_tex_scale
    end
end

function M.UpdateCardNode(dataBinder, node)
    if node == EMjTileNode.LockNode then
        dataBinder.meshRender.sharedMaterial = dataBinder.mats[1]
    elseif node == EMjTileNode.Heap then
       dataBinder.meshRender.sharedMaterial = dataBinder.mats[2]
    elseif node == EMjTileNode.Private then
        dataBinder.meshRender.sharedMaterial = dataBinder.mats[0]
    else
        dataBinder.meshRender.sharedMaterial = dataBinder.mats[1]
    end
end

local round_type_to_lan_idx = {
    [EnumDefine.RoundType.East] = 1,
    [EnumDefine.RoundType.South] = 2,
    [EnumDefine.RoundType.One] = 3
}
function M.RoundTypeToName(round)
    local idx = round_type_to_lan_idx[round]
    return i18NStr["TOURNAMENT_ROUND_NAME_" .. idx]
end

function M.GetPlayerNickName(player_data)
    if player_data.identity == 1 then
        --CPU
        return CommonHelper.GetCPUName(player_data.user.role_id)
    else
        return player_data.user.nickname
    end
end

function M.OpenMelodyMainView(activity_data)
    local isFirst = csharp.PlayerPrefs.GetInt(PrefsKey.is_first_enter_melody, 1) == 1
    if isFirst then
        csharp.PlayerPrefs.SetInt(PrefsKey.is_first_enter_melody, 0)
        CommonHelper.PlayStoryByConfig(Configuration["story_800301"], function()
            UIHelper.ShowView(UIViewDef.MelodyOpeningAni, function()
                UIHelper.ShowView(UIViewDef.MelodyMain, activity_data)
                UIHelper.ShowView(UIViewDef.MelodyHelp)
            end)
        end)
    else
        UIHelper.ShowView(UIViewDef.MelodyMain, activity_data)
    end
end

function M.StopRankBGMTimer()
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    hallDiyDesignModel:StopRankBGMTimer()
end

--播放对局正常bgm
function M.PlayDefaultRankBGM(game_music_id,rand_game_music_model,rand_game_music_ids)
    SoundManager.StopAudioByType(SoundType.back)
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    hallDiyDesignModel:StopHallBGM()
    hallDiyDesignModel:PlayDefaultRankBGM(game_music_id,rand_game_music_model,rand_game_music_ids)
end

--播放对局正常bgm
---@param isReset boolean 这个是指完全重置播放器，默认是不重置的，会顺着歌单继续播放，一般需求不需要传
function M.PlayDefaultBGM(isReset)
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    hallDiyDesignModel:PlayDefaultBGM(isReset)
end

function M.StopHallBGMTimer()
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    return hallDiyDesignModel:StopHallBGM()
end

function M:PauseHallBGM()
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    hallDiyDesignModel:PauseHallBgm()
end

function M:ContinueHallBGM()
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    hallDiyDesignModel:ContinueHallBgm()
end

--播放卡池默认bgm
function M.PlayPoolDefaultBGM()
    local drawView = UIHelper.FindView(UIViewDef.Draw)
    if drawView and drawView.IsShow and drawView.cur_pool_type then
        if drawView.cur_pool_type == EnumDefine.CardPoolType.AKMalePool or drawView.cur_pool_type == EnumDefine.CardPoolType.AKFemalePool then
            if not SoundManager.IsPlayBgMusic(EnumDefine.SoundName.BgmHallAK) then
                SoundManager.PlayBgMusic(EnumDefine.SoundName.BgmHallAK)
            end
            return
        elseif drawView.cur_pool_type == EnumDefine.CardPoolType.SgMale or drawView.cur_pool_type == EnumDefine.CardPoolType.SgFemale then
            if not SoundManager.IsPlayBgMusic(EnumDefine.SoundName.SGPoolBGM) then
                SoundManager.PlayBgMusic(EnumDefine.SoundName.SGPoolBGM)
            end
            return
        else
            local bgm = drawView:GetPoolBgm()
            if bgm then
                if not SoundManager.IsPlayBgMusic(bgm) then
                    SoundManager.PlayBgMusic(bgm)
                end
                return
            end
        end
    end
    local bg_name = "bgm_gacha"
    if not SoundManager.IsPlayBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name)
    end
end

--获取指令结构数据
function M.GetCommandGameInfo(data)
    if data == nil then
        return
    end
    if not FunctionUtil.IsLuaNil(data.command_game_info) and data.command_game_info[1] then
        return data.command_game_info[1]
    end
    return nil
end

--获取前置指令数据
function M.GetCommandGameInfoPreCard(data)
    local game_info = M.GetCommandGameInfo(data)
    if game_info then
        return game_info.pre_cards
    end
    return nil
end

--获取抵消指令的可选牌
function M.GetShowDirectiveCards(data)
    if data == nil then
        return {}
    end
    local states_data = data
    local list = {}

    for idx, card in ipairs(states_data.to_effect_cards or {}) do
        local cfg = Configuration.directive_card_config[card.card]
        if cfg and cfg.player_tag ~= 0 then
            local item = {trap = false,idx = idx,data = card}
            table.insert(list,item)
        end
    end

    local unknown_num = states_data.to_effect_unknown_cards_num
    if unknown_num and unknown_num > 0 then
        for i = 1,unknown_num,1 do
            local item = {trap = true,idx = i, data = {card = 0}}
            table.insert(list,item)
        end
    end

    return list
end

function M.GetShowDirectiveCardsInMe(data)

    if data == nil then
        return {}
    end
    local states_data = data
    local list = {}

    for idx, card in ipairs(states_data.to_effect_cards or {}) do
        local cfg = Configuration.directive_card_config[card.card]
        if cfg and cfg.player_tag ~= 0 then
            local item = {trap = false,idx = idx,data = card}
            table.insert(list,item)
        end
    end

    for idx, card in ipairs(states_data.to_effect_unknown_cards or {}) do
        local cfg = Configuration.directive_card_config[card.card]
        if cfg and cfg.player_tag ~= 0 then
            local item = {trap = false,idx = idx,data = card}
            table.insert(list,item)
        end
    end
    return list
end


--是否是花牌
function M.IsHuaCard(card_flag)
    if hua_flag_cards == nil then
        local kv = {}
        for k,flag in pairs(taiwan_cards or {} ) do
            kv[flag] = true
        end
       hua_flag_cards = kv
    end
    local is_hua = hua_flag_cards[card_flag]
    return is_hua 
end


--是否在某个玩法牌桌中
function M.CheckInGameTable(aim_play_type)
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.NormalRoom then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game then
            local game_play = game:GetRoomGamePlay()
            if game_play == aim_play_type then
                return true
            end
        end
    end
    return false
end


--是否在台湾麻将玩法中
function M.IsInTaiWanGameTable()

    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.NormalRoom then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game then
            local game_mode = game:GetRoomGameMode()
            if game_mode == EnumDefine.GameModeType.TaiWan then
                return true
            end
        end
    end
    return false
end

function M.IsInAK2PGameTable()
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.NormalRoom then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game then
            local game_mode  = game:GetRoomGameMode()
            if game_mode == EnumDefine.GameModeType.AK2P then
                return true
            end
        end
    end
    return false
end

function M.IsInSeventeenGameTable()
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.NormalRoom or pre_proce_type == EProceStateType.ReplayRoom then
        local game = GameModules.ProceMgr:GetCurrProce():GetGame()
        if game then
            local game_mode  = game:GetRoomGameMode()
            if game_mode == EnumDefine.GameModeType.Seventeen then
                return true
            end
        end
    end
    return false
end

--获取自风

function M.GetSelfWind(dong_chair,chair_idx)
    local check_idx = dong_chair 
    for i = 1, 4 do
        if check_idx == chair_idx then
            return i
        end
        check_idx = check_idx + 1
        if check_idx > 4 then
            check_idx = 1
        end
    end
    return 1    
end

function M.IsActionBuHua(action)
    if action == EMjActionType.ActionBuHua then
        return true
    end
    return false
end

--是否是同种类的牌
function M.GetCardType(card_flag)

    local card_type = 0

    if card_flag == 0x105 then
        return  CardType.TongZi
    end

    if card_flag == 0x115 then
        return CardType.TiaoZi
    end

    if card_flag == 0x125 then
        return CardType.WanZi
    end

    if card_flag >= 0x21 and card_flag <= 0x29 then
        card_type = CardType.WanZi
    end

    if card_flag >= 0x01 and card_flag <= 0x09 then
        card_type = CardType.TongZi
    end

    if card_flag >= 0x11 and card_flag <= 0x19 then
        card_type = CardType.TiaoZi
    end

    if card_flag == 0x31 or card_flag == 0x41 or card_flag == 0x51 or card_flag == 0x61 then
        card_type = CardType.Word
    end
    
    if card_flag == 0x71 or card_flag == 0x81 or card_flag == 0x91then
        card_type = CardType.Word
    end

    return card_type
end

--是否是同数值的牌
function M.GetCardNum(card_flag)
    local num = 0
    if card_flag >= 0x01 and card_flag <= 0x29 then
        num = 0x0F & card_flag
    end
    return num
end

--是否是悠牌
function M.IsYouCard(card_flag)
    local is_you_card = card_flag == 0xb1
    return is_you_card
end

-- 逃杀的四类万能牌，和血流旧 0xc1 分开识别。
---@param card_flag number
---@return boolean
function M.IsPurgatoryWildCard(card_flag)
    return card_flag == 0xd1 or card_flag == 0xd2 or card_flag == 0xd3 or card_flag == 0xd4
end

--是否是万能牌
function M.IsUniCard(card_flag)
    local is_uni_card = card_flag == 0xc1
    return is_uni_card
end


function M.IsLive2dBg(bgId)
    return bgId == 25010 or bgId == 25017
end

function M.GetCardFlagSimple(flag)
    
    local flagToWord = {
        [0x00] = "p",-- "tong_",
        [0x10] = "s",--"tiao_",
        [0x20] = "m",--"wan_",
        [0x31] = "1z",--"east",
        [0x41] = "2z",--"south",
        [0x51] = "3z",--"west",
        [0x61] = "4z",--"north",
        [0x71] = "5z",--"white",
        [0x81] = "6z",--"fa",
        [0x91] = "7z",--"zhong",
    }

    local t = 0xF0 & flag
    local prefix = flagToWord[t]
    if prefix == nil then
        prefix = flagToWord[flag]
    end

    if prefix == "1z" or prefix == "2z" or prefix == "3z" or prefix == "4z" or prefix == "5z" or prefix == "6z" or prefix == "7z" then
        return prefix
    else
        local num = 0x0F & flag
        if GameHelper.IsChiBaoPai(flag) then
            return "0"..prefix
        else
            return  tostring(num)..prefix
        end      
    end
end

function M.SortAnGangFlags(flags, isTurn)
    local redFlags = {}
    local notRedFlags = {}
    for i, flag in ipairs(flags) do
        if M.IsChiBaoPai(flag) then
            table.insert(redFlags, flag)
        else
            table.insert(notRedFlags, flag)
        end
    end
    -- 四赤的时候暗杠的两张赤宝牌要在中间，其余情况宝牌放第二张
    if #redFlags == 2 then
        flags[1] = notRedFlags[1]
        flags[2] = redFlags[1]
        flags[3] = redFlags[2]
        flags[4] = notRedFlags[2]
    elseif #redFlags == 1 then
        flags[1] = notRedFlags[1]

        if isTurn then
            flags[2] = notRedFlags[2]
            flags[3] = redFlags[1]
        else
            flags[2] = redFlags[1]
            flags[3] = notRedFlags[2]
        end

        flags[4] = notRedFlags[3]
    end
end

function M.SortAnGangCards(cards, isTurn)
    local redCards = {}
    local notRedCards = {}
    for i, card in ipairs(cards) do
        local flag = card:GetFlag()
        if M.IsChiBaoPai(flag) then
            table.insert(redCards, card)
        else
            table.insert(notRedCards, card)
        end
    end
    -- 四赤的时候暗杠的两张赤宝牌要在中间，其余情况宝牌放第二张
    if #redCards == 2 then
        cards[1] = notRedCards[1]
        cards[2] = redCards[1]
        cards[3] = redCards[2]
        cards[4] = notRedCards[2]
    elseif #redCards == 1 then
        cards[1] = notRedCards[1]

        if isTurn then
            cards[2] = notRedCards[2]
            cards[3] = redCards[1]
        else
            cards[2] = redCards[1]
            cards[3] = notRedCards[2]
        end

        cards[4] = notRedCards[3]
    end
end

function M.GetCardNameByFlag(flag)
    local t = 0xF0 & flag
    local flag_name = ""
    local card_name = ""
    local prefix = flagToTexName[t]
    if prefix == nil then
        card_name = flagToCardName[flag]
    else
        card_name = flagToCardName[t]
        local num = 0x0F & flag
        if M.IsChiBaoPai(flag) then
            card_name =  string.format("%s%s%s","红",num,card_name)
        else
            card_name =  string.format("%s%s",num,card_name)
        end
    end
    return card_name
end



return M
