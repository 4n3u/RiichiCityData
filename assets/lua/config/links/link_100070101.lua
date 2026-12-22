return {
    ["Start"] = {
        -- duizhang
        {
            accountID = 1000701,
            say = "link_1000701_1_001"
        },
        -- 队i
        {
            accountID = 1000701,
            say = "link_1000701_1_002"
        },
        -- z长
        {
            accountID = 1000701,
            say = "link_1000701_1_003"
        },
        -- 队长
        {
            accountID = 1000701,
            say = "link_1000701_1_004"
        },
        -- ？
        {
            menu = {
                {
                    text = "link_1000701_1_005_A",
                    jump = "link_005_A"
                }
            }
        },
    },

    ["link_005_A"] = {
        -- ？
        {
            accountID = 0,
            say = "link_1000701_1_005_A"
        },
        {
            jump = "link_006"
        },
    },

    ["link_006"] = {
        -- 抱歉，还不太习惯无触感的手机键盘
        {
            accountID = 1000701,
            say = "link_1000701_1_006"
        },
        -- 虽然眼睛看到了
        {
            accountID = 1000701,
            say = "link_1000701_1_007"
        },
        -- 但是没有实体触感的话，果然容易误触呢
        {
            accountID = 1000701,
            say = "link_1000701_1_008"
        },
        -- 和按压琴键是不同的体验
        {
            accountID = 1000701,
            say = "link_1000701_1_009"
        },
        -- 正在适应这种使用方式
        {
            accountID = 1000701,
            say = "link_1000701_1_010"
        },
        -- 百合香很努力呢
        {
            menu = {
                {
                    text = "link_1000701_1_011_A",
                    jump = "link_011_A"
                }
            }
        },
    },

    ["link_011_A"] = {
        -- 百合香很努力呢
        {
            accountID = 0,
            say = "link_1000701_1_011_A"
        },
        {
            jump = "link_012"
        },
    },

    ["link_012"] = {
        -- [猫头鹰：比心]
        {
            accountID = 1000701,
            emoji = "bixin"
        },
        -- 表情包的使用也很有趣
        {
            accountID = 1000701,
            say = "link_1000701_1_013"
        },
        -- 可以这样和队长交流，真的很开心
        {
            accountID = 1000701,
            say = "link_1000701_1_014"
        },
        -- 以后请队长多多zhijiaooo
        {
            accountID = 1000701,
            say = "link_1000701_1_015"
        },
        -- 指教
        {
            accountID = 1000701,
            say = "link_1000701_1_016"
        },
        -- [猫头鹰：爱心]
        {
            accountID = 1000701,
            emoji = "aixin"
        },
        -- 多多指教！
        {
            menu = {
                {
                    text = "link_1000701_1_018_A",
                    jump = "link_018_A"
                }
            }
        },
    },

    ["link_018_A"] = {
        -- 多多指教！
        {
            accountID = 0,
            say = "link_1000701_1_018_A"
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    }

}