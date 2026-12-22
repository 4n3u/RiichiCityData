--[[
    游戏中用到的一些公用定义
]]

EGameType = {
    Normal = 1, --普通
    Match = 2,  -- 比赛游戏
    Replay = 3, --回看
    PlayGuide = 4, --引导
}

EGameNorthType = {
    BaBei=0,--可拔北
    BeiYiPai = 1 --北役牌
}

EPlayerType =
{
    East = 1,
    South = 2,
    West = 3,
    North = 4,
}

EPlayerState =
{
    Invalid = 0,
    Waiting = 1,
    Thinking = 2,
}

EMjSeatType =
{
    MST_OWNER = 1,--自己
    MST_LATTER = 2,--下家
    MST_OPPOSITE = 3,--对家
    MST_FORMER = 4,--上家

    MAX = 4,
}

EMjActionType =
{
    ActionNotOperate   = 0,
    ActionCheck        = 1,
    ActionZuoChi       = 2,  --吃左边的牌 56 吃 4
    ActionZhongChi     = 3,  --吃中间的牌 35 吃 4
    ActionYouChi       = 4,  --吃右边的牌 56 吃 7
    ActionPeng         = 5,
    ActionMingGang     = 6,
    ActionChiHu        = 7,
    ActionAnGang       = 8,
    ActionBuGang       = 9,
    ActionZiMo         = 10,
    ActionOutCard      = 11,
    ActionEndGame      = 12,
    ActionPullNorth    = 13, --拔北
    ActionBuHua        = 14, --台麻补花
    ActionQiangHuaHu   = 15, --抢花胡
    ActionAK2PGuess    = 16, --AK二人麻将猜牌
    ActionHandDrawCard = 17, --悠悠麻将手动摸牌
    ActionPullYou      = 18, --拔悠
    ActionPass         = 19, --過牌，放棄操作

    ActionDirective  = 99,  --出指令牌
    ActionNextInCard = 100, --gm 测试指令

    --客户端自己定义
    ActionLiZhi        = 200,
    ActionDrawCard     = 201,
    ActionXuanGaoTing  = 300, --宣告听
    ActionBaXianGuoHai = 400, --8仙过海
    ActionQiQiang      = 500, --7抢1
    ActionAKXuanGaoTing = 600, -- AK二人麻将宣告听
    ActionYouYouXuanGaoTing = 700, --悠悠麻將宣告聽

    --官方赛趣味语音
    ActionOfficalEnter     = 202,
    ActionOfficalPromotion = 203,
    ActionOfficalFinal     = 204,
    ActionKaiLiZhi         = 205,
}

EMjLayer = 
{
    MjTable = LayerMask.NameToLayer("MjTable"), --麻将桌子
    MjTile = LayerMask.NameToLayer("MjTile"), --麻将子
    LockMjTile = LayerMask.NameToLayer("LockMjTile"), --自己手牌看到的麻将子
}

--麻将子所处的位置
EMjTileNode = 
{
    Heap = 1, --牌堆
    Private = 2, --手牌
    Discard = 3, --弃牌
    Public = 4, --附露
    LockNode = 5, --当前视角的手牌
}

EMjOperOutCardType = {
    DoubleClick = 1, --双击
    SingleClick = 2, --单击
}

EMjPaiShanType = {
    Show = 1, --显示
    Hide = 2, --隐藏
}

-- 双击过牌
EMjPassCardType = {
    DoubleClick = 0,
    RightClick  = 0
}

--下局自动胡牌设置
EMjAutoHuNextGameType = {
    DefaultClose               = 1, --默认关闭
    OpenNextGameAll            = 2, --下局开启
    OpenNextGameExceptOneModel = 3, --下局开启，除一局战玩法之外
}

EMjConst = {
    MTCount              = 136,
    MTCount3             = 108,
    MTCount2             = 36,
    MTSeatCount          = 34,  --牌组数
    MTSeatCount3         = 36,  --3人牌墙数
    MTSeatCount2         = 36,  --2人牌墙数
    BaoPaiIdx            = 6,
    BaoPaiIdx_PullNorth  = 10,  --拔北玩法中宝牌指示牌
    WangPaiIdx           = 14,
    WangPaiIdx_PullNorth = 14,
    MTCountTaiWan        = 128,
    MTSeatCountTaiWan    = 36,
    MTCountYouYou        = 116,
    BaoPaiIdxYouYou      = 6,
    WangPaiYouYouIdx     = 22,
    MTSeatCountYouYou    = 29, 
    MTSeatCountYouYou3   = 38, 
    AK2PAStageMaxRound   = 18, -- AK二人麻将A阶段最大轮次

    --血流玩法
    MTBleedCount         = 140,
    --隐牌战


}

--局内屏蔽设置
EMjShienceType = {
    Default = 1,--默认展示
    DoShield = 2,--启动屏蔽
}

EMjColorType = 
{
    None   = 0,
    Gray   = 1,
    Red    = 2,
    Yellow = 3,
    Blue   = 4,
    Orange = 5,
    Green  = 6,
    Purple = 7,
    Azure  = 8,
}

EMjColor2Type =
{
    None    = 0,
    Gray    = 1,
    Red     = 2,
    Yellow1 = 3,
    Yellow2 = 4,
    White   = 5,
    Blue    = 6,
    Orange  = 7,
    Green   = 8,
}

EmjClipColorType = {
    None = 0

}

--17.70753
--ipad 19.5
--游戏中的一些参数配置
GameParam = {
    --MjCardW = 0.038, -- 牌宽
    MjCardW =  0.044, -- 牌宽
    MjCardH = 0.066 * 0.9,
    MjCardTH = 0.0264, --厚度

    MjDiscardScale = 1.25, --麻将放到弃牌堆得时候会放大

    MTCount = 136, --数量 （GameBase里面动态修改）
    MTSeatCount = 34, --牌组数
    MTInitHandCount = 13, --初始手牌
    MTInitHandCountTaiWan = 16, --台麻初始手牌
    MTInitHiddenWarCount = 12,  --隐牌战初始手牌数量
    MTInitHandCountSeventeenShow = 13, --十七步显示手牌
    MTInitHandCountSeventeen = 21, --十七步初始手牌
    MTSeventeenPlayCount = 17, --十七步可出的牌数

    BaoPaiIdx = 6, --宝牌倒数的索引
    WangPaiIdx = 14, --王牌的倒数索引



    --InitLeftHeapNum = 69,-- 初始时候牌堆的数量

    --发牌
    DealCount = 4,
    DealEachTime = 4,
    DealLastTime = 1,
    --DealInterval = 0.4,

    --摸牌
    DrawOffsetDis = 0.02, --摸牌后的偏移
    DiscardRowCount = 6, --弃牌堆每行几个
    DiscardRowMax = 11, --弃牌堆最后一排最多显示11个
    DiscardLastRowSpace = 0.01, --弃牌堆，超过三行后，从第一行开始，与之前的间距

    GangCardNum = 3,
    PengCardNum = 2,

    TouchMoveUpDis = -0.03,

    chair_id_to_camera_pos = 
    {
        Vector3.New(0, 2.085, -2.374),
        Vector3.New(2.374, 2.085, 0),
        Vector3.New(0, 2.085, 2.374),
        Vector3.New(-2.374, 2.085, 0),
    },

    chair_id_to_camear_rot = 
    {
        Vector3.New(42.5, 0, 0),
        Vector3.New(42.5, -90, 0),
        Vector3.New(42.5, -180, 0),
        Vector3.New(42.5, -270, 0),
    },
    --由于桌布需要永远超向自己，所以需要旋转桌子
    chair_id_to_mjtable_rot = {
        Vector3.New(0, 180, 0),
        Vector3.New(0, 90, 0),
        Vector3.New(0, 0, 0),
        Vector3.New(0, -90, 0),
    },
    
    chair_id_to_rot = {
        [1] = Vector3.New(90, 0, 0),
        [2] = Vector3.New(90, -90, 0),
        [3] = Vector3.New(90, -180, 0),
        [4] = Vector3.New(90, -270, 0),
    },

    chair_id_to_indicate_rot = {
        [1] = Vector3.New(0, -90, 0),
        [2] = Vector3.New(0, -180, 0),
        [3] = Vector3.New(0, -270, 0),
        [4] = Vector3.New(0, 0, 0),
    },

    chair_id_to_player_rot = {
        Vector3.New(0, 0, 0),
        Vector3.New(0, 90, 0),
        Vector3.New(0, 180, 0),
        Vector3.New(0, 270, 0),
    },

    --手牌节点
    private_node_rot =
    {
        private_rot = Vector3.New(90, 0, 0),
        share_rot = Vector3.New(180, 0, 0),
    },
    private_node_pos = {
        private_pos = Vector3.New(-0.362, 0.0465, -0.61),
        share_pos = Vector3.New(-0.362, 0.0285, -0.61),
    },

    PrivatePositionHorZ = 0.0146, --手牌节点横放后Z的值（世界坐标对应Y）
    PrivatePostionHorY = 0.016,

    ManGuanNum = 2000, --基数为2000点以上为满贯
    YiManNum = 13, --13番以上为役满
    LiZhiScore = 1000, --立直后需要减去1000分

    GangInCardDelay = 0.5, --杠后摸牌延迟出现时间
    YiManTipsDelay = 1, --溢满确定提示延迟出现时间

    ReplayDeltaTime = 1, --回看状态时 固定播放间隔

    MjTileResName = "MjTile", --使用的麻将子资源(某些平台下，PC平台下光照计算错误，直接用standard)

    ShowMjTileWG = false, --是否显示万国标记的纹理

    OperOutCardType = EMjOperOutCardType.DoubleClick, --出牌方式
    PaiShanShowType = EMjPaiShanType.Show,--牌山启用
    FirstBanker = 1, --首局东家位置，会决定座位的位置
    MjTileTexID = 0,--33001, --使用的麻将桌纹理id(0就是默认的) 废弃

    NormalPopDelayTime = 0.4,--普通弹框延迟关闭时间

    AutoHuNextGameType = EMjAutoHuNextGameType.DefaultClose, --下局自动胡牌设置
    ShienceType = EMjShienceType.Default, --局内屏蔽设置

    MoQieColorType = EMjColorType.Gray,
    MoQieColorTypeUse = EMjColorType.Gray,

    DirectiveCardName = "DirectiveCardGo", --指令牌模板go Name

    TWHandCount = 16, --台湾麻将基础数量
   
    YiManTaiNum = 4, --役满台数

    BaoPaiTipType = 1,
    TingPaiTipFlag = true,
    TongPaiTipFlag = true,
    WuYiTipFlag = false,
    TiPaiAudioTag = 1,
    TingPaiYiTip = true,
    TingPaiFanTip = true,
    XiangTingTip = 1,
    IsOpenTaiWanMatch = false,
}

--宝牌显示类型
EMBaoPaiDisplayType = {
    Dynamic = 1, --动态提示
    Static  = 2, --静态提示
    None    = 3, --没提示
}

--[[
    胡的类型
]]
EMjHuType = {
    Invalid        = 0,
    PingHu         = 1,
    QiDui          = 2,
    GuoShiWuShuang = 3,
}

EMjOperateType = {
    Li   = 1, --理
    Hu   = 2, --胡
    Ming = 3, --鸣
    Qie  = 4, --切
}

--定义番型
EMjFangType =  {

    fangTypeLiZhi               = 0,  -- 立直
    fangTypeMenQingZiMO         = 1,  -- 门清自摸
    fangTypeYiFa                = 2,  -- 一发
    fangTypeLingShangKaihua     = 3,  -- 岭上开花
    fangTypeHaiDiLaoYue         = 4,  -- 海底捞月
    fangTypeHeDiLaoYu           = 5,  -- 河底捞鱼
    fangTypeQiangGang           = 6,  -- 抢杠
    fangTypeYiPaiZhong          = 7,  -- 役牌 中
    fangTypeYiPaiFa             = 8,  -- 役牌 发
    fangTypeYiPaiBai            = 9,  -- 役牌 白
    fangTypeYiPaiQuan           = 10, --役牌 圈风牌
    fangTypeYiPaiMen            = 11, -- 役牌 场风牌
    fangTypeYiBeiKou            = 12, -- 一杯口
    fangTypePingHe              = 13, -- 平和
    fangTypeDuanYaoJiu          = 14, --断幺九
    fangTypeShuangLiZhi         = 15, -- 双立直
    fangTypeDuiDuiHe            = 16, -- 对对和
    fangTypeQiDuiZi             = 17, -- 七对子
    fangTypeSanAnKe             = 18, -- 三暗刻
    fangTypeSanGangZi           = 19, --三杠子
    fangTypeHuiYaoJiu           = 20, -- 混幺九，混老头
    fangTypeHuiQuanDaiYaoJiu    = 21, --混全带幺九
    fangTypeYiQiTongGuan        = 22, -- 一气通贯
    fangTypeSanSeTongShui       = 23, -- 三色同顺
    fangTypeXiaoSanYuan         = 24, -- 小三元
    fangTypeSanSeTongKe         = 25, -- 三色同刻
    fangTypeChunQuanDaiYaoJiu   = 26, -- 纯全带幺九
    fangTypeHuiYiSe             = 27, -- 混一色
    fangTypeErBeiKou            = 28, -- 二杯口
    fangTypeQingYiSe            = 29, --清一色
    fangTypeLiuJuManGuan        = 30, --流局满贯
    fangTypeTianHe              = 31, --天和
    fangTypeDiHe                = 32, -- 地和
    fangTypeRenHe               = 33, -- 人和
    fangTypeGuoShiWuShuang      = 34, -- 国士无双
    fangTypeGuoShiWuShuang13    = 35, -- 国士无双13面
    fangTypeJiuLianBaoDeng      = 36, -- 九莲宝灯
    fangTypeChunaJiuLianBaoDeng = 37, -- 纯正九莲宝灯
    fangTypeSiAnKe              = 38, --四暗刻
    fangTypeSiAnKeDan           = 39, --四暗刻单骑
    fangTypeSiGangZi            = 40, -- 四杠子
    fangTypeQingLaoTou          = 41, -- 清老头
    fangTypeZiYiSe              = 42, -- 字一色
    fangTypeDaSiXi              = 43, -- 大四喜
    fangTypeXiaoSiXi            = 44, -- 小四喜
    fangTypeDaSanYuan           = 45, -- 大三元
    fangTypeLvYiSe              = 46, -- 绿一色
    --fangTypeChunLvYiSe          = 47, -- 纯绿一色
    --fangTypeBaLianZhuang        = 48, -- 八连庄
    fangTypeQiBaoPai            = 49, -- 赤宝牌
    fangTypeBaoPai              = 50, -- 宝牌
    fangTypeLiBaoPai            = 51, -- 里宝牌
    fangTypeKaiLiZhi            = 52, --开立直
    fangTypeKaiShuangLiZhi      = 53, --开双立直
    fangTypeKaiYiMan            = 54, --开立直役满
    fangTypePullNorth           = 55, --拔北宝牌
    fangTypeYiPaiBei            = 56, --役牌北

    -- 古役
    fangTypeYanFan              = 57, -- 燕返
    fangTypeGangZhen            = 58, -- 杠振
    fangTypeTuiBuDao            = 59, -- 推不倒
    fangTypeTaiLuo              = 60, -- 十二抬落
    fangTypeChiSanSe            = 61, -- 赤三色
    fangTypeWuMenQi             = 62, -- 五门齐
    fangTypeSanSeTongGuan       = 63, -- 三色通贯
    fangTypeSanLianKe           = 64, -- 三连刻
    fangTypeYiSeSanShun         = 65, -- 一色三顺
    fangTypeSiLianKe            = 66, -- 四连刻
    fangTypeYiSeSiShun          = 67, -- 一色四顺
    fangTypeHongKongQue         = 68, -- 红孔雀
    fangTypeHongYiDian          = 69, -- 红一点
    fangTypeHeiYiSe             = 70, -- 黑一色
    fangTypeDaCheLun            = 71, -- 大车轮
    fangTypeDaShuLin            = 72, -- 大数邻
    fangTypeDaZhuLin            = 73, -- 大竹林
    fangTypeShiShangSanNian     = 74, -- 石上三年
    fangTypeShiSanBuDa          = 75, -- 十三不搭
    fangTypeBaLianZhuang        = 76, -- 八连庄
    fangTypeBaiWangShi          = 77, -- 百万石
    fangTypeJinMenQiao          = 78, -- 金门桥
    fangTypeXinGanXian          = 79, -- 东北新干线
    fangTypeChunLvYiSe          = 80, -- 无发绿一色
    fangTypeDaQiXin             = 81, -- 大七星

    --指令战: 新加特殊番型
    fangTypeYiPaiMenDong   = 1001, --役牌 门风牌-东
    fangTypeYiPaiMenNan    = 1002, --役牌 门风牌-南
    fangTypeYiPaiMenXi     = 1003, --役牌 门风牌-西
    fangTypeYiPaiMenBei    = 1004, --役牌 门风牌-北
    fangTypeWeiLiuXiaoYing = 1005, --尾流效应 上局顺位:1+0番 2+1番，3+2番，4+4番
    fangTypeYouLiWusuan    = 1006, --有利误算 固定+2番
    fangTypeCuoWuJisuan    = 1007, --错误计算 役种:[错误计算] 显示番数为-2番，符数不变，至多将玩家减到1番
    
    --台麻：番型
    fangTypeZhuangJia     = 2001, -- 庄家
    fangTypeLianLa1       = 2002, --连1拉1
    fangTypeLianLa2       = 2003, -- 连2拉2
    fangTypeLianLa3       = 2004, -- 连3拉3
    fangTypeLianLa4       = 2005, -- 连4拉4
    fangTypeLianLa5       = 2006, -- 连5拉5
    fangTypeLianLa6       = 2007, -- 连6拉6
    fangTypeLianLa7       = 2008, -- 连7拉7
    fangTypeLianLa8       = 2009, -- 连8拉8
    fangTypeLianLa9       = 2010, -- 连9拉9
    fangTypeLianLa10      = 2011, -- 连10拉10
    fangTypeMenQing       = 2012, -- 门清
    fangTypeZiMo          = 2013, -- 自摸
    fangTypeHuaPai        = 2014, -- 花牌
    fangTypeHuaGang       = 2015, -- 花杠
    fangTypeXuanGaoTing   = 2016, -- 宣告听牌
    fangTypeBianZhang     = 2017, -- 边张
    fangTypeZhongDong     = 2018, -- 中洞
    fangTypeDanDiao       = 2019, -- 单吊
    fangTypeQuanQiu       = 2020, -- 全求
    fangTypeDiTing        = 2021, -- 地听
    fangTypeWuAnKe        = 2022, -- 五暗刻
    fangTypeBaXianGuoHai  = 2023, -- 八仙过海
    fangTypeQiQiangYi     = 2024, -- 七抢一
    fangTypeTianTing      = 2025, -- 天听

    --悠悠麻將新增番型
    fangTypeUnoXuanGaoTing = 3001, --宣告聽牌
    fangTypeJiHu           = 3002, --雞糊
    fangTypePullYou        = 3003, --拔悠寶牌
    --隐牌战
    YinDai                 = 4001, --盈待              
}

--游戏结束
EMjGameEndType = {
    ChiHu                  = 0,    -- 吃胡结束
    ZiMo                   = 1,    --自摸结束
    SiFengLianDa           = 2,    --四风连打
    SiGangSanLe            = 3,    --四杠散了
    SiJiaLiZhi             = 4,    --四家立直
    SanJiaHuLe             = 5,    --三家和了
    JiuZhongJiuPai         = 6,    -- 九种九牌
    HuanPai                = 7,    --慌牌
    VoteTermination        = 8,    --投票终止
    Cheat                  = 9,    --炸胡
    HuangCheat             = 10,   --荒牌错听
    ForcedEnd              = 11,   --强制结束(如超时)
    
    QiQiangYiEnd           = 12,   --七抢一结束
    QiQiangYiAndChiHuEnd   = 13,   --七抢一吃糊结束
    QiQiangYiAndZiMoEnd    = 14,   --七抢一自摸结束

    BaXianGuoHaiEnd        = 15,   --八仙过海结束
    BaXianGuoHaiAndZiMoEnd = 16,   --八仙过海自摸结束

    AK2PGuessSuccess       = 17,   -- AK二人麻将猜牌成功
    AK2PNoTing             = 18,   -- AK二人麻将未听流局
    BleedSomeBobyAndLiuJu  = 19,   -- 血流玩法，有人胡过牌，但终局流局
    BleedAllKonck          = 20,   -- 血流玩法 3家被击飞结束
    PurgatoryHuEnd         = 21,   -- 逃杀：牌山摸完，本局有人和过牌
    PurgatoryAllKnock      = 22,   -- 逃杀：三人中两人被击飞
    SanMaStart             = 1000,
    SanFengLianDa          = 1002, --三分连打，客户端转换 方便处理
    SanJiaLiZhi            = 1004, --三家立直
}

--咋和类型
EMjGameCheatType = {
    CuoHe          = 1, --错和
    CuoHeZhengTing = 2, --错和（振听）
    NoTing         = 3, --没有听牌
}

--振听类型
EMjZhenTingType = {
    None    = 0,
    ShePai  = 1,
    LiZhi   = 2,
    TongXun = 3,
}

EMjSettingType = {
    ShowHands         = 1, --显示手牌（显示其他玩家手牌）
    ShowChongCards    = 2, --铳牌提示
    ShowHeapCards     = 3, --显示牌墙
    ShowAnim          = 4, --播放动画
    HideName          = 5, --隐藏昵称
    ShowReplayView    = 6, --查看记录(显示回放界面)
    ShowTingCardState = 7, --显示听牌状态
}

EMjReplayEventType = {
    GameStart          = 1,
    SendCurrentAction  = 2,
    SendOtherAction    = 3,
    ActionBrc          = 4,
    GameEnd            = 5,
    RoomEnd            = 6,
    GangBaoBrc         = 7,
    LiZhiBrc           = 8,
    UserZhenTing       = 9,
    Pause              = 10, --房间暂停或者再开
    Ting               = 11,
    TaiwanBuHua        = 12, 
    TaiwanXuanGaoTing  = 13,--广播宣告听牌
    TaiwanGuoShui      = 14, --过水
    SeventeenChooseEnd = 18,
    BleedSwapEnd       = 19,
    BleedUserHu        = 20,
    BleedRevokeLizhi   = 21,

}

EMjBaoCardType = {
    BaoPaiIndicate  = 1,
    BaoPai          = 2,
    GangBaoIndicate = 3,
    LiBao           = 4
}

EMjLiZhiOperate = {
    Normal   = 0, --普通立直
    KaiLiZhi = 1, --开立直
}

-- Li_Zhi_Operate 后端说后面要去掉
EMjLiZhiType = {
    Normal         = 1, --正常立直
    DoubleLiZhi    = 2, --双立直
    KaiLiZhi       = 3, --开立直
    DoubleKaiLiZhi = 4, --开立直
}

EMFanFuType = {
    WuFanFu     = 0, --无番缚
    OneFangFu   = 1, --一番缚
    TwoFangFu   = 2, --二番缚
    SiFangfu    = 3, --四番缚
    ManGuanFu   = 4, --满贯缚
    MenQingFu   = 5, --门清缚
    ThreeFangFu = 6, --三番缚
}

EMjFangSort = {
    [EMjFangType.fangTypeUnoXuanGaoTing]  = -1,
    [EMjFangType.fangTypeLiZhi]           = 0,
    [EMjFangType.fangTypeKaiLiZhi]        = 1,
    [EMjFangType.fangTypeShuangLiZhi]     = 2,
    [EMjFangType.fangTypeKaiShuangLiZhi]  = 3,
    [EMjFangType.fangTypeKaiYiMan]        = 4,
    [EMjFangType.fangTypeYiFa]            = 5,
    [EMjFangType.fangTypeQiangGang]       = 6,
    [EMjFangType.fangTypeLingShangKaihua] = 7,
    [EMjFangType.fangTypeHaiDiLaoYue]     = 8,
    [EMjFangType.fangTypeHeDiLaoYu]       = 9,
    [EMjFangType.fangTypeMenQingZiMO]     = 10,
    [EMjFangType.fangTypeYiPaiQuan]       = 11,
    [EMjFangType.fangTypeYiPaiMen]        = 12,

    [EMjFangType.fangTypeYiPaiBei]            = 13,
    [EMjFangType.fangTypeYiPaiBai]            = 14,
    [EMjFangType.fangTypeYiPaiFa]             = 15,
    [EMjFangType.fangTypeYiPaiZhong]          = 16,
    [EMjFangType.fangTypeDuanYaoJiu]          = 17,
    [EMjFangType.fangTypePingHe]              = 18,
    [EMjFangType.fangTypeQingYiSe]            = 19,
    [EMjFangType.fangTypeHuiYiSe]             = 20,
    [EMjFangType.fangTypeSanAnKe]             = 21,
    [EMjFangType.fangTypeDuiDuiHe]            = 22,
    [EMjFangType.fangTypeQiDuiZi]             = 23,
    [EMjFangType.fangTypeHuiYaoJiu]           = 24,
    [EMjFangType.fangTypeQingLaoTou]          = 25,
    [EMjFangType.fangTypeHuiQuanDaiYaoJiu]    = 26,
    [EMjFangType.fangTypeChunQuanDaiYaoJiu]   = 27,
    [EMjFangType.fangTypeSanSeTongShui]       = 28,
    [EMjFangType.fangTypeYiBeiKou]            = 29,
    [EMjFangType.fangTypeSanGangZi]           = 30,
    [EMjFangType.fangTypeYiQiTongGuan]        = 31,
    [EMjFangType.fangTypeXiaoSanYuan]         = 32,
    [EMjFangType.fangTypeSanSeTongKe]         = 33,
    [EMjFangType.fangTypeErBeiKou]            = 34,
    [EMjFangType.fangTypeLiuJuManGuan]        = 35,
    [EMjFangType.fangTypeTianHe]              = 36,
    [EMjFangType.fangTypeDiHe]                = 37,
    [EMjFangType.fangTypeRenHe]               = 38,
    [EMjFangType.fangTypeGuoShiWuShuang]      = 39,
    [EMjFangType.fangTypeGuoShiWuShuang13]    = 40,
    [EMjFangType.fangTypeJiuLianBaoDeng]      = 41,
    [EMjFangType.fangTypeChunaJiuLianBaoDeng] = 42,
    [EMjFangType.fangTypeSiAnKe]              = 43,
    [EMjFangType.fangTypeSiAnKeDan]           = 44,
    [EMjFangType.fangTypeSiGangZi]            = 45,
    [EMjFangType.fangTypeZiYiSe]              = 46,
    [EMjFangType.fangTypeDaSiXi]              = 47,
    [EMjFangType.fangTypeXiaoSiXi]            = 48,
    [EMjFangType.fangTypeDaSanYuan]           = 49,
    [EMjFangType.fangTypeLvYiSe]              = 50,
    --[EMjFangType.fangTypeChunLvYiSe]        = 51,
    --[EMjFangType.fangTypeBaLianZhuang]      = 52,
    [EMjFangType.fangTypeBaoPai]              = 53,
    [EMjFangType.fangTypeQiBaoPai]            = 54,
    [EMjFangType.fangTypePullNorth]           = 55,
    [EMjFangType.fangTypeLiBaoPai]            = 56,


    -- 古役
    [EMjFangType.fangTypeYanFan]   = 101,
    [EMjFangType.fangTypeGangZhen] = 102,
    [EMjFangType.fangTypeTuiBuDao] = 103,
    [EMjFangType.fangTypeTaiLuo]   = 104,

    [EMjFangType.fangTypeChiSanSe]      = 105,
    [EMjFangType.fangTypeWuMenQi]       = 106,
    [EMjFangType.fangTypeSanLianKe]     = 107,
    [EMjFangType.fangTypeSanSeTongGuan] = 108,

    [EMjFangType.fangTypeYiSeSanShun] = 109,

    [EMjFangType.fangTypeBaLianZhuang]    = 110,
    [EMjFangType.fangTypeShiShangSanNian] = 111,
    [EMjFangType.fangTypeSiLianKe]        = 112,
    [EMjFangType.fangTypeYiSeSiShun]      = 113,
    [EMjFangType.fangTypeHongYiDian]      = 114,
    [EMjFangType.fangTypeHongKongQue]     = 115,
    [EMjFangType.fangTypeHeiYiSe]         = 116,
    [EMjFangType.fangTypeDaCheLun]        = 117,
    [EMjFangType.fangTypeDaZhuLin]        = 118,
    [EMjFangType.fangTypeJinMenQiao]      = 119,
    [EMjFangType.fangTypeXinGanXian]      = 120,
    [EMjFangType.fangTypeBaiWangShi]      = 121,
    [EMjFangType.fangTypeDaShuLin]        = 122,
    [EMjFangType.fangTypeShiSanBuDa]      = 123,

    [EMjFangType.fangTypeDaQiXin]    = 124,
    [EMjFangType.fangTypeChunLvYiSe] = 125,
    
    ---一些特殊的役（指令）
    [EMjFangType.fangTypeYiPaiMenDong]   = 201,
    [EMjFangType.fangTypeYiPaiMenNan]    = 202,
    [EMjFangType.fangTypeYiPaiMenXi]     = 203,
    [EMjFangType.fangTypeYiPaiMenBei]    = 204,
    [EMjFangType.fangTypeWeiLiuXiaoYing] = 205,
    [EMjFangType.fangTypeYouLiWusuan]    = 206,
    [EMjFangType.fangTypeCuoWuJisuan]    = 207,

    --台麻
    [EMjFangType.fangTypeZhuangJia]     = 208, -- 庄家
    [EMjFangType.fangTypeLianLa1]       = 209, --连1拉1
    [EMjFangType.fangTypeLianLa2]       = 210, -- 连2拉2
    [EMjFangType.fangTypeLianLa3]       = 211, -- 连3拉3
    [EMjFangType.fangTypeLianLa4]       = 212, -- 连4拉4
    [EMjFangType.fangTypeLianLa5 ]      = 213, -- 连5拉5
    [EMjFangType.fangTypeLianLa6]       = 214, -- 连6拉6
    [EMjFangType.fangTypeLianLa7]       = 215, -- 连7拉7
    [EMjFangType.fangTypeLianLa8]       = 216, -- 连8拉8
    [EMjFangType.fangTypeLianLa9]       = 217, -- 连9拉9
    [EMjFangType.fangTypeLianLa10]      = 218, -- 连10拉10
    [EMjFangType.fangTypeMenQing]       = 219, -- 门清
    [EMjFangType.fangTypeZiMo]          = 220, -- 自摸
    [EMjFangType.fangTypeHuaPai]        = 221, -- 花牌
    [EMjFangType.fangTypeHuaGang]       = 222, -- 花杠
    [EMjFangType.fangTypeXuanGaoTing]   = 223, -- 宣告听牌
    [EMjFangType.fangTypeBianZhang]     = 224, -- 边张
    [EMjFangType.fangTypeZhongDong]     = 225, -- 中洞
    [EMjFangType.fangTypeDanDiao]       = 226, -- 单吊
    [EMjFangType.fangTypeQuanQiu]       = 227, -- 全求
    [EMjFangType.fangTypeDiTing]        = 228, -- 地听
    [EMjFangType.fangTypeWuAnKe ]       = 229, -- 五暗刻
    [EMjFangType.fangTypeBaXianGuoHai]  = 230, -- 八仙过海
    [EMjFangType.fangTypeQiQiangYi]     = 231, -- 七抢一
    [EMjFangType.fangTypeTianTing]      = 232, -- 天听
}

--AI牌谱一致状态
AILogConsistentState = {
    None      = 0,
    Same      = 1,
    Diff      = 2,
    MeButNone = 3,
    Special   = 4, --不纳入一致率统计
}

return EGameType