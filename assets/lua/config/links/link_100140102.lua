return {
    ["Start"] = {
        {
            accountID = 1001401,
            say = "link_1001401_2_001"
        },
        {
            accountID = 1001401,
            say = "link_1001401_2_002"
        },
        {
            accountID = 1001401,
            say = "link_1001401_2_003"
        },
        {
            menu = {
                {
                    text = "link_1001401_2_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1001401_2_004_B",
                    jump = "link_004_B"
                }
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1001401_2_004_A"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1001401_2_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1001401,
            say = "link_1001401_2_005"
        },
        {
            accountID = 1001401,
            say = "link_1001401_2_006"
        },
        {
            accountID = 1001401,
            say = "link_1001401_2_007"
        },
        {
            accountID = 1001401,
            say = "link_1001401_2_008"
        },
        {
            menu = {
                {
                    text = "link_1001401_2_009_A",
                    jump = "link_009_A"
                },
                {
                    text = "link_1001401_2_009_B",
                    jump = "link_009_B"
                }
            }
        }
    },
    ["link_009_A"] = {
        {
            accountID = 0,
            say = "link_1001401_2_009_A"
        },
        {
            accountID = 1001401,
            say = "link_1001401_2_009_A_001"
        },
        {
            jump = "link_010"
        }
    },
    ["link_009_B"] = {
        {
            accountID = 0,
            say = "link_1001401_2_009_B"
        },
        {
            accountID = 1001401,
            say = "link_1001401_2_009_B_001"
        },
        {
            jump = "link_010"
        }
    },
    ["link_010"] = {
        {
            accountID = 1001401,
            say = "link_1001401_2_010"
        },
        {
            accountID = 1001401,
            say = "link_1001401_2_011"
        },
        {
            menu = {
                {
                    text = "link_1001401_2_012",
                    jump = "link_012"
                },
                {
                    text = "link_1001401_2_013",
                    jump = "link_013"
                }
            }
        },
    },
    ["link_012"] = {
        {
            accountID = 0,
            say = "link_1001401_2_012"
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
    ["link_013"] = {
        {
            accountID = 0,
            say = "link_1001401_2_013"
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
