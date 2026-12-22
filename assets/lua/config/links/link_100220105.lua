return {
    ["Start"] = {
        {
            accountID = 1002201,
            say = "link_1002201_5_001"
        },
        {
            accountID = 1002201,
            say = "link_1002201_5_002"
        },
        {
            menu = {
                {
                    text = "link_1002201_5_003",
                    jump = "link_003"
                }
            }
        }
    },
    ["link_003"] = {
        {
            accountID = 0,
            say = "link_1002201_5_003"
        },
        {
            jump = "link_004"
        },
    },
    ["link_004"] = {
        {
            accountID = 1002201,
            say = "link_1002201_5_004"
        },
        {
            accountID = 1002201,
            say = "link_1002201_5_005"
        },
        {
            accountID = 1002201,
            say = "link_1002201_5_006"
        },
        {
            menu = {
                {
                    text = "link_1002201_5_007_A",
                    jump = "link_007_A"
                },
                {
                    text = "link_1002201_5_007_B",
                    jump = "link_007_B"
                },
            }
        }
    },
    ["link_007_A"] = {
        {
            accountID = 0,
            say = "link_1002201_5_007_A"
        },
        {
            jump = "link_008"
        },
    },
    ["link_007_B"] = {
        {
            accountID = 0,
            say = "link_1002201_5_007_B"
        },
        {
            jump = "link_008"
        },
    },
    ["link_008"] = {
        {
            accountID = 1002201,
            say = "link_1002201_5_008"
        },
        {
            accountID = 1002201,
            say = "link_1002201_5_009"
        },
        {
            accountID = 1002201,
            say = "link_1002201_5_010"
        },
        {
            menu = {
                {
                    text = "link_1002201_5_011_A",
                    jump = "link_011_A"
                },
                {
                    text = "link_1002201_5_011_B",
                    jump = "link_011_B"
                }
            }
        }
    },
    ["link_011_A"] = {
        {
            accountID = 0,
            say = "link_1002201_5_011_A"
        },
        {
            jump = "link_012"
        }
    },
    ["link_011_B"] = {
        {
            accountID = 0,
            say = "link_1002201_5_011_B"
        },
        {
            jump = "link_012"
        }
    },
    ["link_012"] = {
        -- 触发剧情
        {
            accountID = 1002201,
            story = "story_102202",
        },
        {
            accountID = 1002201,
            gift = {
                {
                    itemID = 12005,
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
