return {
    ["Start"] = {
        {
            accountID = 1000101,
            say = "link_1000101_2_001"
        },
        {
            accountID = 1000101,
            say = "link_1000101_2_002"
        },
        {
            accountID = 1000101,
            say = "link_1000101_2_003"
        },
        {
            accountID = 1000101,
            say = "link_1000101_2_004"
        },
        {
            menu = {
                {
                    text = "link_1000101_2_005_A",
                    jump = "link_005_A"
                },
                {
                    text = "link_1000101_2_005_B",
                    jump = "link_005_B"
                }
            }
        }
    },
    ["link_005_A"] = {
        {
            accountID = 0,
            say = "link_1000101_2_005_A"
        },
        {
            jump = "link_006"
        },
    },
    ["link_005_B"] = {
        {
            accountID = 0,
            say = "link_1000101_2_005_B"
        },
        {
            jump = "link_006"
        },
    },
    ["link_006"] = {
        {
            accountID = 1000101,
            say = "link_1000101_2_006"
        },
        {
            accountID = 1000101,
            say = "link_1000101_2_007"
        },
        {
            menu = {
                {
                    text = "link_1000101_2_008_A",
                    jump = "link_008_A"
                },
                {
                    text = "link_1000101_2_008_B",
                    jump = "link_008_B"
                }
            }
        }
    },
    ["link_008_A"] = {
        {
            accountID = 0,
            say = "link_1000101_2_008_A"
        },
        {
            jump = "link_009"
        }
    },
    ["link_008_B"] = {
        {
            accountID = 0,
            say = "link_1000101_2_008_B"
        },
        {
            jump = "link_009"
        }
    },
    ["link_009"] = {
        {
            accountID = 1000101,
            say = "link_1000101_2_009"
        },
        {
            accountID = 1000101,
            say = "link_1000101_2_010"
        },
        {
            accountID = 1000101,
            say = "link_1000101_2_011",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
