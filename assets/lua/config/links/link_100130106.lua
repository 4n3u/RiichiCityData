return {
    ["Start"] = {
        {
            accountID = 1001301,
            say = "link_1001301_6_001"
        },
        {
            accountID = 1001301,
            say = "link_1001301_6_002"
        },
        {
            accountID = 1001301,
            say = "link_1001301_6_003"
        },
        {
            menu = {
                {
                    text = "link_1001301_6_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1001301_6_004_B",
                    jump = "link_004_B"
                }
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1001301_6_004_A"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1001301_6_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1001301,
            say = "link_1001301_6_005"
        },
        {
            menu = {
                {
                    text = "link_1001301_6_006",
                    jump = "link_006"
                },
                {
                    text = "link_1001301_6_007",
                    jump = "link_007"
                }
            }
        }
    },
    ["link_006"] = {
        {
            accountID = 0,
            say = "link_1001301_6_006"
        },
        {
            jump = "link_008"
        }
    },
    ["link_007"] = {
        {
            accountID = 0,
            say = "link_1001301_6_007"
        },
        {
            jump = "link_008"
        }
    },
    ["link_008"] = {
        -- 触发剧情
        {
            accountID = 1001301,
            story = "story_101303",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    }

}
