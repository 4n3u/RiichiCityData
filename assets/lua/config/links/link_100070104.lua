return {
    ["Start"] = {
        -- 队长
        {
            accountID = 1000701,
            say = "link_1000701_4_001"
        },
        -- 可能有些唐突
        {
            accountID = 1000701,
            say = "link_1000701_4_002"
        },
        -- 但我们去悦荟吧！
        {
            accountID = 1000701,
            say = "link_1000701_4_003"
        },
        -- 是说约会？
        -- 确实很突然……
        {
            menu = {
                {
                    text = "link_1000701_4_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1000701_4_004_B",
                    jump = "link_004_B"
                }
            }
        },
    },

    ["link_004_A"] = {
        -- 是说约会？
        {
            accountID = 0,
            say = "link_1000701_4_004_A"
        },
        {
            jump = "link_005"
        },
    },

    ["link_004_B"] = {
        -- 确实很突然……
        {
            accountID = 0,
            say = "link_1000701_4_004_B"
        },
        {
            jump = "link_005"
        },
    },

    ["link_005"] = {
        -- 啊
        {
            accountID = 1000701,
            say = "link_1000701_4_005"
        },
        -- 抱歉！
        {
            accountID = 1000701,
            say = "link_1000701_4_006"
        },
        -- 那个，是想说约定会面的意思
        {
            accountID = 1000701,
            say = "link_1000701_4_007"
        },
        -- 可以吗？
        {
            accountID = 1000701,
            say = "link_1000701_4_008"
        },
        -- 可以倒是可以……
        -- 我是没什么问题……
        {
            menu = {
                {
                    text = "link_1000701_4_009_A",
                    jump = "link_009_A"
                },
                {
                    text = "link_1000701_4_009_B",
                    jump = "link_009_B"
                }
            }
        },
    },

    ["link_009_A"] = {
        -- 可以倒是可以……
        {
            accountID = 0,
            say = "link_1000701_4_009_A"
        },
        {
            jump = "link_010"
        },
    },

    ["link_009_B"] = {
        -- 我是没什么问题……
        {
            accountID = 0,
            say = "link_1000701_4_009_B"
        },
        {
            jump = "link_010"
        },
    },

    ["link_010"] = {
        -- 太好了！
        {
            accountID = 1000701,
            say = "link_1000701_4_010"
        },
        -- 我等你哦，队长！
        {
            accountID = 1000701,
            say = "link_1000701_4_011"
        },
        -- 触发剧情
        {
            accountID = 1000701,
            story = "story_100701"
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    }

}