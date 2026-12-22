--region 协议结构：字段及注释来自 lobbys.lobbys.tars
---@class KJPurgatoryGameRequest: purgatoryCommonReq
---@field fromLoading boolean|nil 首次匹配加载流程，不发送给后端
---@field onSnapshot fun(game: PurgatoryGameInfo)|nil 有效快照的后续处理，只保存在客户端

---@class PurgatoryRewardTier
---@field huCount number 和牌次数
---@field tileNum number 奖励随机麻将牌张数

---@class PurgatoryRankReward
---@field rank number 桌内名次
---@field tileNum number 奖励随机麻将牌张数
---@field chips number 奖励筹码

---@class PurgatoryRound
---@field type number 轮次类型
---@field waitSec number 准备阶段倒计时（秒）
---@field shopRefreshCost number 本轮商店手动刷新价格
---@field mjCpuRewardTiers PurgatoryRewardTier[] |nil 麻雀牌CPU轮奖励档位，取达到的最高档
---@field chipCpuPointsPerChip number |nil 筹码CPU轮多少和牌点数兑换1筹码
---@field realRankRewards PurgatoryRankReward[] |nil 真人轮按桌内名次的奖励；镜像占名次不拿，被击飞者不拿

---@class PurgatoryTileNum
---@field tile number 牌
---@field num number 数量

---@class PurgatoryShopGoods
---@field tile number 牌
---@field quality number 品质
---@field price number 价格（筹码）
---@field soldOut boolean 是否已售罄

---@class PurgatoryShop
---@field goods PurgatoryShopGoods[] 商品格子，下标即购买时的idx
---@field locked boolean 是否锁定
---@field refreshCost number 当前轮次的手动刷新价格
---@field shopRates number[]|nil 待后端更新：绿、蓝、橙品质的整数百分比

---@class PurgatoryTableResult
---@field roundIdx number 第几轮，从1开始
---@field roundType number 轮次类型
---@field roomId string 房间ID
---@field tableRank number 桌内排名（按出桌点数，同分按初始位置）
---@field startPoints number 进桌点数
---@field finalPoints number 出桌点数
---@field crownAdd number 获得皇冠数
---@field rewardTiles number[] 本轮奖励的麻将牌（真人轮按名次，CPU轮按达成目标）
---@field rewardChips number 本轮奖励的筹码
---@field lootTiles PurgatoryTileNum[] 击飞奖励麻将牌（每击飞一名真人得固定奖励）
---@field lootChips number 击飞奖励筹码
---@field isOut boolean 是否被击飞
---@field huCount number |nil 和牌次数
---@field huPoints number |nil 和牌点数总和

---@class PurgatoryPlayer
---@field userId number 
---@field nickname string 
---@field roleId number 
---@field skinId number 
---@field profileFrameId number 头像框
---@field headId number |nil 个人头像
---@field initRank number 开局随机排名
---@field rank number 当前排名（淘汰者为最终名次）
---@field points number 当前点数，显示时最低按0
---@field crowns number 皇冠数
---@field deckNum number 牌组张数
---@field ready boolean 是否准备
---@field loaded boolean 是否已加载
---@field eliminated boolean 是否已淘汰
---@field elimReason number |nil 淘汰原因
---@field inTable boolean |nil 是否在牌桌内
---@field isOnline boolean|nil 是否在线
---@field model number |nil 角色形态
---@field willEliminate boolean|nil 淘汰轮倒计时结束时是否会被淘汰，后端待下发

---@class PurgatorySelfInfo
---@field chips number 筹码
---@field bag PurgatoryTileNum[] 背包（不含已放入牌组的牌）
---@field deck number[] 牌组
---@field unlockedSlots number 已解锁格子数
---@field shop PurgatoryShop 商店
---@field roomId string |nil 当前所在牌桌，空表示不在桌内
---@field tableResult PurgatoryTableResult |nil 最近一次小局结算，供重连补展示

---@class PurgatoryGameInfo
---@field gameId string 
---@field rounds PurgatoryRound[] 轮次列表
---@field roundIdx number 当前第几轮，从1开始；Loading阶段为0
---@field phase number 当前阶段
---@field phaseEndAt number 当前阶段截止时间（毫秒），0表示无倒计时；牌桌阶段固定为0，自己roomId为空即显示“等待中”
---@field serverTime number 服务器当前时间（毫秒）
---@field players PurgatoryPlayer[] 6名玩家公共信息
---@field self PurgatorySelfInfo 自己的私有信息
---@field freeSlots number 免费格子数
---@field slotCosts number[] 收费格子解锁价格，依次对应第freeSlots+1格开始

---@class PurgatoryRankItem
---@field player PurgatoryPlayer 
---@field deck number[] 牌组
---@field unlockedSlots number 已解锁格子数

---@class PurgatoryFinalRank
---@field gameId string 
---@field isFinished boolean 整场是否已结束；false表示淘汰时刻的快照
---@field myRank number 自己的名次
---@field list PurgatoryRankItem[] 按名次排列

---@class MSGPurgatoryMatchOk
---@field gameId string 
---@field loadEndAt number 加载截止时间（毫秒）

---@class MSGPurgatoryPhaseChange
---@field gameId string 
---@field roundIdx number 
---@field phase number 
---@field phaseEndAt number 毫秒，牌桌阶段固定为0
---@field players PurgatoryPlayer[] 
---@field self PurgatorySelfInfo |nil 

---@class MSGPurgatoryPlayerUpdate
---@field gameId string 
---@field players PurgatoryPlayer[] 变化的玩家

---@class MSGPurgatoryTableEnd
---@field gameId string 
---@field result PurgatoryTableResult 
---@field self PurgatorySelfInfo 

---@class purgatoryGameInfoData
---@field configId string 配置ID，报名时传入；未开放时接口返回 ErrPurgatoryNotOpen
---@field startTime number 开放时间（秒）
---@field endTime number 结束时间（秒）
---@field playerNum number 匹配人数显示：进行中未淘汰人数+匹配中人数
---@field gameId string |nil 进行中的场次ID，空表示没有

---@class purgatoryGameInfoRsp
---@field code number 
---@field message string |nil 
---@field data purgatoryGameInfoData |nil 

---@class purgatoryCommonReq
---@field gameId string 

---@class purgatoryTableBackReq
---@field gameId string 场次ID
---@field roundIdx number 刚结束牌桌所在轮次

---@class purgatoryReadyReq
---@field gameId string 
---@field ready boolean true准备 false取消准备

---@class purgatoryEditDeckReq
---@field gameId string 
---@field tiles number[] 整个新牌组

---@class purgatoryUnlockSlotReq
---@field gameId string 
---@field slot number 要解锁的格子序号，从1开始，必须等于已解锁数+1

---@class purgatoryShopBuyReq
---@field gameId string 
---@field idx number 商品格子下标，从0开始

---@class purgatoryShopLockReq
---@field gameId string 
---@field lock boolean true锁定 false解锁

---@class purgatoryGameRsp
---@field code number 
---@field message string |nil 
---@field data PurgatoryGameInfo |nil 

---@class purgatorySelfRsp
---@field code number 
---@field message string |nil 
---@field data PurgatorySelfInfo |nil 

---@class purgatoryFinalRankRsp
---@field code number 
---@field message string |nil 
---@field data PurgatoryFinalRank |nil 

-- lobbys 通用报名及响应结构。
---@class commonGameSignReq
---@field id string 场次配置 ID

---@class commonGameCancelReq
---@field matchID string 匹配 ID
---@field configID string 场次配置 ID

---@class commonGameSignResult
---@field matchID string 匹配 ID

---@class commonGameSignRsp
---@field code number 状态码
---@field message string|nil 消息
---@field data commonGameSignResult|nil 匹配结果

---@class commonRsp
---@field code number 状态码
---@field message string|nil 消息

-- activity 通用入口与领取请求，commonGameInfo 和 commonProgressInfo 使用项目已有定义。
---@class commonReq
---@field activityId number 活动 ID

---@class commonReceiveTaskAwardReq
---@field activityId number 活动 ID
---@field id number 奖励 ID
---@field category number|nil 分类

---@class commonGameInfoRsp
---@field code number 状态码
---@field message string|nil 消息
---@field data commonGameInfo|nil 活动进度

---@class commonAwardRsp
---@field code number 状态码
---@field message string|nil 消息
---@field data Award[]|nil 奖励列表

-- activity.activity.tars：排行榜请求与响应。
---@class kjGameRankItem
---@field rank number 名次
---@field userId number 用户 ID
---@field nickname string 昵称
---@field value number 最高单局得分或最终冠军次数

---@class kjGameRankReq
---@field activityId number 活动 ID
---@field rankType number 0最高得点，1累计优胜

---@class kjGameRankData
---@field bestScore number 历史最高单局得分，未上榜为0
---@field winTimes number 累计最终冠军次数
---@field beyondRatio number 成绩超过的玩家百分比
---@field list kjGameRankItem[] 排行榜前100名

---@class kjGameRankRsp
---@field code number 状态码
---@field message string|nil 消息
---@field data kjGameRankData|nil 排行榜数据

--endregion

-- 逃杀 tables 协议结构：以 Test/炼狱逃杀游戏协议/protocol.go 的 JSON 字段为准。
---@class MsgPlayer
---@field user UserInfo|nil
---@field position_at number 位置
---@field hand_chips number 玩家手上筹码
---@field room_status number 用户状态
---@field hand_status number 手牌状态
---@field pai_he number[]
---@field discard_state boolean[] 手切模切状态 false：模切  true：手切 跟PaiHe一一对应
---@field fu_lou_list MsgFuLou[]
---@field is_li_zhi boolean
---@field li_zhi_operate number 立直类型 0：普通立直   1：开立直
---@field li_zhi_pos number
---@field hand_cards number[]
---@field hand_card_num number
---@field hu_card number
---@field is_li_zhi_zhen_ting boolean
---@field is_tong_xun_zhen_ting boolean
---@field is_qi_pai_zhen_ting boolean
---@field cartoon_type number 役满动画类型
---@field is_exist_shao_ji boolean 是否存在烧鸡标签
---@field is_vote_agree boolean 是否投票赞同
---@field luck_score number 玩家祝仪
---@field pull_north_list number[] 拔北列表
---@field pull_north_state boolean[] 拔北模切状态
---@field is_auto_hu boolean 是否自动胡
---@field is_auto_gang boolean 是否自动杠
---@field is_show_auto_gang boolean 是否展示自动杠
---@field identity number 0:玩家   1：机器人(1只有好友房才返回) 2:ai机器人
---@field robot_level number 机器人级别，1-简单，2-中等，3-困难
---@field mortal_module string mortal机器人模型
---@field is_auto_north boolean 是否自动拔北
---@field room_exist_man_guan boolean 是否对局存在满贯
---@field official_match_stage number 官方赛阶段（轮次），玩家当前所处的轮次
---@field wu_yi_zhen_ting_tips boolean 无役振听提示
---@field declare_left_time number 进行宣告是否听牌操作的剩余时间(秒),0为不用操作
---@field diff_ting number 向听数
---@field command_game_info MsgPlayerCommandGameInfo[] 台湾麻将
---@field init_points number 初始筹码，每个人玩家的初始筹码不一样，是开局时的猫币余额
---@field is_xuan_gao_ting boolean 是否宣告听牌
---@field bu_hua_list number[] 补花列表
---@field is_guo_shui boolean 是否过水
---@field status number B阶段状态，0-未定义，1-攻方，2-守方
---@field is_ak_xuan_gao_ting boolean 是否宣告听牌
---@field pai_he_jian_tao_card_indexes number[] 牌河见逃牌索引
---@field xuan_ting_pos number 宣告听牌牌河位置
---@field choose_card_pool number[] 本方玩家才有，候选牌池（确认选择时为空）
---@field out_card_pool number[] 本方玩家才有，出牌候选牌（确认选择后才有）
---@field out_card_pool_num number 非本方玩家才有
---@field choose_cards number[] 本方玩家才有，选中的牌
---@field choose_info SeventeenChooseInfo 本方玩家才有，选牌后听牌信息
---@field confirm_choose boolean 是否已经确认选择
---@field choose_fixed_time number 本方玩家才有，选牌固定时间（结束的时间戳）
---@field is_auto_you boolean 是否自动拔悠
---@field pull_you_list number[] 拔悠列表
---@field pull_you_state boolean[] 拔悠模切状态
---@field check_card_status boolean 过牌状态
---@field is_uno_xuan_gao_ting boolean 是否宣告听牌
---@field recommend_swap_cards number[] 推荐换牌
---@field swap_out_cards number[] 换出的牌（确认了之后有值）
---@field swap_fixed_time number 本方玩家才有，换牌固定时间（SwapOutCards为空才有）
---@field swap_var_time number 本方玩家才有，换牌变动时间（SwapOutCards为空才有）
---@field is_bleeding_hu boolean 是否已经胡了
---@field is_bleeding_out boolean 是否已经出局了
---@field zi_mo_cards number[] 自摸牌列表
---@field hu_card_map table<string, number> 胡牌数量
---@field chong_card_pos number[] 牌河中，铳牌的序号
---@field kai_lizhi_ting_info TingCardInfo[] 开立直的听牌信息（暂时隐牌战使用，对所有人公开）
---@field purgatory_robot_type number 座位类型 0-真人 1-麻雀牌CPU 2-筹码CPU 3-镜像
---@field purgatory_deck_cards number[] 牌组，只下发给本人
---@field is_purgatory_hu boolean 本局是否已经和过牌
---@field is_purgatory_out boolean 是否已经被击飞
---@field purgatory_zi_mo_cards number[] 自摸牌列表
---@field purgatory_hu_card_map table<string, number> 和牌数量
---@field purgatory_chong_card_pos number[] 牌河中，铳牌的序号

---@class MsgHandStatus
---@field dealer_pos number 庄家位置
---@field bao_pai_list number[] 宝牌
---@field quan_feng number 圈风
---@field chang_ci number 场次
---@field ben_chang_num number 本场数量
---@field li_zhi_bang_num number 立直棒数量
---@field left_pai_shan number 剩余牌山数量
---@field dices number[] 色子
---@field game_end_duration number 游戏已经结束到现在的时长
---@field hand_cards_sha_256 string 手牌sha256编码
---@field is_pause boolean 是否暂停
---@field hand_record_num number 手牌记录数量
---@field command_game_info MsgHandStatusCommandGame[] 台湾麻将
---@field dong_pos number 东家位置
---@field stage number 阶段 0-未定义, 1-A, 2-B
---@field game_count number 场次数
---@field remain_out_card_round number 阶段a所剩轮次数
---@field hand_start_time number 本小局开始时间
---@field is_choose_cards_end boolean 是否双方选牌完成
---@field swap_type number 换牌类型
---@field is_swap_cards_end boolean 是否换牌结束
---@field hu_record MsgHandBleedingHuRecord[] 胡牌记录
---@field memory_game_info MemoryGameInfo|nil 炼狱逃杀
---@field purgatory_room_info MsgPurgatoryRoomInfo|nil
---@field purgatory_hu_record MsgHandPurgatoryHuRecord[] 和牌记录

---@class CMDGameStart
---@field hand_cards number[] 当前手牌
---@field dealer_pos number 庄家位置
---@field dices number[] 色子信息
---@field bao_pai_card number 宝牌
---@field ting_list TingCardInfo[] 听牌的列表
---@field quan_feng number 圈风
---@field chang_ci number 场次
---@field ben_chang_num number 本场数量
---@field li_zhi_bang_num number 立直棒数量
---@field user_info_list StartUserInfo[] 用户信息
---@field hand_cards_sha_256 string 手牌sha256编码
---@field hand_record_num number 手牌记录数量
---@field diff_ting number 向听数
---@field command_game_info CMDGameStartCommandGame[] 台湾麻将
---@field dong_pos number 东家位置
---@field remain_out_card_round number
---@field game_count number 场次数
---@field room_left_time number 房间剩余时间，当前时间+剩下的时间
---@field choose_card_pool number[] 可选牌池
---@field choose_fixed_time number 选牌固定时间（结束时间戳）(废弃)
---@field is_all_last boolean 是否最后一局（特殊玩法使用）
---@field recommend_swap_cards number[] 推荐换牌
---@field swap_type number 换牌类型
---@field purgatory_room_info MsgPurgatoryRoomInfo|nil
---@field purgatory_deck_cards number[] 自己的牌组，不能打出

---@class CMDGameEnd
---@field end_type number
---@field win_info WinInfo[]
---@field user_profit UserProfit[]
---@field zhong_liu_info ZhongLiuInfo[]
---@field cheat_info_list CheatInfo[] 指令战：结算
---@field command_game_info CMDGameEndCommandGame[] ak攻防麻将
---@field guess_success_card number
---@field attack_ting_list number[] 血流成河
---@field bleeding_win_info_list BleedingGameWinInfo[]
---@field bleeding_show_huang_card boolean 炼狱逃杀
---@field purgatory_win_info_list PurgatoryGameWinInfo[]
---@field purgatory_show_huang_card boolean

---@class CMDRoomEnd
---@field user_data UserEndData[]
---@field pai_pu_id string
---@field is_exist_room boolean
---@field room_end_type number
---@field is_can_ai_analysis boolean 是否可以AI分析
---@field user_hu_details table<string, BleedingRoomEndHuDetail> 胡牌记录-弃用
---@field user_chong_details table<string, BleedingRoomEndChongDetail> 放铳记录-弃用
---@field room_hu_details BleedingRoomHuDetails[] 房间胡牌记录
---@field room_chong_details BleedingRoomChongDetails[] 房间放铳记录
---@field purgatory_room_hu_details PurgatoryRoomHuDetails[] 房间和牌记录
---@field purgatory_room_chong_details PurgatoryRoomChongDetails[] 房间放铳记录

---@class UserProfit
---@field user_id number
---@field point_profit number 本局盈亏
---@field li_zhi_profit number 立直棒的盈亏
---@field is_bao_pai boolean
---@field user_point number 用户点数
---@field extra_profit number 特殊的盈亏显示（目前只用在台麻7抢1自摸时候，牌谱的显示）

---@class UserEndData
---@field user_id number
---@field point_num number
---@field score number
---@field coin number
---@field rate_value number
---@field pt_value number
---@field user_pt_value number
---@field next_pt_value number
---@field last_user_pt number 更新前玩家PT值
---@field last_next_pt number 更新前玩家升级的PT值
---@field is_shao_ji boolean 是否显示烧鸡标识
---@field shao_ji_score number 烧鸡分数
---@field luck_score number 祝仪分数
---@field casual_levels table<string, UserCasualLevel> 休闲场段位

---@class FangInfo
---@field fang_type number
---@field fang_num number

---@class InTingInfo
---@field discard_card number 丢弃的牌
---@field is_discard_bao boolean 是否丢弃的牌是宝牌。DiscardCard之前的设计是没有宝牌信息的关联的业务太多，添加宝牌信息风险太大
---@field ting_list TingCardInfo[] 听牌列表
---@field ak_can_li_zhi boolean ak攻防麻将是否能立直的牌
---@field ak_can_xuan_ting boolean ak攻防麻将是否能宣告听的牌

---@class TingCardInfo
---@field is_zhen_ting boolean 是否振听
---@field is_wu_yi boolean 是否无役
---@field left_num number 剩余次数
---@field ting_card number 听的牌
---@field is_yi_man boolean 是否役满
---@field fang_info table<string, number> 番型列表(确定番)
---@field ting_type number 听牌类型  0：无 1：无役 2：有役 3：役满 4: 累计役满 5：役满可能 6:役满(无役) 7:三倍满 8:倍满
---@field may_fang_info table<string, number> 番型列表(可能番)
---@field min_fan_num number 最小的番数
---@field is_guo_shui boolean 是否过水

---@class MsgPurgatoryRoomInfo
---@field round_idx number 第几轮
---@field round_type number 轮次类型
---@field left_pai_shan number 用户与后端确认新增：初始剩余牌山，已扣庄家第十四张
---@field can_out_leave boolean|nil 被击飞后是否允许提前离桌，旧服可能缺失

---@class MsgHandPurgatoryHuRecordUser
---@field user_id number
---@field point number
---@field type number 0-自摸，1-荣和，2-放铳

---@class MsgHandPurgatoryHuRecord
---@field record MsgHandPurgatoryHuRecordUser[]
---@field round_num number

---@class PurgatoryGameWinInfo
---@field hu_type_list number[] 和牌类型
---@field hu_card_map table<string, number> 和牌数量
---@field user_cards number[] 最终手牌
---@field max_hu_info PurgatoryGameHuInfo|nil 打点最高的和牌信息
---@field user_id number
---@field li_bao_card number[] 里宝牌
---@field total_hu_point number 总和牌点数

---@class PurgatoryGameHuInfo
---@field fang_info FangInfo[]
---@field all_fang_num number
---@field all_fu number
---@field all_point number
---@field is_yi_man_fang boolean
---@field round number
---@field hu_card number

---@class PurgatoryGameChongUserInfo
---@field hu_user_id number
---@field hu_point number

---@class PurgatoryGameChongInfo
---@field hu_users PurgatoryGameChongUserInfo[]
---@field chong_user_id number
---@field chong_point number
---@field round number

---@class PurgatoryRoomEndHuDetail
---@field user_cards number[] 最终手牌
---@field game_profit_point number 小局收益
---@field hu_info_list PurgatoryGameHuInfo[] 和牌信息列表

---@class PurgatoryRoomHuDetails
---@field quan_feng number 圈风
---@field chang_ci number 场次
---@field user_hu_details table<string, PurgatoryRoomEndHuDetail> 和牌记录

---@class PurgatoryRoomChongDetails
---@field quan_feng number 圈风
---@field chang_ci number 场次
---@field user_chong_details table<string, PurgatoryRoomEndChongDetail> 放铳记录

---@class PurgatoryRoomEndChongDetail
---@field game_profit_point number 小局收益
---@field chong_info_list PurgatoryGameChongInfo[] 放铳信息列表

---@class CMDPurgatoryHuUserInfo
---@field user_id number
---@field hu_card number
---@field round number
---@field fang_num number
---@field bash_points number

---@class CMDPurgatoryKnockInfo
---@field user_id number 被击飞的人
---@field knocker_user_id number 击飞者

---@class CMDPurgatoryHuInfoBrc
---@field hu_users CMDPurgatoryHuUserInfo[] 和牌人
---@field hu_type number 和牌类型，0-荣和，1-自摸
---@field chong_user_id number 放铳的人
---@field profit_list UserProfit[] 收益信息
---@field out_list number[] 所有已经被击飞的人
---@field knock_list CMDPurgatoryKnockInfo[] 本次被击飞的人

---@class CMDPurgatoryLiZhiRevokeBrc
---@field user_id number

---@class PurgatoryPlayerState
---@field selectedZiMoCard Card|nil 本人天胡已提交的手牌对象，用于匹配胡牌广播。
---@field hasHu boolean
---@field isOut boolean
---@field hu_list table[]
---@field hu_card_list table[]
---@field is_put_down booleans

local KJGameConst = require "UIView/KJGame/KJGameConst"

---@class KJGameModel
local M = class()
local S2C = {}
local RSP = {}

---@type KJGameModel
local instance

-- 本地请求等待状态，仅用于 UI 禁用操作，不承载协议结果。

NetEvt.purgatoryGameInfo = "purgatoryGameInfo"
NetEvt.purgatoryGameSign = "purgatoryGameSign"
NetEvt.purgatoryGameCancel = "purgatoryGameCancel"
NetEvt.purgatoryGetGame = "purgatoryGetGame"
NetEvt.purgatoryLoaded = "purgatoryLoaded"
NetEvt.purgatoryTableBack = "purgatoryTableBack"
NetEvt.purgatoryReady = "purgatoryReady"
NetEvt.purgatoryEditDeck = "purgatoryEditDeck"
NetEvt.purgatoryUnlockSlot = "purgatoryUnlockSlot"
NetEvt.purgatoryShopBuy = "purgatoryShopBuy"
NetEvt.purgatoryShopRefresh = "purgatoryShopRefresh"
NetEvt.purgatoryShopLock = "purgatoryShopLock"
NetEvt.purgatoryFinalRank = "purgatoryFinalRank"
NetEvt.kjPurgatoryGameInfo = "kjPurgatoryGameInfo"
NetEvt.kjGameRank = "kjGameRank"
NetEvt.kjPurgatoryReceiveTask = "kjPurgatoryReceiveTask"
NetEvt.cmd_purgatory_match_ok = "cmd_purgatory_match_ok"
NetEvt.cmd_purgatory_phase_change = "cmd_purgatory_phase_change"
NetEvt.cmd_purgatory_player_update = "cmd_purgatory_player_update"
NetEvt.cmd_purgatory_table_end = "cmd_purgatory_table_end"
NetEvt.cmd_purgatory_player_out = "cmd_purgatory_player_out"
NetEvt.cmd_purgatory_game_end = "cmd_purgatory_game_end"

-- 处理 Init。
function M:Init()

    instance = self
    ---@type PurgatoryGameInfo
    self.game = nil
    ---@type string
    self.matchID = nil
    ---@type PurgatoryFinalRank
    self.finalRank = nil
    ---@type number
    self.serverTimeBase = nil
    ---@type number
    self.serverTimeLocal = nil
    ---@type string|nil
    self.shopSkipConfirmGameId = nil
    ---@type number|nil
    self.activityId = nil
    ---@type string|nil 已展示最终排名的场次，用于结算去重。
    self.resultShownGameId = nil
    ---@type string|nil
    self.matchConfigId = nil
    ---@type KJPurgatoryGameRequest|nil 当前快照及其排名补查共享的请求上下文，进房或新请求使旧回包失效。
    self.snapshotRequest = nil
    ---@type purgatoryTableBackReq|nil 刚进入的牌桌所属场次和轮次，用于离桌上报。
    self.tableBackContext = nil
    self.returningFromTable = false
    ---@type PurgatoryTableResult|nil
    self.pendingTableResult = nil
    ---@type Award[]|nil 等待排名结算展示的活动奖励。
    self.pendingActivityReward = nil
    ---@type table<string, boolean>
    self.shownTableResults = {}
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.ResetMatching)
    Event.AddSelfListener(self, NetEvt.CMDInGame, self.OnRoomReconnectPending)
    Event.AddSelfListener(self, NetEvt.CMDRoomReconnectFailed, self.RestoreAfterLogin)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnPurgatoryRoomEntered)
end

-- 处理 Release。
function M:Release()
    Event.RemoveSelfListener(self)
    if instance == self then instance = nil end
end

-- 从活动列表补回真实活动 ID，支持未经过活动入口的登录恢复。
---@return number|nil
function M:ResolveActivityId()
    local activity = GameModules.ModelMgr:GetModel(EModelType.Activity):GetActivityData(EnumDefine.ActivityType.KJ)
    if activity then
        self.activityId = activity.activityId
    end
    return self.activityId
end

-- 已把本场交给场外界面、牌桌或排名后才消费登录 ID，迟到回包不能清掉另一场。
local function ClearLoginGameId(gameId)
    local login = GameModules.ModelMgr:GetModel(EModelType.Login):GetLoginData()
    if login and login.purgatoryGameId == gameId then
        login.purgatoryGameId = nil
    end
end

-- 登录进入大厅或牌桌重连失败后，按登录场次 ID 恢复逃杀。
function M:RestoreAfterLogin()
    if GameModules.ProceMgr:GetCurrProceType() ~= EProceStateType.Hall then
        return
    end
    local login = GameModules.ModelMgr:GetModel(EModelType.Login):GetLoginData()
    local gameId = login and login.purgatoryGameId
    if type(gameId) ~= "string" or gameId == "" or GameModules.ModelMgr:GetModel(EModelType.Room):IsInGameData() then
        return
    end
    if self.resultShownGameId == gameId then
        ClearLoginGameId(gameId)
        return
    end
    self:ResolveActivityId()
    self:purgatoryGetGame(gameId, nil, function(game)
        -- 本人在桌内时等待正式进房。进房保存返场上下文后再消费登录 ID。
        if type(game.self.roomId) == "string" and game.self.roomId ~= "" then
            return
        end
        --这里是处理登录重连没有进入房间，只进入主界面的情况
        UIHelper.ShowView(UIViewDef.KJGameTransition, gameId, true)
        ClearLoginGameId(gameId)
    end)
end

-- 结算按钮直接安排大厅就绪后的返场。离开牌桌前保存原轮次，避免阶段推进后报错轮次。
function M:ReturnFromTable()
    local context = self.tableBackContext
    self.tableBackContext = nil
    local login = GameModules.ModelMgr:GetModel(EModelType.Login):GetLoginData()
    local gameId = context and context.gameId or (self.game and self.game.gameId) or (login and login.purgatoryGameId)
    local roomInfo = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetPurgatoryRoomInfo()
    -- 正常开局的桌内 round_idx 可能在进房之后才下发，离桌时优先取本桌的最终值。
    if gameId and type(roomInfo) == "table" and roomInfo.round_idx then
        context = {gameId = gameId, roundIdx = roomInfo.round_idx}
    end
    local finalRank = self.finalRank
    local showFinalRank = finalRank and finalRank.gameId == gameId and not self.pendingTableResult
    if showFinalRank then
        self.snapshotRequest = nil
        GameModules.ModelMgr:GetModel(EModelType.Room):ClearInGameData()
    end
    self.returningFromTable = true
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, nil, nil, nil, function()
        self.returningFromTable = false
        if type(gameId) ~= "string" or gameId == "" or self.resultShownGameId == gameId then
            return
        end
        if showFinalRank then
            ClearLoginGameId(gameId)
            UIHelper.ShowView(UIViewDef.KJGameFinalRank, finalRank)
            return
        end
        if self.game and self.game.gameId == gameId then
            UIHelper.ShowView(UIViewDef.KJGameMain, false, context)
            self:purgatoryGetGame(gameId)
        else
            -- 冷启动直接回桌时场外数据可能尚未建立，取回快照后再展示并上报原轮次。
            self:purgatoryGetGame(gameId, nil, function()
                UIHelper.ShowView(UIViewDef.KJGameMain, false, context)
                ClearLoginGameId(gameId)
            end)
        end
    end)
end

-- 公共房间已接管本次恢复，即使它先清理 room_id，迟到的场外快照也不能再导航。
function M:OnRoomReconnectPending(data)
    if not FunctionUtil.IsLuaNil(data.room_id) then
        self.snapshotRequest = nil
    end
end

-- 收到正式进桌消息后关闭场外编辑与奖励，避免跨场景残留弹窗。
---@param data table cmd_enter_room 的 data
function M:OnPurgatoryRoomEntered(data)
    self.snapshotRequest = nil
    self.returningFromTable = false
    if data.options.game_play ~= EnumDefine.GamePlayType.Purgatory then
        return
    end
    local login = GameModules.ModelMgr:GetModel(EModelType.Login):GetLoginData()
    local gameId = (self.game and self.game.gameId) or (login and login.purgatoryGameId)
    local roomInfo = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetPurgatoryRoomInfo()
    local roundIdx = type(roomInfo) == "table" and roomInfo.round_idx or (self.game and self.game.roundIdx)
    if type(gameId) == "string" and gameId ~= "" and roundIdx and roundIdx > 0 then
        self.tableBackContext = {gameId = gameId, roundIdx = roundIdx}
        ClearLoginGameId(gameId)
    end
    UIHelper.HideView(UIViewDef.KJGameTransition)
    UIHelper.HideView(UIViewDef.KJGameBag)
    UIHelper.HideView(UIViewDef.KJGameShop)
    UIHelper.HideView(UIViewDef.KJGamePop)
    UIHelper.HideView(UIViewDef.KJGameReward)
    UIHelper.HideView(UIViewDef.KJGameMain)
    UIHelper.HideView(UIViewDef.KJGameEnter)
end

-- 缓存最近一次真实桌结果，以 gameId/roundIdx 去重，支持出桌和重连补展示。
---@param result PurgatoryTableResult|nil
function M:CacheTableResult(result)
    if type(result) ~= "table" then
        return
    end
    local key = self.game.gameId .. ":" .. result.roundIdx
    if not self.shownTableResults[key] then
        self.pendingTableResult = result
    end
end

-- 领取非最后一轮的实际奖励；空结果不占用去重记录。
---@return PurgatoryTableResult|nil
function M:TakeTableResult()
    local result = self.pendingTableResult
    if result then
        self.pendingTableResult = nil
        -- 最后一轮直接等待游戏最终结算，不展示本桌奖励。
        if result.roundIdx == #self.game.rounds then
            return nil
        end
        -- Go 空切片可能为 JSON null；筹码字段为协议必填值。
        local hasReward = (type(result.rewardTiles) == "table" and #result.rewardTiles > 0)
            or (type(result.lootTiles) == "table" and #result.lootTiles > 0)
            or result.rewardChips > 0 or result.lootChips > 0
        if not hasReward then
            return nil
        end
        self.shownTableResults[self.game.gameId .. ":" .. result.roundIdx] = true
    end
    return result
end

-- KJ 活动奖励也可能来自其他牌桌。逃杀牌桌和返场期间才等排名展示。
function M:ShouldCacheActivityReward(proceType)
    if proceType == EProceStateType.NormalRoom then
        local room = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetEnterRoomData()
        return room and room.options.game_play == EnumDefine.GamePlayType.Purgatory
    end
    return proceType == EProceStateType.Hall and self.returningFromTable
end

-- 缓存 KJ 活动奖励；排名已打开时直接消费迟到的推送。
---@param items Award[]|nil
function M:CacheActivityReward(items)
    self.pendingActivityReward = items
    if UIHelper.IsViewShow(UIViewDef.KJGameFinalRank) then
        self:ShowPendingActivityReward()
    end
end

-- 排名结算展示活动横幅前先清空已缓存的奖励。
function M:ShowPendingActivityReward()
    local items = self.pendingActivityReward
    if items then
        self.pendingActivityReward = nil
        CommonHelper.ShowReward(items)
    end
end

-- 策划规定满血为 100000 点，颜色按实际点数切换。淘汰轮可能在点数非零时
-- 淘汰，因此 X 标记不能仅靠点数判断。血量百分比按每 1000 点向下取整，
-- 正数至少显示 1%，100000 点及以上封顶 100%。
---@param player PurgatoryPlayer
function M:GetPlayerHealth(player)
    if not player or type(player.points) ~= "number" then return nil end
    local points = math.max(0, player.points)
    local color = points < 20000 and "red" or (points < 50000 and "orange" or "green")
    local percent = points > 0 and math.max(1, math.floor(points / 1000)) or 0
    local fill = math.min(percent, 100) / 100
    return {fill = fill, color = color, eliminated = player.eliminated == true or points == 0}
end

-- 加载小游戏牌面，默认使用牌桌外固定牌背；调用方可传入指定牌背。
---@param cardBgId number|nil 牌背 ID，未传时使用默认牌背 14001
function M:ShowCardFlag(cardGo, tile, resLoader, cardBgId)
    -- 场外 uni1–uni4 已有标准源图；桌内 TP 合图待用户补齐，统一沿用通用加载。
    return UIHelper.ShowCardFlag(cardGo, tile, resLoader, cardBgId or 14001)
end

-- 每条协议独立保留请求和响应处理，便于后续按协议增加特殊逻辑。
function M:purgatoryGameInfo()
    local data = {}
    HttpUtil.MjGamePost("lobbys/purgatoryGameInfo", data, RSP.purgatoryGameInfo, data, true)
end

-- 处理 purgatoryGameInfo。
---@param ret_data purgatoryGameInfoRsp
function RSP.purgatoryGameInfo(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if self and ret_data.code == KJGameConst.ErrorCode.ErrPurgatoryNotOpen then
        Event.Brocast(NetEvt.purgatoryGameInfo, nil, req_data)
        return
    end
    if not self or not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.purgatoryGameInfo, ret_data.data, req_data)
end

-- 发送 purgatoryGameSign。
function M:purgatoryGameSign(configId)
    local data = {id = configId}
    HttpUtil.MjGamePost("lobbys/purgatoryGameSign", data, RSP.purgatoryGameSign, data)
end

-- 处理 purgatoryGameSign。
---@param ret_data commonGameSignRsp
---@param req_data commonGameSignReq
function RSP.purgatoryGameSign(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    -- 大厅模型首次初始化会清理匹配状态，先初始化再保存本次匹配 ID。
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    self.matchID = ret_data.data.matchID
    self.matchConfigId = req_data.id
    self.snapshotRequest = nil
    self.tableBackContext = nil
    self.game = nil
    self.finalRank = nil
    self.pendingTableResult = nil
    lobbyModel:AddPurgatoryMatch(self.matchID, req_data.id)
    UIHelper.ShowView(UIViewDef.MatchingStatus, true)
    Event.Brocast(NetEvt.purgatoryGameSign, ret_data.data, req_data)
end

-- 重连后服务端已取消匹配，清理本地匹配状态。
function M:ResetMatching()
    self.matchID = nil
    GameModules.ModelMgr:GetModel(EModelType.Lobby):CancelPurgatoryMatch()
end

-- 发送 purgatoryGameCancel。
function M:purgatoryGameCancel(configId)
    local data = {matchID = self.matchID, configID = configId or self.matchConfigId}
    HttpUtil.MjGamePost("lobbys/purgatoryGameCancel", data, RSP.purgatoryGameCancel, data)
end

-- 处理 purgatoryGameCancel。
---@param ret_data commonRsp
---@param req_data commonGameCancelReq
function RSP.purgatoryGameCancel(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    self.matchID = nil
    GameModules.ModelMgr:GetModel(EModelType.Lobby):CancelPurgatoryMatch()
    Event.Brocast(NetEvt.purgatoryGameCancel, ret_data.data, req_data)
end

-- HTTP 仅发送 gameId。调用者指定快照成功后的动作，首次匹配仍通过 fromLoading 发送 loaded。
---@param gameId string
---@param fromLoading boolean|nil
---@param onSnapshot fun(game: PurgatoryGameInfo)|nil
function M:purgatoryGetGame(gameId, fromLoading, onSnapshot)
    local data = {gameId = gameId}
    local context = {gameId = gameId, fromLoading = fromLoading, onSnapshot = onSnapshot}
    self.snapshotRequest = context
    HttpUtil.MjGamePost("lobbys/purgatoryGetGame", data, RSP.purgatoryGetGame, context, true, nil, true)
end

-- 全场结束或本人已淘汰需要补查排名；其他人出局不影响本人的恢复。
local function NeedsFinalRank(game)
    if game.phase == KJGameConst.PurgatoryPhase.PurgatoryPhaseFinished then
        return true
    end
    local userId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    for _, player in ipairs(game.players) do
        if player.userId == userId then
            return player.eliminated == true
        end
    end
    return false
end

-- 处理完整场次快照，登录恢复回包只供发起它的那次恢复使用。
---@param ret_data purgatoryGameRsp
---@param req_data KJPurgatoryGameRequest
function RSP.purgatoryGetGame(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or not ret_data or self.snapshotRequest ~= req_data or self.resultShownGameId == req_data.gameId then
        return
    end
    if GameModules.ProceMgr:GetCurrProceType() ~= EProceStateType.Hall then
        self.snapshotRequest = nil
        return
    end
    if ret_data.code == KJGameConst.ErrorCode.ErrPurgatoryPhase or ret_data.code == KJGameConst.ErrorCode.ErrPurgatoryEliminated then
        self:purgatoryFinalRank(req_data)
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        self.snapshotRequest = nil
        return
    end
    if ret_data.data.gameId ~= req_data.gameId then
        self.snapshotRequest = nil
        return
    end
    self.game = ret_data.data
    if self.shopSkipConfirmGameId ~= self.game.gameId then
        self.shopSkipConfirmGameId = nil
    end
    -- 使用单调计时器记录拉取快照时刻，后续阶段推送沿用服务器时间基准。
    self.serverTimeBase = ret_data.data.serverTime
    self.serverTimeLocal = UnityEngine.Time.realtimeSinceStartup
    if self.finalRank and self.finalRank.gameId ~= self.game.gameId then
        self.finalRank = nil
    end
    self:CacheTableResult(self.game.self.tableResult)
    if NeedsFinalRank(self.game) then
        self:purgatoryFinalRank(req_data)
        Event.Brocast(NetEvt.purgatoryGetGame, self.game, req_data)
        return
    end
    self.snapshotRequest = nil
    if req_data.onSnapshot then
        req_data.onSnapshot(self.game)
    end
    Event.Brocast(NetEvt.purgatoryGetGame, ret_data.data, req_data)
    if req_data.fromLoading then
        self:purgatoryLoaded(req_data.gameId)
    end
end

-- 返回以最近一次场次快照校准的服务端毫秒时间。
function M:GetPurgatoryServerTime()
    if not self.serverTimeBase then
        return nil
    end
    return self.serverTimeBase + (UnityEngine.Time.realtimeSinceStartup - self.serverTimeLocal) * 1000
end

-- 发送 purgatoryLoaded。
function M:purgatoryLoaded(gameId)
    local data = {gameId = gameId}
    HttpUtil.MjGamePost("lobbys/purgatoryLoaded", data, RSP.purgatoryLoaded, data, true, nil, true)
end

-- 处理 purgatoryLoaded。
---@param ret_data commonRsp
---@param req_data purgatoryCommonReq
function RSP.purgatoryLoaded(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or not ret_data or not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.purgatoryLoaded, ret_data.data, req_data)
end

-- 牌桌结算返回游戏页后通知服务端，轮次取刚结束的牌桌。
---@param gameId string
---@param roundIdx number
function M:purgatoryTableBack(gameId, roundIdx)
    local data = {gameId = gameId, roundIdx = roundIdx}
    HttpUtil.MjGamePost("lobbys/purgatoryTableBack", data, RSP.purgatoryTableBack, data, true, nil, true)
end

-- 超时进入下一轮或本人已淘汰时，旧轮次上报无需提示。
---@param ret_data commonRsp
---@param req_data purgatoryTableBackReq
function RSP.purgatoryTableBack(ret_data, req_data)
    local self = instance
    if not self or not ret_data then
        return
    end
    if ret_data.code == KJGameConst.ErrorCode.ErrPurgatoryPhase
        or ret_data.code == KJGameConst.ErrorCode.ErrPurgatoryEliminated then
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.purgatoryTableBack, ret_data.data, req_data)
end

-- 发送本人选择的准备状态。
function M:purgatoryReady(gameId, ready)
    local data = {gameId = gameId, ready = ready}
    HttpUtil.MjGamePost("lobbys/purgatoryReady", data, RSP.purgatoryReady, data, true)
end

-- 准备成功后更新本人状态并通知主界面。
---@param ret_data commonRsp
---@param req_data purgatoryReadyReq
function RSP.purgatoryReady(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or not self.game or not ret_data then
        return
    end
    if ret_data.code == KJGameConst.ErrorCode.ErrPurgatoryPhase then
        -- 当前阶段不接受准备操作，保留本人已有状态。
        return
    end
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    -- 服务端只向其他玩家推送准备状态，本人请求成功后更新本地状态。
    local userId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    for _, player in ipairs(self.game.players) do
        if player.userId == userId then
            player.ready = req_data.ready
            break
        end
    end
    Event.Brocast(NetEvt.purgatoryReady, ret_data.data, req_data)
end

-- 发送 purgatoryEditDeck。
function M:purgatoryEditDeck(gameId, tiles)
    local submitted = nil
    for index, tile in ipairs(tiles) do
        if submitted == nil then
            submitted = {}
        end
        submitted[index] = tile
    end
    local data = {gameId = gameId, tiles = submitted}
    HttpUtil.MjGamePost("lobbys/purgatoryEditDeck", data, RSP.purgatoryEditDeck, data, true)
end

-- 处理 purgatoryEditDeck。
---@param ret_data purgatorySelfRsp
---@param req_data purgatoryEditDeckReq
function RSP.purgatoryEditDeck(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    -- 更新服务端返回的完整个人信息。
    self.game.self = ret_data.data
    Event.Brocast(NetEvt.purgatoryEditDeck, ret_data.data, req_data)
end

-- 按当前场次的筹码余额校验消费。
---@param cost number|nil
function M:CheckBuyChips(cost)
    local game = self.game
    if not game or cost == nil then
        return false
    end
    if game.self.chips < cost then
        CommonHelper.ShowTips(i18NStr.Kj_Game_Shop_Buy_Error)
        return false
    end
    return true
end

-- 发送 purgatoryUnlockSlot。
function M:purgatoryUnlockSlot(gameId, slot)
    local data = {gameId = gameId, slot = slot}
    HttpUtil.MjGamePost("lobbys/purgatoryUnlockSlot", data, RSP.purgatoryUnlockSlot, data, true)
end

-- 处理 purgatoryUnlockSlot。
---@param ret_data purgatorySelfRsp
---@param req_data purgatoryUnlockSlotReq
function RSP.purgatoryUnlockSlot(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    -- 更新服务端返回的完整个人信息。
    self.game.self = ret_data.data
    Event.Brocast(NetEvt.purgatoryUnlockSlot, ret_data.data, req_data)
end

-- 发送 purgatoryShopBuy。
function M:purgatoryShopBuy(gameId, idx)
    local data = {gameId = gameId, idx = idx}
    HttpUtil.MjGamePost("lobbys/purgatoryShopBuy", data, RSP.purgatoryShopBuy, data, true)
end

-- 处理 purgatoryShopBuy。
---@param ret_data purgatorySelfRsp
---@param req_data purgatoryShopBuyReq
function RSP.purgatoryShopBuy(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    -- 更新服务端返回的完整个人信息。
    self.game.self = ret_data.data
    Event.Brocast(NetEvt.purgatoryShopBuy, ret_data.data, req_data)
end

-- 发送 purgatoryShopRefresh。
function M:purgatoryShopRefresh(gameId)
    local data = {gameId = gameId}
    HttpUtil.MjGamePost("lobbys/purgatoryShopRefresh", data, RSP.purgatoryShopRefresh, data, true)
end

-- 处理 purgatoryShopRefresh。
---@param ret_data purgatorySelfRsp
---@param req_data purgatoryCommonReq
function RSP.purgatoryShopRefresh(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    -- 更新服务端返回的完整个人信息。
    self.game.self = ret_data.data
    Event.Brocast(NetEvt.purgatoryShopRefresh, ret_data.data, req_data)
end

-- 发送 purgatoryShopLock。
function M:purgatoryShopLock(gameId, lock)
    local data = {gameId = gameId, lock = lock}
    HttpUtil.MjGamePost("lobbys/purgatoryShopLock", data, RSP.purgatoryShopLock, data, true)
end

-- 处理 purgatoryShopLock。
---@param ret_data purgatorySelfRsp
---@param req_data purgatoryShopLockReq
function RSP.purgatoryShopLock(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    -- 更新服务端返回的完整个人信息。
    self.game.self = ret_data.data
    Event.Brocast(NetEvt.purgatoryShopLock, ret_data.data, req_data)
end

-- 沿用触发补查的快照上下文，旧请求不能在新场次打开排名页。
---@param request KJPurgatoryGameRequest
function M:purgatoryFinalRank(request)
    local data = {gameId = request.gameId}
    HttpUtil.MjGamePost("lobbys/purgatoryFinalRank", data, RSP.purgatoryFinalRank, request)
end

-- 处理 purgatoryFinalRank。
---@param ret_data purgatoryFinalRankRsp
---@param req_data KJPurgatoryGameRequest
function RSP.purgatoryFinalRank(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or self.snapshotRequest ~= req_data or self.resultShownGameId == req_data.gameId then
        return
    end
    self.snapshotRequest = nil
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    local result = ret_data.data
    if type(result) ~= "table" or result.gameId ~= req_data.gameId then
        return
    end
    -- 排名列表可能仍是进行中的快照，只有本人淘汰或整场结束才能结算。
    if result.isFinished ~= true then
        if type(result.list) ~= "table" then
            return
        end
        local userId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
        local eliminated = false
        for _, item in ipairs(result.list) do
            if item.player.userId == userId and item.player.eliminated == true then
                eliminated = true
                break
            end
        end
        if not eliminated then
            return
        end
    end
    self.finalRank = result
    ClearLoginGameId(result.gameId)
    if GameModules.ProceMgr:GetCurrProceType() ~= EProceStateType.Hall or GameModules.ModelMgr:GetModel(EModelType.Room):IsInGameData() then
        return
    end
    UIHelper.HideView(UIViewDef.KJGameTransition)
    -- 主界面自己处理排名事件，保留先展示本桌奖励的顺序。
    if not UIHelper.IsViewShow(UIViewDef.KJGameMain) then
        UIHelper.ShowView(UIViewDef.KJGameFinalRank, result)
    end
    Event.Brocast(NetEvt.purgatoryFinalRank, ret_data.data, req_data)
end

-- 发送 kjGameInfo。
function M:kjGameInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/kjGameInfo", data, RSP.kjGameInfo, data)
end

-- 处理 kjGameInfo。
---@param ret_data commonGameInfoRsp
---@param req_data commonReq
function RSP.kjGameInfo(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.kjPurgatoryGameInfo, ret_data.data, req_data)
end

-- 发送 kjGameRank。
function M:kjGameRank(activityId, rankType)
    local data = {activityId = activityId, rankType = rankType}
    HttpUtil.MjGamePost("activity/kjGameRank", data, RSP.kjGameRank, data)
end

-- 处理 kjGameRank。
---@param ret_data kjGameRankRsp
---@param req_data kjGameRankReq
function RSP.kjGameRank(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.kjGameRank, ret_data.data, req_data)
end

-- 发送 kjReceiveTask。
function M:kjReceiveTask(activityId, id)
    local data = {activityId = activityId, id = id, category = 1}
    HttpUtil.MjGamePost("activity/kjReceiveTask", data, RSP.kjReceiveTask, data)
end

-- 处理 kjReceiveTask。
---@param ret_data commonAwardRsp
---@param req_data commonReceiveTaskAwardReq
function RSP.kjReceiveTask(ret_data, req_data)
    ---@type KJGameModel
    local self = instance
    if not self or not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    local rewards = {}
    for _, award in ipairs(ret_data.data or {}) do
        rewards[#rewards + 1] = {itemID = award.itemId, num = award.count, category = award.category}
    end
    CommonHelper.ShowReward(rewards)
    Event.Brocast(NetEvt.kjPurgatoryReceiveTask, ret_data.data, req_data)
end

-- 阶段推送是公共玩家列表的完整快照；self 在 tars 中是 optional，缺失时保留原值。
---@param data MSGPurgatoryPhaseChange
function M:ApplyPhase(data)
    local game = self.game
    if not game or not data or game.gameId ~= data.gameId then return false end
    if data.roundIdx < game.roundIdx or (data.roundIdx == game.roundIdx and data.phase < game.phase) then
        return false
    end
    game.roundIdx, game.phase, game.phaseEndAt = data.roundIdx, data.phase, data.phaseEndAt
    game.players = data.players
    if type(data.self) == "table" then
        game.self = data.self
    end
    Event.Brocast(NetEvt.cmd_purgatory_phase_change, data)
    return true
end

-- 处理 ApplyPlayerUpdate。
---@param data MSGPurgatoryPlayerUpdate
function M:ApplyPlayerUpdate(data)
    local game = self.game
    if not game or not data or game.gameId ~= data.gameId then return end
    for _, player in ipairs(data.players) do
        for i, old in ipairs(game.players) do
            if old.userId == player.userId then
                game.players[i] = player
                break
            end
        end
    end
    Event.Brocast(NetEvt.cmd_purgatory_player_update, data)
end

-- 处理 cmd_purgatory_match_ok。
---@param message {cmd: string, data: MSGPurgatoryMatchOk}
function S2C.cmd_purgatory_match_ok(message)
    ---@type KJGameModel
    local self = instance
    if not self or not message.data then return end
    self:ResetMatching()
    self.pendingTableResult = nil
    self.snapshotRequest = nil
    UIHelper.ShowView(UIViewDef.KJGameTransition, message.data.gameId, false)
    Event.Brocast(NetEvt.cmd_purgatory_match_ok, message.data)
end

-- 处理 cmd_purgatory_phase_change。
---@param message {cmd: string, data: MSGPurgatoryPhaseChange}
function S2C.cmd_purgatory_phase_change(message)
    ---@type KJGameModel
    local self = instance
    if not self or not message.data then
        return
    end
    local data = message.data
    self:ApplyPhase(data)
end

-- 处理 cmd_purgatory_player_update。
---@param message {cmd: string, data: MSGPurgatoryPlayerUpdate}
function S2C.cmd_purgatory_player_update(message)
    ---@type KJGameModel
    local self = instance
    if self then
        self:ApplyPlayerUpdate(message.data)
    end
end

-- 处理 cmd_purgatory_table_end。
---@param message {cmd: string, data: MSGPurgatoryTableEnd}
function S2C.cmd_purgatory_table_end(message)
    ---@type KJGameModel
    local self = instance
    local data = message.data
    if not self or not data or not self.game or self.game.gameId ~= data.gameId then return end
    self.game.self = data.self
    self:CacheTableResult(data.result)
    Event.Brocast(NetEvt.cmd_purgatory_table_end, data)
end

-- 处理本人淘汰推送，保存排名快照。
---@param message {cmd: string, data: PurgatoryFinalRank}
function S2C.cmd_purgatory_player_out(message)
    ---@type KJGameModel
    local self = instance
    local data = message.data
    if not self or not data then
        return
    end
    local login = GameModules.ModelMgr:GetModel(EModelType.Login):GetLoginData()
    local gameId = (self.game and self.game.gameId) or (self.tableBackContext and self.tableBackContext.gameId)
        or (login and login.purgatoryGameId)
    if not gameId or gameId ~= data.gameId then
        return
    end
    self.finalRank = data
    Event.Brocast(NetEvt.cmd_purgatory_player_out, data)
end

-- 处理整场结束推送，保存最终排名。
---@param message {cmd: string, data: PurgatoryFinalRank}
function S2C.cmd_purgatory_game_end(message)
    ---@type KJGameModel
    local self = instance
    local data = message.data
    if not self or not data or not self.game or self.game.gameId ~= data.gameId then
        return
    end
    self.finalRank = data
    Event.Brocast(NetEvt.cmd_purgatory_game_end, data)
end

MessageManager.RegistCMDBroadcast(S2C)
-- 当前允许编辑的阶段，供主界面和已打开的编辑界面共用。
---@return boolean
function M:CanEditGame()
    local game = self.game
    if not game or self.finalRank then
        return false
    end
    return game.phase == KJGameConst.PurgatoryPhase.PurgatoryPhasePrepare
        or (game.phase == KJGameConst.PurgatoryPhase.PurgatoryPhasePlaying
            and (type(game.self.roomId) ~= "string" or game.self.roomId == ""))
end


return M
