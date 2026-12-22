return {
    ["Start"] = {
        -- 和队长激情拥抱后思路更通畅了！
        {
            accountID = 1000401,
            say = "link_1000401_7_001"
        },
        -- 不愧是队长呢！
        {
            accountID = 1000401,
            say = "link_1000401_7_002"
        },
        -- 但话又说回来
        {
            accountID = 1000401,
            say = "link_1000401_7_003"
        },
        -- 体液真的不行吗
        {
            accountID = 1000401,
            say = "link_1000401_7_004"
        },
        -- 别想了
        -- 不可能的事
        {
            menu = {
                {
                    text = "link_1000401_7_005_A",
                    jump = "link_005_A"
                },
                {
                    text = "link_1000401_7_005_B",
                    jump = "link_005_B"
                }
            }
        },
    },

    ["link_005_A"] = {
        -- 别想了
        {
            accountID = 0,
            say = "link_1000401_7_005_A"
        },
        {
            jump = "link_006"
        },
    },

    ["link_005_B"] = {
        -- 不可能的事
        {
            accountID = 0,
            say = "link_1000401_7_005_B"
        },
        {
            jump = "link_006"
        },
    },

    ["link_006"] = {
        -- 没办法没办法
        {
            accountID = 1000401,
            say = "link_1000401_7_006"
        },
        -- 既然队长这么坚定了
        {
            accountID = 1000401,
            say = "link_1000401_7_007"
        },
        -- 哎呀，但是坚定的队长也让我很兴奋呢！
        {
            accountID = 1000401,
            say = "link_1000401_7_008"
        },
        -- 不如来打赌吧队长！
        {
            accountID = 1000401,
            say = "link_1000401_7_009"
        },
        -- 就赌我的研究什么时候突破！
        {
            accountID = 1000401,
            say = "link_1000401_7_010"
        },
        -- 来嘛来嘛！
        {
            accountID = 1000401,
            say = "link_1000401_7_011"
        },
        -- [猫头鹰：发]
        {
            accountID = 1000401,
            emoji = "fa"
        },
        -- 那就赌吧！
        -- 我可不会输的哦！
        {
            menu = {
                {
                    text = "link_1000401_7_013_A",
                    jump = "link_013_A"
                },
                {
                    text = "link_1000401_7_013_B",
                    jump = "link_013_B"
                }
            }
        },
    },

    ["link_013_A"] = {
        -- 那就赌吧！
        {
            accountID = 0,
            say = "link_1000401_7_013_A"
        },
        {
            accountID = 1000401,
            gift = {
                {
                    itemID = 11014,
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
    },

    ["link_013_B"] = {
        -- 我可不会输的哦！
        {
            accountID = 0,
            say = "link_1000401_7_013_B"
        },
        {
            accountID = 1000401,
            gift = {
                {
                    itemID = 11014,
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