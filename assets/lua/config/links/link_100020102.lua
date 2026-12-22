return {
    ["Start"] = {
        {
            accountID = 1000201,
            say = "link_1000201_2_001"
        },
        {
            menu = {
                {
                    text = "link_1000201_2_002_A",
                    jump = "link_002_A"
                },
                {
                    text = "link_1000201_2_002_B",
                    jump = "link_002_B"
                }
            }
        }
    },
    ["link_002_A"] = {
        {
            accountID = 0,
            say = "link_1000201_2_002_A"
        },
        {
            accountID = 1000201,
            say = "link_1000201_2_002_A_001"
        },
        {
            jump = "link_003"
        }
    },
    ["link_002_B"] = {
        {
            accountID = 0,
            say = "link_1000201_2_002_B"
        },
        {
            accountID = 1000201,
            say = "link_1000201_2_002_B_001"
        },
        {
            jump = "link_003"
        }
    },
    ["link_003"] = {
        {
            accountID = 1000201,
            say = "link_1000201_2_003"
        },
        {
            menu = {
                {
                    text = "link_1000201_2_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1000201_2_004_B",
                    jump = "link_004_B"
                }
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1000201_2_004_A"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1000201_2_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1000201,
            say = "link_1000201_2_005"
        },
        {
            accountID = 1000201,
            say = "link_1000201_2_006"
        },
        {
            accountID = 1000201,
            say = "link_1000201_2_007"
        },
        {
            accountID = 1000201,
            say = "link_1000201_2_008"
        },
        {
            menu = {
                {
                    text = "link_1000201_2_009_A",
                    jump = "link_009_A"
                },
                {
                    text = "link_1000201_2_009_B",
                    jump = "link_009_B"
                }
            }
        }
    },
    ["link_009_A"] = {
        {
            accountID = 0,
            say = "link_1000201_2_009_A"
        },
        {
            jump = "link_010"
        }
    },
    ["link_009_B"] = {
        {
            accountID = 0,
            say = "link_1000201_2_009_B"
        },
        {
            jump = "link_010"
        }
    },
    ["link_010"] = {
        {
            accountID = 1000201,
            say = "link_1000201_2_010"
        },
        {
            accountID = 1000201,
            say = "link_1000201_2_011"
        },
        {
            accountID = 1000201,
            say = "link_1000201_2_012",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
