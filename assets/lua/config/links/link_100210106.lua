return {
    ["Start"] = {
        {
            accountID = 1002101,
            say = "link_1002101_6_001"
        },
        {
            accountID = 1002101,
            say = "link_1002101_6_002"
        },
        {
            menu = {
                {
                    text = "link_1002101_6_003",
                    jump = "link_003"
                },
            }
        },
    },
    ["link_003"] = {
        {
            accountID = 0,
            say = "link_1002101_6_003"
        },
        {
            accountID = 1002101,
            say = "link_1002101_6_004"
        },
        {
            accountID = 1002101,
            say = "link_1002101_6_005"
        },
        {
            accountID = 1002101,
            say = "link_1002101_6_006"
        },
        {
            menu = {
                {
                    text = "link_1002101_6_007_A",
                    jump = "link_007_A"
                },
                {
                    text = "link_1002101_6_007_B",
                    jump = "link_007_B"
                },
            }
        },
    },
    ["link_007_A"] = {
        {
            accountID = 0,
            say = "link_1002101_6_007_A"
        },
        {
            jump = "link_008"
        }
    },
    ["link_007_B"] = {
        {
            accountID = 0,
            say = "link_1002101_6_007_B"
        },
        {
            jump = "link_008"
        }
    },
    ["link_008"] = {
        -- 触发剧情
        {
            accountID = 1002101,
            story = "story_102103",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    }

}
