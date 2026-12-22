return {
    title = "SHINING_LADDER_fan_level",
    desc = "story_800201_desc",
    chapter_id = "800201",    
    --演員列表(有需要設置才設置，装扮等各种信息)
    Actors= {
        -- [10001] = {
        --     role_id = 10001,
        --     skin_id = 1000102,
        --     model = 0,
        --     name = "AbC",
        --     sex = 1,
        -- },
    },
    --全局資源路徑配置(需要才配置)
    GlobalPath = { 
        AudioPath = "", --bgm资源路径
        ImgPath = "",   --图片资源路径
        EffectPath = "",--音效资源路径
    },

    --设置相关
    --设置对话框 setSayDialog (string)[DefaultSayDialog,NarrationSayDialog]
    --设置选项弹窗 setOptionsDialog (string)
    --设置位置信息弹框 setLocationDialog (string)
    --设置章节弹框 setChapterDialog (string)
    --设置舞台 setStage (string)

    --指令集合（s）
    --标题展示 titleDisplay (bool)
    --UI展示 uidisplay (bool)
    --对话框展示 saydisplay (bool)
    --对话框展示 saydisplay (bool)

    --地点信息 locationDisplay (bool)
    --text --地点文本

    --场景切换 scene (string)
    -- resPath 资源路径 （可选）
    -- transition 过渡方式 (可选) [normal,black,white,blur] 默认：normal
    -- time 过渡时间 （可选） 默认：2s
    -- roleOut 所有角色退场 （可选） 默认：true

    --运镜shot(obj)
    -- path 或 focal 至少存在一个
    -- exp:{
    --     path = {85,50},  --点(终点)到点(起点)
    --     type = "curve",  --曲线
    --     time = 3,        --时间
    --     focal = 2        --焦距                   
    -- },
    -- {
    --     path = {50,102,0},
    --     time = 1,
    --     type = "line",
    --     focal = 1                          
    -- },

    --切换BGM bgm(string)
    -- gradually 淡入淡出效果（可选） 默认：true
    -- time 淡入淡出时长 （可选）默认：1.5
    -- resPath 资源路径 （可选） 
    -- autoPlay 自动播放 （可选）默认：true

    --暂停BGM pauseBgm (bool)
    -- gradually 淡入淡出效果（可选） 默认：true
    -- time 淡入淡出时长 （可选）默认：1.5

    --播放BGM resumeBgm (bool)
    -- gradually 淡入淡出效果（可选） 默认：true
    -- time 淡入淡出时长 （可选）默认：1.5

    --播放音效 soundEffect (string)
    --resPath 资源路径 （可选）

    --播放语音 roleVoice (string)
    -- role 角色

    --角色淡入  fadeIn (float)
    -- fadePos 位置
    -- role 角色

    --角色淡出  fadeOut (float)
    -- role 角色

    --角色移动 move (string) [right_4..right_1,center,left_1..left_4]
    --role 角色
    --effect 移动效果（可选） [jump,rush,run,normal] 默认：normal
    --time 移动时间 （可选）默认：0.5

    --角色表情切换 state (string)[normal,smile,happy,however,angry,shy]
    --role 角色 

    --角色动作 action （string)[shake,jump,squat]
    --role 角色
    --time 时间（可选）默认:shake 0.8 jump&squat 0.3
    --count 次数 （可选）默认：1

    --角色播放情绪 bubble (string)[say,amazed,shock,sweat,angry,doubt,however,shy,kirakira,trouble,happy,hubbub]
    -- role 角色

    --计时器（延迟）delay (float)

    --相机抖动 cameraShake 
    --time 时间（可选） 默认：1
    --count 次数（可选） 默认：10

    --对话 say (string)
    --sayRoleName:设置名字 （可选）
    --fontSize 字体大小（可选）默认：36  [36 - 56 - 76]
    --print 打字机效果（可选）默认：normal [all,none,normal]
    --gray 置灰效果 （可选） 默认：normal [all,none,normal] 
    --nameInject 昵称注入 （可选）
    
    StoryStart = {
        {
            commends = {
                {
                    setSayDialog = "NarrationSayDialog"
                }
            },
            role = 0,
            say = "ACT_CL_STORY_1_2"
        },
        {

            commends = {
                {
                    sayDisplay = false
                },
                {
                    titleDisplay = true
                }
            }
        },
        {

            commends = {
                {
                    titleDisplay = false
                }
            }
        },
        {

            commends = {
                {
                    locationDisplay = true,
                    text = "back_card_btn_home"
                }
            }
        },
        {
            commends = {
                {
                    locationDisplay = false,
                },
                {
                    role = 10001,
                    move = "center",
                }
            }
        },
        {
            role = 10001,
            say = "ACT_CL_STORY_1_3",
            state = "happy",
            bubble = "kirakira",
            commends = {
                {
                    setSayDialog = "DefaultSayDialog"
                },
                {
                    sayDisplay = true,
                }
            }
        },
        {
            role = 10001,
            say = "ACT_CL_STORY_1_6",
            state = "shy",
        },
        {
            role = 20003,
            say = "ACT_CL_STORY_1_8",
            commends = {
                {
                    role = 10001,
                    move = "left_2",
                    time = 0.5,
                },
                {
                    role = 20003,
                    move = "right_2",
                    time = 0.5,
                },
            }
        },
        {
            role = 10001,
            say = "ACT_CL_STORY_2_1",
            state = "however"
        },
        {
            role = 20003,
            say = "ACT_CL_STORY_2_4",
            bubble = "surprise"
        },
        {
            commends = {
               {
                  scene = "shining_ladder_background",
                  transition = "blur"
               },
               {
                 sayDisplay = false
               }
            }
        },
        {
            commends = {
                {
                    role = 10001,
                    fadeIn = 0.2
                },
                {
                    role = 20003,
                    fadeIn = 0.2
                },
            }
        },
        {
            role = 20003,
            say = "ACT_CL_STORY_3_7",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 20003,
            say = "ACT_CL_STORY_2_2",
        },
        {
            role = 10001,
            say = "ACT_CL_STORY_2_6",
            action = "shake"
        },
        {

            commends = {
                {
                    uiDisplay = false
                },
                {
                  shot = {
                    {
                        path = {85,50},  --点到点
                        type = "curve",  --曲线
                        time = 3,        --时间
                        focal = 2        --焦距                   
                    },
                    {
                        path = {50,102,0},
                        time = 1,
                        type = "line",
                        focal = 1                          
                    },
                    {
                        delay = 4,
                    }
                  }
                }
            }
        },
        {
            role = 20003,
            say = "ACT_CL_STORY_4_15",
        },
        {
            commends = {
                {
                    soundEffect = "kaishi"
                },
                {
                    cameraShake = true,
                    time = 0.8
                }
            }
        },
        {
            role = 10001,
            say = "ACT_CL_STORY_4_15",
            bubble = "happy"
        },
        {
            role = 20003,
            say = "ACT_CL_STORY_3_7",
            commends = {
                {
                    role = 20003,
                    roleVoice = "1019"
                },
                {
                    uiDisplay = true
                },
            }
        },
        {
            commends = {
                {
                    bgm = "summer_bgm",
                }
            }
        },
        {
            role = 10001,
            say = "ACT_CL_STORY_5_3",
        },
        {
            role = 20003,
            say = "ACT_CL_STORY_6_10",
            commends = {
                {
                    action = "shake"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_900001_023_A",
                    -- 让你们久等了
                    jump = "Story_Ep5"
                },
                {
                    text = "story_900001_023_B",
                    -- 我回来了
                    jump = "Story_Ep6"
                },
            }
        }
    },

    Story_Ep5 = {
        {
            role = 10001,
            say = "ACT_CL_STORY_6_1",
        },
        {
            role = 20003,
            say = "ACT_CL_STORY_6_7",
            commends = {
                {
                    action = "shake"
                }
            }
        },
    },
    Story_Ep6 = {
        {
            role = 10001,
            say = "ACT_CL_STORY_7_9",
        },
        {
            role = 20003,
            say = "ACT_CL_STORY_7_10",
            commends = {
                {
                    action = "shake"
                }
            }
        },
    }
}