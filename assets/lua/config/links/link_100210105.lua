return {
    ["Start"] = {
        {
            accountID = 1002101,
            say = "link_1002101_5_001"
        },
        {
            accountID = 1002101,
            say = "link_1002101_5_002"
        },
        {
            menu = {
                {
                    text = "link_1002101_5_003_A",
                    jump = "link_003_A"
                },
                {
                    text = "link_1002101_5_003_B",
                    jump = "link_003_B"
                },
            }
        },
    },
    ["link_003_A"] = {
        {
            accountID = 0,
            say = "link_1002101_5_003_A"
        },
        {
            accountID = 1002101,
            say = "link_1002101_5_003_A_001"
        },
        {
            jump = "link_004"
        }
    },
    ["link_003_B"] = {
        {
            accountID = 0,
            say = "link_1002101_5_003_B"
        },
        {
            accountID = 1002101,
            say = "link_1002101_5_003_B_001"
        },
        {
            jump = "link_004"
        }
    },
    ["link_004"] = {
        {
            accountID = 1002101,
            say = "link_1002101_5_004"
        },
        {
            accountID = 1002101,
            say = "link_1002101_5_005"
        },
        {
            accountID = 1002101,
            say = "link_1002101_5_006"
        },
        {
            accountID = 1002101,
            say = "link_1002101_5_007"
        },
        {
            menu = {
                {
                    text = "link_1002101_5_008",
                    jump = "link_008"
                },
            }
        },
    },
    ["link_008"] = {
        {
            accountID = 1002101,
            say = "link_1002101_5_008"
        },
        {
            accountID = 1002101,
            say = "link_1002101_5_009"
        },
        {
            accountID = 1002101,
            say = "link_1002101_5_010"
        },
        {
            accountID = 1002101,
            say = "link_1002101_5_011"
        },
        {
            accountID = 1002101,
            say = "link_1002101_5_012"
        },
        {
            menu = {
                {
                    text = "link_1002101_5_013_A",
                    jump = "link_013_A"
                },
                {
                    text = "link_1002101_5_013_B",
                    jump = "link_013_B"
                },
            }
        },
    },
    ["link_013_A"] = {
        {
            accountID = 0,
            say = "link_1002101_5_013_A"
        },
        {
            jump = "link_014"
        }
    },
    ["link_013_B"] = {
        {
            accountID = 0,
            say = "link_1002101_5_013_B"
        },
        {
            jump = "link_014"
        }
    },
    ["link_014"] = {
        -- 触发剧情
        {
            accountID = 1002101,
            story = "story_102102",
        },
        {
            accountID = 1002101,
            gift = {
                {
                    itemID = 12003,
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
