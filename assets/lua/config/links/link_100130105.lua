return {
    ["Start"] = {
        {
            accountID = 1001301,
            say = "link_1001301_5_001"
        },
        {
            accountID = 1001301,
            say = "link_1001301_5_002"
        },
        {
            accountID = 1001301,
            say = "link_1001301_5_003"
        },
        {
            menu = {
                {
                    text = "link_1001301_5_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1001301_5_004_B",
                    jump = "link_004_B"
                }
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1001301_5_004_A"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1001301_5_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1001301,
            say = "link_1001301_5_005"
        },
        {
            accountID = 1001301,
            say = "link_1001301_5_006"
        },
        {
            accountID = 1001301,
            say = "link_1001301_5_007"
        },
        {
            menu = {
                {
                    text = "link_1001301_5_008_A",
                    jump = "link_008_A"
                },
                {
                    text = "link_1001301_5_008_B",
                    jump = "link_008_B"
                }
            }
        }
    },
    ["link_008_A"] = {
        {
            accountID = 0,
            say = "link_1001301_5_008_A"
        },
        {
            jump = "link_009"
        }
    },
    ["link_008_B"] = {
        {
            accountID = 0,
            say = "link_1001301_5_008_B"
        },
        {
            jump = "link_009"
        }
    },
    ["link_009"] = {
        -- 触发剧情
        {
            accountID = 1001301,
            story = "story_101302",
        },
        {
            accountID = 1001301,
            gift = {
                {
                    itemID = 12006,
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
