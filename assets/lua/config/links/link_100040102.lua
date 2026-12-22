return {
    ["Start"] = {
        -- 真是的
        {
            accountID = 1000401,
            say = "link_1000401_2_001"
        },
        -- 现在的小孩真是脆弱啊
        {
            accountID = 1000401,
            say = "link_1000401_2_002"
        },
        -- 学校应该每周举办一次恐怖电影放映会才对
        {
            accountID = 1000401,
            say = "link_1000401_2_003"
        },
        -- 一本正经地在说什么可怕的话……
        -- 发生什么事了
        {
            menu = {
                {
                    text = "link_1000401_2_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1000401_2_004_B",
                    jump = "link_004_B"
                }
            }
        },
    },

    ["link_004_A"] = {
        -- 一本正经地在说什么可怕的话……
        {
            accountID = 0,
            say = "link_1000401_2_004_A"
        },
        {
            jump = "link_005"
        },
    },

    ["link_004_B"] = {
        -- 发生什么事了
        {
            accountID = 0,
            say = "link_1000401_2_004_B"
        },
        {
            jump = "link_005"
        },
    },

    ["link_005"] = {
        -- 听我说啊队长
        {
            accountID = 1000401,
            say = "link_1000401_2_005"
        },
        -- 我今天路过儿童门诊那边
        {
            accountID = 1000401,
            say = "link_1000401_2_006"
        },
        -- 有个小女孩被我吓哭了！
        {
            accountID = 1000401,
            say = "link_1000401_2_007"
        },
        -- 嘻，我又没做什么
        {
            accountID = 1000401,
            say = "link_1000401_2_008"
        },
        -- 也不意外
        -- 莲心情绪太高昂啦
        {
            menu = {
                {
                    text = "link_1000401_2_009_A",
                    jump = "link_009_A"
                },
                {
                    text = "link_1000401_2_009_B",
                    jump = "link_009_B"
                }
            }
        },
    },

    ["link_009_A"] = {
        -- 也不意外
        {
            accountID = 0,
            say = "link_1000401_2_009_A"
        },
        {
            jump = "link_010"
        },
    },

    ["link_009_B"] = {
        -- 莲心情绪太高昂啦
        {
            accountID = 0,
            say = "link_1000401_2_009_B"
        },
        {
            jump = "link_010"
        },
    },

    ["link_010"] = {
        -- 是嘛？
        {
            accountID = 1000401,
            say = "link_1000401_2_010"
        },
        -- 幼崽还真是麻烦
        {
            accountID = 1000401,
            say = "link_1000401_2_011"
        },
        -- 小孩子对情绪很敏感的
        -- 下次试着在有小孩在的场合冷静点吧
        {
            menu = {
                {
                    text = "link_1000401_2_012",
                    jump = "link_012"
                },
                {
                    text = "link_1000401_2_013",
                    jump = "link_013"
                }
            }
        },

    },

    ["link_012"] = {
        -- 小孩子对情绪很敏感的
        {
            accountID = 0,
            say = "link_1000401_2_012"
        },
        {
            jump = "link_014"
        },
    },

    ["link_013"] = {
        -- 下次试着在有小孩在的场合冷静点吧
        {
            accountID = 0,
            say = "link_1000401_2_013"
        },
        {
            jump = "link_014"
        },
    },

    ["link_014"] = {
        -- 哈！没办法咯！
        {
            accountID = 1000401,
            say = "link_1000401_2_014"
        },
        -- 约束自我也是狂战士修行的一环呢！
        {
            accountID = 1000401,
            say = "link_1000401_2_015"
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    }

}