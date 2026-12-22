return {
    ["Start"] = {
        {
            accountID = 1000201,
            say = "link_1000201_7_001"
        },
        {
            accountID = 1000201,
            say = "link_1000201_7_002"
        },
        {
            menu = {
                {
                    text = "link_1000201_7_003_A",
                    jump = "link_003_A"
                },
                {
                    text = "link_1000201_7_003_B",
                    jump = "link_003_B"
                },
            }
        }
    },
    ["link_003_A"] = {
        {
            accountID = 0,
            say = "link_1000201_7_003_A"
        },
        {
            jump = "link_004"
        }
    },
    ["link_003_B"] = {
        {
            accountID = 0,
            say = "link_1000201_7_003_B"
        },
        {
            jump = "link_004"
        }
    },
    ["link_004"] = {
        {
            accountID = 1000201,
            say = "link_1000201_7_004"
        },
        {
            accountID = 1000201,
            say = "link_1000201_7_005"
        },
        {
            accountID = 1000201,
            say = "link_1000201_7_006"
        },
        {
            menu = {
                {
                    text = "link_1000201_7_007_A",
                    jump = "link_007_A"
                },
                {
                    text = "link_1000201_7_007_B",
                    jump = "link_007_B"
                },
            }
        }
    },
    ["link_007_A"] = {
        {
            accountID = 0,
            say = "link_1000201_7_007_A"
        },
        {
            jump = "link_008"
        }
    },
    ["link_007_B"] = {
        {
            accountID = 0,
            say = "link_1000201_7_007_B"
        },
        {
            jump = "link_008"
        }
    },
    ["link_008"] = {
        {
            accountID = 1000201,
            gift = {
                {
                    itemID = 11015,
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
