return {
    ["Start"] = {
        -- 哈啊，真是开心的一天~
        {
            accountID = 1000201,
            say = "link_4000701_5_001"
        },
        -- 下次再一起去吃拉面吧！
        {
            accountID = 1000201,
            say = "link_4000701_5_002"
        },
        -- 赞成
        -- 好的
        {
            menu = {
                {
                    text = "link_4000701_5_003_A",
                    jump = "link_003_A"
                },
                {
                    text = "link_4000701_5_003_B",
                    jump = "link_003_B"
                }
            }
        },
    },

    ["link_003_A"] = {
        -- 赞成
        {
            accountID = 0,
            say = "link_4000701_5_003_A"
        },
        {
            jump = "link_004"
        },
    },

    ["link_003_B"] = {
        -- 好的
        {
            accountID = 0,
            say = "link_4000701_5_003_B"
        },
        {
            jump = "link_004"
        },
    },

    ["link_004"] = {
        -- 在下次聚餐前
        {
            accountID = 1000101,
            say = "link_4000701_5_004"
        },
        -- 队长酱，奈酱——
        {
            accountID = 1000101,
            say = "link_4000701_5_005"
        },
        -- 新雀士呢？
        {
            accountID = 1000101,
            say = "link_4000701_5_006"
        },
        -- [猫头鹰：枯叶]
        {
            accountID = 1000201,
            emoji = "kuye"
        },
        -- [猫头鹰：饿了]
        -- [猫头鹰：哭哭]
        {
            menu = {
                {
                    text = "link_4000701_5_008_A",
                    jump = "link_008_A"
                },
                {
                    text = "link_4000701_5_008_B",
                    jump = "link_008_B"
                }
            }
        },
    },

    ["link_008_A"] = {
        -- [猫头鹰：饿了]
        {
            accountID = 0,
            emoji = "ele"
        },
        {
            jump = "link_009"
        },
    },

    ["link_008_B"] = {
        -- [猫头鹰：哭哭]
        {
            accountID = 0,
            emoji = "kuku"
        },
        {
            jump = "link_009"
        },
    },

    ["link_009"] = {
        -- [猫头鹰：无语]
        {
            accountID = 1000101,
            emoji = "wuyu"
        },
        {
            tips = "starLink_info_comingSoon",
            over = true
        },
    }

}