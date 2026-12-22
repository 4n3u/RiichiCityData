
return [[
.package {
	type 0 : integer
	session 1 : integer
}

heartbeat 1 {
}

s2c_test 2 {
    request {}
}

.prop { # 道具
    id 0 : integer
    quantity 1 : integer
	add_time 2 : integer
}

table_player_sit_down 3 {
	request {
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
        using_cannon_multiple 10 : integer # 当前使用的炮倍
        is_bankruptcy 11 : boolean # 是否破产
        vip_level 12 : integer # 玩家的VIP等级
        items 13 : *prop  # 玩家道具数量，用于魂石房间魂石数量显示
        account_id 14: integer # 玩家账号ID
        score 15: integer #玩家分数(比赛场)
        icon_box_id 16 : integer #头像框id
	}
}

table_player_stand_up 4 {
	request {
		uid 0 : string
		chair_id 1 : integer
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

push_changed_task 5 {
    request {
        list            0 : *task_info
        # 新增字段，没有这个字段或字段值为1表示更新数量，状态
        # 值为2表示新增
        event_id        1 : integer
    }
}
]]