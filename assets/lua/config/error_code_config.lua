ErrorCode = {
    OK = 0,
    ErrParam = 1,
    ErrInternal = 2,
    ErrSession = 3,
    ErrGetNotExist = 4,
    ErrGetExist = 5,
    ErrVersionLow = 6,
    ErrWsBreak = 7,
    ErrWillStop = 8, --即将停服
    ErrStopService = 9, --停服

    ErrAuth = 10, --user not auth
    ErrRepairing = 11, --维护中

    --100- 199 users特定异常状态
    ErrUserFrozen = 100, --用户处于封禁状态
    ErrUserNotMatch = 101, --user not found or password not match
    ErrUserExist = 102, --user exist ( register)
    ErrUserNotExist = 103, --get user
    ErrTokenExist = 105, --待绑定的token已经存在，绑定无效
    ErrTokenExpired = 106, --token 过期
    ErrorInvalidPasswd = 107, --无效密码
    ErrorAccountBan = 108,
    ErrVerifyCodeNotMatch = 110, --验证码校验失败
    ErrorEmailRegistered = 111, --邮箱已注册
    ErrorEmailNotRegister = 112, --邮箱未注册
    ErrNameOrPassword = 113, --用户名或密码错误
    ErrNotRenameCard = 114, --没有改名卡
    ErrEmailCodeLimit = 115, --邮件验证码频率限制
    ErrUserNameMask = 116, --用户昵称包含敏感词
    ErrorEmailIsBingding = 117, --用户已绑定邮箱
    ErrorLoginInQueue = 130, --需排队登录
    ErrorDeviceDisable = 131, --设备被封禁
    ErrorDeviceMoreAccount = 132, --设备注册账号过多
    ErrUserLimitKoreaLogin = 133,--限制韩国地区玩家登录
    ErrUserLimitIpLogin = 134,--限制Ip玩家登录
    ErrCoinNotEnough = 150, --wallet account not enough(金币不足)
    ErrLevelTooLow = 151, --等级太低
    ErrLevelOvertop = 152, --等级太高
    ErrRateValueTooLow = 153, --R值太低
    ErrVersionError = 154, --版本号不符合
    ErrOnlineRoomStartLimit = 155, --观战开始时间限制
    ErrOnlineRoomEndLimit = 156, --观战结束时间限制

    --200-299 labbys状态码
    ErrMatchOverTop = 202,
    ErrSelfNameReuse = 203, --自建赛的名字重复使用
    ErrCreateSelfReachUpper = 204, --自建赛的创建达到上限
    ErrOfficialSignOrPlaying = 205, --用户报名官方赛或者在打
    ErrSelfTimeOver = 206, --自建赛结束
    ErrSelfPasswordError = 207, --自建赛密码错误
    ErrSignFeeNotEnough = 208, --报名费不足
    ErrSpriteOnHook = 209, --恶意挂机
    ErrBadWord = 210, --大会战名字含有屏蔽字
    ErrFriendRoomNotExist = 220,--友人房不存在
    ErrFriendRoomPlayerExceed = 221,--友人房玩家已满
    ErrNotFriendMatchOwner = 222,--用户不是友人房房主
    ErrFriendRoomStarted = 223,--友人房游戏已开始
    ErrTickPlayerNotAllow = 224,--被踢玩家不允许进入
    ErrUserNotInFriendRoom = 225,--用户不在友人房内
    ErrUserFriendRoomExist = 226,--用户已拥有友人房
    ErrUserInOtherRoom = 227,--用户在其他友人房内
    ErrSelfNotManagement = 228,--不是自建赛管理员或者创建者
    ErrSelfBlacklistNotAdmin = 229,--黑名单玩家不能加入管理员
    ErrSelfAdminNotBlacklist = 230,-- 管理员或者黑名单玩家不能加入黑名单
    ErrSelfUserInBlacklist = 301,--用户在黑名单中
    ErrSelfUserNotInInvite = 302,--用户没有在邀请名单中
    ErrSelfExistNotReady = 303,--存在未准备玩家
    ErrTransformerRoomNotExist = 340, --transformer房间不存在
    ErrTransformerSaveNotExist = 350, --transformer存档不存在
    ErrTransformerBattleCardsNotEnough = 351, --transformer战斗牌组数量不足
    AIBanTips = 335, --AI作弊封禁提示

    --400-499 record状态码
    ErrCollectReachUpper = 401, --牌谱收藏达到上限
    ErrPaiPuIDNotExist = 402, --牌谱ID不存在

    --500-599 stores商场模块
    ErrTokenInvalid = 501, --token无效
    ErrProductInvalid = 502, --ProductID无效
    ErrNotPurchased = 503, --订单未支付
    ErrTestPurchased = 504, --无效的测试订单

    --600-699 backpack模块
    ErrItemNotEnough = 600, --物品数量不够

    --700-799 activity模块

    ErrorActivityNotExists = 700, --活动不存在
    ErrorActivityNotStart = 701, --活动未开始
    ErrorActivityEnd = 702, --活动已结束
    ErrorTodayHadSignIN = 703, --当天已签到
    ErrorConditionsNotMet = 704, --领取条件不满足
    ErrorRewardHadReceive = 705, --奖励已领取
    ErrorExchangeExceedTimes = 706, --超过兑换次数

    --1000 - 1099 connector特定异常状态
    ErrAuthFail = 1001, --user not found or password not match
    ErrUnAuthOpt = 1002, --未授权的请求

    --1100- 1199 registrator部分状态码

    --1200 - 1299 message 部分状态码
    ErrorMailNotExist = 1200, --用户邮件不存在
    ErrorAwardHadReceived = 1201, --附件奖励已领取
    ErrorAwardNotReceived = 1202, --附件奖励未领取

    --20000-30000 tables状态码

    --20000-20199 tables通用状态码
    ErrAlreadyInRoom = 20000, --已经在房间中
    ErrPlayerNotInRoom = 20001, --玩家没有在房间中
    ErrTerminationVote = 20002, --正在投票終止遊戲階段
    ErrTerminationFreeze = 20003, --终止游戏冻结(5分钟间隔)
}