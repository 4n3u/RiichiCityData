return {
    ["Start"] = {
        {
            accountID = 1002201,
            say = "link_1002201_2_001"
        },
        {
            accountID = 1002201,
            say = "link_1002201_2_002"
        },
        {
            menu = {
                {
                    text = "link_1002201_2_003",
                    jump = "link_003"
                }
            }
        }
    },
    ["link_003"] = {
        {
            accountID = 0,
            say = "link_1002201_2_003"
        },
        {
            jump = "link_004"
        }
    },
    ["link_004"] = {
        {
            accountID = 1002201,
            say = "link_1002201_2_004"
        },
        {
            accountID = 1002201,
            say = "link_1002201_2_005"
        },
        {
            menu = {
                {
                    text = "link_1002201_2_006_A",
                    jump = "link_006_A"
                },
                {
                    text = "link_1002201_2_006_B",
                    jump = "link_006_B"
                }
            }
        }
    },
    ["link_006_A"] = {
        {
            accountID = 0,
            say = "link_1002201_2_006_A"
        },
        {
            jump = "link_007"
        }
    },
    ["link_006_B"] = {
        {
            accountID = 0,
            say = "link_1002201_2_006_B"
        },
        {
            jump = "link_007"
        }
    },
    ["link_007"] = {
        {
            accountID = 1002201,
            say = "link_1002201_2_007"
        },
        {
            accountID = 1002201,
            say = "link_1002201_2_008"
        },
        {
            menu = {
                {
                    text = "link_1002201_2_009_A",
                    jump = "link_009_A"
                },
                {
                    text = "link_1002201_2_009_B",
                    jump = "link_009_B"
                }
            }
        }
    },
    ["link_009_A"] = {
        {
            accountID = 0,
            say = "link_1002201_2_009_A"
        },
        {
            jump = "link_010"
        }
    },
    ["link_009_B"] = {
        {
            accountID = 0,
            say = "link_1002201_2_009_B"
        },
        {
            jump = "link_010"
        }
    },
    ["link_010"] = {
        {
            accountID = 1002201,
            say = "link_1002201_2_010"
        },
        {
            accountID = 1002201,
            say = "link_1002201_2_011"
        },
        {
            accountID = 1002201,
            say = "link_1002201_2_012"
        },
        {
            accountID = 1002201,
            say = "link_1002201_2_013",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
