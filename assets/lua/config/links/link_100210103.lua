return {
    ["Start"] = {
        {
            accountID = 1002101,
            say = "link_1002101_3_001"
        },
        {
            menu = {
                {
                    text = "link_1002101_3_002",
                    jump = "link_002"
                }
            }
        },
    },
    ["link_002"] = {
        {
            accountID = 1002101,
            say = "link_1002101_3_002"
        },
        {
            accountID = 1002101,
            say = "link_1002101_3_003"
        },
        {
            accountID = 1002101,
            say = "link_1002101_3_004"
        },
        {
            accountID = 1002101,
            say = "link_1002101_3_005"
        },
        {
            menu = {
                {
                    text = "link_1002101_3_006",
                    jump = "link_006"
                }
            }
        },
    },
    ["link_006"] = {
        {
            accountID = 0,
            say = "link_1002101_3_006"
        },
        {
            accountID = 1002101,
            say = "link_1002101_3_007"
        },
        {
            accountID = 1002101,
            say = "link_1002101_3_008"
        },
        {
            accountID = 1002101,
            say = "link_1002101_3_009"
        },
        {
            accountID = 1002101,
            say = "link_1002101_3_010"
        },
        {
            accountID = 1002101,
            say = "link_1002101_3_011"
        },
        {
            accountID = 1002101,
            say = "link_1002101_3_012"
        },
        {
            menu = {
                {
                    text = "link_1002101_3_013_A",
                    jump = "link_013_A"
                },
                {
                    text = "link_1002101_3_013_B",
                    jump = "link_013_B"
                }
            }
        }
    },
    ["link_013_A"] = {
        {
            accountID = 0,
            say = "link_1002101_3_013_A"
        },
        {
            jump = "link_014"
        }
    },
    ["link_013_B"] = {
        {
            accountID = 0,
            say = "link_1002101_3_013_B"
        },
        {
            jump = "link_014"
        }
    },
    ["link_014"] = {
        {
            accountID = 1002101,
            say = "link_1002101_3_014"
        },
        {
            accountID = 1002101,
            say = "link_1002101_3_015",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },

}
