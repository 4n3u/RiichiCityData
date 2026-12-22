return {
    Gravity = -2934, -- 重力加速度
    JumpVelocity = 848, -- 跳跃初速度

    MoveSpeed = 300, -- 移动速度
    SprintSpeed = 900, -- 冲刺速度

    ReadyTime = 0, -- 游戏开始的准备时间（无敌状态）
    SprintTime = 3, -- 冲刺持续时间
    InvincibleTime = 2, -- 冲刺结束后无敌持续时间
    ItemAddScoreValue = 3, -- 道具增加分数

    ObstacleMin = 100, -- 障碍物最小凸出值
    ObstacleMax = 750, -- 障碍物最大凸出值

    ObstacleChangeMin = 200, -- 障碍物变为浮空最小凸出值
    ObstacleChangeMax = 500, -- 障碍物变为浮空最大凸出值

    NormalSpace = 360, -- 障碍物上下间隔（无道具）
    ItemSpace = 460, -- 障碍物上下间隔（有道具）

    ObstacleSpace = 500, -- 障碍物左右间隔

    ItemProb = 0.15, -- 道具生成概率
    ItemDiffCnt = 2, -- 重复道具最大数量

    RelaxSpace = 48, -- 缓冲段生成间隔数量
    RelaxCnt = 2, -- 缓冲段生成数量
    RelaxObstacleMin = 350, -- 缓冲段障碍物最小凸出值
    RelaxObstacleMax = 400, -- 缓冲段障碍物最大凸出值
    RelaxObstacleRange = 20, -- 缓冲段障碍物凸出值随机范围

    BgLoopSpeedFactor = 0.5, -- 背景移动速度系数
}