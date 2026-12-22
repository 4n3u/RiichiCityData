return {
    ["Start"] = {
        -- 队长
        {
            accountID = 1000701,
            say = "link_1000701_6_001"
        },
        -- 可以来我家吗？
        {
            accountID = 1000701,
            say = "link_1000701_6_002"
        },
        -- 莫非是曲子……
        -- 创作完成了？
        {
            menu = {
                {
                    text = "link_1000701_6_003_A",
                    jump = "link_003_A"
                },
                {
                    text = "link_1000701_6_003_B",
                    jump = "link_003_B"
                }
            }
        },
    },

    ["link_003_A"] = {
        -- 莫非是曲子……
        {
            accountID = 0,
            say = "link_1000701_6_003_A"
        },
        {
            jump = "link_004"
        },
    },

    ["link_003_B"] = {
        -- 创作完成了？
        {
            accountID = 0,
            say = "link_1000701_6_003_B"
        },
        {
            jump = "link_004"
        },
    },

    ["link_004"] = {
        -- 嗯！
        {
            accountID = 1000701,
            say = "link_1000701_6_004"
        },
        -- 请队长务必要来
        {
            accountID = 1000701,
            say = "link_1000701_6_005"
        },
        -- 我想弹给队长听
        {
            accountID = 1000701,
            say = "link_1000701_6_006"
        },
        -- [猫头鹰：爱心]
        {
            accountID = 1000701,
            emoji = "aixin"
        },
        -- 会去的
        -- 期待！
        {
            menu = {
                {
                    text = "link_1000701_6_008_A",
                    jump = "link_008_A"
                },
                {
                    text = "link_1000701_6_009_A",
                    jump = "link_009_A"
                }
            }
        },
    },

    ["link_008_A"] = {
        -- 会去的
        {
            accountID = 0,
            say = "link_1000701_6_008_A"
        },
        {
            accountID = 1000701,
            story = "story_100703",
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    },

    ["link_009_A"] = {
        -- 期待！
        {
            accountID = 0,
            say = "link_1000701_6_009_A"
        },
        {
            accountID = 1000701,
            story = "story_100703",
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    }

}