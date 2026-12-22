return {
    ["Start"] = {
        {
            accountID = 1001301,
            say = "link_1001301_4_001"
        },
        {
            accountID = 1001301,
            say = "link_1001301_4_002"
        },
        {
            accountID = 1001301,
            say = "link_1001301_4_003"
        },
        {
            menu = {
                {
                    text = "link_1001301_4_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1001301_4_004_B",
                    jump = "link_004_B"
                }
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1001301_4_004_A"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1001301_4_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1001301,
            say = "link_1001301_4_005"
        },
        {
            accountID = 1001301,
            say = "link_1001301_4_006"
        },
        {
            menu = {
                {
                    text = "link_1001301_4_007_A",
                    jump = "link_007_A"
                },
                {
                    text = "link_1001301_4_007_B",
                    jump = "link_007_B"
                }
            }
        }
    },
    ["link_007_A"] = {
        {
            accountID = 0,
            say = "link_1001301_4_007_A"
        },
        {
            jump = "link_008"
        }
    },
    ["link_007_B"] = {
        {
            accountID = 0,
            say = "link_1001301_4_007_B"
        },
        {
            jump = "link_008"
        }
    },
    ["link_008"] = {
        -- 触发剧情
        {
            accountID = 1001301,
            story = "story_101301",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    }
}
