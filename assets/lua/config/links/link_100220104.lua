return {
    ["Start"] = {
        {
            accountID = 1002201,
            img = "starlink_img_1002201_1",
            language = false
        },
        {
            accountID = 1002201,
            say = "link_1002201_4_002"
        },
        {
            accountID = 1002201,
            say = "link_1002201_4_003"
        },
        {
            menu = {
                {
                    text = "link_1002201_4_004",
                    jump = "link_004"
                }
            }
        }
    },
    ["link_004"] = {
        {
            accountID = 0,
            say = "link_1002201_4_004"
        },
        {
            jump = "link_005"
        },
    },
    ["link_005"] = {
        {
            accountID = 1002201,
            say = "link_1002201_4_005"
        },
        {
            accountID = 1002201,
            say = "link_1002201_4_006"
        },
        {
            accountID = 1002201,
            say = "link_1002201_4_007"
        },
        {
            accountID = 1002201,
            say = "link_1002201_4_008"
        },
        {
            menu = {
                {
                    text = "link_1002201_4_009",
                    jump = "link_009"
                }
            }
        }
    },
    ["link_009"] = {
        {
            accountID = 0,
            say = "link_1002201_4_009"
        },
        {
            jump = "link_010"
        },
    },
    ["link_010"] = {
        {
            accountID = 1002201,
            say = "link_1002201_4_010"
        },
        {
            menu = {
                {
                    text = "link_1002201_4_011_A",
                    jump = "link_011_A"
                },
                {
                    text = "link_1002201_4_011_B",
                    jump = "link_011_B"
                }
            }
        }
    },
    ["link_011_A"] = {
        {
            accountID = 0,
            say = "link_1002201_4_011_A"
        },
        {
            jump = "link_012"
        }
    },
    ["link_011_B"] = {
        {
            accountID = 0,
            say = "link_1002201_4_011_B"
        },
        {
            jump = "link_012"
        }
    },
    ["link_012"] = {
        -- 触发剧情
        {
            accountID = 1002201,
            story = "story_102201",
        },
        {
            tips = "starLink_info_end",
            over = true
        }
    }
}
