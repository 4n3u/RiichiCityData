return {
    title = "story_801441_title",
    desc = "story_801441_desc",
    chapter_id = "801441",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
        -- 10023
        -- 旁白
        [0] = {
            role_id = 0,
            sex = 2
        },
        [1] = {
            role_id = 0,
            sex = 2,
            name = "player_name",
        },
        [10023] = {
            role_id = 10023,
            name = "role_name_10023",
            sex = 1,
            scale = {x = 0.88,y = 0.88},
            offset = {x = -80, y = 10}
        },
    },
    StoryStart = {
        {
            commends = {
                {
                    viewColor = { 0, 0, 0, 0.0 }
                },
                {
                    sceneColor = { 0, 0, 0, 0.75 }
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
                    role = 10023,
                    fadeIn = 0.5,
                    fadePos = "center"

                },
                {
                    role = 10023,
                    state = "smile"
                },
                {
                    delay = 1.0
                },
            }
        },
        -- 说起来，真是难得看见前辈穿职业服装的特殊造型呢。
        {
            role = 10023,
            say = "story_801441_001"
        },
        -- 上一次是什么时候来着？我想想……啊，想起来了，是那个时候吧。
        {
            role = 10023,
            say = "story_801441_002"
        },
        -- 那一次校园祭，麻雀社选择举办的活动，原本想做女仆咖啡厅，不过有人觉得和麻雀毫无关联……
        {
            role = 10023,
            say = "story_801441_003"
        },
        -- 后来不是改成了女仆雀庄来着~所有雀士都要穿着女仆装入场，我还记得那时的前辈——
        {
            role = 10023,
            say = "story_801441_004",
            state = "happy"
        },
        -- 哎呀，不想我继续说下去？真是的，明明那次前辈的校园人气再创新高了呢。
        {
            role = 10023,
            say = "story_801441_005",
            state = "smile"
        },
        -- 好啦，我会为前辈保密的，不过作为交换，为我调一杯酒吧。
        {
            role = 10023,
            say = "story_801441_006"
        },
        -- “温馨岁月”……嗯，看到这个名字，就不由自主地想起那段胡闹又快乐的时光呢。
        {
            role = 10023,
            say = "story_801441_007",
            state = "happy"
        },
    },
}
