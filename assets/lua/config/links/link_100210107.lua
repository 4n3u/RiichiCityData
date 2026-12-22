return {
    ["Start"] = {
        {
            accountID = 1002101,
            say = "link_1002101_7_001"
        },
        {
            accountID = 1002101,
            say = "link_1002101_7_002"
        },
        {
            menu = {
                {
                    text = "link_1002101_7_003_A",
                    jump = "link_003_A"
                },
                {
                    text = "link_1002101_7_003_B",
                    jump = "link_003_B"
                },
            }
        },
    },
    ["link_003_A"] = {
        {
            accountID = 0,
            say = "link_1002101_7_003_A"
        },
        {
            jump = "link_004"
        }
    },
    ["link_003_B"] = {
        {
            accountID = 0,
            say = "link_1002101_7_003_B"
        },
        {
            jump = "link_004"
        }
    },
    ["link_004"] = {
        {
            accountID = 1002101,
            say = "link_1002101_7_004"
        },
        {
            accountID = 1002101,
            say = "link_1002101_7_005"
        },
        {
            accountID = 1002101,
            say = "link_1002101_7_006"
        },
        {
            accountID = 1002101,
            say = "link_1002101_7_007"
        },
        {
            menu = {
                {
                    text = "link_1002101_7_008",
                    jump = "link_008"
                },
                {
                    text = "link_1002101_7_009",
                    jump = "link_009"
                },
            }
        },
    },
    ["link_008"] = {
        {
            accountID = 0,
            say = "link_1002101_7_008",
        },
        {
            jump = "link_010"
        }
    },
    ["link_009"] = {
        {
            accountID = 0,
            say = "link_1002101_7_009",
        },
        {
            jump = "link_010"
        }
    },
    ["link_010"] = {
        {
            accountID = 1002101,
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
