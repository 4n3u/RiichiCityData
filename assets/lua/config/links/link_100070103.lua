return {
    ["Start"] = {
        -- 今天在附近的慈善机构进行了舞台汇演
        {
            accountID = 1000701,
            say = "link_1000701_3_001"
        },
        -- 灯光真是漂亮呀，原来舞台的灯可以照出这么多效果，感觉眼睛都要看花了
        {
            accountID = 1000701,
            say = "link_1000701_3_002"
        },
        -- 可惜我除了上台表演就只在后台活动，没有办法拍给队长看
        {
            accountID = 1000701,
            say = "link_1000701_3_003"
        },
        -- [猫头鹰：哭哭]
        {
            accountID = 1000701,
            emoji = "kuku"
        },
        -- 有这份心就很好啦
        -- 以后有机会的
        {
            menu = {
                {
                    text = "link_1000701_3_005_A",
                    jump = "link_005_A"
                },
                {
                    text = "link_1000701_3_005_B",
                    jump = "link_005_B"
                }
            }
        },
    },

    ["link_005_A"] = {
        -- 有这份心就很好啦
        {
            accountID = 0,
            say = "link_1000701_3_005_A"
        },
        {
            jump = "link_006"
        },
    },

    ["link_005_B"] = {
        -- 以后有机会的
        {
            accountID = 0,
            say = "link_1000701_3_005_B"
        },
        {
            jump = "link_006"
        },
    },

    ["link_006"] = {
        -- 嗯嗯，队长真好！
        {
            accountID = 1000701,
            say = "link_1000701_3_006"
        },
        -- 这次汇演结束后，我有了新曲子的思路
        {
            accountID = 1000701,
            say = "link_1000701_3_007"
        },
        -- 可能还不够成熟，不过我会尽量完善的
        {
            accountID = 1000701,
            say = "link_1000701_3_008"
        },
        -- 到时候第一个弹给队长听！
        {
            accountID = 1000701,
            say = "link_1000701_3_009"
        },
        -- 很期待！
        -- 加油！
        {
            menu = {
                {
                    text = "link_1000701_3_010_A",
                    jump = "link_010_A"
                },
                {
                    text = "link_1000701_3_010_B",
                    jump = "link_010_B"
                }
            }
        },
    },

    ["link_010_A"] = {
        -- 很期待！
        {
            accountID = 0,
            say = "link_1000701_3_010_A"
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    },

    ["link_010_B"] = {
        -- 加油！
        {
            accountID = 0,
            say = "link_1000701_3_010_B"
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    }

}