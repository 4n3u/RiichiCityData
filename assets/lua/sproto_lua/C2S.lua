return [[
.package {
	type 0 : integer
	session 1 : integer
}

handshake 1 {
    request {}
}

get 2 {
	request {
		what 0 : string
	}
	response {
		result 0 : string
	}
}

heartbeat 3 { # 心跳
    request { } 
    response { }
}


# account_type 描述见 const.accout_type
login 100 {
    request {
        account_type 1 : string # "qq", "wc", "test", "phone", "xiaomi", "oppo", "fastlogin", "xiaomi_com"  
        openid 2 : string  
        token 3 : string
        device_info 4 : string # 设备信息 json格式 
        # {"os_type" = const.os_type, "brand"="xxx", "IMEI"="", "ChannelId"="xm123456", 
        #   "androidid":"xxx", "idfa":"ios系统才有的"}
        appver 5 : string # 客户端版本号 "1.1.1.0930_a"
        extra 6 : string # 附加信息 json格式
            # {appstore=true, reconnect=true, reconnect_token='abcd', nickname='xxx' unionid='nil',
            #  install_source=1, ad_source='xxx', complete_app=true}
        
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        user_info 2 : string # 登陆成功返回的数据, json格式
        # { account_id = 123, 
        #   uid="123", 
        #   nickname="abc", 
        #   gender=1,
        #   gold=123, 
        #   diamond=123, 
        #   img_url="http://xxxx", 
        #   exp=123, 
        #   vip=123, 
        #   signature = "签名",
        #   lottery=123, 
        #   cannon_multiple=123, 
        #   level=123, 
        #   logined_moblie = 1(已经从移动端登陆过),
        #   energy = 123, 
        #   energy_factor = 1000, 
        #   phone_number="12345678", 
        #   last_bind_phone_t=1111111111,
        #   createtime=1553483514 账号创建时间, 
        #   payment_switch=支付开关, 
        #   reconnect_token = "", 
        #   modify_nickname_count = 修改昵称次数,
        #   pay_mode = 支付模式,
        #   next_pop_status = 绑定手机弹窗状态(0:不能弹窗，1：可以弹窗7天不显示 2：可以弹窗永久不现实),
        #   next_pop_phone_box_time = 下一次弹出绑定手机窗口的时间}, 
        #   authentication = 是否实名认证 0：不是 1：是, 
        #   icon_box_id = 头像框id,
        #   img_url_type=头像类型（1:可以修改2:不可修改）,
        #   is_new_account = 是否新注册玩家,
        #   is_second_login = 是否是第二次登录 1：是 2：不是,
        #   idcard = 身份证信息, 
        #   name = 玩家真实姓名,
        #   complete_app = 完整下载是否可以领奖 0-不可 1-可以,
        #   entered_rooms=[玩家进入过的房间id列表,用于判断首次进入]
        #   fish_guide_switch = bool类型，记录是否开启捕鱼新手引导
        # }
        openid 3 : string
        token 4 : string
        app_update_info 5 : string # 当版本不兼容时返回的更新信息,json格式
        # {"min_ver":"1.1.1", "max_ver":"1.1.9"} 
        account 6 : string #新的账号
        passwd  7 : string #新的密码
    }
}

.room_info {
    id 0 : integer
    name 1 : string
    can_enter 2: boolean
    unlocked 3: boolean
    start_time 4 : integer
    end_time 5 : integer
    is_open 6 : integer
    start_date 7 : integer
    end_date 8 : integer
    jackpot_score 9 : string
}

.private_table_info {
    id 0 : integer
    create_consume 1 : integer
    exist_time 2 : integer
    create_vip_limit 3 : integer
    create_gold_limit 4 : string
    create_energy_limit 5 : string
    join_vip_limit 6 : integer
    join_gold_limit 7 : string
    join_energy_limit 8 : string
    renew_consume 9 : integer
    consume_item_id 10 : integer
}

req_room_list 101 {
    request {}
    response {
        list 0 : *room_info
        p_table_cfg 1 : *private_table_info # 私人桌子配置
    }
}

    
.table_player {
    uid 0 : string
    chair_id 1 : integer
    gold 2 : string
    level 3 : integer
    gender 4 : integer
    nickname 5 : string
    img_url 6 : string
    diamond 7 : integer
    unlock_battery 8 : integer # 当前已经解锁了的最高的炮倍数
    using_cannon   9 : integer #正在使用的炮，是物品表的id
    using_skill_ids  10 : *integer # 当前正在使用的技能，id是技能对应的道具的id
    cannon_id_raise_weight 11  : integer # 使用加速卡(增加威力的卡)后，炮的id（对应物品表的物品id,如果值为0表示没有使用加速卡）
    cannon_power     12 : integer # 炮积累的能量
    using_cannon_multiple 13 : integer # 当前使用的炮倍数
    is_bankruptcy 14 : boolean # 是否破产了
    items 15 : *prop  # 玩家道具数量，用于魂石房间魂石数量显示
    account_id 16 : integer # 玩家的账号ID
    free_auto_fire_remain    17 : integer # 免费的自动发炮剩余时间
    pay_auto_fire_end        18 : string # 非免费的自动发炮截至时刻
    small_game_id 19 : integer # 玩家目前进行的小游戏ID
    machine_storm_cannon 20 : integer # 机械风暴使用的炮
    dizzy_time 21 : integer # 玩家眩晕到期时间
    slow_time 22 : integer # 玩家减速到期时间
    world_boss_rewarding 23 : boolean # 玩家是否处于世界boss状态
    icon_box_id 24 : integer #玩家头像框id
    battery_skill_energy 25 : integer #玩家炮台技能能量
    s_battery_skill_energy 26 : string #炮台技能能量string值
    in_boss_pay_lottery 27 : boolean # 玩家是否处于海王幸运抽奖
    pirate_status 30 : integer # 幽灵海盗状态const.pirate_status
}

room_sign_up 102 {
    request {
        room_id 0 : integer
        table_id 1 : integer
        ignore_table_id 2 : integer        # 不会坐下的桌子id
        table_type 3 : integer             # 桌子类型：0-普通桌子，1-私人桌子（默认普通桌子）
        private_id 4 : integer             # 私人桌子id
    }
    response {
        error_code 0 : integer
        players 1 : *table_player
        chair_id 2 : integer
        room_id 3 : integer
        frozen_end_time 4 : integer
        table_id 5 : integer
        table_status 6 : integer           # 桌子状态
        table_type 8 : integer             # 桌子类型
        room_slots_open 9 : boolean        # 拉霸机开关
        slots_star 10 : integer            # 拉霸机星星(废弃)
        room_slots_score 11 : integer      # 拉霸机房间积分
        room_slots_costs 12 : *integer     # 拉霸机花费积分(分成三个档次)
        room_pool 13 : string              # 彩金池
        room_slots_max_score 14 : integer  # 拉霸机累计最大积分
        private_id 15 : integer            # 私人桌子id
        p_table_expire_t 16 : integer      # 私人桌子过期时间
        creator_uid 17 : string           # 私人桌子创建者uid
    }
}

room_quit 103 {
    request {
        mark 0 : integer # response 里原样返回,辅助标识房间切换
    }
    response {
        error_code 0 : integer
        mark 1 : integer 
    }
}

.reach_cond {
    id 0 : integer
    num 1 : integer
}

.task_info {
    id 0 : integer
    status 1 : integer
    cond_list 2 : *reach_cond
}

.liveness_info {
    type 0 : integer # 1是日活跃度  2是周活跃度
    value 1 : integer # 活跃度值
    rewarded_record 2 : *integer # 已经领取过奖励的活跃奖励id
}
req_task_list 104 {
    request {}
    response {
        error_code 0 : integer
        error_msg 1 : string
        task_list 2 : *task_info  # 任务信息
        liveness 3 : *liveness_info # 活跃度信息
    }
}

req_task_reward 105 {
    request {
        task_id 0 : integer
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        task_id 2 : integer
        total_gold 3 : string # 总金币
        total_diamond 4 : integer # 总宝石
        next_main 5 : integer # 如果领取主线任务的奖励，则推送下一个主线任务的id，否则为0
    }
}

req_backpack_data 106 { # 请求背包数据
    response {
        error_code 0 : integer
        error_msg 1 : string
        props 2 : *prop
    }
}

.prop { # 道具
    id 0 : integer
    quantity 1 : integer
}

# 快递填写信息
.express_info_item {
    recv_name   0 : string # 收件名字
    phone       1 : string # 收件人手机号
    address     2 : string # 收件人地址
}

use_prop 107 { # 使用道具 
    request {
        id              0 : integer # 道具id
        quantity        1 : integer # 消耗道具数量
        buy             2 : integer # 1表示消耗钻石来购买道具
        test            3 : integer # 只查询可否使用，正常使用道具情况下需要设nil
        # 客户端判断到是快递实物道具，弹出填写地址窗口，玩家填写后，再请求这个协议并发送快递信息
        express_info    4 : express_info_item
    }
    response {
        error_code 0 : integer
        error_msg  1 : string
        props      2 : *prop # 使用道具之后的改变的道具
        id         3 : integer #使用的道具ID
    }
}

recycle_prop 108 { # 道具回收
    request {
        id 0 : integer 
        quantity 1 : integer 
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        reward 2 : *prop # 回收成功后，获取的奖励 
        total_gold 3: string 
        id 4 : integer # 回收成功后道具的id
        quantity 5 : integer # 回收成功后道具的数量
    }
}

gm 109 { # 客户端gm
    request {
        cmd 0 : string # sg 10000
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        help 2 : string # 当cmd == help 时返回所有支持的gm
        result 3 : string # json 格式;error_code=100000时popup 表示需要弹出的内容
        # {total_gold=123, total_diamond=123, total_lottery=123,
        #  popup= ''}
    }
}

.reward_info_day {
    day_seq 0 : integer #  第几天
    item    1 : prop    # 获得的物品和数量
}

req_lottery_list 110 { # 周签到转盘礼包列表(弃用)
    request {}
    response {
        error_code 0 : integer
        error_msg 1 : string
        gift_items 2 : *prop  # 每个礼包的物品
        is_seventh_lottery 3 : integer # 1表示连续7天签到抽奖，每天只要登陆游戏就一定会抽奖
        is_done_lottery_today 4 : integer # 1表示今天已经抽过奖了
        rewarded_record       5 : *reward_info_day   # 每天抽奖的记录
    }
}

req_do_lottery 111 { # 登陆签到抽奖(弃用)
    request {}
    response {
        error_code      0 : integer
        error_msg       1 : string
        lucky_item      2 : prop # 抽取到的物品和物品数量
        multiple        3 : integer # 奖励倍数
        pos_index       4 : integer # 抽到的物品在转盘上的位置的索引
        rewarded        5 : given_items # 奖励，有立刻装备的炮，客户端不要放入背包，V13开始用
    }
}

.victim {
    id 0 : integer
    tag_id 1 : integer
    score 2 : integer
    func_id 3 : integer # 特殊鱼死亡后触发的特殊网的功能id，需要判空
    net_id 4 : integer  # 特殊鱼死亡后触发的特殊网的网id，需要判空
    items 5 : *prop     # 掉落道具
    factor_list 6 : *integer # 特殊的大鱼死亡之后触发的翻倍显示序列
    func_param 7 : integer   # 特殊鱼死亡后触发的特殊网的功能参数
    slots_score 8 : integer  # 拉霸机积分
    crit_gold 9 : integer    # 暴击金币
    must_show 10 : *prop       # 掉落宝箱必定展示道具
    must_show_num 11 : integer # 掉落宝箱必定展示道具个数
    choose_show 12 : *prop     # 掉落宝箱填充展示道具
    reward_level 13 : integer  # 爆奖等级
    boss_lucky 14 : *prop      # 海王幸运抽奖奖励的道具
    small_game 15 : string     # boss触发小游戏奖励，json格式: 
                               # {
                               #    small_game_id = 1,--小游戏id : 1-小鱼快跑,2-抽奖爬梯,3-抽奖对决,4-翻牌抽奖
                               #    reward = {},    -- 奖励
                               #    game_msg = {},  -- 游戏信息
                               #    process = {},   -- 游戏流程
                               # }
}
fire 112 { # 发炮
    request {
        uid 0 : string # uid
        rot 1 : string # 转动角度
        bullet_id 2 : integer # id
        lock_fish_id 3 : integer # 如果使用了锁定技能，就带上被锁定的鱼
    }
}

.machine_storm { # 机械风暴 
    init 0 : boolean # 是否始化机械风暴
    silo_id 1 : integer # 炮台id
    time 2 : integer # 剩余时间 
    factor 3 : integer # 初始倍率
    add_time 4 : integer # 增加的时间 
    add_factor 5 : integer # 增加的倍数
}

fish_net 113 { # 网
    request {
        net_type 0 : integer    # 网类型 0-普通网 1-特殊网
        factor 1 : integer      # 翻倍
        fishes 2 : *victim      # 网中的鱼，只需要鱼的tag_id和id
        count 3 : integer       # 叠加网的数量
        func_id 4 : integer     # 特殊网使用的功能id
        net_id 5 : integer      # 特殊网使用的网id
    }
    response {
        error_code 0 : integer # 错误码
        uid 1 : string         # uid
        fishes 2 : *victim     # 死掉的鱼，可以带有victim里边的全部字段
        factor 3 : integer     # 翻倍
        silo_award 4 : integer # 炮的增益(要除以10，保留一位小数)
        total_gold 5 : string # 玩家总金币
        add_gold 6 : integer   # 额外加的金币
        machine_storm 7 : machine_storm # 机械风暴
        func_id 8 : integer     # 特殊网使用的功能id
        net_id 9 : integer      # 特殊网使用的网id
        total_exp 10 : integer  # 玩家经验
        invalid_tags 11 : *integer  # 非法的tag_id
        total_diamond 12 : integer  # 玩家总钻石
        gold_red_packet 13 : integer # 红包活动的累计消耗的金币
        room_slots_score 14 : integer   # 拉霸机房间积分
        bullet 15 : integer #玩家子弹数量(比赛房)
        battery_skill_energy 16 : integer #炮台技能能量
        hitting_fishes 17 : *victim     # 命中的鱼,可以带有victim里边的全部字段
        s_battery_skill_energy 18 : string #炮台技能能量string值
        sea_soul_score 19 : integer # 海魂积分
        jackpot_score 20 : string # 彩金积分
        pirate_hat_type 21 : integer # 击杀幽灵海盗后抽中的海盗帽类型const.pirate_hat_type
    }
}

.sign_in_multiple {
    day_seq 0 : integer # 第几日签到
    multiple 1 : integer # 这天签到的奖励倍数，倍数为0表示这天没有签到
}

req_new_sign_in_info 114 { # 打开界面，请求新手7日签到领奖信息
    request {}
    response {
        error_code 0 : integer
        error_msg 1 : string
        multiples 2 : *sign_in_multiple
    }
}

req_do_new_sign_in 115 { # 登陆签到领奖
    request {}
    response {
        error_code 0 : integer
        error_msg 1 : string
        multiple 2 : sign_in_multiple # 奖励倍数
    }
}

.forge_battery {
        multi_index 0           : integer # 炮倍数
        own_base_items 1        : *prop # 拥有的解锁下一个倍数需要的道具和道具数量
        own_extra_items 2       : *prop
}

req_upgrade_battery 116 { # 解锁炮台倍数
    request {
        use_extra_item 0  : integer # 1使用额外材料，增加成功率
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        unlock_multi_index 2 : integer # 成功解锁的倍数在配置表中的配置表ID字段
        show_forge_battery 3 : forge_battery # 显示锻造材料
        total_diamond      4 : integer # 总的钻石数
        total_gold         5 : string # 总金币
        use_extra_item     6 : integer # 1使用额外材料，增加成功率
        grow_reward        7 : *prop # 炮倍成长的奖励
    }
}

req_quick_task_reward 117 { # 一键领取所有当前可以领取的奖励
    request {
        task_type 0 : integer
    }
    response {
        error_code 0   : integer
        error_msg 1    : string
        task_type 2    : integer
        task_ids 3     : *integer # 这次领取了奖励的任务
        total_gold 4   : string
        total_diamond 5 : integer
    }
}

req_liveness_reward 118 { # 领取活跃度奖励
    request {
        reward_id 0     : integer
    }

    response {
        error_code 0     : integer
        error_msg 1      : string
        reward_id 2      : integer # 活跃奖励id，配置表中标识唯一一条记录的id
        reward_item 3    : prop    # 获得的奖励
        total_gold 4     : string
        total_diamond 5  : integer
    }
}

function_timer_start 119 { # 开始某个功能的倒计时
    request {
        func_id 0 : integer # 功能id
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        func_id 2 : integer # 功能id
    }
}

req_battery 120 { # 打开炮台升级界面
    request {
    }
    response {
        error_code 0            : integer
        error_msg 1             : string
        show_forge_battery 2    : forge_battery # 界面显示锻造材料
    }
}

.equipment { # 装备
    id 0 : integer # 道具id
    create_time 1 : integer # 创建时间 
    expire_time 2 : integer # 过期时间 
    is_use 3 : integer # 1 表示装备中， 0 表示当前没有装备
    use_skill_times 4 : integer # 炮台技能使用次数
}

get_user_equipment 121 { # 获取用户装备 
    request {
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        data 2 : *equipment
    }
}

switch_equipment 122 { # 切换装备
    request {
        from_id 0 : integer # 切换前的装备道具id (如果没有则不填)
        to_id 1 : integer # 切换后的装备道具id
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        from_id 2 : integer
        to_id 3 : integer
        equip 4 : equipment # 由道具变成了装备
        battery_skill_energy 5 : integer # 炮技能能量
        s_battery_skill_energy 6 : string #炮台技能能量string值
    }
}

req_gold_fish_lottery 123 { # 黄金鱼抽奖界面数据
    request {

    }
    response {
        error_code 0        : integer
        error_msg  1        : string
        gold_fish_score 2   : integer
        gold_fish_num 3     : integer
        energy_score    4   : integer # 魂石房 能量积分
    }
}

req_do_lottery_gold_fish 124 { # 黄金积分和魂石能量积分抽奖
    request {
    }

    response {
        error_code      0       : integer
        error_msg       1       : string
        type            2       : integer # 1表示免费抽奖 2表示付费抽奖
        reward_index    3       : integer # 被抽到的物品在转盘上的位置
        total_gold      4       : string # 总金币
        total_diamond   5       : integer # 总的宝石
        draw_type       6       : integer # 1 黄金积分抽奖 2 魂石能量积分抽奖
        level           7       : integer # 抽奖等级
    }
}

give_prop_2_others 125 { # 赠送道具给其它玩家
    request {
        account_id 0 : integer # 接收赠送的玩家账号id
        id 1 : integer # 道具id
        quantity 2: integer # 道具数量
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        id 2 : integer # 赠送成功的道具id
        quantity 3 : integer # 赠送成功的道具id
        total_remain_give_cnt 4 : integer # 今天赠送道具总次数剩余次数
        hunshi_remain_give_cnt 5 : integer # 今天赠送魂石剩余次数
    }
}

get_mail_list 126 { # 获取用户邮件列表
    request {
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        # 邮件列表用s2c 返回 mail_list 
    }
}

open_mail 127 { # 打开邮件
    request {
        guid 0 : string # 邮件唯一标识 
    }
    response {
        error_code 0 : integer
        error_msg 1 : string 
        guid 2 : string #
    }
}

take_mail_reward 128 { # 领取邮件奖励 
    request {
        guid 0 : string # 邮件唯一标识 
    }
    response {
        error_code 0    : integer
        error_msg 1     : string
        guid 2          : string # 邮件唯一标识 
        reward 3        : *prop # 领取成功的奖励(添加到背包中)
        total_gold 4    : string
        total_diamond 5 : integer
        total_lottery 6 : integer
        equip_list_active 7 : *integer # 立刻被使用了的装备，客户端只用它来做展示，不要将它加到背包中
    }
}

req_change_cannon_multiple 129 { # 请求切换当前使用的炮倍率
    request {
        multiple 0 : integer # 炮的倍率
    }

    response {
        error_code 0    : integer
        error_msg 1     : string
        multiple 2     : integer # 炮的倍率
    }
}

delete_mail 130 {
    request {
        guid 0 : string # 邮件唯一标识 
    }
    response {
        error_code 0    : integer
        error_msg 1     : string
        guid 2 : string # 邮件唯一标识 
    }
}

req_lock_fish 131 { # 锁定一条鱼
    request {
        tag_id 0 : integer #标志一条鱼的唯一id
    }
    response {
        error_code 0    : integer
        error_msg 1     : string
    }
}

eat_fish 132 {              # 吃鱼
    request {
        eat_id 0 : integer  # 被吃的鱼的tag_id
        tag_id 1 : integer  # 吃鱼的鱼的tag_id
    }
}

use_spec_bullet 133 {           # 使用弹头
    request {
        id 0 : integer          # 弹头id
        fishes 1 : *victim      # 炸到的鱼
    }
    response {
        error_code 0 : integer  # 错误码
        id 1 : integer          # 弹头id
        quantity 2 : integer    # 弹头剩余数量
        gold 3 : integer        # 获得的金币
        total_gold 4 : string  # 玩家总金币
        fishes 5 : *victim      # 死掉的鱼
    }
}

request_purchase 134 {	        # 请求购买
    request {
        mall_id 0 : integer     # 商城ID
        goods_id 1 : integer    # 商品ID
        count 2 : integer       # 数量
    }
    response {
        error_code 0 : integer      # 错误码
        items 1 : *prop             # 购买获得
        total_gold 2 : string       # 金币
        total_diamond 3 : integer   # 钻石
        mall_id 4 : integer         # 反馈给客户端的商城ID
        goods_id 5 : integer        # 商品ID
        count 6 : integer           # 数量
        extra 7 : string            # 订单号
        total_lottery 8 : integer     #兑换券数量
    }
}

quick_sign_up 135 {                 # 快速进入房间
    request {}
    response {
        error_code 0 : integer
        players 1 : *table_player
        chair_id 2 : integer
        room_id 3 : integer
        frozen_end_time 4 : integer
        table_id 5 : integer
        table_status 6 : integer           # 桌子状态
        table_type 8 : integer             # 桌子类型
        room_slots_open 9 : boolean        # 拉霸机开关
        room_slots_score 11 : integer      # 拉霸机房间积分
        room_slots_costs 12 : *integer     # 拉霸机花费积分(分成三个档次)
        room_pool 13 : string              # 彩金池
        room_slots_max_score 14 : integer  # 拉霸机累计最大积分
        private_id 15 : integer             # 私人桌子id
        p_table_expire_t 16 : integer      # 私人桌子过期时间
    }
}

set_activity_read 136 {		# 将活动标记为已读
	request {
		guid 0 : integer	# 活动ID
	}
}

.sand_task_record {
    select_task 0 : task_info
    unselect_task_id 1 : integer
}

req_sand_task_info 137 { # 沙滩派对任务
    request {
    }
    response {
        error_code 0 : integer  # 错误码
        task_record 1 : *sand_task_record  # 之前已经完成的任务记录
        today_received 2 : integer # 0表示今天还没有选择任务，1表示今天已选择任务了
        select_tasks 3   : *integer # 这次可以选择的任务
        cannon_reward 4  : *integer # [3,7]表示已经领取了完成累计3天任务的炮，领取了完成累计7天任务的炮
    }
}

req_do_select_sand_task 138 { # 选择一个任务
    request {
        select_task_id 0 : integer
    }

    response {
        error_code 0 : integer  # 错误码
        select_task_id    1 : integer # 任务id
        day_seq           2 : integer # 领取了第day_seq的任务
    }
}

req_sand_task_reward 139 {
    request {
        day_seq 0 : integer # 领取第几天的奖励
    }

    response {
        error_code 0 : integer  # 错误码
        day_seq    1 : integer
        task_id    2 : integer
        total_gold 3 : string   # 总金币
        total_diamond 4 : integer # 总宝石
    }
}

req_cannon_reward 140 {
    request {
        days 0 : integer # 领取累计完成days天的奖励
    }

    response {
        error_code 0 : integer  # 错误码
        days       1 : integer
        given_cannon  2 : integer # 表示奖励的炮，given_cannon是炮在道具表的id
    }
}


req_take_gift 141 {				# 请求领取礼包
    request {
        gid 0 : integer			# 礼包ID
        options 1 : string      # 额外参数: 对于组合礼包来说, "1,2,3", 意味着领取下标为"1,2,3"的外奖励
    }
    response {
        error_code 0 : integer		# 错误码
        gid 1 : integer             # 礼包ID
        pos 2 : integer             # 礼包触发位置
		extra 3 : string			# 订单号
        total_gold 4 : string		# 总金币
        total_diamond 5 : integer	# 总钻石
        items 6 : *prop             # 变更了的物品列表
    }
}

req_gift 142 {  # 请求礼包
    request {
        pos 0 : integer
    }
    response {
        error_code 0 : integer # 错误码
        pos 1 : integer # 礼包触点
        count 2 : integer # 数量
    }
}

request_update_rookie 143 {			# 请求更新新手进度
	request {
		value 0 : integer			# 新手进度
	}
}

.given_items {
    prop_items 0 : *prop  # 给予的道具 都需要添加到背包中（包括没有激活的炮）
    equip_list_active 1 : *integer # 立刻被使用了的装备，客户端只用它来做展示，不要将它加到背包中
    express_goods 2 : *prop  # 快递的实物
	real_cards_prop 3: *prop # 实物卡id（例如物品表中的京东卡id，客户端表现，不要添加到背包）
}

req_cd_key_reward 144 { # 礼包码奖励
    request {
        key_code 0 : string
    }

    response {
		error_code      0   : integer		# 错误码
        rewarded        1   :  given_items
        total_diamond   2   : integer
        total_gold      3   : string
    }
}

request_bankrupt 145 {  # 申请破产
    request {
        is_take 0 : integer         # 是否领取
    }
    response {
        error_code 0 : integer      # 错误码
        break_times 1 : integer     # 破产次数
        timeout 2 : integer         # 需要等待时间
        gold_amount 3 : integer     # 救济金数量
        total_gold  4 : string      # 金币数量
        left_times 5 : integer      # 剩余可领取次数
    }
}

req_server_time 146 { # 请求服务器时间
    request {
        client_time 0 : integer # 客户端时间
        client_time_s 1 : string # 客户端时间
    }

    response {
        error_code 0 : integer
        client_time 1 : integer
        server_time 2 : integer
        client_time_s 3 : string
        sys_time 4 : string         # 服务器时间，带小数，字符串
    }
}

bomb_fish_click 147 {               # 玩家点击爆炸河豚
    request {
        tag_id 0 : integer          # tag_id
        status 1 : integer          # 状态
    }
}

get_fast_login_account 148 { # 快速登陆方式前获取的随机账号
    request {
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        openid 2 : string # 成功时返回的随机openid
        token 3: string
    }
}

sync_machine_storm_gold 149 { # 同步机械风暴爆金
    request {
        gold 0 : integer # 爆金数量
    }
}

update_user_bio 150 { # 更新玩家简介信息
    request {
        signature 0 : string # 个性签名
    }
    response {
        error_code 0 : integer 
    }
}

.user_bio {
    account_id 0      : integer #  账号id
    nickname 1        : string # 昵称
    img_url 2         : string # 头像
    gender 3          : integer # 性别
    gold 4            : string  # 金币
    diamond 5         : integer # 钻石
    level 6           : integer # 等级
    vip 7             : integer # vip
    signature 8       : string # 个性签名
    cannon_multiple 9 : integer # 炮倍率
    icon_box_id 10    : integer # 头像框id
    position 11       : integer # 玩家的公会职位
}

get_user_bio 151 { # 查询某个玩家的个人信息
    request {
        account_id 0 : integer #  账号id
    }
    response {
        error_code 0 : integer
        user_bio 1 : user_bio
    }
}

# 兑换信息
.item_exchange {
    id 0 : integer # 兑换项id（玩家进行兑换，给服务器发送这个id）
    name 1 : string # 名字
    consume_lottery 2 : integer # 消耗的奖券
    remain_quantity 3 : integer # 剩余可以兑换的数量
    recommended     4 : integer # 1表示推荐
    tips_icon       5 : integer # 0表示不显示，1 +50%  2热销 3超值 4双倍 5折扣 6新
    icon            6 : string  # 图标
    consume_type    7 : integer # 消耗的券的类型  4是奖券  106是红包券 204是人民币
    reward_type     8 : integer # 1 游戏道具 2 话费卡(兑换话费功能用)
    item_list       9 : *prop   # 礼包的物品列表(兑换话费功能用)
    item_desc       10 : string # 描述
    ex_day_in_week  11 : *integer # [1,3]表示星期一和星期三才能兑换
    show_type       12 : integer # 1 商城兑换 2 vip兑换 3 龙珠许愿 4 充50送50
    mult_consume    13 : *prop # show_type为3的使用，消耗多个道具
    pos             14 : integer # 显示位置，龙珠许愿用
    is_need_address 15 : integer # 1需要先填写快递邮件地址 0不需要
    vip_level       16 : integer # vip登记大于或等于vip_level才可兑换
    end_time        17 : integer # 限时商品，这是结束时刻
    corner_mark_name         18 : string  # 角标名称
    corner_mark_name_colour  19 : string  # 角标颜色（现在是数字，只改变底色，以后可能改为url）
    corner_mark_id           20 : integer # 角标ID
    level           21 : integer # 玩家等级
    sort            22 : integer # 排序字段（每个区的商品排序字段，除推荐区）
    sort_recommend  23 : integer # 推荐排序值（推荐区商品是客户端从各个区找到角标为推荐的商品，然后集中显示，所以需要客户端自己排序）
    logic_type      24 : integer # 是3，道具集合，多选一，当玩家点击弹出窗口，展示item_list中所有道具，让玩家点击选择
    bind_phone      25 : integer # 红包兑换，1绑定手机号 0 不用绑定
}


.exchange_tab {
    tab_id          0 : integer # 页签ID
    tab_sort        1 : integer # 页签排序值
    tab_name        2 : string  # 页签名
    items           3 : *item_exchange # 这个页签的所有兑换项
    tab_name_colour 4 : string  # 页签名颜色
    end_time_show   5 : string  # 显示结束时间（如果不为空，则显示倒计时）
}

req_mall_exchange_info 152 { # 请求商城兑换信息
    request {
        show_type       0 : integer # 显示的ui类型 看const.mall_exchange.show_type 1商城兑换 2vip兑换 3龙珠许愿兑换
        start_idx       1 : integer # 记录的页索引，每次下发30条记录，第一次是1，第一页，第二次是2，第二页
    }
    response {
        error_code      0 : integer
        items           1 : *item_exchange    # 所有兑换选项的信息(贵族兑换，龙珠许愿，充50送50)
        show_type       2 : integer           # 显示的ui类型 1商城兑换 2vip兑换 3 龙珠许愿 4 充50送50
        exchange_tabs   3 : *exchange_tab     # 兑换商城
        start_idx       4 : integer           # 记录的页索引，每次下发30条记录，第一次是1，第一页，第二次是2，第二页
        send_last       5 : integer           # 1表示已经发送了最后一条，客户端不用再请求
    }
}

req_exchange_mall 153 { # 兑换商城的商品
    request {
        id                   0 : integer # 兑换项id
        prop_id_optional     1 : integer # 商品的logic_type为3，是道具集合，玩家从多个道具中选择一个，发送选中的道具id
    }
    response {
        error_code      0 : integer
        get_real_item   1 : integer # 物品类型 5 实物卡卡密 19 快递实物 11为游戏道具（装备和道具）
        rewarded        2 : given_items
        total_gold      3 : string
        total_diamond   4 : integer
        total_lottery   5 : integer
        id              6 : integer # 兑换项id
        consume_type    7 : integer # 消耗的道具的类型
        order_number    8 : string  # 使用人民币购买会有订单号（consume_type是204代表人民币）
        show_type       9 : integer # 1 商城兑换 2 vip兑换 3 龙珠许愿 4 充50送50
        prop_id_optional  10 : integer # 商品的logic_type为3，是道具集合，玩家从多个道具中选择一个，返回请求时发送选中的道具id
    }
}

req_mall_info 154 { # 请求商城信息
    request {
        mall_type 0 : integer   # 请求的商城
    }
}

.newbie_guide_step {
    id 0 : integer # 引导id
    count 1 : integer # 引导数量
}

get_newbie_guide_progress 155 { # 获取新手引导进度
    request {}
    response {
        error_code 0 : integer
        progress 1 : *newbie_guide_step
    }
}

set_newbie_guide_step 156 { # 设置新手引导
    request {
        id 0 : integer # 引导id
    }
    response {
        error_code 0 : integer  # 错误码
        props 1 : *prop         # 奖励道具
    }
}


.recd_exchanged {
    name 0 : string # 名字
    lottery 1 : integer # 消耗的奖券
    icon 2 : string # 图标
    time 3 : integer #兑换时间
}

req_user_exchanged_info 157 {
    request {
    }

    response {
        error_code 0 : integer
        recd_list 1 : *recd_exchanged # 兑换记录列表
    }
}

req_rank_info 158 {             # 请求排行榜信息
    request {
        rank_type 0 : integer   # 排行榜类型：1-魂石榜 2-金币榜 3-活动日榜 4-活动周榜 5-活动月榜
    }
    response {
        error_code 0 : integer
        rank_type 1 : integer   # 排行榜类型
        score 2 : string        # 自己的分数
        user_rank 3 : integer   # 自己的排名：没有排名或者不入榜 -1
        turn 4 : integer        # 排行榜轮次
        award 5 : boolean       # 排行榜是否发奖
    }
}

req_payment_order 159 { # 请求签名后的订单信息
    request {
        pay_sdk_type 0 : integer # 支付的SDK 类型 const.pay_sdk_type
        out_trade_no 1 : string # 预创建的订单号(在业务模块里返回给前端了)
        pay_mode 2 : integer # 支付模式 const.pay_mode
        extra 3 : string # json 格式，额外字段 
                # {"pay_platform":const.pay_platform, "clinet_ip":"127.0.0.1"}
    }
    response {
        error_code 0 : integer
        order_info 1 : string # 根据pay_sdk_type 返回生成订单需要的参数(json)
    }
}

req_monthly_card_ui_data 160 { # 请求月卡界面数据
    request {
    }
    response {
        error_code 0 : integer
        end_time 1 : string # 领取的截止日期，秒数
        today_received 2 : integer # 1表示今天已经领取了，0表示还没领取
        monthly_card_type 3 : integer # 月卡类型 0 老版月卡 1 三十天 2 七天
        used_flag     4 : integer # 是否已经用过免费月卡 0 代表 无 1 代表用过
        remain_free_time     5 : integer #免费自动发炮剩余时间
        pay_auto_fire_end     6 : string #非免费的自动发炮截至时刻
    }
}

req_receive_monthly_card 161 { # 领取月卡奖励
    request {
    }
    response {
        error_code 0 : integer
        reward_items 1 : *prop
        total_diamond 2 : integer
        total_gold 3 : string
        
    }
}

req_buy_monthly_card 162 { # 请求购买月卡
    request {
        card_type   0 : integer #1 三十天 2 七天
    }

    response {
        error_code 0 : integer
        order_number 1 : string #订单号
        card_type    2 : integer#1 三十天 2 七天
    }
}

req_catch_fish_expert_info 163 { # 捕鱼达人
    request {
    }
    response {
        error_code 0 : integer
        number  1 : integer # 已经捕获的鱼的数量
        rewarded 2 : *integer # 已经领取过的奖励（{1, 5}表示已经领取了任务列表的第一个任务和第五个任务的奖励）
        start_time 3 : integer # 活动开始时间
        end_time 4 : integer # 活动结束时间
    }
}

req_reward_catch_fish_expert 164 { # 请求领取捕鱼达人的奖励
    request {
        index 0 : integer # 任务在任务列表上的索引
    }

    response {
        error_code 0 : integer
        index 1 : integer
        total_diamond 2 : integer
        total_gold 3 : string
        rewarded 4 : given_items
    }
}

req_need_pop_interface 165 { # 请求活动在现在需要弹出窗口的活动
    request {

    }
    response {
        error_code 0 : integer
        activity_id_list 1 : *integer
    }
}

.activity_tab { #活动选项卡
    id 0            : integer
    name 1          : string
    tag 2           : integer   # 1 热门 2 新 3 限时
    readever 3      : integer   # 1表示已经打开过这个活动的UI了
    style 4         : integer   # 类型 1精彩活动 2游戏公告
    close_rooms 5   : *integer  # 这些房间不开启这个活动（龙珠许愿）
    sub_title   6   : string    # 子标题
    start_time      7   : integer # 开始时间
    end_time        8   : integer # 结束时间
    show_start_time 9   : integer # 展示开始时间
    show_end_time   10  : integer # 展示结束时间
    image_src       11  : string  # 活动配置图片地址
    in_list         12  : integer # 是否显示在活动列表
}

req_activity_tab_list 166 { # 请求活动列表
    request {
        style 0 : integer # 类型 1精彩活动 2游戏公告
        ac_id 1 : integer # 活动ID（不发style，发ac_id，只请求这个活动的配置数据）
    }
    response {
        error_code 0 : integer
        activities 1 : *activity_tab
    }
}

req_click_pop_interface 167 { # 点击了弹出的活动的界面
    request {
        activity_id 0 : integer
    }
}

req_vdaily_reward 168 {  # VIP每日奖励领取
    request {
        method 0 : string # 方法 gold: 金币补齐, prop: 领取道具 view: 查看领取
    }
    response {
        error_code 0 : integer  # 错误码
        method 1 : string
        total_gold 2 : string   # 总金币
        total_diamond 3 : integer # 总钻石
        rewards 4 : *prop   # 物品奖励
        next_gold 5 : integer   # 下一个等级的补足金币
        vip 6 : integer # 玩家当前的vip等级
    }
}

func_penetration_shoot 169 {        # 发射穿透弹
    request {
        net_id 0 : integer          # net_id
        rot 1 : string              # 转动角度
    }
    response {
        error_code 0 : integer      # 错误码
    }
}

req_room_info 170 {                 # 重新请求房间信息，会返回同桌信息，并推送刷鱼信息
    request {}
    response {
        players 0 : *table_player   # 同桌信息
    }
}

req_mark_gift 171 { # 请求标记礼包
    request {
        gid 0 : integer # 礼包ID
    }
}

req_today_give_prop_info 172 { # 今天赠送道具信息
    request {}
    response {
        error_code 0 : integer 
        total_remain_give_cnt 1 : integer # 今天赠送道具总次数剩余次数
        hunshi_remain_give_cnt 2 : integer # 今天赠送魂石剩余次数
    }
}

req_open_backpack 173 { # 打开背包  服务端检查并删除过期的装备 如果删除了装备会通过push_changed_equipment推送
    request {

    }
}


.redpack_exch_activity_info { #红包兑换(人人100元界面配置信息)
    id         0  : integer #标识ID 点击后发送 req_red_packet_exchange_info 获取兑换的具体配置
    icon       1  : string  #点击配置的奖励图标信息
    fare_value 2 : integer #兑换所需红包券价值
}

req_common_activity_info 174 {
    request {
        activity_id 0 : integer # 活动id
    }
    response {
        error_code 0 : integer
        activity_id 1 : integer # 活动id
        quantity  2 : integer # 已经达成的数量
        rewarded 3 : *integer # 已经领取过的奖励（{1, 5}表示已经领取了配置表中的id为1和5的记录的奖励）
        start_time 4 : integer # 活动开始时间
        end_time 5 : integer # 活动结束时间
        circle_time 6 : integer # 循环时间（魂石活动 客户端显示到界面）
        start_daily 7 : integer # 每日开启时间
        end_daily   8 : integer # 每日结束时间
        curr_stage  9 : integer # 当前期数
        next_reward_time   10 : integer # 下次可以领取奖励的最早时间（每日分享）
        red_packet_exchange 11 : *redpack_exch_activity_info ##红包兑换(人人100元界面配置信息) 有多个就显示多个奖励信息
    }
}

req_common_activity_reward 175 { # 请求领取奖励
    request {
        activity_id 0 : integer # 活动id
        index 1 : integer # 配置表上的id
        award 2 : *prop #如果是多选奖励/上行选择得道具ID
    }

    response {
        error_code 0 : integer
        activity_id 1 : integer
        index 2 : integer
        given_items 3 : *prop  # 给予的道具 都需要添加到背包中（包括没有激活的炮）
        given_equip_active 4 : *integer # 立刻被使用了的装备，客户端只用它来做展示，不要将它加到背包中
        total_diamond 5 : integer
        total_gold 6 : string
        rewarded_all 7 : integer # 1领取完所有的奖励，隐藏按钮
    }
}

.ninja_card {               # 忍者游戏卡牌
    id 1 : integer          # 卡牌类型
    extra 2 : integer       # 额外字段
}

req_ninja_uncover 176 {                 # 请求翻牌
    request {
        index       0 : integer         # 下标
    }
    response {
        error_code  0 : integer         # 错误码
        index       1 : integer         # 下标
        cards       2 : *ninja_card     # 卡片内容
        round       3 : integer         # 回合数
        gold        4 : integer         # 金池金币数额
        max_score   5 : integer         # 下一个回合能获得最大分数
        nextdata    6 : *ninja_card     # 下一个回合的卡片显示
    }
}

# 成长任务信息
.grow_up_task_info {
    task_id 0       : integer # 任务id
    completed_num 1 : integer # 完成数量
    status 2        : integer # 任务状态{wait_complete = 1, wait_reward = 2, already_reward = 3}
    day_seq 3       : integer # 第几天
}

# 客户端说如果是新号在客户端打开主界面还没有收到返回消息，主界面不能显示这个活动的图标，改为主动推送的协议push_grow_up_activity
req_grow_up_activity 177 {
    request {
    }

    response {
        error_code 0        : integer
        create_time 1       : integer       # 玩家账号的注册时间
        total_score 2       : integer       # 积分
        task_list 3         : *grow_up_task_info # 任务
        score_rewarded 4    : *integer      # 领取奖励的记录
    }
}

req_grow_up_task_reward 178 {
    request {
        task_id 0 : integer
    }

    response {
        error_code 0 : integer
        task_id 1 : integer
        rewarded 2 : given_items
        total_score 3    : integer # 积分
        total_diamond 4 : integer
        total_gold 5 : string
        rewarded_all 6 : integer # 1领取完所有的奖励，隐藏按钮
    }
}

#不用了，走req_common_activity_reward
#req_grow_up_score_reward 179 {
#    request {
#        index 0 : integer # 配置表上的id
#    }

#    response {
#        error_code 0 : integer
#        index 1 : integer
#        rewarded 2 : given_items
#        total_diamond 3 : integer
#        total_gold 4 : string
#    }
#}

req_last_rank_info 180 {        # 请求上一次排行榜信息
    request {
        rank_type 0 : integer   # 排行榜类型：1-魂石榜 2-金币榜 3-活动日榜 4-活动周榜 5-活动月榜
    }
    response {
        error_code 0 : integer
        rank_type 1 : integer   # 排行榜类型
        score 2 : string        # 自己的分数
        user_rank 3 : integer   # 自己的排名：没有排名或者不入榜 -1
        turn 4 : integer        # 排行榜轮次
    }
}


room_energy_exchange 181 {              # 能量兑换
    request {
        itemid 0 : integer              # 道具id
        count 1 : integer               # 道具数量
        exchange_type 2 : integer       # 兑换类型
    }
    response {
        error_code 0 : integer
        energy 1 : string               # 兑换后能量
        itemid 2 : integer              # 道具id
        count 3 : integer               # 道具数量
        exchange_type 4 : integer       # 兑换类型
        exchange_count  5 : integer     # 当天累积兑换的能量总量
        s_exchange_count  6 : string    # 当天累积兑换的能量总量
    }
}

req_energy_factor_unlock 182 {          # 解锁能量房炮台解锁
    request {
        use_extra_item 0  : integer     # 1使用额外材料，增加成功率
    }
    response {
        error_code 0 : integer
        unlock_index 1 : integer        # 成功解锁的倍数在配置表中的配置表ID字段
        energy_factor 2 : integer       # 倍数
        props 3 : *prop                 # 同步道具数量
        total_diamond 4 : integer       # 总的钻石数
        total_gold 5 : string           # 总金币
    }
}

req_red_packet_reward 183 {
    request {
    }

    response {
        error_code 0       : integer
        red_packet_value 1 : integer #当前累计的红包的值
        random_index     2 : integer #随机到的红包在列表中的索引号
        cosumed_gold     3 : integer #剩余的已经消耗的金币
    }
}

.rank_config {
    id 0 : integer          # 排行榜id
    kill_fish 1 : integer   # 分数计算类型：0-捕鱼积分 1-目标鱼条数 2-目标鱼积分
    targets 2 : *integer    # 目标
}

req_rank_config 184 {       # 请求排行榜配置信息
    request {}
    response {
        config 0 : *rank_config
    }
}


.redpack_exchange_item {
    id          0 : integer #兑换ID兑换带该ID上行
    name        1 : string  #兑换物品名称
    icon        2 : string  #兑换物品图标信息
    reward_type 3 : integer #兑换商品类型 1:游戏内道具 2:实物道具
    reward      4 : *prop  #兑换后得到的奖励信息
    min_vip     5 : integer #最小VIP等级
    bind_phone  6 : integer #是否需要绑定电话后才能领取奖励 1:是 0:否
}

req_red_packet_exchange_info 185 {
    request {
        value 0 : integer # 配置表的ui_type字段
    }
    response {
        error_code 0 : integer
        value      1 : integer
        items      2 : *item_exchange # 所有兑换选项的信息
    }
}

req_red_packet_exchange 186 {
    request {
        exchange_id 0 : integer # 配置表的兑换id
    }

    response {
        error_code          0 : integer
        exchange_id         1 : integer
        is_tel_fare         2 : integer # 1 兑换了话费卡 0 非话费卡(通过邮件发放)
        value               3 : integer # 兑换的话费卡或礼包的价值
        red_packet_value    4 : integer # 当前剩余的红包
        exchanged_all       5 : boolean # true 兑换完所有 false 没有兑换完所有奖励
    }
}

bind_phone_number 187 { # 绑定手机号
    request {
        phone_number 0 : string # 手机号
        code 1 : string # 短信验证码
    }
    response {
        error_code 0 : integer 
        error_msg 1 : string
    }
}

modify_nickname 188 {
    request {
        cost_type 0 : integer # 消耗类型 1 表示道具， 2 表示钻石 (const.cost_type)
        new_nickname 1 : string # 新昵称
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        total_diamond 2 : integer  
        cost_diamond 3 : integer # 消耗的钻石
        cost_prop 4 : prop # 消耗的道具 
        new_nickname 5 : string # 成功后会返回
        count 6 : integer #修改次数
    }
}

# 任务信息
.new_task_info {
    task_id 0       : integer # 任务id
    completed_num 1 : integer # 完成数量
    status 2        : integer # 任务状态{wait_complete = 1, wait_reward = 2, already_reward = 3}
}

req_fish_expert 189 {
    request {

    }
    response {
        error_code 0 : integer
        task_list 1 : *new_task_info
        start_time 2 : integer
        end_time 3 : integer
    }
}

req_fish_expert_reward 190 {
    request {
        task_id 0 : integer
    }

    response {
        error_code 0 : integer
        task_id 1 : integer
        rewarded 2 : given_items
        total_diamond 3 : integer
        total_gold 4 : integer
        total_gold_s 5 : string  #保留上边的int 用string替代
    }
}

send_sms_verification_code 191 { # 发送短信验证码
    request {
        phone_number 0 : string # 手机号
    }
    response {
        error_code 0 : integer
        error_msg 1 : string 
    }
}

req_mobile_package 192 { # 请求对应移动端安装包的信息(PC版本)
    request {
        channel_id 0 : string # 客户端的渠道号
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        url 2 : string # 安装包的下载链接
    }
}


req_energy_rank_info 193 {      # 请求排行榜信息
    request {}
    response {
        error_code 0 : integer
        score 1 : string        # 自己的分数
        user_rank 2 : integer   # 自己的排名：没有排名或者不入榜 -1
    }
}

req_last_energy_rank_info 194 { # 请求排行榜信息
    request {}
    response {
        error_code 0 : integer
        score 1 : string        # 自己的分数
        user_rank 2 : integer   # 自己的排名：没有排名或者不入榜 -1
    }
}

req_click_mall_info 195 { # 点击商城按钮后的数据
    request {}
    response {
        error_code 0 : integer
        vip_show_vip_exchange 1 : integer # 显示vip兑换界面的vip等级要求
    }
}

unbind_phone_number 196 { # 解绑手机号
    request {
        phone_number 0 : string # 解绑的手机号
        code 1 : string # 短信验证码
    }
    response {
        error_code 0 : integer 
        error_msg 1 : string
    }
}

.daily_share {
    share_num 0 : integer       # 分享次数
    rewards   1 : *prop         # 奖励
    summary   2 : string        # 任务概述
    interval  3 : integer       # 两次分享的间隔时间，少于这个时间没有奖励
}

.cond {
    id              0 : integer # 条件id
    quantity        1 : integer # 数量
    para            2 : *integer # 参数
    para_range      3 : integer # 参数
}

.invite_task {
    id                  0 : integer         # id
    simple              1 : string          # 任务名称
    simple1             2 : string          # 任务名称1
    complete_condition  3 : cond           # 完成条件
    rewards             4 : *prop           # 奖励
}

.invite_bind {
    id              0 : integer    # 记录ID
    inv_rewards     1 : *prop      # 邀请人奖励道具
    inved_rewards   2 : *prop      # 被邀请人奖励道具
}

.exchange_rcd {
    id              0 : integer
    name            1 : string # 名称
    consume_item    2 : *prop  #消耗道具
    exchange_item   3 : *prop  #兑换到道具
    exchange_count  4 : integer #最大兑换次数
    icon            5 : string #图片
    item_type       6 : integer # 奖励类型 5游戏道具 11卡密 19为实物
}

.act_stage_comm {
    stage               0 : integer     # 期数
    pic                 1 : string      # 主题图品
    name                2 : string      # 活动名，打开活动界面，左边按钮的名字
    start_time          3 : integer     # 活动开始时间（多期轮换，每一期的开始时间都不同）
    end_time            4 : integer     # 活动结束时间（多期轮换，每一期的结束时间都不同）
}

.new_fish_item {
    id                  0 : integer
    simple              1 : string      # 任务名称
    simple1             2 : string      # 任务名称1
    complete_condition  3 : cond        # 完成条件
    rewards             4 : *prop       # 奖励
}

.new_fish_stage {
    stage_info          0 : act_stage_comm
    new_fish_items      1 : *new_fish_item
}

.accu_rechar_item {
    id              0 : integer # ID 
    recharge_money  1 : integer # 充值金额
    rewards         2 : *prop   # 奖励
    summary         3 : string  # 任务概述
    note2           4 : string  # 奖励2描述
    note3           5 : string  # 奖励3描述
}

.accu_rechar_stage {
    stage_info          0 : act_stage_comm
    accu_rechar_items   1 : *accu_rechar_item
}

.lucky_purch_item {
    id              0 : integer
    stage           1 : string # 期数
    name            2 : string
    rewards         3 : *prop   # 中奖者的奖励
    req_qty         4 : integer # 购买数量小于req_qty则不能开奖
    consume_type    5 : integer # 消耗类型
    valid_time      6 : integer # 单位：分钟，购买开始后，达到购买量就立刻开奖，过了valid_time时间还没有买够就不能开奖
    show_tab        7 : integer # 页签id，根据id到页签表tab_cfg找到页签名和页签颜色
    min_lottery     8 : integer # 购买后，奖券不少于min_lottery才能购买
    min_vip         9 : integer # vip大于或等于min_vip才能购买
    corner_mark_id  10: integer # 角标
    min_vip_show    11: integer # vip大于或等于min_vip_show才能显示
    icon            12: string  # 展示的图片
}

.fun_task_rcd {
    id                  0 : integer
    type                1 : integer # 1新手 2捕鱼成长 3贵族成长
    close               2 : integer # 1关闭 0开放
    simple              3 : string  # 任务名称
    simple1             4 : string  # 任务名称1
    complete_condition  5 : cond   # 完成条件
    rewards             6 : *prop   # 奖励
    jump                7 : integer # 跳转id
    jump_close          8 : integer # 关闭跳转 1开 0关
}

.conch_item {
    id                      1 : integer # 配置表记录ID
    rank_id                 2 : integer # 排名
    rank_id_url             3 : string  # rank_id对应的图片，即一等奖图片 二等奖图片
    rank_name               4 : string  # 奖项名字
    reward                  5 : prop   # 奖励
    type_qty_jackpot        6 : integer # 池子数量的计算方式，1使用比率和池子值计算 2配置的池子奖励数量
    reward_qty_jackpot      7 : string #池子奖励的数量，不根据比率计算数量
    reward_rate_jackpot     8 : integer # 池子奖励，数量占池子数的万分比
    url_jackpot_beach       9 : string # 在海滩页签，池子展示的图片
    pay_quota               10 : integer #付费中奖个数
    free_quota              11 : integer #免费中奖个数
    mix_quota               12 : integer #免费和付费中奖个数
    free_reward_id_jackpot  13 : integer # 池子奖励id，免费抽奖
    pay_reward_id_jackpot   14 : integer # 池子奖励id，付费抽奖
    mix_reward_id_jackpot   15 : integer # 池子奖励id，混合抽奖
    select_reward_id_jackpot 16 : integer # 池子奖励，可选择的另一个奖励id
    rate_select_reward       17 : string # 选择另外一个奖励，数量比例(浮点型，客户端自己转换)
}

.conch_stage {
    stage_info          0 : act_stage_comm
    conch_items         1 : *conch_item
}

req_activity_cfg 197 {#请求活动配置表
    request {
        ac_id 0 : integer #活动id
    }

    response {
        error_code          0 : integer
        ac_id               1 : integer         # 活动id
        daily_share_cfg     2 : *daily_share    # 每日分享配置表信息
        invite_task_cfg     3 : *invite_task    # 邀请任务
        invite_bind_cfg     4 : *invite_bind   	# 邀请绑定奖励
        exchange_item_cfg   5 : *exchange_rcd   # 限时兑换
        new_fish_expert_cfg 6 : new_fish_stage # 当前这一期的新捕鱼达人
        lucky_purch_cfg     7 : *lucky_purch_item # 幸运购
        accu_recharge_cfg   8 : accu_rechar_stage # 累计充值配置
        fun_task_cfg        9 : *fun_task_rcd    # 基金任务
        conch_reward_cfg    10: conch_stage      # 海螺活动海滩配置表的一期数据
    }
}

req_com_daily_share 198 {#完成了一次每日分享
    request {
    }

    response {
        error_code      0 : integer
        rewarded        1 : integer # 1 获得了奖励 0没有奖励
        rewarded_num    2 : integer # 已经领取奖励的次数
        next_time       3 : integer # 下次能领取奖励的最早时间，如果所有次数都领完了，为nil
    }
}

user_feedback 199 { # 用户反馈
    request {
        contact 0 : string # 联系方式
        type 1    : integer # 反馈类型
        detail 2  : string # 反馈详情
    }
    response {
        error_code 0 : integer 
        error_msg 1 : string
    }
}

req_write_inviter 200 {
    request {
        inv_acc_id 0 : integer # 邀请人账号id
    }

    response {
        error_code      0 : integer
    }
}

.inv_info {
    uid     0 : string # 邀请人uid
    name    1 : string # 邀请人名字
}

.lucky_purch {
    id              0 : integer # 购买id
    purched_num     1 : integer # 总的购买数量
    draw_time       2 : integer # 开奖时刻
    my_purched_num  3 : integer # 这个玩家已经购买的数量
    status          4 : integer # 1还没开始(下一期开) 2抢购中 3正在发奖  4已经发奖
    stage           5 : string # 期数
}

# 海螺中奖名单
.conch_draw_item {
    id                  0 : integer # 海螺配置表的记录id，根据id找到奖项名,找到第二个奖励，池子奖励的奖励id
    account_id          1 : integer # 中奖者账号id（客户端比较account_id，如果等于自己的账号id，则是自己的中奖号码）
    winner_name         2 : string  # 中奖者名字
    img_url             3 : string  # 中奖者头像
    number              4 : string  # 中奖号码
    reward_qty_jackpot  5 : integer # 池子奖励数量
    vip                 6 : integer # vip等级
    had_num_conch       7 : integer # 中奖者拥有的海螺号码的数量
    icon_box_id         8 : integer # 头像框id
}

.main_interface_conch {
    value_jackpot           0 : string # 池子的值
    # 所有已经开启的期数，第一个元素是第一期，最后一个元素是当前这一期，
    # 根据期数id和req_stage_draw_conch请求这一期的中奖列表
    stage_list              1 : *integer
}

# 寻宝惩罚 已经领取奖励信息
.treature_punish_item {
    level               0 : integer # 等级类型 1低 2中 3高
    punish_count        1 : integer # 这个等级的惩罚次数
    rewarded_ids        2 : *integer # 寻宝惩罚配置表上已经领取了奖励的记录id
}

req_mul_activity 201 {
    request {
        ac_id   0 : integer # 活动id
        type    1 : integer # 成长基金,类型 1 新手 2捕鱼成长 3贵族成长
    }
    response {
        error_code      0 : integer
        ac_id           1 : integer # 活动id
        task_list       2 : *new_task_info
        inviter         3 : inv_info # 邀请人信息
        inved_count     4 : integer # 已经邀请人数
        start_time      5 : integer # 活动开始时间
        end_time        6 : integer # 活动结束时间
        lucky_purch_ui  7 : *lucky_purch # 幸运购
        buy_funs        8 : *integer # 已经购买的基金，1 新手 2捕鱼成长 3贵族成长
        fun_received_all 9 : *integer # 已经领取完了所有任务的奖励的基金
        conch_lucky_ui  10 : main_interface_conch # 幸运海螺
        time_remain     11 : integer # 捕鱼有钱花在线奖励倒计时
        time_remain_state 12 : integer # 0未开始1开始未完成2完成待领取3已领取
        treature_punish_ui 13 : *treature_punish_item # 寻宝惩罚活动
    }
}

req_activity_reward 202 {
    request {
        ac_id   0 : integer # 活动id
        tid     1 : integer # 配置表的id（海螺活动是发海螺幸运id）
        prop_id 2 : integer # 海螺活动（二选一，金币id或魂石能量id）
        level   3 : integer # 等级（寻宝惩罚活动配置表的level）
    }

    response {
        error_code      0 : integer
        ac_id           1 : integer
        tid             2 : integer # 配置表的id
        rewarded        3 : given_items
        total_diamond   4 : integer
        total_gold      5 : integer
        level           6 : integer # 等级（寻宝惩罚活动配置表的level）
        total_gold_s   7 : string #保留上边的int型，新版本用string替代
    }
}

verify_phone_number 203 { # 验证原手机号
    request {
        phone_number 0 : string # 原手机号
        code 1 : string # 短信验证码
    }
    response {
        error_code 0 : integer 
        error_msg 1 : string
    }
}

sync_user_info 204 {            # 请求用户信息同步
    request {}
    response {
        gold 0 : string         # 金币
        energy 1 : string       # 能量
        diamond 2 : integer     # 钻石
    }
}

req_purch_lucky_purch 205 {
    request {
        id          0 : integer # id
        purch_num   1 : integer # 购买数量
        stage       2 : string # 期数id
    }
    response {
        error_code      0 : integer
        id              1 : integer
        remain_pur_num  2 : integer # 剩余可购数量
        my_purched_num  3 : integer # 我已购买数量 客户端计算中奖概率
        remain_item     4 : prop    # 购买消耗魂石，返回魂石剩余数量，消耗奖励，返回奖券剩余数量
        stage           5 : string # 期数id
    }
}

room_slots_luckydraw 206 {              # 请求房间拉霸机抽奖
    request {
        id 0 : integer                  # 房间id(废弃)
        index 1 : integer               # 选择档次
    }
    response {
        error_code 0 : integer          # 错误码
        award 1 : *prop                 # 奖励道具
        star 2 : integer                # 剩余星星数(废弃)
        award_id 3 : integer            # (废弃)
        small_game_id 4 : integer       # 小游戏id
        room_slots_score 5 : integer    # 拉霸机房间积分
        slots_ids 6 : *integer          # 奖励id组合 1-lucky 2-帝王鲸 3-黑洞鱼 4-乌龟队长 5-连环鱼雷 6-魔鬼鱼 7-河豚 8-小丑鱼 9-彩金
        total_gold 7 : string           # 总金币
        total_diamond 8 : integer       # 总钻石
        award_type 9 : integer          # 1-不中奖 2-触发小游戏 3-彩金 其他中奖
        all_slots_ids 10 : *integer     # 所有能出现的图标id
    }
}

.item_reward_lucky_purch {
    stage       0 : string # 期数
    name        1 : string # 商品名
    acc_name    2 : string # 中奖者名字
    time        3 : string # 参与时间
    img_url     4 : string # 中奖玩家头像
    vip_level   5 : integer# vip等级
    icon_box_id    6 : integer# 头像框id
}

req_reward_record_lucky_purch 207 { # 获奖记录
    request {
        
    }
    response {
        error_code 0    : integer
        reward_rcds 1   : *item_reward_lucky_purch # 获奖记录
    }
}

.purch_item {
    acc_id          0 : integer # 账号id
    stage           1 : string  # 期数
    id              2 : integer # 购买id
    purched_num     3 : integer # 购买量
    stage_status    4 : integer # 这一期的状态 1还没开始 2抢购中 3正在发奖  4已经发奖 5流拍
    update_time     5 : integer # 参与时间
    recv_name       6 : string  # 收件名字
    phone           7 : string  # 收件人手机号
    address         8 : string  # 收件人地址
    remark          9 : string  # 备注
    item_name       10 : string # 物品名称
    item_type       11: integer # 物品类型 5 实物卡卡密 19 快递实物 11为游戏道具（装备和道具）
    express_order   12: string  # 快递单号
    express_company 13: string  # 快递公司
    express_status  14: integer # 是实物，有快递状态，1还没发货 2 发货了，还没签收 3 已签收
    is_drawer       15: integer # 收到这个字段而且为1，则玩家是中奖者 没有这个字段，则不是中奖者
    recd_id         16: integer # 快递记录ID，奖励实物才发这个字段，玩家确认这一期的地址时发recd_id给服务器
}

req_my_lucky_purch_record 208 { #获取玩家自己的购买记录
    request {
        start_idx       0 : integer # 记录的页索引，每次下发20条记录，第一次是1，第二次是2
    }
    response {
        error_code  0 : integer
        purch_rcds  1 : *purch_item # 购买记录
        start_idx   2 : integer # 记录的页索引，每次下发20条记录，第一次是1，第二次是2
        send_last   3 : integer # 1表示已经发送了最后一条，客户端不用再请求
    }
}

req_buy_gos 209 {    # 请求购买每日优惠礼包
    request {
        id 0 : integer # 请求的礼包ID
    }
    response {
        error_code  0 : integer # 错误码
        extra       1 : string  # 订单号
    }
}

req_small_game_start 210 {          # 请求小游戏开始
    request {
        id          0 : integer     # 小游戏ID
        type        1 : integer     # 类型：0-鱼死亡触发（默认） 1-拉霸机触发
    }
    response {
        error_code  0 : integer     # 错误码
        id          1 : integer     # 小游戏ID
        extra       2 : string      # 小游戏开始额外数据
                                    # 砸蛋 {{id = 1, egg_color = 1, multi = 1, color_multi = 0, pos = 1}, {}}
                                    # 浣熊 {factor = 1, interval = 1, max_score = 1, nextdata = {{id = 1, extra = 0}, {}}}
        count       3 : integer     # 小游戏进行次数
    }
}

req_small_game_end 211 {            # 请求小游戏结束
    request {
        id 0 : integer              # 小游戏ID
    }
    response {
        error_code 0 : integer      # 错误码
    }
}

req_select_egg 212 {                # 选择一个蛋
    request {
        egg_id 0 : integer # 蛋的id
    }
    response {
        error_code      0 : integer
        egg_id          1 : integer # 蛋的id
        multi           2 : integer #倍数
        reward          3 : *prop   #奖励
    }
}

req_guess_number 213 {
    request {
        choice          0 : integer # [0, 1, 2] = [大, 小, 关闭]
    }
    response {
        error_code      0 : integer # 错误码
        choice          1 : integer # 玩家选择
        round           2 : integer # 当前回合
        dice_value      3 : integer # 点数
        gold1           4 : integer # 目前累积的金额
        gold2           5 : integer # 下个回合可以获得金币
    }
}

req_guess_fish 214 {
    request {
        fish_id 0 : integer # 玩家选择的鱼的ID
        fish_color 1 : integer # 玩家选择的鱼的颜色
    }
    response {
        error_code 0 : integer
        fish_id 1 : integer
        fish_color 2 : integer
        round 3 : integer
        gold 4 : integer   # 目前累积的金币
        real_fish_id 5 : integer # 真正的鱼ID
    }
}

req_start_auto_fire 215 {
    request {

    }
    response {
        error_code      0 : integer
        remain_time     1 : integer #自动发炮剩余时间
    }
}

req_stop_auto_fire 216 {
    request {

    }
    response {
        error_code      0 : integer
        remain_time     1 : integer #自动发炮剩余时间
    }
}

sync_spec_fire 217 {    # 请求特殊发炮同步
    request {
        uid 0 : string # uid
        rot 1 : string # 转动角度
    }
}

.tile {   # 网格点
    index   0 : integer # 在路径中的下标
    pos     1 : integer # 网格的下标
	event   2 : integer # 事件类型
    items   3 : *prop   # 物品奖励
	choices	4 : integer	# 额外步数奖励
}

req_monopoly_dice 218 {	# 请求投掷骰子
    request {}
    response {
        error_code  0 : integer # 错误码
        dice_value  1 : integer # 骰子值
        chances     2 : integer # 剩余次数
        tiles       3 : *tile   # 经过的网格
    }
}

req_free_auto_fire_time 219 { # 请求免费自动发炮时间
    request {}
    response {
        error_code      0 : integer # 错误码
        remain_time     1 : integer # 剩余时间
    }
}

req_buy_comp_goods 220 {# 请求购买综合的商品
    request {
        id      0 : integer # 综合商品表的id
    }

    response {
        error_code      0 : integer # 错误码
        id              1 : integer # 综合商品表的id
        order_number    2 : string  # 订单号
    }
}

.gang_info {    # 公会信息
    gang_id 0 : integer # ID
    gang_name 1 : string # 名称
    gang_level 2 : integer # 公会等级
    member_count 3 : integer # 会员数量
    entry_vip_level 4 : integer # 入会VIP等级
    score 5 : integer # 公会活跃度
    rank_number 6 : integer # 排行数字
    leader_name 7 : string # 会长昵称
    leader_vip 8 : integer # 会长VIP
    richness 9 : string # 公会财富值
    bulletin 10 : string # 公会公告
    entry_approve 11: boolean # 申请是否需要审批
    score_rank 12 : integer # 贡献度排行
    richness_rank 13 : integer # 财富值排行
    old_rank_number 14 : integer # 旧排行
    old_score_rank 15 : integer # 旧贡献度排行
    old_richness_rank 16 : integer # 旧财富值排行
}

req_gang_list 221 { # 请求公会列表
    request {
        gang_id 0 : integer # 查询公会ID
        index 1 : integer # 第几页
        tab 2 : integer # 页签: 1 默认推荐; 2 贡献排名; 3 财富排名
    }
    response {
        error_code 0 : integer # 错误码
        gang_id 1 : integer # 查询的公会ID
        index 2 : integer # 第几页
        gangs 3 : *gang_info # 公会信息
        tab 4 : integer # 页签
    }
}

req_join_gang 222 { # 请求加入公会
    request {
        gang_id 0 : integer # 公会ID，填0则标识一键加入
        msg 1 : string # 申请留言
    }
    response {
        error_code 0 : integer # 错误码
        gang_id 1 : integer # 公会ID
        total_diamond 2 : integer # 充值冷却
    }
}

handle_gang_invitation 223 { # 处理公会邀请
    request {
        gang_id 0 : integer # 公会ID
        action 1 : integer # 1 接受； 2 拒绝
    }
    response {
        error_code 0 : integer # 错误码
        gang_id 1 : integer # 公会ID
        action 2 : integer 
        total_diamond 3 : integer # 钻石（充值冷却消费）
    }
}

req_gang_info 224 { # 请求公会信息
    request {
    }
    response {
        error_code 0 : integer # 错误码
        id 1 : integer # ID
        name 2 : string # 名称
        level 3 : integer # 等级
        richness 4 : string # 财富值
        richness_rank 5 : integer # 财富值排名
        score 6 : integer # 贡献度
        score_rank 7 : integer # 贡献度排名
        rank_number 8 : integer # 等级排行
        bulletin 9 : string # 公告
        leader_name 10 : string # 会长名称
        leader_vip 11 : integer # 会长VIP
        welfare 12 : *prop # 公会今日福利
        entry_approve 13 : boolean # 加入公会需要申请
        entry_vip_level 14 : integer # 加入需要VIP等级
        member_count 15 : integer # 公会成员数量
        position 16 : integer # 玩家的公会职位
        passwd_done 17 : boolean # 作为会长是否有设置密码
        user_day_score 18 : integer # 玩家今日的贡献度
        user_month_score 19 : integer # 玩家当月的贡献度
        welfare_drawn 20 : boolean # 今日福利已经领取
        newbie_step 21 : integer # 新手指引进度
        last_quit_time 22 : integer # 最后一次退出公会时间
        welfare_curr_setting 23 : prop # 公会今日福利当前设置道具和剩余数量
        refuse_invite_expire 24 : integer # 拒绝邀请过期时间
        folk_list_count 25 : integer # 今日刷新推荐玩家列表次数
    }
}

.gang_member_info { # 公会成员信息
    uid 0 : string # 成员的玩家ID
    nickname 1 : string # 名称
    icon_url 2 : string # 头像地址
    account_id 3 : integer # 账号ID
    vip 4 : integer # VIP等级
    level 5 : integer # 等级
    score 6 : integer # 贡献值
    gold 7 : string # 财富值
    position 8 : integer # 职位
    last_online_time 9 : integer # 最后在线时间
    rank_number 10 : integer # 排序数
    online 11 : boolean # 是否在线
}

req_gang_members 225 { # 请求公会成员信息
    request {
        index 0 : integer # 玩家列表第几页
        order_method 1 : integer # 排序方式
        desc 2 : boolean # 降序排名
        uid 3 : string # 搜索玩家ID
    }
    response {
        error_code 0 : integer # 错误码
        index 1 : integer # 玩家列表第几页
        order_method 2 : integer # 排序方式
        desc 3 : boolean # 降序排名
        members 4 : *gang_member_info # 成员信息
        uid 5 : string # 搜索的玩家ID
    }
}

.apply_info { # 公会进入申请
    uid 0 : string # 用户ID
    account_id 1 : integer # 账号ID
    nickname 2 : string # 名称
    icon_url 3 : string # 头像地址
    level 4 : integer # 等级
    vip_level 5 : integer # VIP
    message 6 : string # 留言
    richness 7 : string # 玩家财富值
}

req_gang_applications 226 { # 请求公会加入申请信息
    request {}
    response {
        error_code 0 : integer # 错误码
        list 1 : *apply_info # 申请列表
    }
}

.invite_info {
    gang 0 : gang_info # 公会信息
    message 1 : string # 留言
}

req_gang_invitations 227 { # 请求公会的邀请信息
    request {}
    response {
        error_code 0 : integer # 错误码
        list 1 : *invite_info # 邀请列表
    }
}

req_create_gang 228 { # 请求创建公会
    request {
        name 0 : string # 名称
        entry_vip_level 1 : integer # 进入需要VIP等级
        entry_approve 2 : boolean # 进入是否需要审批
    }
    response {
        error_code 0 : integer # 错误码
        total_diamond 1 : integer # 还剩钻石
    }
}

handle_gang_apply 229 { # 处理公会申请
    request {
        uid 0 : string # 被操作玩家ID
        action 1 : integer # 行为: 1 同意; 2 拒绝; 3 同意全部
    }
    response {
        error_code 0 : integer # 错误码
        uid 1 : string # 被操作玩家ID
    }
}

req_treasure_info 230 {          # 获取宝箱信息
    request {
        prop_id      0 : integer #道具ID
    }

    response {
        error_code   0 : integer       # 错误码
        prop_id      1 : integer      # 道具ID
        use_cnt      2 : integer       # 使用次数
        use_limit    3 : integer       # 使用次数
        box_type     4 : integer       # 宝箱类型 15:全部获得 16:自由选择其中一项 17:概率获得其中一个 18:概率获得多个 27:vip有额外奖励
        award_info   5 : *prop         # 奖励信息
        box_vip      6 : integer       # 打开宝箱的VIP等级
        box_cannon   7 : integer       # 打开箱子的大炮等级
        user_level  8 : integer    # 打开箱子的玩家等级
        extra_vip_level 9 : integer  # 有额外奖励的vip等级
    }   
}

req_treasure_open 231 {          # 打开宝箱
    request {
        prop_id      0 : integer #道具ID
        opt_idx      1 : *integer #操作索引(自由选择某一项奖励时  选择得奖励索引)
		quantity     2 : integer #操作得宝箱数量
    }

    response {
        error_code   0 : integer       # 错误码
        prop_id      1 : integer       # 道具ID
        use_count    2 : integer       # 使用道具的数量
        award_info   3 : *prop         # 奖励信息
        total_diamond      4 : integer # 总的钻石数
        total_gold         5 : string # 总金币
    }
}

modify_gang_info 232 { # 请求修改公会信息
    request {
        name 0 : string # 公会名称
        bulletin 1 : string # 公告内容
        entry_vip_level 2 : integer # 入会VIP等级
        entry_approve 3 : boolean # 入会需要审批
    }
    response {
        error_code 0 : integer # 错误码
        total_diamond 1 : integer # 钻石，玩家改名之后会扣除钻石
    }
}

quit_gang 233 { # 退出公会
    request {
    }
    response {
        error_code 0 : integer # 错误码
    }
}

req_recommend_users 234 { # 请求一批推荐玩家
    request {
        refresh 0 : boolean # 刷新与否
        uid 1 : string # 搜索玩家ID
    }
    response {
        error_code 0 : integer # 错误码
        users 1 : *apply_info # 玩家列表
        total_diamond 2 : integer # 剩余钻石
        folk_list_count 3 : integer # 今日刷新推荐玩家列表次数
        refresh 4 : boolean # 刷新与否
    }
}

gang_invite_user 235 { # 邀请玩家加入公会
    request {
        uid 0 : string # 邀请人的玩家ID
        message 1 : string # 邀请留言
        account_id 2 : integer # 账号ID
    }
    response {
        error_code 0 : integer # 错误码
        uid 1 : string # 玩家ID
        account_id 2 : integer # 账号ID
    }
}

gang_donate_items 236 { # 公会捐献物品
    request {
        item 0: prop # 捐献的物品
    }
    response {
        error_code 0 : integer # 错误码
        item       1 : prop # 捐献的物品
    }
}

.cabinet_log { # 捐献记录
    name 	0 : string # 捐献人名称
    time 	1 : integer # 时间
    action 	2 : integer  # 记录类型，1捐赠 2领取捐赠 3设置悬赏 4领取悬赏 5设置保险柜 6领取保险柜 7 领取所有捐赠
    items 	3 : *prop # 道具，会长领取所有道具，可能领取了多种道具，是一个数组
    passwd  4 : string
}

req_gang_warehouse 237 { # 请求会长仓库的物品（防止信息量太多，将物品和捐赠日志分开请求）
    request {
        passwd 0 : string # 密码； 没有设置密码，则该协议用于设置密码；如果已有密码，则用于验证密码；
    }
    response {
        error_code 0 : integer # 错误码
        items 1 : *prop # 仓库物品
    }
}

req_withdraw_warehouse 238 { # 会长请求领取仓库物品（捐赠）
    request {
        prop_id 0 : integer # 物品ID，不填则领取所有物品
        quantity 1 : integer # 领取数量
    }
    response {
        error_code 0 : integer # 错误码
        items 1 : *prop # 领取到的物品
    }
}

.cabinet {
    id 0 : integer # 保险柜ID
    url 1 : string # ICON地址
    name 2 : string # 创建人名称
    type 3 : integer # 类型：1，奖励；2，普通
    recv_passwd 4 : string # 领取密码
}

req_create_cabinet 239 { # 创建保险柜 
    request {
        acc_id 0 : string # 指定玩家：会长赠送道具用；普通创建则不要该字段
        passwd 1 : string # 密码，普通创建需要该字段；会长赠送道具则不需要
        item 2 : prop # 放进保险柜的道具
    }
    response {
        error_code 0 : integer # 错误码
        cabinet 1 : cabinet # 保险柜
        item    2 : prop # 放进保险柜的道具
    }
}

req_gang_cabinets 240 { # 请求公会的保险柜列表
    request {
        id 0 : integer # 保险柜ID，没有这个字段时候请求所有的保险柜
        index 1 : integer # 分页
    }
    response {
        error_code 0 : integer # 错误码
        list 1 : *cabinet # 所有保险柜
        used_cabinet_num 2 : integer # 已经被使用的柜子数量（普通+奖赏）
    }
}

req_open_cabinet 241 { # 打开保险柜
    request {
        id 0 : integer # 保险柜id，根据id可以识别是奖赏柜或保险柜
        passwd 1 : string # 保险柜密码，奖励柜不需要这个字段
    }
    response {
        error_code 0 : integer # 错误码
        item 1 : prop # 获得物品
        type 2 : integer # 柜子类型 ：1，奖励；2，普通
    }
}

req_warehouse_logs 242 { # 请求仓库记录
    request {
        type 0 : integer # 1 会长仓库的捐赠记录  2 我的记录 3 公会仓库记录
    }
    response {
        error_code 0 : integer # 错误码
        logs 1 : *cabinet_log # 错误码
        type 2 : integer      # 1 会长仓库的捐赠记录  2 我的记录 3 公会仓库记录
    }
}

req_adjust_member_position 243 { # 调整成员职位
    request {
        uid 0 : string # 被玩弄的玩家ID
        position 1 : integer # 职位
    }
    response {
        error_code 0 : integer # 错误码
    }
}

.gang_access { # 公会职位权限分配
    position 0 : integer # 职位
    kick 1 : boolean # 踢掉成员
    grant 2 : boolean # 设置权限
    store 3 : boolean # 存储物品
    withdraw 4 : boolean # 领取奖励
    cabinet 5 : boolean # 查看房间保险柜
    donate 6 : boolean # 捐献物品
}

req_adjust_gang_access 244 { # 调整职位权限
    request {
        access 0 : *gang_access # 发送该字段，请求设置权限； 不发送，请求查看公会权限
    }
    response {
        error_code 0 : integer # 错误码
        access 1 : *gang_access # 权限，在请求查看时候才会反馈
    }
}

req_gang_upgrade 245 { # 请求公会等级提升
    request {
        use_diamond 0 : boolean # 使用钻石
    }
    response {
        error_code 0 : integer # 错误码
        total_diamond 1 : integer # 总钻石
    }
}

req_my_applications 246 { # 请求玩家自己的申请记录
    request {}
    response {
        list 0 : *gang_info # 申请的公会列表
    }
}

req_my_invitations 247 { # 请求公会的邀请记录
    request {}
    response {
        list 0 : *apply_info # 邀请的玩家列表
    }
}

.topup_activity_item{
    id                  0 : integer #索引信息（索引代表第几天) 
    status              1 : integer #状态 0:可购买状态 1:已完成购买 2:未来可以购买
    buyinfo             2 : *prop   #购买的道具
    rtninfo             3 : *prop   #返奖信息
    btn_descA           4 : string  #按钮描述
    btn_descB           5 : string  #按钮描述  
    goods_id            6 : integer #通用商品的购买ID  
}

req_topup_activity_info 248 { # 冲50送50活动信息
    request {
        type            0 : integer # 1:获取图标ICON信息 2:获取页面详情信息
    }
    response {
        error_code          0 : integer # 错误码
        type                1 : integer #操作类型
        complete            2 : integer # 1:当天已充值 0:当天未充值
        next_time           3 : integer #兑换剩余时间
        cur_balance         4 : integer #当前余额
        tol_progress        5 : integer #需要多少余额可产生最大兑换
        item_data           6: *topup_activity_item #每个页面活动配置数据
        cur_page            7 : integer #当前页索引
		surplus_tm          8 : integer #活动剩余时间
    }
}

req_cancel_join 249 { # 取消公会申请
    request {
        gang_id 0 : integer # 公会ID
    }
    response {
        error_code 0 : integer # 错误码
        gang_id 1 : integer # 公会ID
    }
}

req_cancel_invite 250 { # 取消玩家邀请
    request {
        user_id 0 : string # 玩家ID
    }
    response {
        error_code 0 : integer # 错误码
        user_id 1 : string # 玩家ID
    }
}

req_put_gang_rewards 251 { # 请求放置公会奖励
    request {
        item 0 : prop # 每日奖励
    }
    response {
        error_code 0 : integer # 错误码
        total_diamond 1 : integer # 剩余钻石
        item          2 : prop # 客户端发给服务器的道具
    }
}

req_draw_gang_rewards 252 { # 领取公会的每日奖励
    request {
    }
    response {
        error_code 0 : integer # 错误码
        item 1 : prop # 每日奖励
    }
}
req_room_pool 253 {         # 请求房间彩金池
    request {}
    response {
        error_code 0 : integer # 错误码
        room_pool 1 : string   # 彩金池
    }
}

gang_kick_member 254 { # 公会踢出成员
    request {
        uid 0 : string # 被踢玩家ID
    }
    response {
        error_code 0 : integer # 错误码
        uid 1 : string
    }
}

req_set_gang_guide 255 { # 设置公会玩家新手进度
    request {
        value 0 : integer
    }
    response {}
}
.topup_activity_status_item {
    id      0 : integer #兑换商城的商品ID
    status  1 : integer #兑换状态 1:可兑换 2:已兑换
}

req_topup_activity_status 256 { #获取充值50送50兑换按钮状态
    request {}
    response {
        item_list 0 : *topup_activity_status_item #充值活动
    }
}

.gang_message { # 公会消息
    time 0 : integer # 事件类型
    data 1 : string # 文本内容
}

req_gang_messages 257 { # 请求公会的事件|消息
    request {
        type 0 : integer # 类型：1 是事件 | 2 是消息
    }
    response {
        error_code 0 : integer # 错误码
        type 1 : integer # 类型
        list 2 : *gang_message # 具体的数据
    }
}

req_gang_redpoints 258 { # 请求公会的红点
    request {}
    response {
        list 0 : *integer # 红点的数组，数组元素参照 const.gang.red_point
    }
}

req_write_express 259 { # 填写快递收件信息
    request {
        name        0 : string # 收件名字
        phone       1 : string # 收件人手机号
        address     2 : string # 收件人地址
        biz_id      3 : integer# 2幸运购
        stage       4 : string # 如果是幸运购，填写和确认一期的快递信息，需要传递期数
        recd_id     5 : integer# 快递记录的流水ID，确认幸运购快递地址时，发给服务器
    }

    response {
        error_code 0 : integer # 错误码
    }
}

req_express_info 260 { # 请求快递收件信息
    request {

    }

    response {
        error_code      0 : integer
        is_written      1 : integer # 1已经填写了快递收件信息 0 没有填写
        name            2 : string  # 收件人姓名
        phone           3 : string  # 收件人手机号
        address         4 : string  # 收件人地址，省-市-区-详细地址
    }
}

.express_recd {
        recd_id             0 : integer # 记录ID
        create_recd_time    1 : integer # 创建奖励记录的时间
        rewards             2 : *prop   # 奖励物品
        biz_id              3 : integer # 1 兑换商城获得 2 幸运购获得
        recv_name           4 : string  # 收件人姓名
        phone               5 : string  # 收件人手机号码
        address             6 : string  # 收货地址
        status              7 : integer # 0 默认值 1还没发货 2 发货了，还没签收 3 已签收
        remark              8 : string  # 备注
        item_name           9 : string  # 物品名称
        item_type           10: integer # 物品类型 5 实物卡卡密 19 快递实物 11为游戏道具（装备和道具）
        express_order       11: string  # 快递单号
        express_company     12: string  # 快递公司
}

req_exchange_records 261 { # 请求兑换记录
    request {
        biz_id        0 : integer # 1 兑换商城获得 2 幸运购获得 6实物大赛 不传递biz_id，查询所有
        start_idx     1 : integer # 页数，第一次为1，第二次为2，记录数很多时，不能一次发送发送所有，要分批次发，每次发送20条
    }

    response {
        error_code      0 : integer
        recd_list       1 : *express_recd
        start_idx       2 : integer # 请求记录的页索引，客户端上发的
        send_last       3 : integer # 1表示已经发送了最后一条，客户端不用再请求
    }
}

.match_type_item {
    match_type          0 : integer #获取的比赛类型 1:全民赛 2:大奖赛 3:人满赛
    match_img           1 : string  #比赛图片
    is_free             2 : integer #是否是免费报名
    sub_title           3 : string  #子标题
    week                4 : string  #每周开启时间{1,0,1,0,1,0,0} 1 3 5 开启
    match_time          5 : string  #开始时间段
    is_valid            6 : integer #是否是开启状态
}


req_tb_cfg 262 {    # 请求配置表
    request {
        # id看const.id_to_tb_cfg_name
        # 1 （兑换商城）banner图  # 2（商城兑换 幸运购）页签 3 角标 4 简单兑换配置 5.海螺引导配置 6.实物配置表 7.海螺池子调控配置表
        # 8 任务表 9 悬赏任务 10 共用任务配置（悬赏任务）12 loading图配置
        # 看const.tb_cfg_id
        tb_cfg_id   0 : integer
        index_page  1 : integer # 每一页30条记录，第index_page页 1第一页
    }

    response {
        error_code  0 : integer
    }
}


req_get_match_type 263 { #获取比赛类型列表
    request {
    }

    response {
        error_code       0 : integer           #错误码
        match_type_list  1 : *match_type_item  #比赛类型列表
    }
}

req_get_match_list 264 { #获取比赛列表
    request {
        match_type      0 : integer #获取的比赛类型 1:全民赛 2:大奖赛 3:人满赛
    }

    response {
        error_code      0 : integer     #错误码
    }
}

req_apply_match 265 { #报名比赛
    request {
        match_id        0 : integer #比赛ID
    }

    response {
        error_code      0 : integer #错误码
        match_id        1 : integer #比赛ID
    }
}

req_unapply_match 266 { #取消报名
    request {
        match_id        0 : integer #比赛ID
    }

    response {
        error_code      0 : integer #错误码
    }
}


.express_recd_broadcast {
        nick_name           0 : string  # 兑换玩家的昵称
        item_name           1 : string  # 物品名称
}

req_servers_exchange_records 267 { # 请求全服最新一百条兑换记录， 轮播
    request {
        biz_id        0 : integer # 业务模块ID，1 普通兑换商城  6实物大赛
    }

    response {
        error_code 0 : integer
        recd_list  1 : *express_recd_broadcast
        biz_id     2 : integer
    }
}


.match_table_player{
    uid 0 : string
    chair_id 1 : integer
    gold 2 : string   # gold代表比赛场中子弹数量
    level 3 : integer
    gender 4 : integer
    nickname 5 : string
    img_url 6 : string
    diamond 7 : integer
    unlock_battery 8 : integer # 当前已经解锁了的最高的炮倍数
    using_cannon   9 : integer #正在使用的炮，是物品表的id
    using_skill_ids  10 : *integer # 当前正在使用的技能，id是技能对应的道具的id
    cannon_id_raise_weight 11  : integer # 使用加速卡(增加威力的卡)后，炮的id（对应物品表的物品id,如果值为0表示没有使用加速卡）
    cannon_power     12 : integer # 炮积累的能量
    using_cannon_multiple 13 : integer # 当前使用的炮倍数
    account_id 14 : integer # 玩家的账号ID
    score     15 : integer # 玩家分数
    free_auto_fire_remain    16 : integer # 免费的自动发炮剩余时间
    pay_auto_fire_end        17 : string# 非免费的自动发炮截至时刻
    icon_box_id       18 : integer #头像框id
}

req_enter_match_room 268 { #进入比赛房间
    request {
        match_id        0 : integer #比赛ID
    }

    response {
        error_code 0 : integer
        players 1 : *match_table_player
        chair_id 2 : integer
        room_id 3 : integer
        frozen_end_time 4 : integer
        table_id 5 : integer
        table_status 6 : integer           # 桌子状态
        table_type 7 : integer             # 桌子类型
        factor 8   : *integer               # 炮台倍数
        spawn_cfg 9 : *integer  #刷鱼表配置
        skill_ids 10 : *integer #房间可使用技能列表
    }

}
req_leave_match_room 269 { #离开比赛房间
    request {
    }

    response {
        error_code 0 : integer
    }

}

fastlogin_transfer 270 { # 快速登陆账号(openid)转渠道账号(openid)
    request {
        # 字段含义与login 协议一致
        account_type 0: string # const.account_type 中的key
        openid 1 : string # 渠道账号对应的openid
        token 2 : string 
        extra 3 : string # json 格式
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
    }
}

req_red_point_tips 271 { # 每次登陆，请求红点提示
    request {

    }
}

req_click_red_point 272 { # 点击红点
    request {
        biz_id          0 : integer # 业务ID 1兑换商城 2幸运购中奖
        remark          1 : string # 如果biz_id为38，点击查看了一个有红点的物品设物品id为38，mark为物品id格式是：{38}
    }

    response {
        error_code      0 : integer
        biz_id          1 : integer # 业务ID 1兑换商城 2幸运购中奖
        remark          2 : string # 如果biz_id为38，点击查看了一个有红点的物品设物品id为38，mark为物品id格式是：{38}
    }
}

req_simple_exchange 273 {
    request {
        exchange_id      0 : integer # 简单兑换配置表的记录ID
        consume_num      1 : integer # 消耗数量
    }

    response {
        error_code       0 : integer
        rewards          1 : *prop
        remain_consume   2 : prop # 消耗道具的剩余数量
    }
}

request_dizzy_shake 274 { # 玩家处于眩晕状态，点击屏蔽减少眩晕时间
    request {}
    response {
        dizzy_time 0 : integer # 眩晕到期时间，返回0表明状态失效
    }
}

req_match_rank_info 275 {           # 请求比赛排行榜信息
    request {
        match_id 0 : integer        # 比赛id
    }
    response {
        error_code 0 : integer      # 错误码
    }
}

req_last_match_rank_info 276 {      # 请求上次比赛排行榜信息
    request {
        match_id 0 : integer        # 比赛id
    }
    response {
        error_code 0 : integer      # 错误码
    }
}

req_collect_lucky_purch 277 {       # 申请收藏
    request {
        stage   0 : string # 收藏的期数ID
    }

    response {
        error_code  0 : integer      # 错误码
        stage       1 : string      # 收藏的期数ID
    }
}

req_cancel_collect_lucky_purch 278 { # 取消收藏
    request {
        stage   0 : string # 收藏的期数ID
    }
    response {
        error_code  0 : integer      # 错误码
        stage       1 : string      # 收藏的期数ID
    }
}

req_collect_info_lucky_purch 279 { # 请求收藏信息
    request {
    }
    response {
        error_code  0 : integer # 错误码
        stages      1 : *string # 期数列表
    }
}

req_match_room_settlement 280 {
    request {
    }
    response {
        error_code  0 : integer # 错误码
    }
}

.match_prop_item {
    start_idx           0 : integer #开始索引
    end_idx             1 : integer #结束索引
    prop_item           2 : *prop   #物品
    desc                3 : string
}

.match_item {
    match_id             0 : integer #比赛ID
    status               1 : integer #比赛状态(1:未报名 2:已报名 3:继续挑战 4:禁止报名)
    match_tag            2 : integer #比赛在当前页面所属标签 1:活动场 2:新手场 3:进阶场 4:高手场
    name                 3 : string  #比赛昵称
    desc                 4 : string  #比赛描述
    start_tm             5 : integer #比赛开始时间
    end_tm               6 : integer #比赛结束时间
    min_player           7 : integer #最小参赛人数
    max_player           8 : integer #最大参赛人数
    vip_lvl              9 : integer #需要的VIP等级
    cannon_lvl          10 : integer #最大的VIP等级
    can_unapply         11 : integer #开赛前多久可取消报名 0:不可 其他:取消报名的分钟
    reward              12 : *match_prop_item #比赛奖励物品
    apply               13 : *prop #报名费用
    is_free             14 : integer #是否可免费报名 (0:否 1:免费报名)
    match_img           15 : string  #比赛图片
    retry_count         16 : integer #剩余挑战次数
    apply_count         17 : integer #已经挑战的次数
    sort                18 : integer #排序(降序排序)
    discount            19 : integer #折扣(比赛折扣)
    rank                20 : integer #当前比赛排名
    score               21 : integer #当前比赛分数
}

.match_cfg {
    match_data        0 : match_item #比赛基础信息
    best_score        1 : integer #历史最高积分
    best_rank         2 : integer #历史最高排名
    init_bullet       3 : integer #初始化分数
}

req_get_match_cfg 281 { #获取指定比赛ID配置
    request {
        match_id      0 : integer #获取的比赛ID
    }

    response {
        error_code      0 : integer     #错误码
        match_list      1 : match_cfg  #比赛配置信息
    }
}

broadcast_world_boss_rewards 282 { # 将爆奖记录广播到同桌其它玩家
    request {}
}


req_match_guide_record 283 { #是否存在比赛引导记录
    request {
    }

    response {
        error_code 0 : integer #错误码
        record     1 : integer #为 1 存在引导 nil不存在引导
    }
}

req_vip_daily_raffle 284 { # 请求VIP每日抽奖
    request {
        peek 0 : boolean # 是否仅仅查看
    }
    response {
        error_code 0 : integer
        actions 1 : *integer # 抽中了的下标
        rewards 2 : *prop # 获得的奖励
        total_gold 3 : string # 总金币
        total_diamond 4 : integer # 总钻石
    }
}

req_match_record 285 { #获取比赛记录
    request {}

    response {
        error_code 0 : integer #错误码
    }
    
}

req_get_last_match_cfg 286 { #获取指定比赛ID配置
    request {
        match_id      0 : integer #获取的比赛ID
    }

    response {
        error_code      0 : integer     #错误码
        best_score      1 : integer     #最好的分数
        best_rank       2 : integer    #最好的排行
    }
}

req_daily_topup 287 { # 请求每日首充
    request {
        id 0 : integer # 购买ID
    }
    response {
        error_code 0 : integer # 错误码
        id 1 : integer # 购买ID
        extra 2 : string # 错误码
        total_gold 3 : string # 总金币
        total_diamond 4 : integer # 总钻石
        rewards 5 : *prop # 获得物品
    }
}

req_upd_match_good_new 288 { #比赛奖状状态
    request {
        match_id 0 : integer # 对应的比赛奖状ID
    }
    response {
        error_code 0 : integer # 错误码
    }
}

req_reset_warehouse_passwd 289 { # 请求重新设置公会仓库密码
    request {
        passwd 0 : string
    }
    response {
        error_code 0 : integer
    }
}

req_stage_draw_conch 290 { # 请求一期的海螺中奖名单
    request {
        stage       0 : integer # 期数id
        index_page  1 : integer # 每一页30条记录 第几页 1第一页
    }
    response {
        error_code      0 : integer
        stage           1 : integer # 期数，返回客户端请求的期数
        index_page      2 : integer # 页数，返回客户端请求的页数的索引
        draw_list       3 : *conch_draw_item # 中奖名单
        send_last       4 : integer # 1发送完这一期的最后一条记录 0还没有
        had_num_conch   5 : integer # 我拥有的海螺号码的数量
    }
}

req_reward_list_activity 291 { # 请求活动的奖励列表
    request {
        ac_id       0 : integer # 活动id
    }

    response {
        error_code  0 : integer
        ac_id       1 : integer # 活动id
    }
}

req_conch_number_stage 292 { # 请求一期的海螺号码
    request {
        stage       0 : integer # 期数id
    }

    response {
        error_code      0 : integer
        stage           1 : integer # 期数id
    }
}

.rank_target {
    id 0 : integer                  # 鱼id
}
req_cycle_room_rank_info 293 {      # 请求排行榜信息
    request {
        rank_type 0 : integer       # 排行榜类型
        room_id   1 : integer       # 房间id
    }
    response {
        error_code 0 : integer
        rank_type 1 : integer       # 排行榜类型
        score 2 : string            # 自己的分数
        user_rank 3 : integer       # 自己的排名：没有排名或者不入榜 -1
        targets 4 : *rank_target    # 鱼id
        id      5 : integer         # 排行榜ID
    }
}

req_last_cycle_room_rank_info 294 { # 请求排行榜信息
    request {
        rank_type 0 : integer       # 排行榜类型
        room_id   1 : integer       # 房间id
    }
    response {
        error_code 0 : integer
        rank_type 1 : integer       # 排行榜类型
        score 2 : string            # 自己的分数
        user_rank 3 : integer       # 自己的排名：没有排名或者不入榜 -1
        targets 4 : *rank_target    # 鱼id
        id      5 : integer         # 排行榜ID
    }
}

.match_tag {
        id             0 : integer
        name           1 : string  #标签名称
        img            2 : string  #图片名称
        show_tm        3 : integer  #显示时间
        start_tm       4 : integer #开始时间
        end_tm         5 : integer #结束时间

}

req_match_tag 295 { #比赛标签列表
    request {
    }

    response {
        error_code     0 : integer
        tag_list       1 : *match_tag #比赛标签
    }    
}

.publicize_item {
        id            0 : integer #ID信息
        start_tm      1 : integer #开始时间
        end_tm        2 : integer #结束时间
        type          4 : integer #标签类型
        show_tm       5 : integer #显示时间
        sort          6 : integer #显示顺序
        desc          7 : string  #气泡内容
}

req_plaza_publicize 296 { #大厅气泡
    request {
    }    

    response {
        error_code     0 : integer
        item          1 : *publicize_item
    }
}

req_not_show_phone_box 297 {#七天内不再显示引导绑定手机窗口
    request {
        type    0 : integer #请求类型，1：请求七天不弹窗 2：永久不弹
    }

    response {
        error_code    0 : integer
        next_pop_phone_box_time     1 : integer
    }
}

req_match_click_event 298 { #点击赛事中心时间
    request {
    }
    response {
        error_code     0 : integer
    }
}

.comp_goods_item { #综合商品item
    id             0 : integer #索引ID
    main_type      1 : integer #商品类型
    need_pay       2 : string  #商品价格
    rewards        3 : *prop   #购买的商品
    payment_name   4 : string  #商品名称
    payment_desc   5 : string  #商品描述
}

req_comp_goods_list 299 { #根据类型获取综合商品购买列表
    request {
        type           0 : integer   #需要获取的商品类型
    }
    response {
        error_code     0 : integer    #错误码
        good_list      1 : *comp_goods_item #商品列表
    }
}

.phoenix_draw_info { # 凤凰礼包领取信息
    start_time 0 : integer # 可以开始领取的时间戳
    draw_duration 1 : integer # 领取从开始到结束持续多久（秒）
    draw_items 2 : *prop # 道具奖励
    hint 3 : string # 礼包的标题
    jump_times 4 : *integer # 可以跳转到房间的时间区间
    is_taken 5 : boolean # 是否已经领取
}

req_phoenix_draw_info 300 { # 请求凤凰活动礼包领取信息
    request {}
    response {
        error_code 0 : integer # 错误码
        ui_image 1 : string # 礼包UI图
        bg_image 2 : string # 背景宣传图
        icon_image 3 : string # 活动图标
        title_hint 4 : string # 副标题
        draw_min_factor 5 : integer # 领取所需最低炮倍，供客户端判断
        draw_info 6 : *phoenix_draw_info # 奖励信息 + 领取记录（数组）
    }
}

req_draw_phoenix 301 { # 请求领取凤凰礼包
    request {
        index 0 : integer # 第几个礼包
    }
    response {
        error_code 0 : integer # 错误码
        index 1 : integer # 第几个礼包
        rewards 2 : *prop # 物品奖励
        total_gold 3 : string # 总金币
        total_diamond 4 : integer # 总钻石
    }
}

.cost_item {
    id         0 : integer
    quantity    1 : integer
    count       2 : integer #抽奖次数
    desc        3 : string #描述
}

req_phoenix_raffle_info 302 { # 请求凤凰抽奖信息
    request {
        id 0 : integer # 抽奖id: 0 或者为空，普通抽奖；1，大奖
    }
    response {
        error_code 0 : integer # 错误码
        title 1 : string # 标题
        bg_image 2 : string # 背景图
        rewards 3 : *prop # 物品奖励
        big_prizes 4 : *integer # 大奖的下标
        max_times 5 : integer # 每日次数上限
        today_times 6 : integer # 今日抽奖次数
        id 7 : integer # 抽奖id 
        cost_items   8 : *cost_item # 消耗道具
    }
}

req_jump_room_id 303 { # 请求可进入的房间ID
    request {
        type 0 : integer # 请求类型：1, 凤凰礼包; 2, 凤凰抽奖; 3,玄武抽奖; 4,灭霸蟹抽奖 5,海魂积分
    }
    response {
        error_code 0 : integer # 错误码
        type 1 : integer # 请求类型
        room_id 2 : *integer # 房间ID数组
    }
}

req_raffle_phoenix 304 { # 请求凤凰抽奖
    request {
        id 0 : integer # id
    }
    response {
        error_code 0 : integer # 错误码
        count 1 : integer # 今日抽奖次数
        index 2 : integer # 抽中的下标
        rewards 3 : *prop # 获得奖励
        props 4 : *prop # 消费的道具剩余的数量
        total_gold 5 : string # 总金币
        total_diamond 6 : integer # 总钻石
        id 7 : integer #  抽奖id
    }
}

req_auth_idcard_info 305 { #请求实名认证
    request {
        name    0 : string   #名字
        idcard  1 : string   #身份证号
    }
    response {
        error_code  0 : integer     #错误码
        rewards     1 : *prop       #实名认证奖励
    }
}

.phoenix_exch_item { #兑换item
    id             0 : integer #兑换标识
    upper_limit    1 : integer #兑换上限
    cur_exch_cnt   2 : integer #当前兑换次数
    cost_prop      3 : *prop #兑换所需材料
    exch_prop      4 : *prop #兑换所需材料
    own_prop       5 : *prop #拥有的材料数量
}


req_phoenix_exch_cfg 306 { #朱雀炮台兑换配置
    request {
    }
    response {
        error_code     0 : integer #错误码
        exch_item      1 : *phoenix_exch_item #兑换ITEM
        main_title     2 : string #主标题
        sub_title      3 : string #子标题
    }
}

req_phoenix_exchange 307 { #朱雀炮台兑换配置
    request {
        id             0 : integer #兑换的ID
    }
    response {
        error_code     0 : integer #错误码
        exch_item      1 : phoenix_exch_item #兑换后的更新信息

    }
}

req_click_event 308 { #点击事件
    request {
        event_type            0 : integer #事件类型
        pos                   1 : integer #点击位置
        id                    2 : integer #物品id(礼包、月卡、白送50)
        click_type            3 : integer #点击类型 1：主动点击 2：后台弹出
    }
    response {
        error_code            0 : integer #错误码
    }
}

.room_draw_red_packet_data{ #每个房间红包抽奖数据
    room_id 0 : integer #房间id
    rest_times 1 : integer #剩余抽奖次数
    the_highest_value 2 : integer #最高红包金额
}

req_draw_red_packet_data 309{ #请求红包抽奖信息
    request {
    }
    response {
        error_code     0 : integer #错误码
        red_packet_count 1 : integer #当前拥有红包个数
        activity_end_time 2 : integer #活动结束时间
        room_red_packet_data 3 : *room_draw_red_packet_data #每个房间的红包抽奖数据
    }
}

req_migration_account  310 {
    request {
        account       0 : string   #玩家账号
        passwd        1 : string   #玩家密码
        mobile        2 : string   #玩家手机号码
        verify        3 : string   #短信验证码
    }

    response {
        error_code    0 : integer  #错误码
        account       1 : string   #迁移成功后的账号
        passwd        2 : string   #迁移成功后的密码
    }

}

req_energy_red_packet_reward 311 {
    request {
        type 0 :integer        #请求抽奖类型 1：初级 2：中级 3：高级
    }

    response {
        error_code 0       : integer
        red_packet_value 1 : integer #当前累计的红包的值
        random_index     2 : integer #随机到的红包在列表中的索引号
        cosumed_energy     3 : integer #剩余的消耗能量积分
    }
}

.packet_exchange{#兑换物品信息
    id 0 : integer # 兑换项id（玩家进行兑换，给服务器发送这个id）
    name 1 : string # 名字
    need_consume 2 : integer # 消耗的活动红包
    icon            3 : string  # 图标
    reward_type     4 : integer # 1 游戏道具 2 话费卡(兑换话费功能用)
    item_list       5 : *prop   # 礼包的物品列表(兑换话费功能用)
    index_id        6 : integer # 兑换物品的档次ID
}

req_energy_red_packet_exchange_info 312 {
    request {
    }
    response {
        error_code 0 : integer
        items      1 : *packet_exchange # 所有兑换选项的信息
    }
}

req_energy_red_packet_exchange 313 {
    request {
        exchange_id 0 : integer # 配置表的兑换id
        index_id 1 : integer #档次id
    }

    response {
        error_code          0 : integer
        exchange_id         1 : integer
        is_tel_fare         2 : integer # 1 兑换了话费卡 0 非话费卡(通过邮件发放)
        value               3 : integer # 兑换的话费卡或礼包的价值
        red_packet_value    4 : integer # 当前剩余的红包
    }
}

req_black_list_function 314 { # 请求封禁功能
    request {

    }

    response {
        error_code          0 : integer
        function_list       1 : *integer    # 被禁功能id，功能定义在const.black_list.id
    }
}

req_saving_pot_info 315{ # 捕鱼有钱花信息
    request {
    }
    response {
        error_code            0 : integer # 错误码
        saving_state          1 : integer # 存钱罐状态,0不可领取,1可领取
        saving_coin           2 : integer # 存钱罐累计金币值
        saving_multi          3 : integer # 存钱罐翻倍数
        saving_limit          4 : boolean # 存钱罐是否达到累计上限  
        online_reward_cfg     5 : *online_reward_item #在线奖励配置
        online_reward_id      6 : integer # 用户当前处于的配置档位
        online_reward_time    7 : integer # 用户在当前档位的累计时间
        online_reward_state   8 : integer # 用户在当前档位的状态
        online_reward_all_states    9 : *integer #用户所有档位状态 0未开始1开始未完成2完成待领取3已领取
        online_reward_box_cfg      10 : *online_reward_box_item # 奖励宝箱内容配置
        online_reward_vip_cfg      11 : *online_reward_vip_item # 在线奖励vip加成比例配置,百分比需除以100
    }
}

.online_reward_vip_item{ # 在线奖励vip加成比例配置
    vip 0 : integer #vip等级
    percent 1 : integer #百分比perceng%
}

.online_reward_item { # 在线奖励
    id 0 : integer #第几个时间点
    duration 1 : integer #时间节点值,总时间
    reward 2 : integer #奖励类型 1代表1号宝箱,2代表2号宝箱,其他代表金币
    reserve 3 : integer #存钱罐储备金
}

.online_reward_box_item{ # 奖励宝箱内容
    id 0 : integer #宝箱编号
    reward 1 : *prop #奖励配置998翻倍卡1999翻倍卡2 json格式 #[{"id":2,"quantity":10000},{"id":998,"quantity":1},]
    multi 2 : *integer #倍率范围json格式 #[1,2,3,4,5,6,7,8]
    probability 3 : *integer #权重万分比json格式 #[1250,1250,1250,1250,1250,1250,1250,1250]
}

req_saving_pot_reward 316 { # 捕鱼有钱花领奖
    request {
        id                    0 : integer # 领取id,0为存钱罐,1、2、3...为第几个时间点
    }
    response {
        error_code  0 : integer # 错误码
        id          1 : integer # 领取id,0为存钱罐,1、2、3...为第几个时间点
        reward_type 2 : integer # 在线奖励奖励类型 1代表1号宝箱,2代表2号宝箱,其他代表金币
                                # 宝箱里面的物品读excel在线奖励宝箱配置表
        multi       3 : integer # 如果宝箱里有翻倍卡，获得翻倍卡的倍数 
        reward      4 : integer # 获得配置奖励部分
        total_gold  5 : string # 总金币
        vip_reward  6 : integer # vip奖励加成部分
    }
}

req_subscribe_bulletin 317 { # 订阅上榜信息
    request {
        type 0 : integer # 榜单类型; 1: 召唤boss; 2: 猜数字小游戏; 3: 黄金鱼抽奖; 4: 魂石房抽奖
        open 1 : boolean # 开启或关闭
    }
    response {}
}

req_change_icon 318 { # 更换头像
    request {
        id            0 : integer # 头像id
    }
    response {
        error_code     0 : integer # 错误码
        id             1 : integer  # 头像id
    }
}

.box_info {
    lock_type        0 : integer #解锁类型 1：已解锁 2：未解锁 3：已解锁但有时间限制
    box_id           1 : integer #头像框id
    end_time         2 : integer #到期时间
}

.box_type_info { #头像框信息
    box_type             0 : integer #头像框类型 1：全部 2：贵族 3：活动 4: 高贵
    box_info_list        1 : *box_info #头像框列表
}

req_icon_box_info 319 { #查看头像框
    request {

    }
    response {
        error_code          0 : integer # 错误吗
        box_type_list       1 : *box_type_info #头像框类型列表
    }
}

req_change_icon_box 320 { #更换头像框
    request {
        icon_box_id         0 : integer #头像框id
    }

    response {
        error_code          0 : integer #错误码
        icon_box_id         1 : integer #头像框id
    }
}

.rank_item_task_off_reward {
    uid                     0 : string # 玩家uid
    nick_name               1 : string  # 昵称 
    img_url                 2 : string  # 头像
    ranking                 3 : integer # 排名
    score                   4 : integer # 积分(任务的完成数量 可能是积分，可能是打死鱼的数量)
}

req_rank_task_off_reward 321 { # 悬赏任务排行榜
    request {
    }

    response {
        error_code          0 : integer # 错误码
        rank_item_list      1 : *rank_item_task_off_reward # 排行榜列表
    }
}


.option_award_item {
    id         0 : integer #字段索引
    quantity   1 : integer #奖励物品数量
    image      2 : string  #图片路径
}

.turntable_reward {
    award                   0 : prop    #奖励信息
    image                   1 : string  #背景图片
    status                  2 : integer #领取状态 0:不能领取 1:可领取 2:已领取
    cur_step                3 : integer #当前进度
    tol_count               4 : integer #总进度 
    option_award            5 : *option_award_item   #存在该值时奖励为多选N奖励,需要忽略 award字段
}

req_luck_turntable_cfg 322  { #获取抽奖配置
    request {
    }

    response {
        error_code              0 : integer #错误码
        play_status             1 : integer #是否满足参与资格 1:是 0:否
        single_price            2 : string  #单次价格描述
        multi_price             3 : string  #抽多次价格
        turntable_rule          4 : string  #转盘描述
        total_cnt               5 : integer #累积抽奖次数
        reward                  6 : *turntable_reward #奖励信息
        progress                7 : *turntable_reward #抽奖进度
        cur_idx                 8 : integer #当前索引
        ex_reward_switch        9 : integer #累积奖励开关 1:开 2关
        left_count              10 : integer #剩余抽奖次数
        vip_condition           11 : *integer #对应的vip每日可抽奖次数
        cost_items              12 : *cost_item # 消耗道具
    }
}

req_luck_turntable 323 { #幸运转盘
    request {
        count              0 : integer #抽奖次数
    }

    response {
        error_code         0 : integer  #错误码
        idx                1 : *integer #索引
        rewards            2 : *prop    #奖励道具
        ticket             3 : integer  #剩余的奖券
        play_status        4 : integer  #是否满足抽奖资格
        progress           5 : *turntable_reward #抽奖进度
        total_cnt          6 : integer #累积抽奖次数
        left_cost          7 : string #消耗物品的剩余数量(兼容版本15之前新增字段)
        left_count         8 : integer #剩余抽奖次数
    }
}

req_turntable_good_news 324 { #幸运转盘喜报
    request {
    }

    response {
        error_code        0 : integer #错误码
        good_news         1 : *string #喜报
    }
}

req_turn_table_exreward 325 { #领取幸运转盘额外奖励
    request {
        get_idx          0 : integer #领取索引
        award_info       1 : prop #如果为多选奖励/填充选择得奖励道具ID
    }

    response {
        error_code      0 : integer #错误码
        get_idx         1 : integer #领取索引
        reward          2 : *prop   #奖励信息
        progress        3 : *turntable_reward #领奖进度信息
    }
}

.turntable_record{
    event_time         0 : integer #时间
    reward             1 : prop #奖励物品
}

req_lucky_turntable_record 326 { #转盘抽奖记录
    request {
    }

    response {
        error_code      0 : integer #错误码
        record_list     1 : *turntable_record
    }
}

req_share_other 327 {
    request {
        share_type 0 : integer # 1-分享,2-绑定分享人
        share_id   1 : integer # 分享人账号id
    }

    response {
        error_code 0 : integer
        share_type 1 : integer # 1-分享,2-绑定分享人
    }
}

req_share_reward 328 {
    request {
        reward_type 0 : integer # 1-获取奖励信息,2-抽奖
    }

    response {
        error_code  0 : integer
        reward_type 1 : integer # 1-获取奖励信息,2-抽奖
        rewards     2 : string  # 奖品信息列表
        lottery_num 3 : integer # 剩余抽奖次数
        share_id    4 : integer # 被绑定人id
        total_gold  5 : string # 总金币
        total_diamond 6 : integer # 总钻石
    }
}

.new_year_gift { # 新年砸蛋礼包
    rewards 0 : *prop # 奖励内容
    price 1 : integer # 价格 * 100
    original 2 : integer # 原价 * 100
    discount 3 : integer # 折扣
    max_purchase 4 : integer # 最大购买次数
    desc 5 : string # 描述文本
}

req_new_year_activity 329 { # 请求新年砸蛋活动配置
    request {
    }
    response {
        error_code 0 : integer # 错误码

        # 免费奖励部分
        free_rewards 1 : *prop # 免费金蛋奖励
        free_taken 2 : integer # 免费奖励领取次数

        # 付费礼包部分
        pay_gift 3: new_year_gift # 付费礼包
        pay_taken 4 : integer # 付费购买次数

        # 返利奖券
        extra_rewards 5 : *prop # 额外金蛋奖励
        extra_taken 6 : integer # 额外金蛋领取次数

        # 额外部分
        liked 7 : integer # 是否点赞: 0, 未操作; 1, 已赞; 2, 已踩
    }
}

req_new_year_egg 330 { # 请求砸蛋
    request {
        action 0 : integer # 行为: 1，砸免费蛋；2，砸付费蛋；3，砸奖券蛋；4，点赞；5，点踩
    }
    response {
        error_code 0 : integer # 错误码
        action 1 : integer # 行为
        rewards 2 : *prop # 奖励
        pay_gift 3 : new_year_gift # 礼包内容
        order_no 4 : string # 订单号
    }
}


req_exchange_battery_chips 331 { # 请求兑换碎片
    request {
        chip_id 0 : integer		#物品id
	    quantity 1 : integer	#数量
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
	    rewarded 2 : *prop
	    consume_id 3 : integer		#消耗的物品id
	    quantity 4 : integer		#消耗的数量
        exchange_times 5: integer   #同步兑换次数
    }
}

.battery_chip { #炮台碎片信息
    chip_id 0 : integer            #碎片id
    exchange_times 1 : integer     #兑换次数
}

req_battery_chip_exchange_info 332 { #请求炮台碎片兑换信息
    request {

    }
    response {
        error_code 0 : integer
	    battery_chips 1 : *battery_chip  #碎片兑换信息
    }
}

req_compound_battery 333 { # 请求炮台合成 
    request {
        battery_id 0 : integer  #
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        consume_id 2 : integer		#消耗的物品id
	    quantity 3 : integer		#消耗的数量
        battery_id 4: integer       #合成后的炮id
    }
}

req_upgrade_star 334 { # 请求炮台升星 
    request {
        battery_id 0 : integer
    }
    response {
        error_code 0 : integer
        error_msg 1 : string
        consume_id 2 : integer		#消耗的物品id
	    quantity 3 : integer		#消耗的数量
        battery_id 4: integer       #升星后的炮id
    }
}

req_use_battery_skill 335 { # 请求使用炮台技能
    request {
        tag_id 0 : integer  #锁定的鱼id
    }
    response {
        error_code    0 : integer # 错误码
        func_id		  1 : integer # 功能id
        net_id		  2 : integer # 网id
        index		  3 : integer #随机结果
    }
}

req_genbu_raffle_info 336 { # 请求玄武抽奖信息
    request {}
    response {
        error_code 0 : integer # 错误码
        title 1 : string # 标题
        bg_image 2 : string # 背景图
        rewards 3 : *prop # 物品奖励
        big_prizes 4 : *integer # 大奖的下标
        max_times 5 : integer # 每日次数上限
        today_times 6 : integer # 今日抽奖次数
        cost_items 7 : *prop # 消耗道具
    }
}

req_raffle_genbu 337 { # 请求玄武抽奖
    request {}
    response {
        error_code 0 : integer # 错误码
        count 1 : integer # 今日抽奖次数
        index 2 : integer # 抽中的下标
        rewards 3 : *prop # 获得奖励
        props 4 : *prop # 消费的道具剩余的数量
        total_gold 5 : string # 总金币
        total_diamond 6 : integer # 总钻石
    }
}

.new_year_log {
    timestamp 0 : integer # 事件发生时间
    action 1 : integer # 行为: 同协议336
    rewards 2 : *prop # 奖励内容
}

req_new_year_log 338 { # 请求新年砸蛋日志
    request {
        index 0 : integer # 第几页
        max 1 : integer # 每页最多日志数量
    }
    response {
        error_code 0 : integer # 错误码
        index 1 : integer
        max 2 : integer 
        list 3 : *new_year_log # 内容
    }
}

.record_drift_bottle {
    bottle_id           0 : string     # 漂流瓶id(逐渐增大，用string安全稳定)
    end_time            1 : string      # 瓶子截止时刻（秒数，用string）
    item                2 : prop        # 道具（根据id到物品表找到物品名称）
    status              3 : integer     # 状态 1 还未被领取 2已经被领取（已被打捞）
    name_receive        4 : string      # 领取了漂流瓶的玩家的昵称（打捞者名称）
    passwd              5 : string      # 密码（中间字符用*屏蔽）
}

#打开漂流瓶界面
req_open_drift_bottle_ui 339 {
    request {

    }

    response {
        error_code      0 : integer                 # 错误码
                                                    #我的瓶子记录，由s2c.push_drift_bottle_event下发
        count_created   1 : integer                 # 今日已创建瓶子的个数
    }
}

# 请求创建漂流瓶
req_create_drift_bottle 340 {
    request {
        item            0 : prop        # 放入到瓶子的道具
        passwd          1 : string      # 瓶子密码
    }

    response {
        error_code      0 : integer     # 错误码
        # 创建成功，新增的漂流瓶通过s2c.push_drift_bottle_event下推
        item_remain     1 : prop        # 剩余物品（放入瓶子的道具的剩余数量，客户端刷新背包）
        bottle_id       2 : string      # 漂流瓶id
        passwd          3 : string      # 漂流瓶密码
        count_created   4 : integer     # 今日已创建瓶子的个数
    }
}

# 搜索漂流瓶
req_search_drift_bottle 341 {
    request {
        bottle_id           0 : string     # 漂流瓶id
    }

    response {
        error_code              0 : integer             # 错误码
        record_bottle           1 : record_drift_bottle # 查找到的瓶子记录
        count_invalid_passwd    2 : integer             # 输错密码的次数(被搜索的这个瓶子)
    }
}

# 输入密码领取漂流瓶
req_receive_drift_bottle 342 {
    request {
        bottle_id           0 : string      # 漂流瓶id
        passwd              1 : string      # 输入的密码
    }

    response {
        error_code          0 : integer     # 错误码
        item                1 : prop        # 领取到的道具
        end_time_cooldown   2 : string      # 如果连续三次输错密码(error_code为153008)，进入冷却时间，返回冷却结束时刻（客户端显示倒计时）
        count_invalid_passwd    3 : integer # 输错密码的次数(被搜索的这个瓶子)
        total_diamond           4 : integer # 当前拥有的总钻石数
    }
}


.like_award { #点赞数对应的奖励列表
    index_id    0 : integer #索引ID
    count       1 : integer #需要的点赞次数
    content_title   2 : string #标题内容
    item        3 : *prop  #奖励列表
    btn_status     4 : integer #按钮状态 0:未达到 1：可领取 2：已领取 3：活动结束
}

req_gather_likes_info 343 { # 请求集赞信息
    request {

    }
    response {
        error_code  0 : integer # 错误码
        curr_all_like_count 1 : integer # 全服点赞次数
        curr_owner_like_count 2 : integer # 自己点赞次数
        all_like_award_list 3 : *like_award #全服点赞奖励列表
        own_like_award_list 4 : *like_award #自己点赞奖励列表
    }
}

req_take_gather_likes_award 344 { # 领取集赞奖励
    request {
        index_id      0 : integer #奖励配置表index_id
        type    1 : integer #奖励类型 1:个人点赞奖励 2：全服点赞奖励
    }

    response {
        error_code 0 : integer #错误码
        award_list 1 : *prop    #奖励
    }
}

req_battery_likes 345 { # 请求炮分享点赞
    request {
    
    }

    response {
        error_code  0 : integer # 错误码
        curr_all_like_count 1 : integer # 全服点赞次数
        curr_owner_like_count 2 : integer # 自己点赞次数
        all_like_award_list 3 : *like_award #全服点赞奖励列表
        own_like_award_list 4 : *like_award #自己点赞奖励列表
    }
}

req_lucky_box_info 346 { # 请求幸运宝箱信息(炮台抽奖活动)
    request {}
    response {
        error_code 0 : integer # 错误码
        reward_ids 1 : *integer # 物品奖励id
        reward_num 2 : *item_num # 奖励物品对应数量范围
        big_prizes 3 : *integer # 大奖的下标 0不是大奖1是大奖
        cost_items 4 : *prop # 消耗道具
    }
}

.item_num{
    range 1 : *integer # 数量范围,1个值代表数量,2个值代表范围
}

req_open_lucky_box 347 { # 开启幸运宝箱
    request {
        open_type 0 : integer # 开启类型 1单次开启2十连开启
    }
    response {
        error_code 0 : integer # 错误码 201001活动未开启,201002开启道具不足弹出购买提示
        open_type 1 : integer # 开启类型 1单次开启2十连开启
        indexs 2 : *integer # 每次抽中的下标,第几项奖励
        rewards 3 : *prop # 获得奖励
        props 4 : *prop # 消费的道具剩余的数量
        total_gold 5 : string # 总金币
        total_diamond 6 : integer # 总钻石
    }
}

req_exchange_soul_bead 348 { # 魂珠合成
    request {
        consume_item        0 : prop # 消耗的道具和数量
    }

    response {
        error_code      0 : integer     # 错误码
        result          1 : boolean     # true 合成成功 false 合成失败
        rewarded        2 : given_items # 奖励得到的道具
        remain_consume  3 : prop        # 消耗道具的剩余数量
        count_exchanged 4 : integer     # 今天已经合成的次数
    }
}

req_open_exchange_soul_bead_ui 349 { # 打开魂珠合成界面
    request {

    }

    response {
        error_code      0 : integer     # 错误码
        count_exchanged 1 : integer    # 今天已经合成的次数
    }
}

mark_world_boss_notice 350 { # 标记世界boss预告
    request {
    }
    response {
        error_code 0 : integer # 错误码
    }
}

req_energy_room_xp_reward 351 { # 请求领取魂石能量房体验奖励
    request {

    }
    response {
        error_code 0 : integer # 错误码
        rewards    1 : *prop   # 奖励道具
        total_gold 5 : string # 总金币
        total_diamond 6 : integer # 总钻石
    }
}

gang_invite_users 352 { # 邀请玩家加入公会
    request {
        uids 0 : *string # 邀请人的玩家ID
        message 1 : string # 邀请留言
    }
    response {
        error_code 0 : integer # 错误码
        uids 1 : *string # 邀请成功玩家ID
    }
}

req_refuse_invitation 353 { # 拒绝邀请
    request {
        duration 0 : integer # 拒绝多久，单位秒
    }
    response {
        error_code 0 : integer 
        refuse_invite_expire 1: integer # 拒绝邀请过期时间
    }
}

req_compound_soul_stone 354 { # 魂石合成
    request {
        id        0 : integer # 魂石合成配置表id
        quantity  1 : integer # 数量
    }

    response {
        error_code      0 : integer     # 错误码
        rewarded        1 : given_items # 奖励得到的道具
        remain_consume  2 : prop        # 消耗道具的剩余数量
    }
}

req_sync_battery_skill_status 355 { # 请求同步技能使用状态
    request {
        action 0 : integer # 1 锁定 2解除锁定 3 播放技能动画
        param 1 : integer # 附带参数直接传回客户
    }

    response {
        error_code      0 : integer     # 错误码
        param 1 : integer
    }
}

req_record_download 356 { # 请求记录分段下载
    request {
        room_id 0 : integer #下载房间id
        result 1 : integer #下载结果 1:成功 2：失败
    }

    response {
        error_code  0 : integer  #错误码
    }
}

req_change_pay_type 357 { # 请求切换支付方式
    request {
        sdk_pay_type 0 : integer #当前的支付方式
    }

    response {
        error_code   0 : integer #错误码
        sdk_pay_type 1 : integer #切换之后的支付方式
    }
}

.game_broadcast_info { # 跑马灯信息 见:s2c.sproto: `game_broadcast_info 35`
    id 0 : integer
    info 1 : *string
    str 2 : string
    order 3 : integer
    style 4 : integer
}

req_last_broadcasts 358 { # 请求跑马灯的最近记录
    request {
        type 0 : integer # 跑马灯类型: 1 系统通知; 2 世界消息 
    }
    response {
        error_code 0 : integer # 错误码
        type 1 : integer # 跑马灯类型
        list 2 : *game_broadcast_info # 跑马灯信息: 最新的排在数组尾部
    }
}

req_broadcast_guide 359 { # 标记跑马灯引导
    request {}
    response {
        error_code 0 : integer
    }
}

req_set_two_passwd 360 { #设置二级密码
    request {
        passwd 0 : string
        code 1 : string
        phone_number 2 : string
    }
    response {
        error_code 0 : integer
        left_count  1 : integer       #剩余次数
    }
}

req_two_passwd_verification 361 { #验证二级密码
    request {
        passwd 0 : string
    }
    response {
        error_code 0 : integer
    }
}

req_bind_phone_idcard 362 { #请求绑定手机及实名认证
    request {
        name    0 : string   #名字
        idcard  1 : string   #身份证号
        phone_number 2 : string #电话号码
        code 3 : string #验证码
    }
    response {
        error_code  0 : integer     #错误码
        rewards     1 : *prop       #实名认证奖励
    }
}

req_two_passwd_info 363 {
    request {
        
    }
    response {
        error_code  0 : integer     #错误码
        left_count  1 : integer       #剩余次数
    }
}

req_thanos_raffle_info 364 { # 请求灭霸蟹抽奖信息
    request {}
    response {
        error_code 0 : integer # 错误码
        title 1 : string # 标题
        bg_image 2 : string # 背景图
        rewards 3 : *prop # 物品奖励
        big_prizes 4 : *integer # 大奖的下标
        max_times 5 : integer # 每日次数上限
        today_times 6 : integer # 今日抽奖次数
        cost_items 7 : *prop # 消耗道具
    }
}

req_thanos_raffle 365 { # 请求灭霸蟹抽奖
    request {}
    response {
        error_code 0 : integer # 错误码
        count 1 : integer # 今日抽奖次数
        index 2 : integer # 抽中的下标
        rewards 3 : *prop # 获得奖励
        props 4 : *prop # 消费的道具剩余的数量
        total_gold 5 : string # 总金币
        total_diamond 6 : integer # 总钻石
    }
}

.guess_info {
    cards 0 : *integer #当前牌
    bet_num 1 : integer #玩家下注数
    total_bet_num 2 : string #所有玩家下注数
}

.guess_user_info {
    uid 0 : string
    account_id 1 : integer 
    vip 2 : integer
    nickname 3 : string
    img_url 4 : string
    bet_num 5 : integer
    rank 6 : integer
    gold 7 : string
}

guess_sign_up 366 { #请求进入竞猜游戏
    request {
        room_type 0 : integer #房间类型类型 1-金币房 2-能量房 
    }
    response {
        error_code 0 : integer
        total_gold 1 : string
        stage 2   : integer #当前期数
        status 3 : integer #当前状态
        wait_time 4 : integer #当前状态的等待时间
        red_info 5 : guess_info #红方信息
        blue_info 6 : guess_info #蓝方信息
        is_first 7 : integer #是否首次 0-不是 1-是
        room_id 8 : integer
        rank_type 9 : integer #排行榜类型
        red_result 10 : integer #红方结果
        blue_result 11 : integer #蓝方结果
        drum_limit 12 : string #鼓锤限制
        bet_limit 13 : string #下注限制
        sgclient_common_args_cfg 14 : string #前端显示配置
        guess_time_cfg 15 : string #各状态时间配置
        morale 16 : string #士气值
        red_guess_info 17 : *guess_user_info #红方翻牌人信息
        blue_guess_info 18 : *guess_user_info #蓝方翻牌人信息
        is_settle 19 : integer #是否未结算 0-不是 1-是
        open_rank 20 : integer #开牌阶段排名
    }
}

guess_quit 367 { #请求退出竞猜游戏
    request {
        morale_exchange 0 : integer #0-退出不兑换 1-退出兑换
    }
    response {
        error_code 0 : integer #错误码
        total_gold 1 : string # 总金币
        total_energy 2 : string # 总能量
    }
}

guess_bet 368 { #请求竞猜下注
    request {
        stage 0   : integer #当前期数
        red_bet_num 1 : integer #红方下注数
        blue_bet_num 2 : integer #蓝方下注数
    }
    response {
        error_code    0 : integer #错误码
        red_bet_num 1 : string #玩家红方下注数
        blue_bet_num 2 : string #玩家蓝方下注数
        red_total_bet_num 3 : string #所有玩家红方下注数
        blue_total_bet_num 4 : string #所有玩家蓝方下注数
        morale 5 : string #士气值
        red_cur_bet_num 6 : string #玩家本次红方下注数
        blue_cur_bet_num 7 : string #玩家本次蓝方下注数
    }
}

req_guess_rank 369 { #请求竞猜排行榜
    request {
    }
    response {
        error_code    0 : integer #错误码
    }
}

.guess_record {
    stage 0 : integer
    red_cards 1 : *integer
    blue_cards 2 : *integer
    red_result 3 : integer
    blue_result 4 : integer
}

req_guess_record 370 { #请求竞猜记录
    request {
    }
    response {
        error_code    0 : integer #错误码
        guess_record  1 : *guess_record
    }
}

req_guess_user_list 371 { #请求竞猜玩家列表
    request {
    }
    response {
        error_code    0 : integer #错误码
    }
}

req_join_private_table 372 { #请求加入私人桌子
    request {
        is_create 0 : boolean   # 是否新建
        room_id 1 : integer     # 房间id
        private_id 2 : integer  # 私人桌子id
    }
    response {
        error_code 0 : integer
        players 1 : *table_player
        chair_id 2 : integer
        room_id 3 : integer
        frozen_end_time 4 : integer
        table_id 5 : integer
        table_status 6 : integer           # 桌子状态
        table_type 8 : integer             # 桌子类型
        room_slots_open 9 : boolean        # 拉霸机开关
        room_slots_score 11 : integer      # 拉霸机房间积分
        room_slots_costs 12 : *integer     # 拉霸机花费积分(分成三个档次)
        room_pool 13 : string              # 彩金池
        room_slots_max_score 14 : integer  # 拉霸机累计最大积分
        private_id 15 : integer            # 私人桌子id
        p_table_expire_t 16 : integer      # 私人桌子过期时间
        creator_uid 17 : string            # 私人桌子创建者uid
        p_items 18 : *prop                 # 私人桌子消耗道具 
    }
}

req_invite_join_private_table 373 { # 邀请其他人加入私人桌子
    request {
        account_id 0 : integer # 接收邀请的玩家账号id
        room_id    1 : integer # 房间id
        private_id 2 : integer # 私人桌子id
    }
    response {
        error_code 0 : integer # 错误码
    }
}

req_renew_private_table 374 { # 请求私人桌子续费
    request {
        private_id 1 : integer # 私人桌子id
    }
    response {
        error_code 0 : integer # 错误码
        total_gold 1 : string # 总金币
        total_diamond 2 : integer # 总宝石
        expire_time 3 : integer # 过期时间
        p_items 4 : *prop # 消耗的道具
    }
}

.private_table { # 私人桌子信息
    room_id 0 : integer # 房间id
    private_id 1 : integer # 私人桌子id
    num_player 2 : integer # 当前人数
    expire_time 3 : integer # 到期时间
}

req_private_table_list 375 { # 请求获取私人桌子列表
    request {
    }
    response {
        error_code 0 : integer # 错误码
        private_tables 1 : *private_table
    }
}

req_complete_app 376 { # 请求完整下载
    request {
    }
    response {
        error_code 0 : integer # 错误码
        reward_list 1 : *prop  # 奖励列表
        total_gold 2 : string # 总金币
        total_diamond 3 : integer # 总钻石
    }
}

req_complete_app_list 377 { # 请求完整下载奖励列表
    request {
    }
    response {
        error_code 0 : integer # 错误码
        reward_list 1 : *prop  # 奖励列表
        total_gold 2 : string # 总金币
        total_diamond 3 : integer # 总钻石
    }
}

reject_private_table_invite 378 { # 拒绝加入私人桌子
    request {
        account_id 0 : integer # 邀请方的玩家账号id
    }
    response {
        error_code 0 : integer # 错误码
    }
}

req_take_sea_soul_award 379 { #领取海魂奖励
    request {
        room_id 0 : integer # 房间id
    }
    response {
        error_code 0 : integer # 错误码
        award 1 : *prop # 奖励
    }
}

.boss_lucky_prop { # 道具
    id 0 : integer
    quantity 1 : integer
    quality 2 : integer #品质 1-极品卡 2-特级卡 3-高质卡 4-普通卡
}

req_boss_lucky_list 380 { #请求幸运抽奖奖品信息
    request {
        room_id 0 : integer
    }
    response {
        error_code 0 : integer # 错误码
        normal_num 1 : integer # 累计普通抽奖次数,10次后清0
        max_num 2 : integer # 普通抽奖最大累计次数
        normal_list 3 : *boss_lucky_prop # 普通奖励列表信息
        lucky_list 4 : *boss_lucky_prop # 幸运奖励列表信息
        is_first 5 : integer # 是否首次抽奖 0-否 1-是
        lucky_price 6 : string #付费礼包价格
    }
}

req_boss_lucky_lottery 381 { #请求幸运抽奖
    request {
        lottery_type 0 : integer # 抽奖类型 0-关闭抽奖界面 1-普通抽奖 2-幸运抽奖
        room_id 1 : integer
    }
    response {
        error_code 0 : integer # 错误码
        award_list 1 : *prop # 奖励
    }
}

req_boss_lucky_gift 382 { #请求购买抽奖礼包
    request {
        room_id 0 : integer
    }
    response {
        error_code 0 : integer # 错误码
        gid 1 : integer        # 礼包ID
        extra 2 : string       # 订单号
    }
}

.sail_player {
    uid 0             : string # 账号uid
    nickname 1        : string # 昵称
    gold 2            : string  # 金币或者能量
    vip 3             : integer # vip
    img_url 4         : string # 头像
    icon_box_id 5     : integer # 头像框id
    route 6           : integer # 航线id
}

sailing_room_sign_up 383 {  # 登陆sailing_room
    request {
        room_id 0 : integer # 房间id
        ignore_table_id 1 : integer # 不会坐下的桌子id
    }
    response {
        error_code 0 : integer # 错误码
        players 1 : *sail_player # 房间玩家信息
        room_id 2 : integer # 房间id
        table_status 3 : integer # 桌子状态
        table_id 4 : integer # 桌子id
        status_start_time 5 : integer # 状态开始时间
        gold 6 : string # 金币数量
        energy 7 : string # 能量数量
    }
}

sailing_room_quit 384 { # 退出sailing_room
    request {
        mark 0 : integer # response 里原样返回,辅助标识房间切换
    }
    response {
        error_code 0 : integer
        mark 1 : integer # 错误码
    }
}

req_sail_event 385 { # 航行事件
    request {
        route 0 : integer # 航线
        type 1 : integer # 1.选择航线 2.离开航线 3.航行出发
    }
    response {
        error_code 0 : integer # 错误码
        route 1 : integer
        type 2 : integer
    }
}

get_sail_record 386 { # 获取航行记录
    request {

    }
    response {
        error_code 0 : integer # 错误码
    }
}

get_sail_detail 387 { # 获取详细航行记录
    request {
        sailing_id 0 : integer # 局数id
    }
    response {
        error_code 0 : integer # 错误码
        sailing_id 1 : integer # 局数id
        detail_info 2 : string # 详细结果
    }
}

.sailing_room {
    room_id 0 : integer # 房间id
    name 1 : string # 房间名称
    type 2 : integer # 房间类型
    min_gold 3 : integer   # 金币限制
    min_energy 4 : string  # 能量限制
    min_vip 5 : string # vip限制
    treasure 6 : string # 宝藏金额
    route_num 7 : integer # 航线数量
    start_limit 8 : integer # 开启游戏最少人数
    wait_time 9 : integer # 等待时长
    setout_time 10 : integer # 准备时长 
    rob_time 11 : integer # 抢宝时长
    cal_time 12 : integer # 结算时长
    is_open 13 : boolean # 是否开启
}

req_sailing_room_info 388 { # 请求sailing_room信息
    request {
    }
    response {
        error_code 0 : integer # 错误码
        room_list 1 : *sailing_room # 房间列表
    }
}

req_set_auto_sail 389 { # 请求设置自动航行
    request {
        sail_times 0 : integer # 出航次数
        win_limit 1 : string # 收益上限
        lose_limit 2 : string # 损失上限
    }
    response {
        error_code 0 : integer # 错误码
        is_auto_sail 1 : boolean # 自动抢状态
        route 2 : integer # 航线
    }
}

get_auto_sail_settings 390 { # 请求自动航行设置
    request {
        
    }
    response {
        error_code 0 : integer # 错误码
        sail_times 1 : integer # 出航次数
        win_limit 2 : string # 收益上限
        lose_limit 3 : string # 损失上限
    }
}

req_guess_open_card 391 { #请求竞猜开牌
    request {
        open_card 0 : integer #请求开的第几张牌
    }
    response {
        error_code    0 : integer #错误码
    }
}

check_sail_status 392 { # 客户端定时发送,防止不活跃被踢掉
    request {

    }
    response {
        error_code    0 : integer #错误码
    }
}

.sg_game {
    id 0 : integer          # 游戏id
    name 1 : integer        # 名称    
    start_time 2 : string   # 开启时间
    end_time 3 : string     # 关闭时间
    open_status 4 : integer # 0 关闭 1 开启
    start_date 5 : string   # 开启日期
    end_date 6 : string     # 关闭日期
}

req_sg_games_info 393 { # 请求sg小游戏信息
    request {

    }
    response {
        error_code 0 : integer # 错误码
        list 1 : *sg_game # 游戏列表
    }
}

.auth_auto_sail_info {
    room_id 0 : integer # 房间id
    put_money 1 : string # 投入金额
    times 2 : integer # 寻宝次数
    win_limit 3 : string # 寻宝收益上限
    lose_limit 4 : string # 寻宝损失下限
    cur_money 5 : string # 当前金额
}

req_auth_auto_sail 394 { # 请求委托寻宝
    request {
        type 0 : integer # 0 查询 1 委托
        room_id 1 : integer # 房间id
        put_money 2 : string # 投入金额
        times 3 : integer # 寻宝次数
        win_limit 4 : string # 寻宝收益上限
        lose_limit 5 : string # 寻宝损失下限
    }
    response {
        error_code 0 : integer # 错误码
        type 1 : integer # 0 查询 1 委托
        list 2 : *auth_auto_sail_info # 各房间委托信息
        room_id 3 : integer # 房间id
        route 4 : integer # 航线
        gold 5 : string # 玩家金币
        energy 6 : string # 玩家能量
    }
}

req_stop_auto_sail 395 { # 请求结束委托寻宝
    request {
        take_money_back 0 : integer # 0 不取回 1 取回
    }
    response {
        error_code 0 : integer # 错误码
        take_money_back 1 : integer # 0 不取回 1 取回
        get_money 2 : string # 取回的金额
        total_gold 3 : string # 总金币数量
        total_energy 4 : string # 总能量
    }
}

req_room_up_reward_info 396 { # 请求升场奖励信息
    request {
        room_id 0 : integer
    }
    response {
        error_code 0 : integer # 错误码
        reward_list 1 : *prop # 奖励列表
        receive_flag 2 : integer # 领取标识 0-未领取 1-已领取 
    }
}

req_room_up_reward 397 { # 请求领取升场奖励
    request {
        room_id 0 : integer
    }
    response {
        error_code 0 : integer # 错误码
        reward_list 1 : *prop # 奖励列表
        room_id 2 : integer
        total_gold 3 : string # 总金币
        total_diamond 4 : integer # 总钻石
    }
}

# 礼包时间
# 点击明日礼包按钮，打开明日礼包界面
# 登陆退出房间 弹出明日礼包
req_notify_gift_event 398 {
    request {
        gift_id     0 : integer # 礼包id
        event_id    1 : integer # 事件id 看const.gift.event    
        can_receive 2 : integer # -1不区分是否可领取 0 不可领取 1可领取
    }

    response {
        error_code      0 : integer # 错误码
        gift_id         1 : integer # 礼包id
    }
}

.jackpot_prop { # 道具
    id 0 : integer
    quantity 1 : string
}

req_jackpot_lottery 399 {  #彩金抽奖
    request {
        room_id     0 : integer #房间id
        lottery_type  1 : integer #抽奖类型
    }

    response {
        error_code     0 : integer #错误码
        award          1 : jackpot_prop  #奖励
        award_index    2 : integer #奖励索引
        pool           3 : string #当前池子的值
        jackpot_score  4 : string #当前积分
    }
}

req_jackpot_panel_info 400 {  #请求彩金翻翻乐抽奖界面
    request {   
    }
    response {
        error_code     0 : integer #错误码
    }
}

req_guess_thumb_up 401 { #请求竞猜点赞
    request {
        thumb_up 0 : *integer #点赞数
    }
    response {
        error_code    0 : integer #错误码
    }
}

req_guess_exchange 402 { #请求竞猜兑换士气
    request {
        id 0 : integer #兑换士气的物品id
        quantity 1 : string #兑换士气的物品数量
    }
    response {
        error_code 0 : integer #错误码
        morale     1 : string  #总士气
        id         2 : integer #道具id
        count      3 : string  #道具剩余数量
    }
}

.gift_guess_info {
    product_id 0 : string # 商品id
    rewards    1 : *prop   # 奖励
    price      2 : string  # 价格
    name       3 : string  # 名称    
    desc       4 : string  # 描述
    original_price 5 : string  # 原价
}

req_guess_gift_info 403 {
    request {
    }
    response {
        error_code      0 : integer #错误码
        gift_guess_info 1 : *gift_guess_info #礼包信息
    }
}

req_guess_gift 404 {
    request {
        product_id 0 : string #礼包id
    }
    response {
        error_code    0 : integer #错误码
        gid           1 : integer # 礼包ID
        extra         2 : string  # 订单号
    }
}

req_mall_exchange_event 405 {
    request {
        event_id        0 : integer # 事件id，看const.mall_exchange.event_ids
        tab_id          1 : integer # 专区id
    }

    response {
        error_code      0 : integer # 错误码
    }
}

use_energy_wave 406 {           # 使用波塞冬能量波
    request {
        fishes 0 : *victim      # 炸到的鱼
    }
    response {
        error_code 0 : integer  # 错误码
        fishes 1 : *victim      # 死掉的鱼
    }
}

.click_event { # 点击事件
    event_type            0 : integer #事件类型
    pos                   1 : integer #点击位置
    id                    2 : integer #物品id(礼包、月卡、白送50)
    click_type            3 : integer #点击类型 1：主动点击 2：后台弹出
}

req_click_events 407 { # 扩充点击事件,多条点击事件一起发送
    request {
        click_events 0 : *click_event # 点击事件
    }
    response {
        error_code            0 : integer #错误码
    }
}

.rank_award_config {
    start_rank  0 : integer # 起始排名
    end_rank    1 : integer # 结束排名
    award       2 : *prop   # 奖励
    auditing    3 : integer # 是否需要审核。0.否；1.是
}

req_multi_channel_rank_award_config 408 { # 请求多渠道排行榜奖励配置
    request {
        rank_type        0 : integer # 排行榜类型，28日榜，29总榜
    }
    response {
        error_code       0 : integer # 错误码
        award_config     1 : *rank_award_config # 奖励列表
    }
}

.certificate_task_info {
    task_id 0 : integer    #任务ID
    completed_num 1 : integer  #完成数量
    status 2 : integer     #任务状态 1未完成  2完成但没有领取奖励 3 已领取奖励
    repeat_num 3 : integer  #重复次数
}

req_certificate_task_list 409 {
    request {
    }
    response {
        error_code 0 : integer #错误码
        task_list 1 : *certificate_task_info  # 任务信息
        reset_num 2 : integer #剩余刷新任务次数
        sign_box_flag 3 : integer #宝箱标志 0：未签到 1：已签到
        left_free_reset_times 4 :integer #剩余免费刷新次数
    }
}

req_refresh_task 410 {
    request {
        task_id 0 : integer #任务ID  
    }
    response {
        error_code 0 : integer #错误码
        old_task_id 1 : integer #旧的任务id
        task_id 2 : integer #刷新的任务ID
        reset_num 3 : integer #剩余刷新任务次数
        total_diamond 4 : integer # 总宝石
        left_free_reset_times 5 : integer #剩余免费刷新次数
    }
}

req_get_sign_box 411 {
    request { 
    }
    response {
        error_code 0 : integer #错误码
        prop_list 1 : *prop #返回的道具列表
    }   
}

.status_info{
    certificate_type        0 : integer #证书类型 1普通 2高级 3特殊
    status                  1 : integer #领取状态 1不可领取 2可领取 3已领取
}

.certificate_award{
    level                   0 : integer #证书等级
    status_list              1 : *status_info #领取状态
}

req_certificate_award_panel 412 {
    request {

    }

    response {
        error_code      0 : integer #错误码
        awards          1 : *certificate_award #证书奖励
        buy_status      2 : integer #证书购买按钮状态 1：可以购买 2：已购买不能再购买
        certificate_level   3 : integer #证书等级
        certificate_type    4 : integer #证书类型 1普通 2高级 3特殊
        certificate_exp     5 : integer #证书经验值
        week_exp       6 : integer #本周已获得经验值
        task_redpoint  7 : integer #任务页签红点 1置红点 2不置红点
        certificate_rand     8 : integer #当前是第几轮
        before_certificate_exp      9 : integer #打开之前的经验值
        before_certificate_level    10 : integer #打开界面之前的证书等级
    }
}

.guaguaka{
    certificate_type    0 : integer #证书类型
    item_list           1 : *prop #可刮出的奖品
    prop_id             2 : integer #刮刮卡id
}


req_take_certificate_award 413 {
    request {
        level 0 : integer #等级
    }

    response {
        error_code  0 : integer #错误码
        items       1 : *prop #奖励的道具
        level       2 : integer #等级
        take_type 3 : integer #证书类型 1免费 2付费 3领取两个
        guaguaka_info 4 : *guaguaka #刮刮卡信息
        total_gold 5 : string #总金币
        total_diamond 6 : integer # 总宝石
        total_fish_gold 7 : integer #鱼币
    }
}

.certificate_exchange {
    order_id                 0 : integer # 兑换物序号，可以用来做排序，越小越靠前
    goods_uid                1 : integer
    goods                    2 : *prop
    goods_spend              3 : *prop
    certificate_level        4 : integer #证书等级
    certificate_type         5 : integer #证书类型 1普通 2高级 3特殊
    limit                    6 : integer # 玩家剩余的兑换次数
    is_high_level_exchange   7 : integer #是否允许高等级证书持有者兑换 0 不允许 1 允许
    limt_cycle               8 : integer # 1 日限购 2 周限购 ，3 月限购
}

req_certificate_exchange_info 414 { # 请求证书兑换信息
    request {
       
    }
    response {
        error_code      0 : integer
        exchange_list   1 : *certificate_exchange    # 兑换商品列表
    }
}

req_exchange_certificate 415 { #请求兑换
    request {
        goods_uid      0 : integer
        times         1 : integer  # 购买数量
    }

    response {
        error_code      0 : integer
        goods_uid        1 : integer 
        items           2 : *prop  # 兑换获得的物品
        limit           3 : integer # 玩家剩余的兑换次数
        goods_spend_remain     4 : *prop  # 兑换消耗物剩余量
        total_gold 5 : string # 总金币
        total_diamond 6 : integer # 总宝石
    }
}

.certificate_show_award {
    item_id                0 : integer #物品id(显示道具图标用)
    desc                   1 : string #描述
}

.certificate_info {
    certificate_type        0 : integer #证书类型
    show_award              1 : *certificate_show_award #显示的奖励
}

req_certificate_buy_panel 416 { #请求证书购买界面
    request {
        
    }

    response {
        error_code      0 : integer
        certificate_list    1 : *certificate_info
        price               2 : integer
    }

}

req_buy_certificate 417 { #请求购买等级证书
    request {
        certificate_type    0 : integer #等级证书
    }

    response {
        error_code          0 : integer
        order_number  1 : string #订单号
    }
}

req_buy_certificate_level 418 {#请求购买证书等级
    request {
        level       0 : integer #购买的等级
    }

    response {
        error_code  0 : integer
        order_number  1 : string #订单号
    }
}

req_take_certificate_all 419 {#一键领取等级奖励
    request {

    }

    response {
        error_code  0 : integer #错误码
        items       1 : *prop #奖励的道具
        total_gold 2 : string #总金币
        total_diamond 3 : integer # 总宝石
        total_fish_gold 4 : integer #鱼币
    }
}

req_level_award_guaguale 420 {#请求等级奖励刮刮乐
    request {
        level   0 : integer #等级
        certificate_type 1 : integer #证书类型
    }

    response {
        error_code  0 : integer #错误码
        items       1 : *prop #刮出来的道具
        level   2 : integer #等级
        take_type 3 : integer #证书类型 1免费 2付费
        total_gold 4 : string #总金币
        total_diamond 5 : integer # 总宝石
        total_fish_gold 6 : integer #鱼币
    }
}

# 请求服务端是否用新版本的红包
req_if_new_version_red_packet_ui 421 {  
        request {}
        
        response {
            error_code          0 : integer # 错误码
            account_id  1: integer
            is_new    2 : boolean
            is_close_ui 3 : boolean  # 临时版本屏蔽UI
        }
 }

# 请求一种类型的抽奖的奖盘展示的路径id
# 根据路径id到房间彩金路径配置查找记录
req_room_draw_path_id_cfg 422 {
    request {
        draw_type           0 : integer # 1 A抽奖抽 2 B1抽奖 3 B2抽奖 4 C抽奖（暂时是请求B2付费抽奖奖盘，需要服务器计算概率）
    }

    response {
        error_code          0 : integer # 错误码
        draw_type           1 : integer # 1 A抽奖抽 2 B1抽奖 3 B2抽奖 4 C抽奖
        draw_path_id_cfg    2 : integer # 抽奖路径id（根据id到房间彩金路径配置查找记录）
    }
}

# 请求红包活动配置 可以看 数据表/红包抽奖活动.xml

req_red_packet_draw_cfg 423 {
    request {
    
    }
    response {
        error_code          0 : integer # 错误码
        cfg_id           1 : *integer # 使用到的id 数据表/红包抽奖活动.xml
    }
}

send_mail 424 { # 发送邮件
    request {
        to_acc_id   0 : integer  # 玩家account_id
        content     1 : string   # 邮件内容
        type        2 : integer  # 发送类型，默认写邮件。0写邮件，1回邮件
        reply_guid  3 : string   # 邮件唯一标识, 回邮件使用
    }
    response {
        error_code  0 : integer
        type        1 : integer  # 发送类型，默认写邮件。0写邮件，1回邮件
    }
}

req_friend_mail 425 { # 获取好友邮件
    request {
    }
    response {
        error_code      0 : integer  # 错误码
        recv_switch     1 : integer  # 接收邮件开关，默认开启。0关闭，1开启
        reply_switch    2 : integer  # 回复邮件开关，默认关闭。0关闭，1开启
        remain_time     3 : integer  # 玩家可发送邮件剩余次数， -1代表无穷
        shield_acc_ids  4 : *integer # 屏蔽接收用户邮件列表
    }
}

set_friend_mail 426 { # 设置好友邮件
    request {
        recv_switch   0 : integer  # 接收邮件开关，默认开启。0关闭，1开启
        shield_acc_id 1 : integer  # 屏蔽接收用户邮件
    }
    response {
        error_code    0 : integer # 错误码
        recv_switch   1 : integer # 接收邮件开关，默认开启。0关闭，1开启
        shield_acc_id 2 : integer # 屏蔽接收用户邮件
    }
}

.money_border {
    money_border_id     0 : integer # 货币框id
    end_time            1 : integer # 到期时间
}

req_money_border 427 { #查看货币框
    request {
    }
    response {
        error_code          0 : integer # 错误吗
        money_border_data   1 : *money_border # 货币框
    }
}

req_change_money_border 428 { #更换货币框
    request {
        money_border_id     0 : integer # 货币框id
    }
    response {
        error_code          0 : integer # 错误码
        money_border_id     1 : integer # 货币框id
    }
}

req_user_border 429 { #查看当前使用头像框和货币框
    request {
    }
    response {
        error_code                  0 : integer # 错误吗
        current_icon_box_id         1 : integer # 当前头像框
        current_money_border_id     2 : integer # 当前货币框
    }
}

req_pirate_bomb 430 { # 海盗船殉爆
    request {
        net_id 0 : integer  #功能网id
    }
    response {
        error_code   0 : integer # 错误码
        bomb_score   1 : integer # 殉爆分数
        hat_type     2 : integer # 海盗帽类型const.pirate_hat_type
        total_score  3 : integer # 海盗船总分
    }
}


req_boss_small_game_end 431 {           # boss小游戏结束
    request {
        small_game_id 0 : integer       # boss小游戏ID
    }
}

bsm_fr_choose 432 {                     # boss小游戏小鱼快跑选择
    request {
        choose 0 : integer              # 选择鱼ID
    }
}

.fr_history {               # 鱼快跑历史记录
    choose 0 : integer      # 选择鱼ID
    rank 1 : integer        # 名次
}

req_bsm_fr_history 433 {        # 请求小鱼快跑历史记录
    request {
        count 0 : integer       # 条数
    }
    response {
        history 0 : *fr_history # 历史记录
    }
}

.multi_sign_in_data {           # 翻倍签到数据
    id 0 : integer              # 道具id
    quantity 1 : integer        # 道具数量
    vip_multi 2 : integer       # vip翻倍
    multiple 3 : integer        # 翻倍
    rewarded 4 : boolean        # 是否已经领取
    can_multiple 5 : boolean    # 能否翻倍
}

req_multi_sign_in_list 434 {                # 请求翻倍签到信息
    request {}
    response {
        error_code 0 : integer              # 错误码
        list 1 :*multi_sign_in_data       # 签到奖励信息
        index 2 : integer                   # 当前的位置
        can_reward 3 : boolean        # 是否能领取
    }
}

req_sign_in_random_multi 435 {              # 请求签到翻倍
    request {}
    response {
        error_code 0 : integer              # 错误码
        index 1 : integer                   # 当前的位置
        multiple 2 : integer                # 翻倍
    }
}

req_multi_sign_in 436 {                     # 请求签到奖励
    request {}
    response {
        error_code 0 : integer              # 错误码
        reward 1 : prop                     # 基础奖励，没有翻倍的
        multiple 2 : integer                # 翻倍
        vip_multi 3 : integer               # vip翻倍
        index 4 : integer                   # 位置
        total_gold 5 : string               # 同步金币
        total_diamond 6 : integer           # 同步钻石
    }
}

req_buy_lucky_ball_pay_cnt 437 {            # 请求购买付费次数
    request {}
    response {
        error_code 0 : integer
        order_number 1 : string             # 订单号
    }
}

.lucky_ball_config {            # 幸运转转乐配置信息
    id 0 : integer              # id 
    free_reward 1 : *prop       # 免费奖励
    pay_reward 2 : *prop        # 付费奖励
    factor 3 : integer          # 翻倍
    pay_type 4 : integer        # 付费奖励类型 1-奖励 2-翻倍
    free_ball 5 : integer       # 免费球数量
    pay_ball 6 : integer        # 付费球数量
}

req_lucky_ball_config 438 {             # 请求幸运转转乐配置信息
    request {}
    response {
        config 0 : *lucky_ball_config   # 配置信息
        count 1 : integer               # 免费次数
        pay_count 2 : integer           # 付费次数
    }
}

req_lucky_ball_luckydraw 439 {          # 请求幸运转转乐抽奖
    request {
        lucky_type 0 : integer          # 抽奖类型 1-免费 2-付费
    }
    response {
        error_code 0 : integer          # 错误码
        reward_id 1 : integer           # 奖励id
        reward 2 : *prop                # 基础奖励（不包含翻倍）
        multiple 3 : integer            # 翻倍
        steps 4 : *integer              # 步骤，付费抽奖抽到翻倍的顺序
        total_gold 5 : string           # 同步金币
        total_diamond 6 : integer       # 同步钻石
    }
}

req_lucky_ball_rewarded 440 {           # 获奖动画播放完毕
    request {}
}

.history_info {
    account_id 0 : integer
    score 1 : string                # 分数
    user_bio 4 : user_bio           # 用户信息
    time 5 : integer                # 时间
}

req_lucky_ball_history 441 {        # 请求幸运转转乐历史记录
    request {}
    response {
        history 0 : *history_info   # 历史记录
    }
}

req_ads_reward 442 {              #请求视频广告奖励
    request {
        type 0 : integer          #广告类型(unityads/admob)
        biz_id 1 : integer        #业务ID
    }
    response {
        error_code 0 : integer
        total_lottery 1 : integer
    }
}
]]