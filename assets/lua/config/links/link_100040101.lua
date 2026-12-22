return {
    ["Start"] = {
        -- ~！@#￥%……&*（）！！！
        {
            accountID = 1000401,
            say = "link_1000401_1_001"
        },
        -- &……￥*%！@#
        {
            accountID = 1000401,
            say = "link_1000401_1_002"
        },
        -- {P":?><……%#￥
        {
            accountID = 1000401,
            say = "link_1000401_1_003"
        },
        -- ？这是在？
        -- 我说停一下
        {
            menu = {
                {
                    text = "link_1000401_1_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1000401_1_004_B",
                    jump = "link_004_B"
                }
            }
        },
    },

    ["link_004_A"] = {
        -- ？这是在？
        {
            accountID = 0,
            say = "link_1000401_1_004_A"
        },
        {
            jump = "link_005"
        },
    },

    ["link_004_B"] = {
        -- 我说停一下
        {
            accountID = 0,
            say = "link_1000401_1_004_B"
        },
        {
            jump = "link_005"
        },
    },

    ["link_005"] = {
        -- 队长！！！！
        {
            accountID = 1000401,
            say = "link_1000401_1_005"
        },
        -- 刚才太激动了
        {
            accountID = 1000401,
            say = "link_1000401_1_006"
        },
        -- 手指激动到跳舞啦！
        {
            accountID = 1000401,
            say = "link_1000401_1_007"
        },
        -- 什么事这么激动
        {
            menu = {
                {
                    text = "link_1000401_1_008",
                    jump = "link_008"
                }
            }
        },
    },

    ["link_008"] = {
        -- 什么事这么激动
        {
            accountID = 0,
            say = "link_1000401_1_008"
        },
        {
            jump = "link_009"
        },
    },

    ["link_009"] = {
        -- 什么事？
        {
            accountID = 1000401,
            say = "link_1000401_1_009"
        },
        -- 嘻嘻嘻嘻嘻嘻嘻嘻
        {
            accountID = 1000401,
            say = "link_1000401_1_010"
        },
        -- 还能是什么事
        {
            accountID = 1000401,
            say = "link_1000401_1_011"
        },
        -- 当然是加上了队长的账号啊
        {
            accountID = 1000401,
            say = "link_1000401_1_012"
        },
        -- [猫头鹰：肌肉]
        {
            accountID = 1000401,
            emoji = "jirou"
        },
        -- 哦哦……
        {
            menu = {
                {
                    text = "link_1000401_1_014",
                    jump = "link_014"
                }
            }
        },
    },

    ["link_014"] = {
        -- 哦哦……
        {
            accountID = 0,
            say = "link_1000401_1_014"
        },
        {
            jump = "link_015"
        },
    },

    ["link_015"] = {
        -- 总之！
        {
            accountID = 1000401,
            say = "link_1000401_1_015"
        },
        -- 以后就请多指教啦！
        {
            accountID = 1000401,
            say = "link_1000401_1_016"
        },
        -- 队长的指导……真是想想就兴奋到要打镇静剂了
        {
            accountID = 1000401,
            say = "link_1000401_1_017"
        },
        -- 请多指教……
        {
            menu = {
                {
                    text = "link_1000401_1_018",
                    jump = "link_018"
                }
            }
        },
    },

    ["link_018"] = {
        -- 哦哦……
        {
            accountID = 0,
            say = "link_1000401_1_018"
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    }

}