return {
    ["Start"] = {
        -- 呀哈哈哈哈！！！
        {
            accountID = 1000401,
            say = "link_1000401_5_001"
        },
        -- 我就知道是这样的！！
        {
            accountID = 1000401,
            say = "link_1000401_5_002"
        },
        -- 先这样再那样最后这样那样！
        {
            accountID = 1000401,
            say = "link_1000401_5_003"
        },
        -- 就该这么做！！
        {
            accountID = 1000401,
            say = "link_1000401_5_004"
        },
        -- ？？？
        -- 什么情况？？？
        {
            menu = {
                {
                    text = "link_1000401_5_005_A",
                    jump = "link_005_A"
                },
                {
                    text = "link_1000401_5_005_B",
                    jump = "link_005_B"
                }
            }
        },
    },

    ["link_005_A"] = {
        -- ？？？
        {
            accountID = 0,
            say = "link_1000401_5_005_A"
        },
        {
            jump = "link_006"
        },
    },

    ["link_005_B"] = {
        -- 什么情况？？？
        {
            accountID = 0,
            say = "link_1000401_5_005_B"
        },
        {
            jump = "link_006"
        },
    },

    ["link_006"] = {
        -- [用户已下线]
        {
            tips = "link_1000401_5_006"
        },
        -- 还是去看看吧
        {
            menu = {
                {
                    text = "link_1000401_5_007_A",
                    jump = "link_007_A"
                }
            }
        },
    },

    ["link_007_A"] = {
        -- 还是去看看吧
        {
            accountID = 0,
            say = "link_1000401_5_007_A"
        },
        {
            accountID = 1000401,
            story = "story_100402",
        },
        {
            accountID = 1000401,
            gift = {
                {
                    itemID = 12004,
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