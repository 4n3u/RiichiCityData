return {
    ["Start"] = {
        {
            accountID = 1000201,
            say = "link_1000201_1_001"
        },
        {
            accountID = 1000201,
            say = "link_1000201_1_002"
        },
        {
            accountID = 1000201,
            say = "link_1000201_1_003"
        },
        {
            menu = {
                {
                    text = "link_1000201_1_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1000201_1_004_B",
                    jump = "link_004_B"
                }
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1000201_1_004_A"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1000201_1_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1000201,
            say = "link_1000201_1_005"
        },
        {
            accountID = 1000201,
            say = "link_1000201_1_006"
        },
        {
            accountID = 1000201,
            say = "link_1000201_1_007"
        },
        {
            accountID = 1000201,
            say = "link_1000201_1_008"
        },
        {
            menu = {
                {
                    text = "link_1000201_1_009_A",
                    jump = "link_009_A"
                },
                {
                    text = "link_1000201_1_009_B",
                    jump = "link_009_B"
                }
            }
        }
    },
    ["link_009_A"] = {
        {
            accountID = 0,
            say = "link_1000201_1_009_A"
        },
        {
            jump = "link_010"
        }
    },
    ["link_009_B"] = {
        {
            accountID = 0,
            say = "link_1000201_1_009_A"
        },
        {
            jump = "link_010"
        }
    },
    ["link_010"] = {
        {
            accountID = 1000201,
            say = "link_1000201_1_010"
        },
        {
            accountID = 1000201,
            say = "link_1000201_1_011",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
