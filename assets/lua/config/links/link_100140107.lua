return {
    ["Start"] = {
        {
            accountID = 1001401,
            say = "link_1001401_7_001"
        },
        {
            accountID = 1001401,
            say = "link_1001401_7_002"
        },
        {
            accountID = 1001401,
            say = "link_1001401_7_003"
        },
        {
            menu = {
                {
                    text=  "link_1001401_7_004",
                    jump = "link_004"
                }
            }
        }
    },
    ["link_004"] = {
        {
            accountID = 0,
            say = "link_1001401_7_004"
        },
        {
            accountID = 1001401,
            say = "link_1001401_7_005"
        },
        {
            accountID = 1001401,
            say = "link_1001401_7_006"
        },
        {
            accountID = 1001401,
            say = "link_1001401_7_007"
        },
        {
            menu = {
                {
                    text = "link_1001401_7_008_A",
                    jump = "link_008_A"
                },
                {
                    text = "link_1001401_7_008_B",
                    jump = "link_008_B"
                }
            }
        }
    },
    ["link_008_A"] = {
        {
            accountID = 0,
            say = "link_1001401_7_008_A",
        },
        {
            accountID = 1001401,
            gift = {
                {
                    itemID = 11014,
                    count = 1,
                    category = 0
                }
            },
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    },
    ["link_008_B"] = {
        {
            accountID = 0,
            say = "link_1001401_7_008_B",
        },
        {
            accountID = 1001401,
            gift = {
                {
                    itemID = 11014,
                    count = 1,
                    category = 0
                }
            },
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    }

}
