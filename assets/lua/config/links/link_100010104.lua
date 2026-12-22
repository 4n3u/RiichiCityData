return {
    ["Start"] = {
        {
            accountID = 1000101,
            say = "link_1000101_4_001"
        },
        {
            accountID = 1000101,
            say = "link_1000101_4_002"
        },
        {
            accountID = 1000101,
            say = "link_1000101_4_003"
        },
        {
            menu = {
                {
                    text = "link_1000101_4_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1000101_4_004_B",
                    jump = "link_004_B"
                },
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1000101_4_004_A"
        },
        {
            accountID = 0,
            say = "link_1000101_4_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1000101_4_004_A"
        },
        {
            accountID = 0,
            say = "link_1000101_4_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1000101,
            say = "link_1000101_4_005"
        },
        {
            accountID = 1000101,
            say = "link_1000101_4_006"
        },
        {
            menu = {
                {
                    text = "link_1000101_4_007",
                    jump = "link_007"
                }
            }
        }
    },
    ["link_007"] = {
        {
            accountID = 0,
            say = "link_1000101_4_007"
        },
        -- 触发剧情
        {
            accountID = 1000101,
            story = "story_100101"
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    }
}
