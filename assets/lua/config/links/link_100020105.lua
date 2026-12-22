return {
    ["Start"] = {
        {
            accountID = 1000201,
            say = "link_1000201_5_001"
        },
        {
            accountID = 1000201,
            say = "link_1000201_5_002"
        },
       
        {
            menu = {
                {
                    text = "link_1000201_5_003_A",
                    jump = "link_003_A"
                },
                {
                    text = "link_1000201_5_003_B",
                    jump = "link_003_B"
                },
            }
        }
    },
    ["link_003_A"] = {
        {
            accountID = 0,
            say = "link_1000201_5_003_A"
        },
        {
            jump = "link_004"
        }
    },
    ["link_003_B"] = {
        {
            accountID = 0,
            say = "link_1000201_5_003_B"
        },
        {
            jump = "link_004"
        }
    },
    ["link_004"] = {
        {
            accountID = 1000201,
            say = "link_1000201_5_004"
        },
        {
            accountID = 1000201,
            say = "link_1000201_5_005"
        },
        {
            accountID = 1000201,
            say = "link_1000201_5_006"
        },
        {
            accountID = 1000201,
            say = "link_1000201_5_007"
        },
        {
            menu = {
                {
                    text = "link_1000201_5_008",
                    jump = "link_009"
                }
            }
        },
    },
    ["link_009"] = {
        {
            accountID = 0,
            say = "link_1000201_5_008"
        },
        -- 触发剧情
        {
            accountID = 1000201,
            story = "story_100202",
        },
        {
            accountID = 1000201,
            gift = {
                {
                    itemID = 12004,
                    count = 1,
                    category = 0
                }
            },
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
