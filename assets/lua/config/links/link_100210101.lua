return {
    ["Start"] = {
        {
            accountID = 1002101,
            say = "link_1002101_1_001"
        },
        {
            accountID = 1002101,
            say = "link_1002101_1_002"
        },
        {
            menu = {
                {
                    text = "link_1002101_1_003_A",
                    jump = "link_003_A"
                },
                {
                    text = "link_1002101_1_003_B",
                    jump = "link_003_B"
                }
            }
        }
    },
    ["link_003_A"] = {
        {
            accountID = 0,
            say = "link_1002101_1_003_A"
        },
        {
            jump = "link_004"
        }
    },
    ["link_003_B"] = {
        {
            accountID = 0,
            say = "link_1002101_1_003_B"
        },
        {
            jump = "link_004"
        }
    },
    ["link_004"] = {
        {
            accountID = 1002101,
            say = "link_1002101_1_004"
        },
        {
            accountID = 1002101,
            say = "link_1002101_1_005"
        },
        {
            accountID = 1002101,
            say = "link_1002101_1_006"
        },
        {
            accountID = 1002101,
            say = "link_1002101_1_007"
        },
        {
            menu = {
                {
                    text = "link_1002101_1_008_A",
                    jump = "link_008_A"
                },
                {
                    text = "link_1002101_1_008_B",
                    jump = "link_008_B"
                }
            }
        }
    },
    ["link_008_A"] = {
        {
            accountID = 0,
            say = "link_1002101_1_008_A"
        },
        {
            accountID = 1002101,
            say = "link_1002101_1_008_A_001"
        },
        {
            jump = "link_009"
        }
    },
    ["link_008_B"] = {
        {
            accountID = 0,
            say = "link_1002101_1_008_B"
        },
        {
            accountID = 1002101,
            say = "link_1002101_1_008_B_001"
        },
        {
            jump = "link_009"
        }
    },
    ["link_009"] = {
        {
            accountID = 1002101,
            say = "link_1002101_1_009"
        },
        {
            accountID = 1002101,
            say = "link_1002101_1_010",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },

}
