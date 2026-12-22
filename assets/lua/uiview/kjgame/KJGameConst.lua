-- 炼狱逃杀玩法专用常量。
local M = {}

-- 用户确认：仅桌内 GameResultFinalPanel 使用此最大停留秒数。
M.TableResultExitSeconds = 10

-- 后端场外对接文档：需要客户端主动刷新状态的错误码。
M.ErrorCode = {
    ErrPurgatoryNotOpen = 379,
    ErrPurgatoryPhase = 380,
    ErrPurgatoryEliminated = 381,
    ErrPurgatorySoldOut = 388,
}

-- lobbys 协议：轮次类型。
M.PurgatoryRoundType = {
    PurgatoryRoundNone = 0,
    PurgatoryRoundReal = 1,
    PurgatoryRoundMjCpu = 2,
    PurgatoryRoundChipCpu = 3,
    PurgatoryRoundEliminate = 4,
}

-- lobbys 协议：场次阶段。
M.PurgatoryPhase = {
    PurgatoryPhaseLoading = 0,
    PurgatoryPhasePrepare = 1,
    PurgatoryPhasePlaying = 2,
    PurgatoryPhaseFinished = 3,
}

-- lobbys 协议：淘汰原因。
M.PurgatoryElimReason = {
    PurgatoryElimNone = 0,
    PurgatoryElimKnock = 1,
    PurgatoryElimEliminate = 2,
}

-- lobbys 协议：商店麻将品质。
M.PurgatoryTileQuality = {
    PurgatoryQualityNone = 0,
    PurgatoryQualityGreen = 1,
    PurgatoryQualityBlue = 2,
    PurgatoryQualityOrange = 3,
}

-- lobbys 协议：机器人类型。
M.PurgatoryRobotType = {
    PurgatoryRobotNone = 0,
    PurgatoryRobotMjCpu = 1,
    PurgatoryRobotChipCpu = 2,
    PurgatoryRobotMirror = 3,
}

-- 万能牌编码与后端 lobbys 协议一致。
M.WildTile = {
    Wan = 0xd1,
    Tong = 0xd2,
    Tiao = 0xd3,
    Zi = 0xd4,
}

-- tables 机器人枚举对应已存在的两种 CPU 昵称；镜像使用后端昵称。
M.RobotNameKey = {
    [M.PurgatoryRobotType.PurgatoryRobotMjCpu] = "Kj_Game_Table_Cpu_Name_2",
    [M.PurgatoryRobotType.PurgatoryRobotChipCpu] = "Kj_Game_Table_Cpu_Name_1",
    [M.PurgatoryRobotType.PurgatoryRobotMirror] = "Kj_Game_Table_Cpu_Name_3",
}

-- 商店牌名多语言。序号对应现有 Kj_Game_Shop_Tile 文案表。
M.TileNameKey = {
    [0x21] = "Kj_Game_Shop_Tile_1", [0x29] = "Kj_Game_Shop_Tile_2",
    [0x105] = "Kj_Game_Shop_Tile_3", [0x115] = "Kj_Game_Shop_Tile_13",
    [0x31] = "Kj_Game_Shop_Tile_23", [0x41] = "Kj_Game_Shop_Tile_24",
    [0x51] = "Kj_Game_Shop_Tile_25", [0x61] = "Kj_Game_Shop_Tile_26",
    [0x71] = "Kj_Game_Shop_Tile_27", [0x81] = "Kj_Game_Shop_Tile_28", [0x91] = "Kj_Game_Shop_Tile_29",
    [M.WildTile.Wan] = "Kj_Game_Shop_Tile_30", [M.WildTile.Tong] = "Kj_Game_Shop_Tile_31",
    [M.WildTile.Tiao] = "Kj_Game_Shop_Tile_32", [M.WildTile.Zi] = "Kj_Game_Shop_Tile_33",
}
for number = 1, 9 do
    M.TileNameKey[number] = "Kj_Game_Shop_Tile_" .. (number + 3)
    M.TileNameKey[0x10 + number] = "Kj_Game_Shop_Tile_" .. (number + 13)
end

-- 主界面轮次说明与后端四类枚举对应，避免把真人轮显示成 CPU。
M.RoundDescriptionKey = {
    [M.PurgatoryRoundType.PurgatoryRoundReal] = "Kj_Game_Main_Round_Tips_1",
    [M.PurgatoryRoundType.PurgatoryRoundMjCpu] = "Kj_Game_Main_Round_Tips_2",
    [M.PurgatoryRoundType.PurgatoryRoundChipCpu] = "Kj_Game_Main_Round_Tips_3",
    [M.PurgatoryRoundType.PurgatoryRoundEliminate] = "Kj_Game_Main_Round_Tips_4",
}

-- 轮次图标前缀，后缀为 past、light、dark。
M.RoundIcon = {
    [M.PurgatoryRoundType.PurgatoryRoundReal] = "top_icon_fight_",
    [M.PurgatoryRoundType.PurgatoryRoundMjCpu] = "top_icon_mahjong_",
    [M.PurgatoryRoundType.PurgatoryRoundChipCpu] = "top_icon_money_",
    [M.PurgatoryRoundType.PurgatoryRoundEliminate] = "top_icon_eliminate_",
}

return M
