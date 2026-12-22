return {
    ["Start"] = {
        {
            accountID = 1001401,
            say = "link_1001401_5_001"
        },
        {
            accountID = 1001401,
            say = "link_1001401_5_002"
        },
        {
            accountID = 1001401,
            say = "link_1001401_5_003"
        },
        {
            menu = {
                {
                    text = "link_1001401_5_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1001401_5_004_B",
                    jump = "link_004_B"
                }
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1001401_5_004_A"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1001401_5_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1001401,
            say = "link_1001401_5_005"
        },
        {
            accountID = 1001401,
            say = "link_1001401_5_006"
        },
        {
            accountID = 1001401,
            say = "link_1001401_5_007"
        },
        {
            menu = {
                {
                    text = "link_1001401_5_008",
                    jump = "link_008"
                }
            }
        }
    },
    ["link_008"] = {
        {
            accountID = 0,
            say = "link_1001401_5_008"
        },
        {
            jump = "link_009"
        }
    },
    ["link_009"] = {
        {
            accountID = 1001401,
            say = "link_1001401_5_009"
        },
        {
            accountID = 1001401,
            say = "link_1001401_5_010"
        },
        {
            accountID = 1001401,
            say = "link_1001401_5_011"
        },
        {
            menu = {
                {
                    text = "link_1001401_5_012_A",
                    jump = "link_012_A"
                },
                {
                    text = "link_1001401_5_012_B",
                    jump = "link_012_B"
                }
            }
        }
    },
    ["link_012_A"] = {
        {
            accountID = 0,
            say = "link_1001401_5_012_A"
        },
        {
            jump = "link_013"
        }
    },
    ["link_012_B"] = {
        {
            accountID = 0,
            say = "link_1001401_5_012_B"
        },
        {
            jump = "link_013"
        }
    },
    ["link_013"] = {
        -- 触发剧情
        {
            accountID = 1001401,
            story = "story_101402",
        },
        {
            accountID = 1001401,
            gift = {
                {
                    itemID = 12001,
                    count = 1,
                    category = 0
                }
            },
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    }
}
