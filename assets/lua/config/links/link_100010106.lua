return {
    ["Start"] = {
        {
            accountID = 1000101,
            say = "link_1000101_6_001"
        },
        {
            accountID = 1000101,
            say = "link_1000101_6_002"
        },
        {
            accountID = 1000101,
            say = "link_1000101_6_003"
        },
        {
            menu = {
                {
                    text = "link_1000101_6_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1000101_6_004_B",
                    jump = "link_004_B"
                }
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1000101_6_004_A"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1000101_6_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1000101,
            say = "link_1000101_6_005"
        },
        {
            accountID = 1000101,
            say = "link_1000101_6_006"
        },
        {
            accountID = 1000101,
            say = "link_1000101_6_007"
        },
        {
            menu = {
                {
                    text = "link_1000101_6_008_A",
                    jump = "link_008_A"
                },
                {
                    text = "link_1000101_6_008_B",
                    jump = "link_008_B"
                }
            }
        }
    },
    ["link_008_A"] = {
        {
            accountID = 0,
            say = "link_1000101_6_008_A"
        },
        {
            jump = "link_009"
        }
    },
    ["link_008_B"] = {
        {
            accountID = 0,
            say = "link_1000101_6_008_B"
        },
        {
            jump = "link_009"
        }
    },
    ["link_009"] = {
        {
            accountID = 1000101,
            story = "story_100103",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    }
}
