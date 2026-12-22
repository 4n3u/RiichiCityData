return {
    ["Start"] = {
        {
            accountID = 1001301,
            say = "link_1001301_2_001"
        },
        {
            menu = {
                {
                    text = "link_1001301_2_002_A",
                    jump = "link_002_A"
                },
                {
                    text = "link_1001301_2_002_B",
                    jump = "link_002_B"
                }
            }
        }
    },
    ["link_002_A"] = {
        {
            accountID = 0,
            say = "link_1001301_2_002_A"
        },
        {
            accountID = 1001301,
            say = "link_1001301_2_002_A_001"
        },
        {
            jump = "link_003"
        }
    },
    ["link_002_B"] = {
        {
            accountID = 0,
            say = "link_1001301_2_002_B"
        },
        {
            accountID = 1001301,
            say = "link_1001301_2_002_B_001"
        },
        {
            jump = "link_003"
        }
    },
    ["link_003"] = {
        {
            accountID = 1001301,
            say = "link_1001301_2_003"
        },
        {
            accountID = 1001301,
            say = "link_1001301_2_004"
        },
        {
            accountID = 1001301,
            say = "link_1001301_2_005"
        },
        {
            accountID = 1001301,
            say = "link_1001301_2_006"
        },
        {
            menu = {
                {
                    text = "link_1001301_2_007_A",
                    jump = "link_007_A"
                },
                {
                    text = "link_1001301_2_007_B",
                    jump = "link_007_B"
                }
            }
        }
    },
    ["link_007_A"] = {
        {
            accountID = 0,
            say = "link_1001301_2_007_A"
        },
        {
            jump = "link_008"
        }
    },
    ["link_007_B"] = {
        {
            accountID = 0,
            say = "link_1001301_2_007_B"
        },
        {
            jump = "link_008"
        }
    },
    ["link_008"] = {
        {
            accountID = 1001301,
            say = "link_1001301_2_008"
        },
        {
            accountID = 1001301,
            say = "link_1001301_2_009"
        },
        {
            accountID = 1001301,
            say = "link_1001301_2_010"
        },
        {
            accountID = 1001301,
            say = "link_1001301_2_011"
        },
        {
            menu = {
                {
                    text = "link_1001301_2_012_A",
                    jump = "link_012_A"
                },
                {
                    text = "link_1001301_2_012_B",
                    jump = "link_012_B"
                }
            }
        }
    },
    ["link_012_A"] = {
        {
            accountID = 0,
            say = "link_1001301_2_012_A"
        },
        {
            jump = "link_013"
        }
    },
    ["link_012_B"] = {
        {
            accountID = 0,
            say = "link_1001301_2_012_B"
        },
        {
            jump = "link_013"
        }
    },
    ["link_013"] = {
        {
            accountID = 1001301,
            say = "link_1001301_2_013"
        },
        {
            accountID = 1001301,
            say = "link_1001301_2_014"
        },
        {
            accountID = 1001301,
            say = "link_1001301_2_015"
        },
        {
            accountID = 1001301,
            say = "link_1001301_2_016"
        },
        {
            menu = {
                {
                    text = "link_1001301_2_017_A",
                    jump = "link_017_A"
                },
                {
                    text = "link_1001301_2_017_B",
                    jump = "link_017_B"
                }
            }
        }
    },
    ["link_017_A"] = {
        {
            accountID = 0,
            say = "link_1001301_2_017_A",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
    ["link_017_B"] = {
        {
            accountID = 0,
            say = "link_1001301_2_017_B"
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
