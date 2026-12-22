return {
    ["Start"] = {
        {
            accountID = 1000201,
            say = "link_1000201_3_001"
        },
        {
            accountID = 1000201,
            say = "link_1000201_3_002"
        },
        {
            menu = {
                {
                    text = "link_1000201_3_003",
                    jump = "link_003"
                }
            }
        }
    },
    ["link_003"] = {
        {
            accountID = 0,
            say = "link_1000201_3_003"
        },
        {
            accountID = 1000201,
            say = "link_1000201_3_004"
        },
        {
            accountID = 1000201,
            say = "link_1000201_3_005"
        },
        {
            menu = {
                {
                    text = "link_1000201_3_006_A",
                    jump = "link_006_A"
                },
                {
                    text = "link_1000201_3_006_B",
                    jump = "link_006_B"
                }
            }
        }
    },
    ["link_006_A"] = {
        {
            accountID = 0,
            say = "link_1000201_3_006_A"
        },
        {
            jump = "link_007"
        }
    },
    ["link_006_B"] = {
        {
            accountID = 0,
            say = "link_1000201_3_006_B"
        },
        {
            jump = "link_007"
        }
    },
    ["link_007"] = {
        {
            accountID = 1000201,
            say = "link_1000201_3_007"
        },
        {
            accountID = 1000201,
            say = "link_1000201_3_008"
        },
        {
            accountID = 1000201,
            say = "link_1000201_3_009"
        },
        {
            accountID = 1000201,
            say = "link_1000201_3_010"
        },
        {
            accountID = 1000201,
            say = "link_1000201_3_011"
        },
        {
            menu = {
                {
                    text = "link_1000201_3_012_A",
                    jump = "link_012_A"
                },
                {
                    text = "link_1000201_3_012_B",
                    jump = "link_012_B"
                }
            }
        }
    },
    ["link_012_A"] = {
        {
            accountID = 0,
            say = "link_1000201_3_012_A"
        },
        {
            jump = "link_013"
        }
    },
    ["link_012_B"] = {
        {
            accountID = 0,
            say = "link_1000201_3_012_B"
        },
        {
            jump = "link_013"
        }
    },
    ["link_013"] = {
        {
            accountID = 1000201,
            say = "link_1000201_3_013"
        },
        {
            accountID = 1000201,
            say = "link_1000201_3_014"
        },
        {
            accountID = 1000201,
            say = "link_1000201_3_015",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
