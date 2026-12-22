return {
    KeepBgm = true,
    StoryStart = {
        {
            role = 20006,
            say = "dr_debate_ch1_tips_1",
            state = "normal",
            commends = {
                {
                    setSayDialog = "DRSayDialog"
                },
                {
                    scene = "dr_prologue_bg05",
                    resPath = "../StoryImg"
                },
                {
                    uiDisplay = false
                },
                {
                    move = "center",
                    role = 20006,
                    time = 0
                }
            }
        },
        {
            role = 20006,
            say = "dr_debate_ch1_tips_2",
            state = "shy",
        },
        {
            role = 20006,
            say = "dr_debate_ch1_tips_3",
            state = "however",
        },   
    }
}