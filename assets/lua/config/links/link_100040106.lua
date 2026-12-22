return {
    ["Start"] = {
        -- 队长！！
        {
            accountID = 1000401,
            say = "link_1000401_6_001"
        },
        -- 快来我的实验室！
        {
            accountID = 1000401,
            say = "link_1000401_6_002"
        },
        -- 又帮忙？
        -- 这次什么事
        {
            menu = {
                {
                    text = "link_1000401_6_003_A",
                    jump = "link_003_A"
                },
                {
                    text = "link_1000401_6_003_B",
                    jump = "link_003_B"
                }
            }
        },
    },

    ["link_003_A"] = {
        -- 又帮忙？
        {
            accountID = 0,
            say = "link_1000401_6_003_A"
        },
        {
            jump = "link_004"
        },
    },

    ["link_003_B"] = {
        -- 这次什么事
        {
            accountID = 0,
            say = "link_1000401_6_003_B"
        },
        {
            jump = "link_004"
        },
    },

    ["link_004"] = {
        -- 保密哟！先保密！
        {
            accountID = 1000401,
            say = "link_1000401_6_004"
        },
        -- 队长先过来啦！
        {
            accountID = 1000401,
            say = "link_1000401_6_005"
        },
        -- 非常好奇！
        {
            menu = {
                {
                    text = "link_1000401_6_006_A",
                    jump = "link_006_A"
                }
            }
        },
    },

    ["link_006_A"] = {
        -- 非常好奇！
        {
            accountID = 0,
            say = "link_1000401_6_006_A"
        },
        {
            accountID = 1000401,
            story = "story_100403",
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    }

}