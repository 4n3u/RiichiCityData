return {
    ["Start"] = {
        {
            accountID = 1001401,
            say = "link_1001401_4_001"
        },
        {
            accountID = 1001401,
            say = "link_1001401_4_002"
        },
        {
            accountID = 1001401,
            say = "link_1001401_4_003"
        },
        {
            menu = {
                {
                    text = "link_1001401_4_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1001401_4_004_B",
                    jump = "link_004_B"
                }
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1001401_4_004_A"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1001401_4_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1001401,
            say = "link_1001401_4_005"
        },
        {
            accountID = 1001401,
            say = "link_1001401_4_006"
        },
        {
            accountID = 1001401,
            say = "link_1001401_4_007"
        },
        {
            menu = {
                {
                    text = "link_1001401_4_008",
                    jump = "link_008"
                }
            }
        }
    },
    ["link_008"] = {
        {
            accountID = 0,
            say = "link_1001401_4_008"
        },
        {
            jump = "link_009"
        }
    },
    ["link_009"] = {
        -- 触发剧情
        {
            accountID = 1001401,
            story = "story_101401",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    }
}
