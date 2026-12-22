return {
    ["Start"] = {
        {
            accountID = 1002201,
            say = "link_1002201_1_001"
        },
        {
            accountID = 1002201,
            say = "link_1002201_1_002"
        },
        {
            accountID = 1002201,
            say = "link_1002201_1_003"
        },
        {
            menu = {
                {
                    text = "link_1002201_1_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1002201_1_004_B",
                    jump = "link_004_B"
                }
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1002201_1_004_A"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1002201_1_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1002201,
            say = "link_1002201_1_005"
        },
        {
            accountID = 1002201,
            say = "link_1002201_1_006"
        },
        {
            menu = {
                {
                    text = "link_1002201_1_007_A",
                    jump = "link_007_A"
                },
                {
                    text = "link_1002201_1_007_B",
                    jump = "link_007_B"
                }
            }
        }
    },
    ["link_007_A"] = {
        {
            accountID = 0,
            say = "link_1002201_1_007_A"
        },
        {
            jump = "link_008"
        }
    },
    ["link_007_B"] = {
        {
            accountID = 0,
            say = "link_1002201_1_007_B"
        },
        {
            jump = "link_008"
        }
    },
    ["link_008"] = {
        {
            accountID = 1002201,
            say = "link_1002201_1_008"
        },
        {
            accountID = 1002201,
            say = "link_1002201_1_009"
        },
        {
            menu = {
                {
                    text = "link_1002201_1_010_A",
                    jump = "link_010_A"
                },
                {
                    text = "link_1002201_1_010_B",
                    jump = "link_010_B"
                }
            }
        }
    },
    ["link_010_A"] = {
        {
            accountID = 0,
            say = "link_1002201_1_010_A"
        },
        {
            jump = "link_011"
        }
    },
    ["link_010_B"] = {
        {
            accountID = 0,
            say = "link_1002201_1_010_B"
        },
        {
            jump = "link_011"
        }
    },
    ["link_011"] = {
        {
            accountID = 1002201,
            say = "link_1002201_1_011"
        },
        {
            accountID = 1002201,
            say = "link_1002201_1_012"
        },
        {
            menu = {
                {
                    text = "link_1002201_1_013",
                    jump = "link_013"
                },
            }
        }
    },
    ["link_013"] = {
        {
            accountID = 0,
            say = "link_1002201_1_013",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
