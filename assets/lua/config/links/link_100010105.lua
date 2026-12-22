return {
    ["Start"] = {
        {
            accountID = 1000101,
            say = "link_1000101_5_001"
        },
        {
            accountID = 1000101,
            say = "link_1000101_5_002"
        },
        {
            menu = {
                {
                    text = "link_1000101_5_003_A",
                    jump = "link_003_A"
                },
                {
                    text = "link_1000101_5_003_B",
                    jump = "link_003_B"
                }
            }
        }
    },
    ["link_003_A"] = {
        {
            accountID = 0,
            say = "link_1000101_5_003_A"
        },
        {
            jump = "link_004"
        }
    },
    ["link_003_B"] = {
        {
            accountID = 0,
            say = "link_1000101_5_003_B"
        },
        {
            jump = "link_004"
        }
    },
    ["link_004"] = {
        {
            accountID = 1000101,
            say = "link_1000101_5_004"
        },
        {
            accountID = 1000101,
            say = "link_1000101_5_005"
        },
        {
            accountID = 1000101,
            say = "link_1000101_5_006"
        },
        {
            accountID = 1000101,
            say = "link_1000101_5_007"
        },
        {
            accountID = 1000101,
            say = "link_1000101_5_008"
        },
        {
            menu = {
                {
                    text = "link_1000101_5_009_A",
                    jump = "link_009_A"
                },
                {
                    text = "link_1000101_5_009_B",
                    jump = "link_009_B"
                }
            }
        }
    },
    ["link_009_A"] = {
        {
            accountID = 0,
            say = "link_1000101_5_009_A"
        },
        {
            jump = "link_010"
        }
    },
    ["link_009_B"] = {
        {
            accountID = 0,
            say = "link_1000101_5_009_B"
        },
        {
            jump = "link_010"
        }
    },
    ["link_010"] = {
        {
            accountID = 1000101,
            story = "story_100102",
        },
        {
            accountID = 1000101,
            gift = {
                {
                    itemID = 12002,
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
