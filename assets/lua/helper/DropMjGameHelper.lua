---@class DropMjGameHelper
DropMjGameHelper = {}
local M = DropMjGameHelper

--宝牌为0x105,0x115,0x125
M.All_Cards = {
    0x01, 0x02, 0x03, 0x04, 0x105, 0x06, 0x07, 0x08, 0x09,       --筒
    0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09,
    0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09,
    0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09,

    0x11, 0x12, 0x13, 0x14, 0x115, 0x16, 0x17, 0x18, 0x19,       --条
    0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19,
    0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19,
    0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19,

    0x21, 0x22, 0x23, 0x24, 0x125, 0x26, 0x27, 0x28, 0x29,       --万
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

M.Drop_Mj_Wind = {
    [EPlayerType.East] = 0x31,
    [EPlayerType.South] = 0x41,
    [EPlayerType.West] = 0x51,
    [EPlayerType.North] = 0x61,
}

M.All_Round_Wind = {
    EPlayerType.East,
    EPlayerType.South,
    EPlayerType.West,
}

M.Round_Wind_Lan = {
    [EPlayerType.East] = "activity_2_5anniv_tip_023",
    [EPlayerType.South] = "activity_2_5anniv_tip_024",
    [EPlayerType.West] = "activity_2_5anniv_tip_025",
}

M.Seat_Wind_Lan = {
    [EPlayerType.East] = "GAME_COMMON_POSITION_1",
    [EPlayerType.South] = "GAME_COMMON_POSITION_2",
    [EPlayerType.West] = "GAME_COMMON_POSITION_3",
    [EPlayerType.North] = "GAME_COMMON_POSITION_4",
}

M.Prop_Logic_Config = {
    [1001] = {
        -- 随机将牌池2中2张麻将牌揭示为宝牌指示牌
        logic = "Prop_AddBaoPai",
        args = {
            cnt = 2,
        },
    },
    [1002] = {
        -- 选择游戏区内一个或一组麻将牌进行固定它们将不会在小局结束时消失
        logic = "Prop_ToSubstituteSelectedCards",
        args = {
            cnt = 2,
        },
    },
    [1003] = {
        -- 选择4个麻将牌将他们进行消除
        logic = "Prop_RemoveSelectedCards",
        args = {
            cnt = 4,
        },
    },
    [1004] = {
        -- 在预备池中删除1个你已经达成的组合
        logic = "Prop_RemoveSelectedMelds",
        args = {
            cnt = 1,
        },
    },
    [1005] = {
        -- 在本小局游戏中你可以看到未来两张麻将牌
        logic = "Prop_DoubleNextCard",
    },
    [1006] = {
        -- 在本小局游戏中你可以看到未来两张麻将牌
        logic = "Prop_RemoveSelectedSuits",
        args = {
            cnt = 6,
        },
    },
    [1007] = {
        -- 将本次下落牌的花色修改为索
        logic = "Prop_SwitchSuit",
        args = {
            suit = 0x10,
        },
    },
    [1008] = {
        -- 将本次下落牌的花色修改为万
        logic = "Prop_SwitchSuit",
        args = {
            suit = 0x20,
        },
    },
    [1009] = {
        -- 将本次下落牌的花色修改为筒
        logic = "Prop_SwitchSuit",
        args = {
            suit = 0x00,
        },
    },
}

M.Buff_Type = {
    GetPropCnt = 1,
    MjItemCheckRemoveCnt = 2,
    MjItemRemoveCnt = 3,
}

M.Buff_Type_List = {
    DropMjGameHelper.Buff_Type.GetPropCnt,
    DropMjGameHelper.Buff_Type.MjItemCheckRemoveCnt,
    DropMjGameHelper.Buff_Type.MjItemRemoveCnt,
}

M.Buff_Config = {
    [DropMjGameHelper.Buff_Type.GetPropCnt] = {
        value = 2,
        debuffValue = -1,
        debuffMaxLayer = 2,
        title = "Mahjong_Meldscape_title_009",
        desc = "Mahjong_Meldscape_title_010",
        buffItemName = "Mahjong_Meldscape_title_003",
        buffItemDesc = "Mahjong_Meldscape_title_006",
        overturnDescValue = false,
    },
    [DropMjGameHelper.Buff_Type.MjItemCheckRemoveCnt] = {
        value = 25,
        debuffValue = 10,
        debuffMaxLayer = 2,
        title = "Mahjong_Meldscape_title_011",
        desc = "Mahjong_Meldscape_title_012",
        buffItemName = "Mahjong_Meldscape_title_004",
        buffItemDesc = "Mahjong_Meldscape_title_007",
        overturnDescValue = true,
    },
    [DropMjGameHelper.Buff_Type.MjItemRemoveCnt] = {
        value = 10,
        debuffValue = -5,
        debuffMaxLayer = 2,
        title = "Mahjong_Meldscape_title_013",
        desc = "Mahjong_Meldscape_title_014",
        buffItemName = "Mahjong_Meldscape_title_005",
        buffItemDesc = "Mahjong_Meldscape_title_008",
        overturnDescValue = false,
    },
}

function M.GetFlag(flag)
    return flag & 0x0FF
end

function M.IsSuit(flag, suit)
    return DropMjGameHelper.GetSuit(flag) == suit
end

function M.GetSuit(flag)
    return flag & 0x0F0
end

function M.IsZi(flag)
    return DropMjGameHelper.GetSuit(flag) >= 0x30
end

function M.IsTerminalsOrHonor(flag)
    local num = flag & 0x00F
    return num == 1 or num == 9
end

function M.SetMjImgSprite(mjImg, flag, uiResLoaderCmptCache)
    if GameHelper.IsBaiBan(flag) then
        mjImg.gameObject:SetActive(false)
    else
        mjImg.gameObject:SetActive(true)
        mjImg.sprite = UIHelper.LoadUiEquipCardFlag(flag, uiResLoaderCmptCache)
    end
end

function M.GetDropMjGameRoomData(gameInfo,winInfo)
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type BagpackModel
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    local players = {}

    local index = gameInfo and GameHelper.GetQuanFengIdx(gameInfo.menFeng) or 1

    for i = 1, 4 do
        if i ~= index then
            players[i] = {
                position_at = i-1,
                user = {
                    user_id = 0,
                }
            }
        end
    end

    local voiceModel = 0
    if winInfo and winInfo.roleId == EnumDefine.SpecialRole.MiXiao then
        voiceModel = winInfo.voiceModel
    end
    players[index] = {
        position_at = index - 1,
        user = {
            nickname = playerModel:GetNickName(),
            role_id = playerModel:GetHallRoleID(),
            card_back_id = bagpackModel:GetEquipID(EnumDefine.ItemType.CardBack),
            title_id = bagpackModel:GetEquipID(EnumDefine.ItemType.CardFace),
            skin_id = playerModel:GetHallSkinID(),
            model = playerModel:GetHallModel(),
            identity = 0,
            user_id = playerModel:GetUserID(),
            voice_model = voiceModel
        },
        identity = 0,
    }

    local roomData = {
        options = {},
        players = players,
    }
    return roomData
end

function M.GetDropMjGameStartData(gameInfo)
    local startData = {
        dealer_pos = 0,
        hand_cards = {},
        quan_feng = gameInfo.changFeng,
        li_zhi_bang_num = 0,
        ben_chang_num = 0,
        bao_pai_card = gameInfo.baoPaiList[1],
        chang_ci = 1,
    }

    return startData
end

function M.GetDropMjGameEndData(winInfo, gameInfo, huCard)
    local gangBaoPai = {
        cards = {}
    }
    for i = 2, #gameInfo.baoPaiList do
        table.insert(gangBaoPai.cards, gameInfo.baoPaiList[i])
    end

    local lastMeldIndex = #gameInfo.cardList
    local isZiMo = true
    local isLiZhi = true

    local userCards = {}
    local tempGroupCards = {}
    local angangMeldDict = {}

    local pairMeld = gameInfo.cardList[lastMeldIndex]

    for i, flagData in ipairs(pairMeld) do
        if not flagData.isBackup then
            table.insert(userCards, flagData.card)
        else
            isZiMo = false
        end
    end

    for i = 1, lastMeldIndex - 1 do
        local meld = gameInfo.cardList[i]
        local isSubstitute = false
        for j, flagData in ipairs(meld) do
            if flagData.isBackup then
                isSubstitute = true
                break
            end
        end

        for j, flagData in ipairs(meld) do
            if isSubstitute then
                isLiZhi = false
                table.insert(tempGroupCards, flagData.card)
            elseif #meld == 4 then -- 暗杠只放一张进去排序
                table.insert(tempGroupCards, flagData.card)
                angangMeldDict[flagData.card] = meld
                break
            else
                table.insert(userCards, flagData.card)
            end
        end
    end

    local sortMap = GameHelper.GetSortTable(1)

    table.sort(userCards, function(a, b)
        return sortMap[a] < sortMap[b]
    end)

    table.sort(tempGroupCards, function(a, b)
        return sortMap[a] < sortMap[b]
    end)

    local groupCards = {}
    for i, flag in ipairs(tempGroupCards) do
        local angangMeld = angangMeldDict[flag]
        if angangMeld then
            for j, flagData in ipairs(angangMeld) do
                table.insert(groupCards, {
                    flag = flagData.card,
                    is_cover = j == 1 or j == 4,
                })
            end
        else
            table.insert(groupCards, {
                flag = flag,
                is_cover = false,
            })
        end
    end

    local fangInfo = {}
    for i, v in ipairs(winInfo.fangInfo) do
        table.insert(fangInfo, {
            fang_type = v.fangType,
            fang_num = v.fangNum,
        })
    end

    local gameEndData = {
        end_type = isZiMo and EMjGameEndType.ZiMo or EMjGameEndType.ChiHu,
        win_info = {
            {
                user_cards = userCards,
                user_id = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID(),
                all_point = winInfo.allPoint,
                bash_points = winInfo.bashPoints,
                hu_card = huCard,
                group_cards = groupCards,
                all_fang_num = winInfo.allFangNum,
                li_bao_card = gameInfo.liBaoPaiList,
                all_fu = winInfo.allFu,
                fang_info = fangInfo,
            },
        },
        gang_bao_cards = gangBaoPai,
        li_zhi_num = isLiZhi and 1 or 0,
    }

    return gameEndData
end

function M.PlayGameBgMusic()
    local bg_name = EnumDefine.SoundName.DropMjGame_Game_BGM
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

function M.PlayActivityBgMusic()
    local bg_name = EnumDefine.SoundName.DropMjGame_BGM
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

function M.EncodeFlagData(flagData)
    return flagData.flag * (flagData.isSubstitute and -1 or 1)
end

function M.DecodeFlagData(data)
    return {
        flag = math.abs(data),
        isSubstitute = data < 0,
    }
end

function M.EncodeMeldData(meldData)
    local data = {meldData.id}
    for i, flagData in ipairs(meldData.flagDatas) do
        table.insert(data, DropMjGameHelper.EncodeFlagData(flagData))
    end
    return data
end

function M.DecodeMeldData(data)
    local flagDatas = {}
    local hasSubstitute = false

    for i = 2, #data do
        local v = data[i]
        local flagData = DropMjGameHelper.DecodeFlagData(v)
        table.insert(flagDatas, flagData)
        if flagData.isSubstitute then
            hasSubstitute = true
        end
    end

    return {
        id = data[1],
        flagDatas = flagDatas,
        hasSubstitute = hasSubstitute,
    }
end

function M.DecodeDropMjItemData(data)
    local flagDatas = {}

    for i, v in ipairs(data[2]) do
        table.insert(flagDatas, DropMjGameHelper.DecodeFlagData(v))
    end

    local pos = nil
    local rotate = nil
    if #data > 3 then
        pos = Vector3(data[4], data[5], 0)
        rotate = data[6]
    end

    return {
        id = data[1],
        flagDatas = flagDatas,
        isLock = data[3] == 1,
        pos = pos,
        rotate = rotate,
    }
end

function M.DecodeGameData(data)
    local mjDatas = {}
    for i, v in ipairs(data[2]) do
        table.insert(mjDatas, DropMjGameHelper.DecodeDropMjItemData(v))
    end

    local readyMjData = not FunctionUtil.IsLuaNil(data[3]) and DropMjGameHelper.DecodeDropMjItemData(data[3]) or nil

    local propIds = data[6]

    local isCuoHu = data[7] == 1 --废弃

    local debuff = {}
    for _, buffType in pairs(DropMjGameHelper.Buff_Type) do
        local layer = data[8][buffType]
        if layer > 0 then
            debuff[buffType] = layer
        end
    end

    return {
        id = data[1],
        mjDatas = mjDatas,
        readyMjData = readyMjData,
        randomCards = data[4],
        nextCards = data[5],
        propIds = propIds,
        isCuoHu = isCuoHu,
        debuff = debuff,
    }
end

return M