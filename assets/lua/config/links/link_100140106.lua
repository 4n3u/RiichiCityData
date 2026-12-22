return {
    ["Start"] = {
        {
            accountID = 1001401,
            say = "link_1001401_6_001"
        },
        {
            accountID = 1001401,
            say = "link_1001401_6_002"
        },
        {
            accountID = 1001401,
            say = "link_1001401_6_003"
        },
        {
            menu = {
                {
                    text = "link_1001401_6_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1001401_6_004_B",
                    jump = "link_004_B"
                }
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1001401_6_004_A"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1001401_6_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1001401,
            say = "link_1001401_6_005"
        },
        {
            accountID = 1001401,
            say = "link_1001401_6_006"
        },
        {
            accountID = 1001401,
            say = "link_1001401_6_007"
        },
        {
            accountID = 1001401,
            say = "link_1001401_6_008"
        },
        {
            accountID = 1001401,
            say = "link_1001401_6_009"
        },
        {
            menu = {
                {
                    text = "link_1001401_6_010_A",
                    jump = "link_010_A"
                },
                {
                    text = "link_1001401_6_010_B",
                    jump = "link_010_B"
                }
            }
        }
    },
    ["link_010_A"] = {
        {
            accountID = 0,
            say = "link_1001401_6_010_A"
        },
        {
            jump = "link_011"
        }
    },
    ["link_010_B"] = {
        {
            accountID = 0,
            say = "link_1001401_6_010_B"
        },
        {
            jump = "link_011"
        }
    },
    ["link_011"] = {
        -- 触发剧情
        {
            accountID = 1001401,
            story = "story_101403",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    }
    
}
