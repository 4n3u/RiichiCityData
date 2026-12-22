return {
    ["Start"] = {
        {
            accountID = 1002201,
            say = "link_1002201_3_001"
        },
        {
            accountID = 1002201,
            say = "link_1002201_3_002"
        },
        {
            menu = {
                {
                    text = "link_1002201_3_003_A",
                    jump = "link_003_A"
                },
                {
                    text = "link_1002201_3_003_B",
                    jump = "link_003_B"
                }
            }
        }
    },
    ["link_003_A"] = {
        {
            accountID = 0,
            say = "link_1002201_3_003_A"
        },
        {
            jump = "link_004"
        }
    },
    ["link_003_B"] = {
        {
            accountID = 0,
            say = "link_1002201_3_003_B"
        },
        {
            jump = "link_004"
        }
    },
    ["link_004"] = {
        {
            accountID = 1002201,
            say = "link_1002201_3_004"
        },
        {
            accountID = 1002201,
            say = "link_1002201_3_005"
        },
        {
            menu = {
                {
                    text = "link_1002201_3_006_A",
                    jump = "link_006_A"
                },
                {
                    text = "link_1002201_3_006_B",
                    jump = "link_006_B"
                }
            }
        }
    },
    ["link_006_A"] = {
        {
            accountID = 0,
            say = "link_1002201_3_006_A"
        },
        {
            jump = "link_007"
        }
    },
    ["link_006_B"] = {
        {
            accountID = 0,
            say = "link_1002201_3_006_B"
        },
        {
            jump = "link_007"
        }
    },
    ["link_007"] = {
        {
            accountID = 1002201,
            say = "link_1002201_3_007"
        },
        {
            accountID = 1002201,
            say = "link_1002201_3_008"
        },
        {
            accountID = 1002201,
            say = "link_1002201_3_009",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
}
