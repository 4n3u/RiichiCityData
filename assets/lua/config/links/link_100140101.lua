return {
    ["Start"] = {
        {
            accountID = 1001401,
            say = "link_1001401_1_001"
        },
        {
            accountID = 1001401,
            say = "link_1001401_1_002"
        },
        {
            accountID = 1001401,
            say = "link_1001401_1_003"
        },
        {
            menu = {
                {
                    text = "link_1001401_1_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1001401_1_004_B",
                    jump = "link_004_B"
                }
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1001401_1_004_A"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1001401_1_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1001401,
            say = "link_1001401_1_005"
        },
        {
            accountID = 1001401,
            say = "link_1001401_1_006"
        },
        {
            accountID = 1001401,
            say = "link_1001401_1_007"
        },
        {
            menu = {
                {
                    text = "link_1001401_1_008_A",
                    jump = "link_008_A"
                },
                {
                    text = "link_1001401_1_008_B",
                    jump = "link_008_B"
                }
            }
        }
    },
    ["link_008_A"] = {
        {
            accountID = 0,
            say = "link_1001401_1_008_A"
        },
        {
            accountID = 1001401,
            say = "link_1001401_1_008_A_001"
        },
        {
            jump = "link_009"
        }
    },
    ["link_008_B"] = {
        {
            accountID = 0,
            say = "link_1001401_1_008_B"
        },
        {
            accountID = 1001401,
            say = "link_1001401_1_008_B_001"
        },
        {
            jump = "link_009"
        }
    },
    ["link_009"] = {
        {
            accountID = 1001401,
            say = "link_1001401_1_009"
        },
        {
            accountID = 1001401,
            say = "link_1001401_1_010"
        },
        {
            menu = {
                {
                    text = "link_1001401_1_011",
                    jump = "link_011"
                }
            }
        },
    },
    ["link_011"] = {
        {
            accountID = 0,
            say = "link_1001401_1_011",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },

}
