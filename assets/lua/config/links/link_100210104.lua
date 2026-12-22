return {
    ["Start"] = {
        {
            accountID = 1002101,
            say = "link_1002101_4_001"
        },
        {
            accountID = 1002101,
            say = "link_1002101_4_002"
        },
        {
            menu = {
                {
                    text = "link_1002101_4_003",
                    jump = "link_004"
                }
            }
        },
    },
    ["link_004"] = {
        {
            accountID = 0,
            say = "link_1002101_4_003"
        },
        {
            accountID = 1002101,
            say = "link_1002101_4_004"
        },
        {
            accountID = 1002101,
            say = "link_1002101_4_005"
        },
        {
            menu = {
                {
                    text = "link_1002101_4_006",
                    jump = "link_007_A"
                },
                {
                    text = "link_1002101_4_007_A",
                    jump = "link_007_B"
                }
            }
        },
    },
    ["link_007_A"] = {
        {
            accountID = 0,
            say = "link_1002101_4_006"
        },
        {
            jump = "link_008"
        }
    },
    ["link_007_B"] = {
        {
            accountID = 0,
            say = "link_1002101_4_007_A"
        },
        {
            jump = "link_008"
        }
    },
    ["link_008"] = {
        {
            accountID = 1002101,
            say = "link_1002101_4_007_B"
        },
        {
            accountID = 1002101,
            say = "link_1002101_4_008"
        },
        -- 触发剧情
        {
            accountID = 1002101,
            story = "story_102101",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },

}
