return {
    ["Start"] = {
        {
            accountID = 1000201,
            say = "link_1000201_4_001"
        },
        {
            accountID = 1000201,
            say = "link_1000201_4_002"
        },
        {
            menu = {
                {
                    text = "link_1000201_4_003",
                    jump = "link_004"
                }
            }
        },
    },
    ["link_004"] = {
        {
            accountID = 0,
            say = "link_1000201_4_003"
        },
        {
            accountID = 1000201,
            say = "link_1000201_4_004"
        },
        {
            accountID = 1000201,
            say = "link_1000201_4_005"
        },
        {
            accountID = 1000201,
            say = "link_1000201_4_006"
        },
        {
            menu = {
                {
                    text = "link_1000201_4_007_A",
                    jump = "link_007_A"
                },
                {
                    text = "link_1000201_4_007_B",
                    jump = "link_007_B"
                },
            }
        }
    },
    ["link_007_A"] = {
        {
            accountID = 0,
            say = "link_1000201_4_007_A"
        },
        {
            accountID = 1000201,
            say = "link_1000201_4_007_A_001"
        },
        {
            jump = "link_008"
        }
    },
    ["link_007_B"] = {
        {
            accountID = 0,
            say = "link_1000201_4_007_B"
        },
        {
            accountID = 1000201,
            say = "link_1000201_4_007_B_001"
        },
        {
            jump = "link_008"
        }
    },
    ["link_008"] = {
        {
            accountID = 1000201,
            say = "link_1000201_4_008"
        },
        {
            accountID = 1000201,
            say = "link_1000201_4_009"
        },
        -- 触发剧情
        {
            accountID = 1000201,
            story = "story_100201"
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
