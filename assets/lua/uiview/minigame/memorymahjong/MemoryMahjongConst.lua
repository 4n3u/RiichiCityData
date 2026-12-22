local M = {}

-- 记忆麻将固定使用默认 3D 牌背，不读取玩家当前装备的牌背。
M.DefaultCardBackId = 14001
-- 服务端下发挂机惩罚状态时，惩罚行动阶段固定以 5 秒作为基础倒计时。
M.PunishRoundDuration = 5
M.CardState = {
    Back = 1,
    FaceUp = 2,
    Selected = 3,
    Collected = 4,
    Hint = 5,
}

M.Stage = {
    Idle = 0,
    MeldSelect = 1,
    PairSelect = 2,
    RoundResult = 3,
    GameOver = 4,
}

M.Board = {
    RootPath = "Mj_Table/GameMahjongRoot",
    StartPos = Vector3.New(-0.161, 0, 0.154),
    XGap = 0.065,
    ZGap = -0.077,
    Row = 6,
    Col = 6,
}

M.SelfCollect = {
    RootPath = "LockCamera/lookPrivateNode",
    StartPos = Vector3.New(0.5279996, 0, 0),
    XGap = 0.0439986,
}

M.OppCollect = {
    RootPath = "Mj_Table/opposet/privateNode",
    StartPos = Vector3.New(0, 0, 0),
    XGap = 0.044,
}

M.Anim = {
    FlipTime = 0.24,
    -- 面子/雀头成功时，牌从收牌区"入口"滑入实际槽位的时长；策划要求比初版（0.35）快一倍。
    MoveTime = 0.175,
    HintKeepTime = 2,
    SelectFloatY = 0.045,
    SelectFloatTime = 0.16,
    -- 面子/雀头成功时，牌先瞬间摆到收牌区末尾再往外偏移这么多（沿收牌区排列方向，即 X 轴）的
    -- "入口"位置，再滑入实际收牌槽位；自己/对方两侧收牌区排列方向一致，可以共用同一个偏移量。
    CollectEntranceOffsetX = 0.15,
}


function M.GetBoardPos(cell)
    local row = math.floor(cell / M.Board.Col)
    local col = cell % M.Board.Col
    return Vector3.New(
        M.Board.StartPos.x + col * M.Board.XGap,
        M.Board.StartPos.y,
        M.Board.StartPos.z + row * M.Board.ZGap
    )
end

function M.GetSelfCollectPos(index)
    return Vector3.New(M.SelfCollect.StartPos.x + (index - 1) * M.SelfCollect.XGap, 0, 0)
end

function M.GetOppCollectPos(index)
    return Vector3.New(M.OppCollect.StartPos.x + (index - 1) * M.OppCollect.XGap, 0, 0)
end

return M
