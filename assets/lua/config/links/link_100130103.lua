return {
    ["Start"] = {
        {
            accountID = 1001301,
            img = "starlink_img_1001301_1",
            language = false
        },
        {
            accountID = 1001301,
            say = "link_1001301_3_002"
        },
        {
            accountID = 1001301,
            say = "link_1001301_3_003"
        },
        {
            accountID = 1001301,
            say = "link_1001301_3_004"
        },
        {
            menu = {
                {
                    text = "link_1001301_3_005_A",
                    jump = "link_005_A"
                },
                {
                    text = "link_1001301_3_005_B",
                    jump = "link_005_B"
                }
            }
        }
    },
    ["link_005_A"] = {
        {
            accountID = 0,
            say = "link_1001301_3_005_A"
        },
        {
            jump = "link_006"
        }
    },
    ["link_005_B"] = {
        {
            accountID = 0,
            say = "link_1001301_3_005_B"
        },
        {
            jump = "link_006"
        }
    },
    ["link_006"] = {
        {
            accountID = 1001301,
            say = "link_1001301_3_006"
        },
        {
            accountID = 1001301,
            say = "link_1001301_3_007"
        },
        {
            accountID = 1001301,
            say = "link_1001301_3_008"
        },
        {
            menu = {
                {
                    text = "link_1001301_3_009_A",
                    jump = "link_009_A"
                },
                {
                    text = "link_1001301_3_009_B",
                    jump = "link_009_B"
                }
            }
        }
    },
    ["link_009_A"] = {
        {
            accountID = 0,
            say = "link_1001301_3_009_A"
        },
        {
            jump = "link_010"
        }
    },
    ["link_009_B"] = {
        {
            accountID = 0,
            say = "link_1001301_3_009_B"
        },
        {
            jump = "link_010"
        }
    },
    ["link_010"] = {
        {
            accountID = 1001301,
            say = "link_1001301_3_010"
        },
        {
            accountID = 1001301,
            say = "link_1001301_3_011"
        },
        {
            menu = {
                {
                    text = "link_1001301_3_012_A",
                    jump = "link_012_A"
                },
                {
                    text = "link_1001301_3_012_B",
                    jump = "link_012_B"
                }
            }
        }
    },
    ["link_012_A"] = {
        {
            accountID = 0,
            say = "link_1001301_3_012_A"
        },
        {
            jump = "link_013"
        }
    },
    ["link_012_B"] = {
        {
            accountID = 0,
            say = "link_1001301_3_012_B"
        },
        {
            jump = "link_013"
        }
    },
    ["link_013"] = {
        {
            accountID = 1001301,
            say = "link_1001301_3_013"
        },
        {
            accountID = 1001301,
            say = "link_1001301_3_014"
        },
        {
            menu = {
                {
                    text = "link_1001301_3_015_A",
                    jump = "link_015_A"
                },
                {
                    text = "link_1001301_3_015_B",
                    jump = "link_015_B"
                }
            }
        }
    },
    ["link_015_A"] = {
        {
            accountID = 0,
            say = "link_1001301_3_015_A",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
    ["link_015_B"] = {
        {
            accountID = 0,
            say = "link_1001301_3_015_B",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
