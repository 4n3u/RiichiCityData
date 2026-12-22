return {
    ["Start"] = {
        -- [脸部特写，鹦鹉站在手上，对脸颊轻蹭]
        {
            accountID = 1000701,
            img = "starlink_img_1000701_1"
        },
        -- 谁家小鸟
        {
            menu = {
                {
                    text = "link_1000701_2_002_A",
                    jump = "link_002_A"
                }
            }
        },
    },

    ["link_002_A"] = {
        -- 谁家小鸟
        {
            accountID = 0,
            say = "link_1000701_2_002_A"
        },
        {
            jump = "link_003"
        },
    },

    ["link_003"] = {
        -- 在庭院里休息的时候，这孩子自己飞到了我的手上
        {
            accountID = 1000701,
            say = "link_1000701_2_003"
        },
        -- 世界上居然还有这么绚丽的颜色！真是不可思议呀
        {
            accountID = 1000701,
            say = "link_1000701_2_004"
        },
        -- 总觉得注视颜色的眼睛都变得更舒适了
        {
            accountID = 1000701,
            say = "link_1000701_2_005"
        },
        -- 世界就是这么神奇！
        -- 漂亮的颜色能让心情变好
        {
            menu = {
                {
                    text = "link_1000701_2_006_A",
                    jump = "link_006_A"
                },
                {
                    text = "link_1000701_2_006_B",
                    jump = "link_006_B"
                }
            }
        },
    },

    ["link_006_A"] = {
        -- 世界就是这么神奇！
        {
            accountID = 0,
            say = "link_1000701_2_006_A"
        },
        {
            jump = "link_007"
        },
    },

    ["link_006_B"] = {
        -- 漂亮的颜色能让心情变好
        {
            accountID = 0,
            say = "link_1000701_2_006_B"
        },
        {
            jump = "link_007"
        },
    },

    ["link_007"] = {
        -- 想让队长的心情也像我一样变好
        {
            accountID = 1000701,
            say = "link_1000701_2_007"
        },
        -- 所以看到漂亮的颜色就忍不住分享给队长
        {
            accountID = 1000701,
            say = "link_1000701_2_008"
        },
        -- 会不会有点打扰到队长了？
        {
            accountID = 1000701,
            say = "link_1000701_2_009"
        },
        -- 没有哦
        -- 怎么会
        {
            menu = {
                {
                    text = "link_1000701_2_010_A",
                    jump = "link_010_A"
                },
                {
                    text = "link_1000701_2_010_B",
                    jump = "link_010_B"
                }
            }
        },
    },

    ["link_010_A"] = {
        -- 没有哦
        {
            accountID = 0,
            say = "link_1000701_2_010_A"
        },
        {
            jump = "link_011"
        },
    },

    ["link_010_B"] = {
        -- 怎么会
        {
            accountID = 0,
            say = "link_1000701_2_010_B"
        },
        {
            jump = "link_011"
        },
    },

    ["link_011"] = {
        -- 太好了！松了口气
        {
            accountID = 1000701,
            say = "link_1000701_2_011"
        },
        -- 以后也会分享更多颜色给队长的！
        {
            accountID = 1000701,
            say = "link_1000701_2_012"
        },
        -- [猫头鹰：爱心]
        {
            accountID = 1000701,
            emoji = "aixin"
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    }

}