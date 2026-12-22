return {
    title = "role_story_title_3",
    desc = "story_100403_desc",
    chapter_id = "100403",
    lock = "starlink_story_unlock_3",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- '九鬼莲心'
        [10004] = {
            role_id = 10004,
            name = "role_name_10004",
            sex = 1,
            scale = { x = 1, y = 1 },
            offset = { x = -20, y = -350 },
            custom = "role_10004_skill"
        }
        -- '？？？'
    },
    StoryStart = {
        {
            commends = {
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    scene = "bg_institute",
                    transition = "blur",
                    time = 2,
                },
                {
                    bgm = "bgm_story_fog",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        -- 通过一道道门禁，来到位于医院地下的私人实验室。
        {
            role = 0,
            say = "story_100403_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true,
                },
            }
        },
        -- 身边到处是不认识的仪器，奇怪的符咒贴在角角落落，培养皿里还扩散着可疑的红色液体。
        {
            role = 0,
            say = "story_100403_002"
        },
        -- 医院下面还有这种地方？
        -- 有点诡异……
        {
            menu = {
                {
                    jump = "Story_004",
                    text = "story_100403_003_A"
                },
                {
                    jump = "Story_004",
                    text = "story_100403_003_B"
                },
            }
        },
    },
    Story_004 = {
        -- 队~~~长~~~~
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 10004,
                    fadePos = "center",
                    state = "dark"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10004,
            say = "story_100403_004",
            sayRoleName = "story_role_name_0"
        },
        -- 鬼啊！！！
        -- 莲心……别闹……
        {
            menu = {
                {
                    jump = "Story_006",
                    text = "story_100403_005_A"
                },
                {
                    jump = "Story_006",
                    text = "story_100403_005_B"
                },
            }
        },
    },
    Story_006 = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10004
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10004,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 队长，我干得不错吧？有被我吓到吧？有吧有吧？
        {
            role = 10004,
            say = "story_100403_006",
            state = "normal",
            sayRoleName = "role_name_10004"
        },
        -- 吓死了
        -- 怎么还有血
        {
            menu = {
                {
                    jump = "Story_008",
                    text = "story_100403_007_A"
                },
                {
                    jump = "Story_008",
                    text = "story_100403_007_B"
                },
            }
        },
    },
    Story_008 = {
        -- 姆？队长很在意这些血嘛！
        {
            role = 10004,
            say = "story_100403_008"
        },
        -- 嘻嘻，不是我的血！队长放心啦~
        {
            role = 10004,
            say = "story_100403_009"
        },
        -- 这么说就更担心了……
        {
            menu = {
                {
                    jump = "Story_011",
                    text = "story_100403_010_A"
                },
            }
        },
    },
    Story_011 = {
        -- 只是药剂制作过程中的小副产物罢了，队长不要在意~
        {
            role = 10004,
            say = "story_100403_011"
        },
        -- 比起那个……
        {
            role = 10004,
            say = "story_100403_012"
        },
        -- 嗯嗯，果然……
        {
            role = 10004,
            say = "story_100403_013"
        },
        -- 什么？
        {
            menu = {
                {
                    jump = "Story_015",
                    text = "story_100403_014_A"
                },
            }
        },
    },
    Story_015 = {
        -- 这就是最新的研究成果呀。
        {
            role = 10004,
            say = "story_100403_015"
        },
        -- 之前就发现了。
        {
            role = 10004,
            say = "story_100403_016"
        },
        -- 那次的药物只是起到了混乱头脑的作用，真正起效果的并不是它。
        {
            role = 10004,
            say = "story_100403_017"
        },
        -- 不论是捉兔子的时候还是致幻的时候，只要队长出现，大脑都会比平时更清醒……也更慢呢。
        {
            role = 10004,
            say = "story_100403_018"
        },
        -- 队长是比任何药物，任何研究，都要有效的良药呀。
        {
            role = 10004,
            say = "story_100403_019"
        },
        -- 啊……真让人难耐，队长到底是有什么魔力呢……
        {
            role = 10004,
            say = "story_100403_020"
        },
        -- 啊！对了对了，不如就把队长绑在身边吧？只看着我，一直看着我，这样我就能……
        {
            role = 10004,
            say = "story_100403_021"
        },
        -- 我现在也在看着莲心哦
        {
            menu = {
                {
                    jump = "Story_023",
                    text = "story_100403_022_A"
                },
            }
        },
    },
    Story_023 = {
        -- ……
        {
            role = 10004,
            say = "story_100403_023"
        },
        -- 哎呀，队长也太会了吧！
        {
            role = 10004,
            say = "story_100403_024",
            bubble = "shy",
            commends = {
                {
                    soundEffect = "se_bubble_shy"
                }
            }
        },
        -- 不过，嗯嗯，正因如此，这才是队长嘛！
        {
            role = 10004,
            say = "story_100403_025"
        },
        -- 虽然不能一直绑着队长很遗憾啦，但是继续研究的动力也拉满了呢！
        {
            role = 10004,
            say = "story_100403_026"
        },
        -- 呐队长，借我点你的体液吧？一点啦就一点！说不定能研究出什么……
        {
            role = 10004,
            say = "story_100403_027"
        },
        -- 队长？队长？不要装听不到啦队——长——
        {
            role = 10004,
            say = "story_100403_028"
        },
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 1
                },
                {
                    delay = 1.5
                },
            }
        },
    },
}
