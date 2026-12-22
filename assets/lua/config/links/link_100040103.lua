return {
    ["Start"] = {
        -- 今天做了件事
        {
            accountID = 1000401,
            say = "link_1000401_3_001"
        },
        -- 把头埋在放满冷水的浴缸里三十分钟
        {
            accountID = 1000401,
            say = "link_1000401_3_002"
        },
        -- ……？
        -- 没憋出事吧？？
        {
            menu = {
                {
                    text = "link_1000401_3_003_A",
                    jump = "link_003_A"
                },
                {
                    text = "link_1000401_3_003_B",
                    jump = "link_003_B"
                }
            }
        },
    },

    ["link_003_A"] = {
        -- ……？
        {
            accountID = 0,
            say = "link_1000401_3_003_A"
        },
        {
            jump = "link_004"
        },
    },

    ["link_003_B"] = {
        -- 没憋出事吧？？
        {
            accountID = 0,
            say = "link_1000401_3_003_B"
        },
        {
            jump = "link_004"
        },
    },

    ["link_004"] = {
        -- 是为了让发热的大脑更冷静一点所做的措施
        {
            accountID = 1000401,
            say = "link_1000401_3_004"
        },
        -- 已经尝试了很多方法
        {
            accountID = 1000401,
            say = "link_1000401_3_005"
        },
        -- 这是今天份的尝试
        {
            accountID = 1000401,
            say = "link_1000401_3_006"
        },
        -- 感觉打字的语气都变了
        -- 所以成功了吗？
        {
            menu = {
                {
                    text = "link_1000401_3_007_A",
                    jump = "link_007_A"
                },
                {
                    text = "link_1000401_3_007_B",
                    jump = "link_007_B"
                }
            }
        },
    },

    ["link_007_A"] = {
        -- 感觉打字的语气都变了
        {
            accountID = 0,
            say = "link_1000401_3_007_A"
        },
        {
            jump = "link_008"
        },
    },

    ["link_007_B"] = {
        -- 所以成功了吗？
        {
            accountID = 0,
            say = "link_1000401_3_007_B"
        },
        {
            jump = "link_008"
        },
    },

    ["link_008"] = {
        -- 但是完全没成功呢！
        {
            accountID = 1000401,
            say = "link_1000401_3_008"
        },
        -- 算是物极必反吗？感觉脑子反而更加沸腾了！
        {
            accountID = 1000401,
            say = "link_1000401_3_009"
        },
        -- 这就去打上800cc的镇静剂！！！
        {
            accountID = 1000401,
            say = "link_1000401_3_010"
        },
        -- 总感觉情况反而更严重了……
        {
            menu = {
                {
                    text = "link_1000401_3_011_A",
                    jump = "link_011_A"
                }
            }
        },
    },

    ["link_011_A"] = {
        -- 总感觉情况反而更严重了……
        {
            accountID = 0,
            say = "link_1000401_3_011_A"
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    }

}