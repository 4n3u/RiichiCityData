return {
    ["Start"] = {
        -- 我达到初段了！
        {
            accountID = 1000101,
            say = "link_4000701_4_001"
        },
        -- 咦？清美酱不是前几天就升到了吗？
        {
            accountID = 1000201,
            say = "link_4000701_4_002"
        },
        -- 这次是一番个人联赛！
        {
            accountID = 1000101,
            say = "link_4000701_4_003"
        },
        -- 喔恭喜恭喜！
        {
            accountID = 1000201,
            say = "link_4000701_4_004"
        },
        -- 评级达到初段，也就是说，清美酱从现在起，正式成为职业雀士了(。-ω-)
        {
            accountID = 1000201,
            say = "link_4000701_4_005"
        },
        -- [猫头鹰：小曲]
        {
            accountID = 1000101,
            emoji = "xiaoqu"
        },
        -- 多亏了队长的指导，那些平时学到的理论知识通通派上用场了！
        {
            accountID = 1000101,
            say = "link_4000701_4_007"
        },
        -- 恭喜
        -- 个人的努力和天分也很重要
        {
            menu = {
                {
                    text = "link_4000701_4_008_A",
                    jump = "link_008_A"
                },
                {
                    text = "link_4000701_4_008_B",
                    jump = "link_008_B"
                }
            }
        },
    },

    ["link_008_A"] = {
        -- 恭喜
        {
            accountID = 0,
            say = "link_4000701_4_008_A"
        },
        {
            jump = "link_009"
        },
    },

    ["link_008_B"] = {
        -- 个人的努力和天分也很重要
        {
            accountID = 0,
            say = "link_4000701_4_008_B"
        },
        {
            jump = "link_009"
        },
    },

    ["link_009"] = {
        -- 队长酱应该表现得更高兴一点喔！
        {
            accountID = 1000201,
            say = "link_4000701_4_009"
        },
        -- 嘿嘿
        {
            accountID = 1000101,
            say = "link_4000701_4_010"
        },
        -- 对了，奈酱打算什么时候去参加定级赛呢？
        {
            accountID = 1000101,
            say = "link_4000701_4_011"
        },
        -- 奈酱已经是三段了(。-ω-)
        {
            accountID = 1000201,
            say = "link_4000701_4_012"
        },
        -- ？！
        {
            accountID = 1000101,
            say = "link_4000701_4_013"
        },
        -- 什么时候？
        -- ？！
        {
            menu = {
                {
                    text = "link_4000701_4_014_A",
                    jump = "link_014_A"
                },
                {
                    text = "link_4000701_4_014_B",
                    jump = "link_014_B"
                }
            }
        },
    },

    ["link_014_A"] = {
        -- 什么时候？
        {
            accountID = 0,
            say = "link_4000701_4_014_A"
        },
        {
            jump = "link_015"
        },
    },

    ["link_014_B"] = {
        -- ？！
        {
            accountID = 0,
            say = "link_4000701_4_014_B"
        },
        {
            jump = "link_015"
        },
    },

    ["link_015"] = {
        -- [猫头鹰：扇子]
        {
            accountID = 1000201,
            emoji = "shanzi"
        },
        -- 真是惊人
        {
            accountID = 1000101,
            say = "link_4000701_4_016"
        },
        -- 原来是我一直在拖后腿吗……
        {
            accountID = 1000101,
            say = "link_4000701_4_017"
        },
        -- 不要气馁，奈酱毕竟从小就接触麻雀，清美酱作为一个新手，能这么快地成为职业雀士，已经很了不起啦~
        {
            accountID = 1000201,
            say = "link_4000701_4_018"
        },
        -- 从小……
        -- 就外表年龄来说还真是难以想象
        {
            menu = {
                {
                    text = "link_4000701_4_019_A",
                    jump = "link_019_A"
                },
                {
                    text = "link_4000701_4_019_B",
                    jump = "link_019_B"
                }
            }
        },
    },

    ["link_019_A"] = {
        -- 从小……
        {
            accountID = 0,
            say = "link_4000701_4_019_A"
        },
        {
            jump = "link_020"
        },
    },

    ["link_019_B"] = {
        -- 就外表年龄来说还真是难以想象
        {
            accountID = 0,
            say = "link_4000701_4_019_B"
        },
        {
            jump = "link_020"
        },
    },

    ["link_020"] = {
        -- 既然我们都成为职业雀士了，接下来就该参与团体赛了吧？
        {
            accountID = 1000201,
            say = "link_4000701_4_020"
        },
        -- 要想进入顶级俱乐部云集的天下一番赏，还需要先在大会战里进入十六强，拿到资格
        {
            accountID = 1000101,
            say = "link_4000701_4_021"
        },
        -- 可是现在我们只有两个人，团体赛最少需要四个人才行
        {
            accountID = 1000101,
            say = "link_4000701_4_022"
        },
        -- 那么——现在就开始招募新的队员吧！
        {
            accountID = 1000201,
            say = "link_4000701_4_023"
        },
        -- 奈酱已经制定好招新策略了！
        {
            accountID = 1000201,
            say = "link_4000701_4_024"
        },
        -- 你又有点子了？
        -- 有种不祥的预感……
        {
            menu = {
                {
                    text = "link_4000701_4_025_A",
                    jump = "link_025_A"
                },
                {
                    text = "link_4000701_4_025_B",
                    jump = "link_025_B"
                }
            }
        },
    },

    ["link_025_A"] = {
        -- 你又有点子了？
        {
            accountID = 0,
            say = "link_4000701_4_025_A"
        },
        {
            accountID = 1000201,
            story = "story_400701"
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    },

    ["link_025_B"] = {
        -- 有种不祥的预感……
        {
            accountID = 0,
            say = "link_4000701_4_025_B"
        },
        {
            accountID = 1000201,
            story = "story_400701"
        },
        -- END
        {
            tips = "starLink_info_end",
            over = true
        },
    }

}