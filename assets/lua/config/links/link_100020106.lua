return {
    ["Start"] = {
        {
            accountID = 1000201,
            say = "link_1000201_6_001"
        },
        {
            menu = {
                {
                    text = "link_1000201_6_002_A",
                    jump = "link_002_A"
                },
                {
                    text = "link_1000201_6_002_B",
                    jump = "link_002_B"
                },
            }
        }
    },
    ["link_002_A"] = {
        {
            accountID = 0,
            say = "link_1000201_6_002_A"
        },
        {
            accountID = 1000201,
            say = "link_1000201_6_002_A_001"
        },
        {
            jump = "link_003"
        }
    },
    ["link_002_B"] = {
        {
            accountID = 0,
            say = "link_1000201_6_002_B"
        },
        {
            accountID = 1000201,
            say = "link_1000201_6_002_B_001"
        },
        {
            jump = "link_003"
        }
    },
    ["link_003"] = {
        {
            accountID = 1000201,
            say = "link_1000201_6_003"
        },
        {
            accountID = 1000201,
            say = "link_1000201_6_004"
        },
        {
            accountID = 1000201,
            say = "link_1000201_6_005"
        },
        {
            menu = {
                {
                    text = "link_1000201_6_006_A",
                    jump = "link_006_A"
                },
                {
                    text = "link_1000201_6_006_B",
                    jump = "link_006_B"
                },
            }
        }
    },
    ["link_006_A"] = {
        {
            accountID = 0,
            say = "link_1000201_6_006_A"
        },
        {
            jump = "link_007"
        }
    },
    ["link_006_B"] = {
        {
            accountID = 0,
            say = "link_1000201_6_006_B"
        },
        {
            jump = "link_007"
        }
    },
    ["link_007"] = {
        -- 触发剧情
        {
            accountID = 1000201,
            story = "story_100203",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
