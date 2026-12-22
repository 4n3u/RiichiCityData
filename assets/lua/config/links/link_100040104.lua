return {
    ["Start"] = {
        -- 队长！
        {
            accountID = 1000401,
            say = "link_1000401_4_001"
        },
        -- 快快快！
        {
            accountID = 1000401,
            say = "link_1000401_4_002"
        },
        -- 来帮忙啦！！
        {
            accountID = 1000401,
            say = "link_1000401_4_003"
        },
        -- 帮什么忙
        -- 什么帮忙
        {
            menu = {
                {
                    text = "link_1000401_4_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1000401_4_004_B",
                    jump = "link_004_B"
                }
            }
        },
    },

    ["link_004_A"] = {
        -- 帮什么忙
        {
            accountID = 0,
            say = "link_1000401_4_004_A"
        },
        {
            jump = "link_005"
        },
    },

    ["link_004_B"] = {
        -- 什么帮忙
        {
            accountID = 0,
            say = "link_1000401_4_004_B"
        },
        {
            jump = "link_005"
        },
    },

    ["link_005"] = {
        -- 要跑了！！@#￥￥%……
        {
            accountID = 1000401,
            say = "link_1000401_4_005"
        },
        -- &……￥*%！@#
        {
            accountID = 1000401,
            say = "link_1000401_4_006"
        },
        -- {P":?><……%#￥
        {
            accountID = 1000401,
            say = "link_1000401_4_007"
        },
        -- ？
        -- 总觉得这一幕似曾相识……
        {
            menu = {
                {
                    text = "link_1000401_4_008_A",
                    jump = "link_008_A"
                },
                {
                    text = "link_1000401_4_008_B",
                    jump = "link_008_B"
                }
            }
        },
    },

    ["link_008_A"] = {
        -- ？
        {
            accountID = 0,
            say = "link_1000401_4_008_A"
        },
        {
            jump = "link_009"
        },
    },

    ["link_008_B"] = {
        -- 总觉得这一幕似曾相识……
        {
            accountID = 0,
            say = "link_1000401_4_008_B"
        },
        {
            jump = "link_009"
        },
    },

    ["link_009"] = {
        -- 队长快来！
        {
            accountID = 1000401,
            say = "link_1000401_4_009"
        },
        -- 不然就来不及了！！
        {
            accountID = 1000401,
            say = "link_1000401_4_010"
        },
        -- 好吧好吧这就来
        -- 真拿你没办法……
        {
            menu = {
                {
                    text = "link_1000401_4_011_A",
                    jump = "link_011_A"
                },
                {
                    text = "link_1000401_4_011_B",
                    jump = "link_011_B"
                }
            }
        },
    },

    ["link_011_A"] = {
        -- 好吧好吧这就来
        {
            accountID = 0,
            say = "link_1000401_4_011_A"
        },
        -- 触发剧情
        {
            accountID = 1000401,
            story = "story_100401"
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    },

    ["link_011_B"] = {
        -- 真拿你没办法……
        {
            accountID = 0,
            say = "link_1000401_4_011_B"
        },
        -- 触发剧情
        {
            accountID = 1000401,
            story = "story_100401"
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    }

}