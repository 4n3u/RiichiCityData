return {
    ["Start"] = {
        {
            accountID = 1002201,
            say = "link_1002201_6_001"
        },
        {
            accountID = 1002201,
            say = "link_1002201_6_002"
        },
        {
            accountID = 1002201,
            say = "link_1002201_6_003"
        },
        {
            menu = {
                {
                    text = "link_1002201_6_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1002201_6_004_B",
                    jump = "link_004_B"
                },
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1002201_6_004_A"
        },
        {
            jump = "link_005"
        },
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1002201_6_004_B"
        },
        {
            jump = "link_005"
        },
    },
    ["link_005"] = {
        {
            accountID = 1002201,
            say = "link_1002201_6_005"
        },
        {
            accountID = 1002201,
            say = "link_1002201_6_006"
        },
        {
            accountID = 1002201,
            say = "link_1002201_6_007"
        },
        {
            accountID = 1002201,
            say = "link_1002201_6_008"
        },
        {
            menu = {
                {
                    text = "link_1002201_6_009_A",
                    jump = "link_009_A"
                },
                {
                    text = "link_1002201_6_009_B",
                    jump = "link_009_B"
                },
            }
        }
    },
    ["link_009_A"] = {
        {
            accountID = 0,
            say = "link_1002201_6_009_A"
        },
        {
            jump = "link_010"
        }
    },
    ["link_009_B"] = {
        {
            accountID = 0,
            say = "link_1002201_6_009_B"
        },
        {
            jump = "link_010"
        }
    },
    ["link_010"] = {
        -- 触发剧情
        {
            accountID = 1002201,
            story = "story_102203",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    }
}
