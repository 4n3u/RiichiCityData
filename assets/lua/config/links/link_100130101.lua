return {
    ["Start"] = {
        {
            accountID = 1001301,
            say = "link_1001301_1_001"
        },
        {
            accountID = 1001301,
            say = "link_1001301_1_002"
        },
        {
            menu = {
                {
                    text = "link_1001301_1_003_A",
                    jump = "link_003_A"
                },
                {
                    text = "link_1001301_1_003_B",
                    jump = "link_003_B"
                }
            }
        }
    },
    ["link_003_A"] = {
        {
            accountID = 0,
            say = "link_1001301_1_003_A"
        },
        {
            jump = "link_004"
        }
    },
    ["link_003_B"] = {
        {
            accountID = 0,
            say = "link_1001301_1_003_B"
        },
        {
            jump = "link_004"
        }
    },
    ["link_004"] = {
        {
            accountID = 1001301,
            say = "link_1001301_1_004"
        },
        {
            accountID = 1001301,
            say = "link_1001301_1_005"
        },
        {
            accountID = 1001301,
            say = "link_1001301_1_006"
        },
        {
            accountID = 1001301,
            say = "link_1001301_1_007"
        },
        {
            menu = {
                {
                    text = "link_1001301_1_008_A",
                    jump = "link_008_A"
                },
                {
                    text = "link_1001301_1_008_B",
                    jump = "link_008_B"
                }
            }
        }
    },
    ["link_008_A"] = {
        {
            accountID = 0,
            say = "link_1001301_1_008_A"
        },
        {
            jump = "link_009"
        }
    },
    ["link_008_B"] = {
        {
            accountID = 0,
            say = "link_1001301_1_008_B"
        },
        {
            jump = "link_009"
        }
    },
    ["link_009"] = {
        {
            accountID = 1001301,
            say = "link_1001301_1_009"
        },
        {
            accountID = 1001301,
            say = "link_1001301_1_010"
        },
        {
            menu = {
                {
                    text = "link_1001301_1_011_A",
                    jump = "link_011_A"
                },
                {
                    text = "link_1001301_1_011_B",
                    jump = "link_011_B"
                }
            }
        }
    },
    ["link_011_A"] = {
        {
            accountID = 0,
            say = "link_1001301_1_011_A",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
    ["link_011_B"] = {
        {
            accountID = 0,
            say = "link_1001301_1_011_B",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
