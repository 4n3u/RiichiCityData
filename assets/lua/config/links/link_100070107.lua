return {
    ["Start"] = {
        -- 今天其实鼓起了很大的勇气才说出口这些
        {
            accountID = 1000701,
            say = "link_1000701_7_001"
        },
        -- 有点害xiuu
        {
            accountID = 1000701,
            say = "link_1000701_7_002"
        },
        -- 害羞
        {
            accountID = 1000701,
            say = "link_1000701_7_003"
        },
        -- 。
        {
            accountID = 1000701,
            say = "link_1000701_7_004"
        },
        -- 更害臊了！
        {
            accountID = 1000701,
            say = "link_1000701_7_005"
        },
        -- [猫头鹰：哭哭]
        {
            accountID = 1000701,
            emoji = "kuku"
        },
        -- 没事啦没事
        {
            menu = {
                {
                    text = "link_1000701_7_007_A",
                    jump = "link_007_A"
                }
            }
        },
    },

    ["link_007_A"] = {
        -- 没事啦没事
        {
            accountID = 0,
            say = "link_1000701_7_007_A"
        },
        {
            jump = "link_008"
        },
    },

    ["link_008"] = {
        -- 打字方面也要更努力才行呢
        {
            accountID = 1000701,
            say = "link_1000701_7_008"
        },
        -- 钢琴曲以后也会创作出更多
        {
            accountID = 1000701,
            say = "link_1000701_7_009"
        },
        -- 队长，之后可以继续麻烦你来当我的听众吗？
        {
            accountID = 1000701,
            say = "link_1000701_7_010"
        },
        -- 义不容辞！
        -- 想听！
        {
            menu = {
                {
                    text = "link_1000701_7_011_A",
                    jump = "link_011_A"
                },
                {
                    text = "link_1000701_7_011_B",
                    jump = "link_011_B"
                }
            }
        },
    },

    ["link_011_A"] = {
        -- 义不容辞！
        {
            accountID = 0,
            say = "link_1000701_7_011_A"
        },
        {
            jump = "link_012"
        },
    },

    ["link_011_B"] = {
        -- 想听！
        {
            accountID = 0,
            say = "link_1000701_7_011_B"
        },
        {
            jump = "link_012"
        },
    },

    ["link_012"] = {
        -- [猫头鹰：小曲]
        {
            accountID = 1000701,
            emoji = "xiaoqu"
        },
        {
            accountID = 1000701,
            gift = {
                {
                    itemID = 11010,
                    count = 1,
                    category = 0
                }
            },
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    }

}