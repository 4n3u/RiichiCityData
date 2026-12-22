return {
    ["Start"] = {
        {
            accountID = 1002101,
            say = "link_1002101_2_001"
        },
        {
            accountID = 1002101,
            say = "link_1002101_2_002"
        },
        {
            accountID = 1002101,
            say = "link_1002101_2_003"
        },
        {
            menu = {
                {
                    text = "link_1002101_2_004",
                    jump = "link_004"
                }
            }
        },
    },
    ["link_004"] = {
        {
            accountID = 0,
            say = "link_1002101_2_004"
        },
        {
            accountID = 1002101,
            say = "link_1002101_2_005"
        },
        {
            accountID = 1002101,
            say = "link_1002101_2_006"
        },
        {
            accountID = 1002101,
            say = "link_1002101_2_007"
        },
        {
            accountID = 1002101,
            say = "link_1002101_2_008"
        },
        {
            accountID = 1002101,
            say = "link_1002101_2_009"
        },
        {
            menu = {
                {
                    text = "link_1002101_2_010_A",
                    jump = "link_010_A"
                },
                {
                    text = "link_1002101_2_010_B",
                    jump = "link_010_B"
                }
            }
        }
    },
    ["link_010_A"] = {
        {
            accountID = 0,
            say = "link_1002101_2_010_A"
        },
        {
            jump = "link_011"
        }
    },
    ["link_010_B"] = {
        {
            accountID = 0,
            say = "link_1002101_2_010_B"
        },
        {
            jump = "link_011"
        }
    },
    ["link_011"] = {
        {
            accountID = 1002101,
            say = "link_1002101_2_011"
        },
        {
            accountID = 1002101,
            say = "link_1002101_2_012"
        },
        {
            accountID = 1002101,
            say = "link_1002101_2_013",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },

}
