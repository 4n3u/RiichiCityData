return {
    ["Start"] = {
        {
            accountID = 1002201,
            say = "link_1002201_7_001"
        },
        {
            accountID = 1002201,
            say = "link_1002201_7_002"
        },
        {
            accountID = 1002201,
            say = "link_1002201_7_003"
        },
        {
            accountID = 1002201,
            say = "link_1002201_7_004"
        },
        {
            menu = {
                {
                    text = "link_1002201_7_005",
                    jump = "link_005"
                },
            }
        }
    },
    ["link_005"] = {
        {
            accountID = 0,
            say = "link_1002201_7_005"
        },
        {
            jump = "link_006"
        },
    },
    ["link_006"] = {
        {
            accountID = 1002201,
            say = "link_1002201_7_006"
        },
        {
            accountID = 1002201,
            say = "link_1002201_7_007"
        },
        {
            menu = {
                {
                    text = "link_1002201_7_008_A",
                    jump = "link_008_A"
                },
                {
                    text = "link_1002201_7_008_B",
                    jump = "link_008_B"
                },
            }
        }
    },
    ["link_008_A"] = {
        {
            accountID = 0,
            say = "link_1002201_7_008_A"
        },
        {
            jump = "link_009"
        },
    },
    ["link_008_B"] = {
        {
            accountID = 0,
            say = "link_1002201_7_008_B"
        },
        {
            jump = "link_009"
        },
    },
    ["link_009"] = {
        {
            accountID = 1002201,
            say = "link_1002201_7_009"
        },
        {
            accountID = 1002201,
            say = "link_1002201_7_010"
        },
        {
            accountID = 1002201,
            say = "link_1002201_7_011",
        },
        {
            accountID = 1002201,
            gift = {
                {
                    itemID = 11007,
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
