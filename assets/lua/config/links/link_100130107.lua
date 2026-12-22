return {
    ["Start"] = {
        {
            accountID = 1001301,
            say = "link_1001301_7_001"
        },
        {
            accountID = 1001301,
            say = "link_1001301_7_002"
        },
        {
            menu = {
                {
                    text = "link_1001301_7_003_A",
                    jump = "link_003_A"
                },
                {
                    text = "link_1001301_7_003_B",
                    jump = "link_003_B"
                }
            }
        }
    },
    ["link_003_A"] = {
        {
            accountID = 0,
            say = "link_1001301_7_003_A"
        },
        {
            accountID = 1001301,
            say = "link_1001301_7_003_A_001"
        },
        {
            jump = "link_004"
        }
    },
    ["link_003_B"] = {
        {
            accountID = 0,
            say = "link_1001301_7_003_B"
        },
        {
            accountID = 1001301,
            say = "link_1001301_7_003_B_001"
        },
        {
            jump = "link_004"
        }
    },
    ["link_004"] = {
        {
            accountID = 1001301,
            say = "link_1001301_7_004"
        },
        {
            accountID = 1001301,
            say = "link_1001301_7_005"
        },
        {
            accountID = 1001301,
            say = "link_1001301_7_006"
        },
        {
            accountID = 1001301,
            say = "link_1001301_7_007",
        },
        {
            accountID = 1001301,
            gift = {
                {
                    itemID = 11011,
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
