return {
    ["Start"] = {
        {
            accountID = 1000101,
            say = "link_1000101_7_001"
        },
        {
            accountID = 1000101,
            say = "link_1000101_7_002"
        },
        {
            accountID = 1000101,
            say = "link_1000101_7_003"
        },
        {
            menu = {
                {
                    text = "link_1000101_7_004_A",
                    jump = "link_004_A"
                },
                {
                    text = "link_1000101_7_004_B",
                    jump = "link_004_B"
                }
            }
        }
    },
    ["link_004_A"] = {
        {
            accountID = 0,
            say = "link_1000101_7_004_A"
        },
        {
            jump = "link_005"
        }
    },
    ["link_004_B"] = {
        {
            accountID = 0,
            say = "link_1000101_7_004_B"
        },
        {
            jump = "link_005"
        }
    },
    ["link_005"] = {
        {
            accountID = 1000101,
            say = "link_1000101_7_005"
        },
        {
            accountID = 1000101,
            say = "link_1000101_7_006"
        },
        {
            menu = {
                {
                    text = "link_1000101_7_007",
                    jump = "link_007"
                }
            }
        }
    },
    ["link_007"] = {
        {
            accountID = 0,
            say = "link_1000101_7_007",
        },
        {
            accountID = 1000101,
            gift = {
                {
                    itemID = 11008,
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
}
