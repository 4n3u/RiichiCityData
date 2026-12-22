
local M          = class()
local TimerTable = require "Common/TimerTable"

local SelectType = {
    Single = 1,
    Mult = 2,
    Match = 3,
    Check = 4,
}

local StuGameState = {
    None = 1,
    Feng = 2,
    All  = 3,
}

local OptionsType = {
    CardGo = 1,
    CardTxt = 2,
    CheckTxt = 3,
    FanTxt = 4,
    FanNumTxt = 5,
    FuTxt = 6,
    PointTxt = 7,
    CardGoAuto = 8, ---（1-9自己给）
    HandCard = 9,--手牌就是选项
}

local StuMatchType = {
    None = 0,
    CardGo = 1,
    FanTxt = 2,
    FuTxt = 3,
}

local OptionsState = {

    None   = 0,
    Normal  = 1,
    Success = 2,
    Error   = 3,
    Disable = 4
}

local FormatType = {
    None = 0,
    CardFlag = 1,
    CardType = 2,
    GroupType = 3,
    FanType = 4,
    FanNum  = 5,
}

local PKAnswerStatus = {
    Unknow    = 0, -- 未知
    WaitNext  = 1, -- 等待下一题
    EnterNext = 2, -- 进入下一题
    WaitEnd   = 3, --等待结束
    EnterEnd  = 4  --结算
}


local GroudType2Name = {
    [1] = "ai_study_mahjong_learning_mahjong_pair",
    [2] = "ai_study_mahjong_learning_mahjong_triplet",
    [3] = "ai_study_mahjong_learning_mahjong_sequence"
}


local CardGoType = {

    Back = 1,
    Normal = 2,
    Line = 3,
}


--题型对应模板
local Type2Template = {
    [1] = {
        remark = "根据指示词选麻将子（单选）",
        name = "ai_study_mahjong_learning_question_1",
        formatType = FormatType.CardFlag,
        select_type = SelectType.Single,
        template = 1,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = false,
            optionsType = OptionsType.CardGo,
        },
        analyze = 1,
    },
    [2] = {
        remark= "根据指示词选麻将子（不定项选择）",
        name = "ai_study_mahjong_learning_question_2",
        formatType = FormatType.CardType,
        select_type = SelectType.Mult,
        append_none  = true,
        template = 1,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = false,
            optionsType = OptionsType.CardGo,
        },
        analyze = 1,
    },
    [3] = {

        remark = "根据麻将子选名称（单选）",
        name = "ai_study_mahjong_learning_question_3",
        formatType = FormatType.None,
        select_type = SelectType.Single,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardTxt,
        },
        analyze = 1,
    },
    [4] = {
        remark = "配对麻将子以及名称",
        name = "ai_study_mahjong_learning_question_4",
        formatType = FormatType.None,
        select_type = SelectType.Match,
        template = 4,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = false,
            matchType = StuMatchType.CardGo,
            optionsType = OptionsType.CardTxt,
        },
        analyze = 1,
    },
    [5] = {
        remark = "根据指示词以及麻将子选麻将子（单选）",
        name = "ai_study_mahjong_learning_question_5",
        formatType = FormatType.GroupType,
        select_type = SelectType.Single,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardGo,
        },
        analyze = 2,
    },
    [6] = {
        remark = "麻将子配对",
        name = "ai_study_mahjong_learning_question_6",
        formatType = FormatType.None,
        select_type = SelectType.Match,
        template = 4,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = false,
            matchType = StuMatchType.CardGo,
            optionsType = OptionsType.CardGo,
        },
        analyze = 2,
    },
    [7] = {
        remark = "非清一色独听和牌训练（单选）",
        name = "ai_study_mahjong_learning_question_7",
        formatType = FormatType.None,
        select_type = SelectType.Single,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardGo,
        },
        analyze = 3,
    },
    [8] = {
        remark = "非清一色两面听和牌训练（单选）",
        name = "ai_study_mahjong_learning_question_7",
        formatType = FormatType.None,
        select_type = SelectType.Single,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardGo,
        },
        analyze = 3,
    },
    [9] = {
        remark = "非清一色三面听和牌训练（单选）",
        name = "ai_study_mahjong_learning_question_7",
        formatType = FormatType.None,
        select_type = SelectType.Single,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardGo,
        },
        analyze = 3,
    },
    [10] = {
        remark = "清一色和牌训练（不定项选择）",
        name = "ai_study_mahjong_learning_question_7_1",
        formatType = FormatType.None,
        select_type = SelectType.Mult,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardGoAuto,
        },
        analyze = 3,
    },
    [11] = {
        remark = "判断手牌是否有役",
        name = "ai_study_mahjong_learning_question_8",
        formatType = FormatType.None,
        select_type = SelectType.Check,
        template = 3,
        setting = {
            title = true,
            huType = true,
            gameState = StuGameState.Feng,
            handCard = true,
            optionsType = OptionsType.CheckTxt,
        },
        analyze = 4,
        dynamicAnalyze = true,
    },
    [12] = {
        remark = "役种判断",
        name = "ai_study_mahjong_learning_question_9",
        formatType = FormatType.FanType,
        select_type = SelectType.Check,
        template = 3,
        setting = {
            title = true,
            gameState = StuGameState.Feng,
            handCard = true,
            optionsType = OptionsType.CheckTxt,
        },
        analyze = 5,
        fangAnalyze = true,
    },
    [13] = {
        remark = "根据手牌选役种",
        name = "ai_study_mahjong_learning_question_10",
        formatType = FormatType.None,
        select_type = SelectType.Check,
        template = 3,
        setting = {
            title = true,
            gameState = StuGameState.Feng,
            huType = true,
            handCard = true,
            optionsType = OptionsType.FanTxt,
        },
        analyze = 5,
    },
    [14] = {
        remark = "根据役种选手牌",
        name = "ai_study_mahjong_learning_question_11",
        formatType = FormatType.FanType,
        select_type = SelectType.Check,
        template = 3,
        setting = {
            title = true,
            gameState = StuGameState.Feng,
            handCard = true,
            optionsType = OptionsType.CardGo,
        },
        analyze = 5,
    },
    [15] = {

        remark = "根据番数选役种",
        name = "ai_study_mahjong_learning_question_12",
        formatType = FormatType.FanNum,
        select_type = SelectType.Mult,
        append_none  = true,
        template = 1,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = false,
            optionsType = OptionsType.FanTxt,
            considerMenQing = true,
        },
        analyze = 4,
    },
    [16] = {
        remark = "根据手牌选番数",
        name = "ai_study_mahjong_learning_question_13",
        formatType = FormatType.None,
        select_type = SelectType.Single,
        template = 3,
        setting = {
            title = true,
            gameState = StuGameState.All,
            handCard = true,
            optionsType = OptionsType.FanNumTxt,
            appendFulu = true,
        },
        analyze = 6,
    },
    [17] = {
        remark = "符数配对",
        name = "ai_study_mahjong_learning_question_14",
        formatType = FormatType.None,
        select_type = SelectType.Match,
        template = 4,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = false,
            matchType = StuMatchType.FuTxt,
            optionsType = OptionsType.FuTxt,
        },
        analyze = 7,
    },
    [18] = {
        remark = "根据面子选符数（单选）",
        name = "ai_study_mahjong_learning_question_15",
        formatType = FormatType.None,
        select_type = SelectType.Single,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            fuCardLayout = true,
            optionsType = OptionsType.FuTxt,
        },
        analyze = 7,
    },
    [19] = {
        remark = "根据手牌选符数（单选）",
        name = "ai_study_mahjong_learning_question_16",
        formatType = FormatType.None,
        select_type = SelectType.Single,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.All,
            handCard = true,
            optionsType = OptionsType.FuTxt,
            appendFulu = true,
        },
        analyze = 8,
    },
    [20] = {
        remark = "根据4番以上手牌选点数",
        name = "ai_study_mahjong_learning_question_17",
        formatType = FormatType.None,
        select_type = SelectType.Single,
        template = 3,
        setting = {
            title = true,
            gameState = StuGameState.All,
            handCard = true,
            optionsType = OptionsType.PointTxt,
            appendFulu = true,
        },
        analyze = 9,
    },
    [21] = {
        remark = "根据1~4番手牌选点数",
        name = "ai_study_mahjong_learning_question_17",
        formatType = FormatType.None,
        select_type = SelectType.Single,
        template = 3,
        setting = {
            title = true,
            gameState = StuGameState.All,
            handCard = true,
            optionsType = OptionsType.PointTxt,
            appendFulu = true,
        },
        analyze = 10,
    },
    [22] = {
        remark = "清一色和牌训练（不定项选择）",
        name = "ai_study_mahjong_learning_question_7_1",
        formatType = FormatType.None,
        select_type = SelectType.Mult,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardGoAuto,
        },
        analyze = 3,
    },

    [23] = {
        remark = "非清一色独听和牌训练（单选）New",
        name = "ai_study_mahjong_learning_question_7",
        formatType = FormatType.None,
        select_type = SelectType.Single,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardGo,
        },
        analyze = 3,
    },
    [24] = {
        remark = "非清一色两面听和牌训练（单选）New",
        name = "ai_study_mahjong_learning_question_7",
        formatType = FormatType.None,
        select_type = SelectType.Single,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardGo,
        },
        analyze = 3,
    },
    [25] = {
        remark = "非清一色三面听和牌训练（单选）New",
        name = "ai_study_mahjong_learning_question_7",
        formatType = FormatType.None,
        select_type = SelectType.Single,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardGo,
        },
        analyze = 3,
    },
    [26] = {
        remark = "非清一色两面听和牌训练（多选）New",
        name = "ai_study_mahjong_learning_question_7_1",
        formatType = FormatType.None,
        select_type = SelectType.Mult,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardGo,
        },
        analyze = 3,
    },

    [27] = {
        remark = "非清一色三面听和牌训练（多选）New",
        name = "ai_study_mahjong_learning_question_7_1",
        formatType = FormatType.None,
        select_type = SelectType.Mult,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardGo,
        },
        analyze = 3,
    },
    [28] = {
        remark = "简单清一色和牌训练（不定项选择）New",
        name = "ai_study_mahjong_learning_question_7_1",
        formatType = FormatType.None,
        select_type = SelectType.Mult,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardGoAuto,
        },
        analyze = 3,
    },
    [29] = {
        remark = "困难清一色和牌训练（不定项选择）New",
        name = "ai_study_mahjong_learning_question_7_1",
        formatType = FormatType.None,
        select_type = SelectType.Mult,
        template = 2,
        setting = {
            title = true,
            gameState = StuGameState.None,
            handCard = true,
            optionsType = OptionsType.CardGoAuto,
        },
        analyze = 3,
    },

    [30] = {
        remark = "打哪张牌可以使以下手牌听牌牌效率最高",
        name = "ai_study_efficiency_practice_title",
        formatType = FormatType.None,
        select_type = SelectType.Single,
        template = 2,
        setting = {
            title = true,
            subTitle = "ai_study_efficiency_practice_text",
            gameState = StuGameState.None,
            handCard = false,
            optionsType = OptionsType.HandCard,
            xiangTingTag = true,
        },
        analyze = 11,
    },
    
}

local  CalculateFuType = {
        DiFu 				= 1,	--// 底符
        ZiMo 				= 2,	--// 自摸
        MenQingZong 		= 3,	--// 门清荣和
        ShunZi 				= 4,	--// 顺子
        YaoJiuMingKe 		= 5,	--// 幺九明刻
        YaoJiuAnKe 			= 6,	--// 幺九暗刻
        YaoJiuMingGang 		= 7,	--// 幺九明杠
        YaoJiuAnGang 		= 8,	--// 幺九暗杠
        ZhongZhangMingKe 	= 9,	--// 中张明刻
        ZhongZhangAnKe 		= 10,	--// 中张暗刻
        ZhongZhangMingGang 	= 11,	--// 中张明杠
        ZhongZhangAnGang 	= 12,	--// 中张暗杠
        ChangFengQueTou 	= 13,	--// 场风雀头
        ZiFengQueTou 		= 14,	--// 自风雀头
        LianFengQueTou 		= 15,	--// 连风雀头
        SanYuanPaiQueTou 	= 16,	--// 三元牌雀头
        Danqi 				= 17,	--// 单骑待牌
        kanZhang 			= 18,	--// 坎张待牌
        BianZhang 			= 19,	--// 边张待牌
        LiangMian 			= 20,	--// 两面待牌
        ShuangPeng 			= 21,	--// 双碰待牌
}

local BtnState = {

    Disable  = 0,
    Check  = 1,
    Next  = 2,
    Error = 3,
    Empty = 4,
}


local SHOW_TIME = 2

local correct_cfg_1 = {
    [1] = "ai_study_academy_exercise_half_roll_1",
    [2] = "ai_study_academy_exercise_half_roll_2",
    [3] = "ai_study_academy_exercise_half_roll_3"
}

local correct_cfg_2 = {
    [1] = "ai_study_academy_exercise_full_roll_1",
    [2] = "ai_study_academy_exercise_full_roll_2",
    [3] = "ai_study_academy_exercise_full_roll_3"
}


function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.data                 = nil
    self.data_idx             = 0
    self.questionID           = 0
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.handCardBinder       = nil
    self.gameBinder           = nil
    self.optionsBinder        = nil
    self.questionBinder       = nil
    self.freeNode             = nil
    self.cache_cards          = {}
    self.cache_lines          = {}
    self.cache_back           = {}
    self.cache_mini_space     = {}
    self.optionsEle           = {}
    self.matchsEle            = {}
    self.can_select           = true
    self.cur_qa_cfg           = nil
    self.selected             = {}
    self.matched              = {}
    self.disables_options     = {}
    self.disables_matchs      = {}
    self.truly_matched        = {}
    self.root_data            = nil
    self.has_match_error      = false
    self.anim_play_done       = false
    self.anim_play_timer      = nil
    self.refresh_ald          = false
    self.cache_options_cards  = {}
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:SetDataIdx(idx)
    self.data_idx = idx
end

function M:Init()
    local elemsBinder   = self.elemsBinder
    self.handCardBinder = CommonHelper.GetUIElemBinder(elemsBinder.handCardsNode)
    self.gameBinder     = CommonHelper.GetUIElemBinder(elemsBinder.gameStateNode)
    self.optionsBinder  = CommonHelper.GetUIElemBinder(elemsBinder.options)
    self.questionBinder = CommonHelper.GetUIElemBinder(elemsBinder.questionNode)
    self.correctBinder  = CommonHelper.GetUIElemBinder(elemsBinder.correctNode)
    self.mistakeBinder  = CommonHelper.GetUIElemBinder(elemsBinder.mistakeNode)
    self.freeNode       = self.handCardBinder.free
    self.timerTable     = TimerTable.new()
    self.timerTable2    = TimerTable.new()
    self.display_timer  = nil
    if self.parent.is_test then
        elemsBinder.errorTxt.text = i18NStr.ai_study_academy_test_wrong
    else
        elemsBinder.errorTxt.text = i18NStr.ai_study_mahjong_learning_feedback_wrong_1
    end
    
    --回顾，不需要，显示按钮
    if self.parent:IsPreview() then
        self:RefreshBtns(nil)
    else
        self:RefreshBtns(BtnState.Disable)
    end
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, elemsBinder.disableBtn, self.OnClickDisable)
    UITools.AddSelfClickHandle(self, elemsBinder.knownBtn, self.OnClickKnown)
    UITools.AddSelfClickHandle(self, elemsBinder.checkBtn, self.OnClickCheck)
    UITools.AddSelfClickHandle(self, elemsBinder.emptyBtn, self.OnClickCheck)
    UITools.AddSelfClickHandle(self, elemsBinder.nextBtn, self.OnClickNext)
    UITools.AddSelfClickHandle(self, self.mistakeBinder.keepGoingBtn, self.OnClickNext) 
end

function M:StopTimer()
    if self.display_timer then
        self.display_timer:Stop()
        self.display_timer = nil
    end
end

function M:StopPlayingTimer()
    if self.anim_play_timer then
        self.anim_play_timer:Stop()
        self.anim_play_timer = nil
    end
end

function M:OnClickHelp()
    self.parent.OnClickHelp()
end

function M:OnClickTip()
    self.parent:OnClickTip()
end

function M:OnClickDisable()

    if self.cur_qa_cfg == nil then
        return
    end
    local tip_str = ""
     --設置檢查文本
     if self.cur_qa_cfg.select_type == SelectType.Match then
        --匹配題
        tip_str = i18NStr.ai_study_mahjong_learning_feedback_empty_match
    elseif self.cur_qa_cfg.select_type == SelectType.Mult then
        --多選
        tip_str = i18NStr.ai_study_mahjong_learning_feedback_empty_multichoice
    else
        --單選
        tip_str = i18NStr.ai_study_mahjong_learning_feedback_empty
    end
    CommonHelper.ShowTips(tip_str)
end

function M:OnClickKnown()
    self.parent:OnClickKnown()
end

function M:OnClickCheck()
    self.parent:OnClickCheck()
end

function M:OnClickNext()
    self.parent:OnClickNext()
end

function M:SetShowed(flag)
    self.root_data.showed = true
end

function M:GetRefreshAld()
    return self.refresh_ald
end

function M:SetData(root_data)
    local elemsBinder = self.elemsBinder
    elemsBinder.effImg:SetActive(false)
    elemsBinder.correctTxt.gameObject:SetActive(false)
    elemsBinder.pkCorrectTxt.gameObject:SetActive(false)
    elemsBinder.pkErrorTxt.gameObject:SetActive(false)
    elemsBinder.pkWaitTxt.gameObject:SetActive(false)
    elemsBinder.pkTimeOutTxt.gameObject:SetActive(false)
    
    self.root_data = root_data
    local data = root_data.question
    self.data = data
   
    self:StopPlayingTimer()
    self:StopTimer()

    if root_data.error then
        if root_data.showed then
            elemsBinder.keep:SetActive(false)
            elemsBinder.error:SetActive(false)
            elemsBinder.error:SetActive(true)
            self.mistakeBinder.animator:Update(5)
        else
            elemsBinder.keep:SetActive(false)
            elemsBinder.error:SetActive(false)
            elemsBinder.error:SetActive(true)
            self.anim_play_done = false
            self.anim_play_timer = self.timerTable2:Append(function ()
                self.anim_play_done = true
                self.parent:OnClickNext()
            end,SHOW_TIME,1)
            SoundManager.PlayWithPath("mahjongstudy", "mis_keep", SoundType.UI)
        end
        return
    end

    if root_data.keep then
        if root_data.showed then
            elemsBinder.error:SetActive(false)
            elemsBinder.keep:SetActive(false)
            elemsBinder.keep:SetActive(true)
            self.correctBinder.animator:Update(5)
        else
            elemsBinder.error:SetActive(false)
            elemsBinder.keep:SetActive(false)
            elemsBinder.keep:SetActive(true)
            local correctBinder = self.correctBinder
            correctBinder.go:SetActive(true)
            local show_cfg = correct_cfg_1
            if root_data.full then
                show_cfg = correct_cfg_2
            end
            local rand_idx = math.random(1,#show_cfg)
            local msg = show_cfg[rand_idx]
            correctBinder.tipTxt.text = string.format(i18NStr[msg],root_data.keep_count)
            self.anim_play_done = false
            self.anim_play_timer = self.timerTable:Append(function ()
                self.anim_play_done = true
                self.parent:OnClickNext()
            end,SHOW_TIME,1) 
            SoundManager.PlayWithPath("mahjongstudy", "keep_ok", SoundType.UI)
        end
        return
    end

    if root_data.showed then
        self:RefreshBtns(nil)
    end


    elemsBinder.error:SetActive(false)
    elemsBinder.keep:SetActive(false)
    local questionType = data.questionType
    local cfg = Type2Template[questionType]
    if cfg == nil then
        return
    end
    self.anim_play_done = true
    self.has_match_error = false
    self.selected = {}
    self.optionsEle = {}
    self.matchsEle = {}
    self.cur_qa_cfg = cfg
    self.matched = {}
    self.disables_matchs = {}
    self.can_select = true
    self.disables_options = {}
    self.truly_matched = {}
    local setting = cfg.setting

    self:SetLastQABtnName(i18NStr.ai_study_mahjong_learning_answer_btn_4,i18NStr.ai_study_mahjong_learning_answer_btn_2)

    if cfg.name then
        local fm_temp = i18NStr[cfg.name] or cfg.name
        local fmtype = cfg.formatType

        if fmtype == FormatType.CardFlag then
            local flag = data.questionContent[1][1]
            local sm = GameHelper.GetCardFlagSimple(flag)
            local key = "ai_study_mahjong_learning_mahjong_"..sm
            local flag_name = i18NStr[key]
            fm_temp = string.format(fm_temp,flag_name)
        end

        if fmtype == FormatType.CardType then
            local cardtype2name = {
                [1] = i18NStr.ai_study_mahjong_learning_mahjong_p,
                [2] = i18NStr.ai_study_mahjong_learning_mahjong_s,
                [3] = i18NStr.ai_study_mahjong_learning_mahjong_m,
                [4] = i18NStr.ai_study_mahjong_learning_mahjong_wind,
                [5] = i18NStr.ai_study_mahjong_learning_mahjong_dragon

            }
            local card_type = data.cardType
            fm_temp = string.format(fm_temp,cardtype2name[card_type])
        end

        if fmtype == FormatType.GroupType then
            local group_type = data.mjCombineType
            local group_name = GroudType2Name[group_type]
            fm_temp = string.format(fm_temp,i18NStr[group_name])
        end

        if fmtype == FormatType.FanNum then

            local fan_num = data.questionFangNum
            local fan_str = {
                [1] = i18NStr.ai_study_mahjong_learning_question_1fan,
                [2] = i18NStr.ai_study_mahjong_learning_question_2fan,
                [3] = i18NStr.ai_study_mahjong_learning_question_36fan,
                [13] = i18NStr.ai_study_mahjong_learning_mahjong_yakuman
            }
            local ops_str = fan_str[fan_num] or fan_num
            fm_temp = string.format(fm_temp,ops_str)
        end

        if fmtype == FormatType.FanType then
            local fan_type = data.questionFang[1]
            --  题型14：根据役种选手牌，新增特殊情况：当题目役种为<三暗刻>时
            --  题目由：以下手牌差哪张牌可以和出役种「%s」
            --  修改为：以下手牌差哪张牌可以荣和出役种「%s」
            if data.questionType == 14 then
                if fan_type == EMjFangType.fangTypeSanAnKe then
                   fm_temp =  i18NStr.ai_study_mahjong_learning_question_11_1
                end
            end
            local fan_name = i18NStr["ai_study_mahjong_learning_yaku_name_"..fan_type]
            fm_temp = string.format(fm_temp,fan_name)
        end
        elemsBinder.title.text = fm_temp
    end

    if setting.subTitle then
        elemsBinder.subTitle.text = i18NStr[setting.subTitle] or setting.subTitle
    else
        elemsBinder.subTitle.text = ""
    end

    if setting.gameState then
        local gameBinder = self.gameBinder
        if setting.gameState == StuGameState.None then
            gameBinder.go:SetActive(false)
            gameBinder.space:SetActive(false)
        end

        gameBinder.selfWindName.text = i18NStr.ai_study_mahjong_learning_mahjong_seatwind
        gameBinder.changeWindName.text = i18NStr.ai_study_mahjong_learning_mahjong_prvailingwind


        if setting.gameState == StuGameState.Feng then
            gameBinder.go:SetActive(true)
            gameBinder.liZhi:SetActive(false)
            gameBinder.liDora:SetActive(false)
            gameBinder.dora:SetActive(false)
            gameBinder.selfWindGo:SetActive(true)
            gameBinder.changWindGo:SetActive(true)
            gameBinder.space:SetActive(true)
            local sm1 = GameHelper.GetCardFlagSimple(data.menFeng)
            local key1 = "ai_study_mahjong_learning_mahjong_"..sm1
            local self_name = i18NStr[key1]

            local sm2 = GameHelper.GetCardFlagSimple(data.changFeng)
            local key2 = "ai_study_mahjong_learning_mahjong_"..sm2
            local chang_name = i18NStr[key2]

            gameBinder.selfWin.text = self_name
            gameBinder.changWind.text = chang_name
        end

        --显示胡牌类型
        if setting.huType then
            if data.userEndType == 1 then
                gameBinder.rong:SetActive(true)
                gameBinder.ziMo:SetActive(false)
            elseif data.userEndType == 2 then
                gameBinder.rong:SetActive(false)
                gameBinder.ziMo:SetActive(true)
            else
                gameBinder.rong:SetActive(false)
                gameBinder.ziMo:SetActive(false)
            end
        end
        
        if setting.gameState == StuGameState.All then
            gameBinder.go:SetActive(true)
            gameBinder.liZhi:SetActive(true)
            gameBinder.space:SetActive(true)
            if data.isLiZhi then
                gameBinder.lizhiFlagTxt.text = i18NStr.ai_study_mahjong_learning_option_yes
            else
                gameBinder.lizhiFlagTxt.text = i18NStr.ai_study_mahjong_learning_option_no
            end
            gameBinder.selfWindGo:SetActive(true)
            gameBinder.changWindGo:SetActive(true)

            local sm1 = GameHelper.GetCardFlagSimple(data.menFeng)
            local key1 = "ai_study_mahjong_learning_mahjong_"..sm1
            local self_name = i18NStr[key1]

            local sm2 = GameHelper.GetCardFlagSimple(data.changFeng)
            local key2 = "ai_study_mahjong_learning_mahjong_"..sm2
            local chang_name = i18NStr[key2]

            gameBinder.selfWin.text = self_name
            gameBinder.changWind.text = chang_name
           
            gameBinder.dora:SetActive(true)

            if data.userEndType == 1 then
                gameBinder.rong:SetActive(true)
                gameBinder.ziMo:SetActive(false)
            elseif data.userEndType == 2 then
                gameBinder.rong:SetActive(false)
                gameBinder.ziMo:SetActive(true)
            else
                gameBinder.rong:SetActive(false)
                gameBinder.ziMo:SetActive(false)
            end


            if data.isLiZhi then
                gameBinder.liDora:SetActive(true)
                for idx,go in ipairs(gameBinder.lidoras or {}) do
                    local flag = data.liBaoCards[idx]
                    if flag then
                        local ele = CommonHelper.GetUIElemBinder(go)
                        self:SetCardFlag(go,flag)
                        local card_bg_res = "back_white_" .. 14001
                        local path = EnumDefine.AtlasName.CardsBg
                        local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(path, card_bg_res)
                        ele.cardBg.sprite = cardBg
                    else
                        self:SetCardBack(go)
                    end
                end
                gameBinder.liZhi:SetActive(true)
            else
                gameBinder.liDora:SetActive(false)
                gameBinder.liZhi:SetActive(false)
            end
            
            for idx,go in ipairs(gameBinder.doras or {}) do
                local flag = data.baoCards[idx]
                if flag then
                    local ele = CommonHelper.GetUIElemBinder(go)
                    self:SetCardFlag(go,flag)
                    local card_bg_res = "back_white_" .. 14001
                    local path = EnumDefine.AtlasName.CardsBg
                    local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(path, card_bg_res)
                    ele.cardBg.sprite = cardBg
                else
                    self:SetCardBack(go)
                end
            end
        end
    end
    
    if setting.handCard then
        local handCardBinder = self.handCardBinder
        handCardBinder.go:SetActive(true)
        local container = handCardBinder.container
        local cardGo = handCardBinder.card
        local cardLine = handCardBinder.cardLine
        local cardBack = handCardBinder.cardBack
        local miniSpace = handCardBinder.miniSpace
        local cts = data.questionContent

        for k,go in pairs(self.cache_cards or {}) do
            go:SetActive(false)
            go.transform.parent = self.freeNode
        end

        for k,go in pairs(self.cache_lines or {}) do
            go:SetActive(false)
            go.transform.parent = self.freeNode
        end

        for k,go in pairs(self.cache_back or {}) do
            go:SetActive(false)
            go.transform.parent = self.freeNode
        end

        for k, go in pairs(self.cache_mini_space or {}) do
            go:SetActive(false)
            go.transform.parent = self.freeNode
        end

        handCardBinder.cardSpace.transform.parent = self.freeNode

        if setting.fuCardLayout then
            local fuList = data.fuList
            local card_flag = 0
            local fu_type = 0
            for k,v in pairs(fuList or {}) do
                for _,flag in pairs(v or {}) do
                    card_flag = flag
                    fu_type = tonumber(k)
                end
            end

            local show_cards = self.mahjongStudyModel:GetFuFlags(fu_type,card_flag)

            for k,card in pairs(show_cards or {}) do
            
                if card.card_show_type == EnumDefine.CardShowType.Back then
                    local aim_go = self.cache_back[k]
                    if aim_go == nil then
                        aim_go = FunctionUtil.newObject(cardBack, container)
                        self.cache_back[k] = aim_go
                    end
                    aim_go.transform.parent = container
                    aim_go:SetActive(true)        
                elseif card.card_show_type == EnumDefine.CardShowType.Horizontal then
                    local aim_go = self.cache_lines[k]
                    if aim_go == nil then
                        aim_go = FunctionUtil.newObject(cardLine, container)
                        self.cache_lines[k] = aim_go
                    end
                    aim_go:SetActive(true)
                    aim_go.transform.parent = container
                    self:SetCardFlag(aim_go,card_flag)
                else
                    local aim_go = self.cache_cards[k]
                    if aim_go == nil then
                        aim_go = FunctionUtil.newObject(cardGo, container)
                        self.cache_cards[k] = aim_go
                    end
                    aim_go:SetActive(true)
                    aim_go.transform.parent = container
                    aim_go.transform.localScale = Vector3.New(1,1,1)
                    local ele = self:SetCardFlag(aim_go,card_flag)
                    ele.selectBg:SetActive(false)
                end
            end

        else
            local flags = TableUtil.CloneTable(cts)
            local res = flags[1]
            local hand_flags = {}
            for k,flag in pairs(res or {}) do
                local item = {
                    flag = flag,
                    indexOfSet = k,
                    show_card_type = EnumDefine.CardShowType.Normal
                }
                table.insert(hand_flags,item)
            end

            local hand_flags2 = {}

            if setting.appendFulu then
                --补充附露(这里得单独处理，*添加space处理，处理赤宝牌)

                if type(data.fuLouList) == "userdata" then
                    data.fuLouList = {}
                end
                for k,db in pairs(data.fuLouList or {}) do
                    if db.actionType ==EMjActionType.ActionZuoChi then 
                        --左吃
                        local item1 = {flag = db.card,show_card_type = EnumDefine.CardShowType.Horizontal,space = true}
                        local item2 = {flag = db.groupCards[1],show_card_type = EnumDefine.CardShowType.Normal}
                        local item3 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
                        table.insert(hand_flags2,item1)
                        table.insert(hand_flags2,item2)
                        table.insert(hand_flags2,item3)
                   
                    elseif db.actionType ==EMjActionType.ActionZhongChi then
                        --中吃
                        local item1 = {flag = db.card,show_card_type = EnumDefine.CardShowType.Horizontal,space = true}
                        local item2 = {flag = db.groupCards[1],show_card_type = EnumDefine.CardShowType.Normal}
                        local item3 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
                        table.insert(hand_flags2,item1)
                        table.insert(hand_flags2,item2)
                        table.insert(hand_flags2,item3)
                    elseif db.actionType ==EMjActionType.ActionYouChi then
                        --右边
                        local item1 = {flag = db.card,show_card_type = EnumDefine.CardShowType.Horizontal,space = true}
                        local item2 = {flag = db.groupCards[1],show_card_type = EnumDefine.CardShowType.Normal}
                        local item3 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
                        table.insert(hand_flags2,item1)
                        table.insert(hand_flags2,item2)
                        table.insert(hand_flags2,item3)
                    
                    elseif db.actionType == EMjActionType.ActionPeng then
                        --碰
                        local item1 = {flag = db.groupCards[1],show_card_type = EnumDefine.CardShowType.Normal,space = true}
                        local item2 = {flag = db.card,show_card_type = EnumDefine.CardShowType.Horizontal}
                        local item3 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
                        table.insert(hand_flags2,item1)
                        table.insert(hand_flags2,item2)
                        table.insert(hand_flags2,item3)

                    elseif db.actionType == EMjActionType.ActionBuGang then
                        local item1 = {flag = db.groupCards[1],show_card_type = EnumDefine.CardShowType.Normal,space = true}
                        local item2 = {flag = db.card,show_card_type = EnumDefine.CardShowType.Horizontal}
                        local item3 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
                        local item4 = {flag = db.buGangPengCard,show_card_type = EnumDefine.CardShowType.Normal}
                        table.insert(hand_flags2,item1)
                        table.insert(hand_flags2,item2)
                        table.insert(hand_flags2,item3)
                        table.insert(hand_flags2,item4)
                    elseif db.actionType == EMjActionType.ActionMingGang then
                      
                
                        local item1 = {flag = db.groupCards[1],show_card_type = EnumDefine.CardShowType.Normal,space = true}
                        local item2 = {flag = db.card,show_card_type = EnumDefine.CardShowType.Horizontal}
                        local item3 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
                        local item4 = {flag = db.groupCards[2],show_card_type = EnumDefine.CardShowType.Normal}
                        table.insert(hand_flags2,item1)
                        table.insert(hand_flags2,item2)
                        table.insert(hand_flags2,item3)
                        table.insert(hand_flags2,item4)
                    elseif db.actionType == EMjActionType.ActionAnGang then
                        local temp_flags = {}        
                        local chibao = {}
                        --普通牌
                        if GameHelper.IsChiBaoPai(db.card) then
                            table.insert(chibao,db.card)
                        else
                            table.insert(temp_flags,db.card)
                        end
                        --赤宝牌
                        for k,_flag in pairs(db.groupCards or {}) do
                            if GameHelper.IsChiBaoPai(_flag) then
                                table.insert(chibao,_flag)
                            else
                                table.insert(temp_flags,_flag)
                            end
                        end
                        if #chibao == 0 then
                            local item1 = {flag = temp_flags[1],show_card_type = EnumDefine.CardShowType.Back,space = true}
                            local item2 = {flag = temp_flags[2],show_card_type = EnumDefine.CardShowType.Normal}
                            local item3 = {flag = temp_flags[3],show_card_type = EnumDefine.CardShowType.Normal}
                            local item4 = {flag = temp_flags[4],show_card_type = EnumDefine.CardShowType.Back}
                            table.insert(hand_flags2,item1)
                            table.insert(hand_flags2,item2)
                            table.insert(hand_flags2,item3)
                            table.insert(hand_flags2,item4)
                        elseif #chibao == 1 then
                            local item1 = {flag = temp_flags[1],show_card_type = EnumDefine.CardShowType.Back,space = true}
                            local item2 = {flag = chibao[1],    show_card_type = EnumDefine.CardShowType.Normal}
                            local item3 = {flag = temp_flags[2],show_card_type = EnumDefine.CardShowType.Normal}
                            local item4 = {flag = temp_flags[3],show_card_type = EnumDefine.CardShowType.Back}
                            table.insert(hand_flags2,item1)
                            table.insert(hand_flags2,item2)
                            table.insert(hand_flags2,item3)
                            table.insert(hand_flags2,item4)
                        elseif #chibao == 2 then
                            local item1 = {flag = temp_flags[1],show_card_type = EnumDefine.CardShowType.Back,space = true}
                            local item2 = {flag = chibao[1],    show_card_type = EnumDefine.CardShowType.Normal}
                            local item3 = {flag = chibao[2],show_card_type = EnumDefine.CardShowType.Normal}
                            local item4 = {flag = temp_flags[2],show_card_type = EnumDefine.CardShowType.Back}
                            table.insert(hand_flags2,item1)
                            table.insert(hand_flags2,item2)
                            table.insert(hand_flags2,item3)
                            table.insert(hand_flags2,item4)
                        end
                    end
                end
            end

               --这里需要确定的是，到底要不要把其中一张牌放在最后
            if #hand_flags + #hand_flags2 >= 14 then
                --需要
                --胡牌
                local last_card = hand_flags[#hand_flags]
                --去掉最后一张牌
                table.remove(hand_flags,#hand_flags)
                GameHelper.SortCards(hand_flags)
                for k, v in ipairs(hand_flags2 or {}) do
                    table.insert(hand_flags,v)
                end
                table.insert(hand_flags,last_card)
            else
                ---不需要
                for k, v in ipairs(hand_flags2 or {}) do
                    table.insert(hand_flags,v)
                end
                GameHelper.SortCards(hand_flags)
            end

            local count = #hand_flags
            local spx_idx = 1
            for _,item in pairs(hand_flags or {}) do

                local aim_go = nil
                if item.show_card_type == EnumDefine.CardShowType.Normal then
                    aim_go = self.cache_cards[_]
                elseif item.show_card_type == EnumDefine.CardShowType.Horizontal then
                    aim_go = self.cache_lines[_]
                else
                    aim_go = self.cache_back[_]
                end

                if count >= 14 and _ == count then
                    handCardBinder.cardSpace.transform.parent = container
                    handCardBinder.cardSpace:SetActive(true)
                end

                --补充间隔
                local aim_space = nil
                if item.space then
                    aim_space = self.cache_mini_space[spx_idx]
                    if aim_space == nil then
                        aim_space = FunctionUtil.newObject(miniSpace, container)
                        self.cache_mini_space[spx_idx] = aim_space
                    end
                    spx_idx = spx_idx + 1
                    aim_space:SetActive(true)
                    aim_space.transform.parent = container
                end

                if aim_go == nil then
                    if item.show_card_type == EnumDefine.CardShowType.Normal then
                        aim_go = FunctionUtil.newObject(cardGo, container)
                        self.cache_cards[_] = aim_go
                    elseif item.show_card_type == EnumDefine.CardShowType.Horizontal then
                        aim_go = FunctionUtil.newObject(cardLine, container)
                        self.cache_lines[_] = aim_go
                    else
                        aim_go = FunctionUtil.newObject(cardBack, container)
                        self.cache_back[_] = aim_go
                    end
                end

                aim_go.transform.parent = container
                aim_go.transform.localScale = Vector3.New(1,1,1)
                aim_go:SetActive(true)
                if item.show_card_type == EnumDefine.CardShowType.Normal or item.show_card_type == EnumDefine.CardShowType.Horizontal then
                    local ele = self:SetCardFlag(aim_go,item.flag)
                    if count >= 14 and _ == count then
                        ele.selectBg:SetActive(true)
                    else
                        ele.selectBg:SetActive(false)
                    end
                end
            end
        end
    else
        local handCardBinder = self.handCardBinder
        handCardBinder.go:SetActive(false)
    end


    if setting.matchType then
        local questionBinder = self.questionBinder
        questionBinder.go:SetActive(true)
        local matchType = setting.matchType

        if matchType == StuMatchType.CardGo then
            local cardlist = {}
            if #data.questionContent > 1 then
                cardlist = data.questionContent
            else
                for k, v in pairs(data.questionContent[1] or {}) do
                    local item = {v}
                    table.insert(cardlist,item)
                end
            end

            for idx,list in pairs(cardlist or {}) do
                local go = questionBinder.opts[idx]
                local ele = self:SetCardGoOptions(go,list,idx)
                table.insert(self.matchsEle,ele)
                UITools.AddSelfClickHandleSafe(self, go, self.OnSelectMatch,idx)
            end
        end

        if matchType == StuMatchType.FanTxt then
            for idx,fan in pairs(data.questionFang or {}) do
                local go = questionBinder.opts[idx]
                local name = i18NStr["ai_study_mahjong_learning_yaku_name_"..fan]
                local ele = self:SetCustomTxtOptions(go,name,idx)
                table.insert(self.matchsEle,ele)
                UITools.AddSelfClickHandleSafe(self, go, self.OnSelectMatch,idx)
            end
        end

        if matchType == StuMatchType.FuTxt then
            for idx,fu in pairs(data.questionFuType or {}) do
                local go = questionBinder.opts[idx]
                local name = i18NStr["ai_study_mahjong_learning_option_fu_"..fu]
                local ele = self:SetCustomTxtOptions(go,name,idx)
                table.insert(self.matchsEle,ele)
                UITools.AddSelfClickHandleSafe(self, go, self.OnSelectMatch,idx)
            end
        end

    else
        local questionBinder = self.questionBinder
        questionBinder.go:SetActive(false)
    end

    local options_go = nil
    --设置手牌
    if setting.optionsType then
        local optype = setting.optionsType
        if optype == OptionsType.CardGo then
            local choices = self:GetChoiceList(data.choice[1])
            local opts,layout_go = self:GetOptionGoList(#choices)
            layout_go:SetActive(true)
            options_go = layout_go
            for _,flag in pairs(choices or {}) do
                local go = opts[_]
                local ele = self:SetCardGoOptions(go,{flag},_)
                table.insert(self.optionsEle,ele)
                UITools.AddSelfClickHandleSafe(self, go, self.OnSelectOption,_)
            end
        end

        if optype == OptionsType.CardGoAuto then
            local _chs = data.choice == nil and {} or data.choice 
            local choices =self:GetChoiceList(_chs[1])
            local hands =  data.questionContent[1]
            local one_card_flag = hands[1]
            local word_type = GameHelper.GetCardType(one_card_flag)
            if choices == nil then
                choices = self:GetQingYiSeOptions(word_type)
                if data.choice == nil then
                    data.choice = {}
                end
                data.choice[1] = choices
            end

            local opts,layout_go = self:GetOptionGoList(#choices)
            layout_go:SetActive(true)
            options_go = layout_go
            for _,flag in pairs(choices or {}) do
                local go = opts[_]
                local ele = self:SetCardGoOptions(go,{flag},_)
                table.insert(self.optionsEle,ele)
                UITools.AddSelfClickHandleSafe(self, go, self.OnSelectOption,_)
            end
        end

        if optype == OptionsType.CardTxt then
            local choices = self:GetChoiceList(data.choice[1])
            local opts,layout_go = self:GetOptionGoList(#choices)
            layout_go:SetActive(true)
            options_go = layout_go
            for _,flag in pairs(choices or {}) do
                local go = opts[_]
                local ele = self:SetCardTextOptions(go,{flag},_)
                table.insert(self.optionsEle,ele)
                UITools.AddSelfClickHandleSafe(self, go, self.OnSelectOption,_)
            end
        end

        if optype == OptionsType.CheckTxt then
            local opts,layout_go = self:GetOptionGoList(0)
            layout_go:SetActive(true)
            options_go = layout_go
            local lans = {i18NStr.COMMON_NAME_YES,i18NStr.COMMON_NAME_NO}
            for _,go in pairs(opts or {}) do
                local go = opts[_]
                local ele = self:SetCustomTxtOptions(go,lans[_],_)
                table.insert(self.optionsEle,ele)
                UITools.AddSelfClickHandleSafe(self, go, self.OnSelectOption,_)
            end
        end

        if optype == OptionsType.FanTxt then
            local choiceFang = self:GetChoiceList(data.choiceFang)
            local opts,layout_go = self:GetOptionGoList(#choiceFang)
            layout_go:SetActive(true)
            options_go = layout_go
            local fuLu = data.isChoiceFangFuLou or {}
            for _,fan in pairs(choiceFang or {}) do
                local go = opts[_]
                local fan_name = ""
                if setting.considerMenQing then  --考虑门清and 附露 
                    local suffix = "_1"
                    if fuLu[_] then
                        suffix = "_2"
                    end
                    fan_name = i18NStr["ai_study_mahjong_learning_yaku_name_"..fan..suffix]
                    --没区分
                    if fan_name == nil then
                        fan_name = i18NStr["ai_study_mahjong_learning_yaku_name_"..fan]
                    end
                else
                    fan_name = i18NStr["ai_study_mahjong_learning_yaku_name_"..fan]
                end
                local ele = self:SetCustomTxtOptions(go,fan_name,_)
                table.insert(self.optionsEle,ele)
                UITools.AddSelfClickHandleSafe(self, go, self.OnSelectOption,_)
            end
        end

        if optype == OptionsType.FanNumTxt then
            local choiceFangNum = self:GetChoiceList(data.choiceFangNum)
            local opts,layout_go = self:GetOptionGoList(#choiceFangNum)
            layout_go:SetActive(true)
            options_go = layout_go
            for _,num in pairs(choiceFangNum or {}) do
                local go = opts[_]
                local name = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fan,num)
                local ele = self:SetCustomTxtOptions(go,name, _)
                table.insert(self.optionsEle,ele)
                UITools.AddSelfClickHandleSafe(self, go, self.OnSelectOption,_)
            end
        end

        if optype == OptionsType.FuTxt then
            local choiceFuNum = self:GetChoiceList(data.choiceFuNum)
            local opts,layout_go = self:GetOptionGoList(#choiceFuNum)
            layout_go:SetActive(true)
            options_go = layout_go
            for _,num in pairs(choiceFuNum or {}) do
                local go = opts[_]
                local fu_name = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fu,num)
                local ele = self:SetCustomTxtOptions(go,fu_name,_)
                table.insert(self.optionsEle,ele)
                UITools.AddSelfClickHandleSafe(self, go, self.OnSelectOption,_)
            end
        end

        if optype == OptionsType.PointTxt then
            local choicePoint = self:GetChoiceList(data.choicePoint)
            local opts,layout_go = self:GetOptionGoList(#choicePoint)
            layout_go:SetActive(true)
            options_go = layout_go
            for _,point in pairs(choicePoint or {}) do
                local go = opts[_]
                local ele = self:SetCustomTxtOptions(go,point,_)
                table.insert(self.optionsEle,ele)
                UITools.AddSelfClickHandleSafe(self, go, self.OnSelectOption,_)
            end
        end

        if optype == OptionsType.HandCard then

            for k,go in pairs(self.cache_options_cards or {}) do
                go:SetActive(false)
            end
            local optionsBinder = self.optionsBinder
            --手牌就是选项....
            local opts,layout_go = self:GetOptionGoList(#data.questionChoice)
            layout_go:SetActive(true)
            options_go = layout_go
            for k,flag in ipairs(data.questionChoice or {}) do    
                local card_go = self.cache_options_cards[k]
                if card_go == nil then
                    card_go = FunctionUtil.newObject(optionsBinder.card, layout_go.transform)
                    self.cache_options_cards[k] = card_go
                end
                card_go:SetActive(true)
                local card_ele = self:SetCardFlag(card_go,flag)
                card_ele.correctTag.gameObject:SetActive(false)
                card_ele.correctMask:SetActive(false)
                card_ele.mistakeMask:SetActive(false)
                card_ele.root.anchoredPosition = Vector3.New(0,0,0)
                table.insert(self.optionsEle,card_ele)
                UITools.RemoveSelfClickHandle(self,card_go)
                UITools.AddSelfClickHandleSafe(self, card_go, self.OnSelectOption,k)
            end
        end
    end

    if setting.gameState == StuGameState.None and  (not setting.handCard) and (not setting.matchType)  then
        elemsBinder.header:SetActive(false)
        if options_go then
            options_go.transform.localPosition = Vector3.New(0,0,0)
        end
    else
        if cfg.select_type == SelectType.Match then
            elemsBinder.headerImg.enabled = false
        else
            elemsBinder.headerImg.enabled = true
        end
        if options_go then
            options_go.transform.localPosition = Vector3.New(0,-97,0)
        end
        elemsBinder.header:SetActive(true)
    end

    if setting.xiangTingTag then
        if data.diffTing > 0 then
            elemsBinder.tag:SetActive(true)
            elemsBinder.tagName.text = string.format(i18NStr.ai_study_efficiency_calculator_shanten,data.diffTing)
        else
            elemsBinder.tag:SetActive(false)
        end
    else
        elemsBinder.tag:SetActive(false)
    end

end

function M:GetChoiceList(choice)

    local res = TableUtil.CloneTable(choice)
    if self.cur_qa_cfg.append_none then
        table.insert(res,1)
    end
    return res
end

function M:RefreshBtns(btn_state)
    local elemsBinder = self.elemsBinder
    elemsBinder.checkBtn:SetActive(btn_state == BtnState.Check)
    elemsBinder.nextBtn:SetActive(btn_state == BtnState.Next)
    elemsBinder.disableBtn:SetActive(btn_state == BtnState.Disable)
    elemsBinder.knownBtn:SetActive(btn_state == BtnState.Error)
    elemsBinder.errorTxt.gameObject:SetActive(btn_state == BtnState.Error)
    elemsBinder.emptyBtn:SetActive(btn_state == BtnState.Empty)
  
    if self.parent.is_test then
        elemsBinder.tipBtn:SetActive(false)
    elseif self.parent.is_challenge_paixiao then
        elemsBinder.tipBtn:SetActive(false)
        elemsBinder.errorTxt.gameObject:SetActive(false)
    else
        elemsBinder.tipBtn:SetActive(btn_state == BtnState.Error or btn_state == BtnState.Next)
        if btn_state == BtnState.Error then
            if self.cur_qa_cfg then
                if self.cur_qa_cfg.select_type == SelectType.Mult then
                    local count = #self.data.answerChoice
                    local msg = string.format(i18NStr.ai_study_mahjong_learning_feedback_wrong_2,count)
                    elemsBinder.errorTxt.text = msg
                elseif self.cur_qa_cfg.select_type == SelectType.Match then
                    elemsBinder.errorTxt.text = i18NStr.ai_study_mahjong_learning_feedback_wrong_3
                else
                    elemsBinder.errorTxt.text = i18NStr.ai_study_mahjong_learning_feedback_wrong_1
                end
            end
        end
    end
end

function M:SetPxAnswerState(flag,wait_text)
    local elemsBinder = self.elemsBinder
    if flag then
        elemsBinder.pkCorrectTxt.gameObject:SetActive(true)
        elemsBinder.pkCorrectTxt.text = i18NStr.ai_study_mahjong_learning_feedback_right_1
    else
        elemsBinder.pkErrorTxt.gameObject:SetActive(true)
        elemsBinder.pkErrorTxt.text = i18NStr.ai_study_mahjong_learning_feedback_wrong_3
    end
    elemsBinder.pkWaitTxt.gameObject:SetActive(true)  
    elemsBinder.pkWaitTxt.text = wait_text
    
end

function M:GetOptionGoList(count)
    local optionsBinder = self.optionsBinder
    local opts = nil
    local layout_go = nil
    local is_check = false
    if count== 0 then
        opts = optionsBinder.opts2
        --选择提
        layout_go = optionsBinder.layout2.gameObject
    elseif count == 2 then
        opts = optionsBinder.opts2
        layout_go = optionsBinder.layout2.gameObject
    elseif count == 4 then
        opts = optionsBinder.opts4
        layout_go = optionsBinder.layout4.gameObject
    elseif count == 9 then
        opts = optionsBinder.opts9
        layout_go = optionsBinder.layout9.gameObject
    elseif count >= 13 then
        layout_go = optionsBinder.handCardsNode.gameObject
    end

    optionsBinder.layout2.gameObject:SetActive(false)
    optionsBinder.layout4.gameObject:SetActive(false)
    optionsBinder.layout9.gameObject:SetActive(false)
    optionsBinder.handCardsNode.gameObject:SetActive(false)

    return opts,layout_go
end

function M:SetCardGoOptions(go,flags,idx)
    local ele = CommonHelper.GetUIElemBinder(go)
    for k,cardGo in pairs(ele.cards or {}) do
        local flag = flags[k]
        if flag then
            cardGo:SetActive(true)
            self:SetCardFlag(cardGo,flag)
        else
            cardGo:SetActive(false)
        end
    end

    for k,state in pairs(ele.states or {}) do
        state:SetActive(false)
    end
    ele.content.text = ""
    if ele.correctNode then
        ele.correctNode:SetActive(false)
        ele.correctTxt.text = i18NStr.ai_study_academy_pk_review_rightanswer
    end
     --是否要補充：以上都不是的選項
     if self.cur_qa_cfg.append_none then
        if idx == 4 then
            for k,cardGo in pairs(ele.cards or {}) do
                cardGo:SetActive(false)
            end
            ele.content.text = i18NStr.ai_study_mahjong_learning_option_budingxiang
        end
    end
    return ele
end

function M:SetCardTextOptions(go,flags,idx)
    local ele = CommonHelper.GetUIElemBinder(go)
    local flag = flags[1]
    for k,cardGo in pairs(ele.cards or {}) do
        cardGo:SetActive(false)
    end
    for k,state in pairs(ele.states or {}) do
        state:SetActive(false)
    end
    local sm = GameHelper.GetCardFlagSimple(flag)
    local key = "ai_study_mahjong_learning_mahjong_"..sm
    local flag_name = i18NStr[key]
    ele.content.text = flag_name
    if ele.correctNode then
        ele.correctNode:SetActive(false)
        ele.correctTxt.text = i18NStr.ai_study_academy_pk_review_rightanswer
    end
    --是否要補充：以上都不是的選項
    if self.cur_qa_cfg.append_none then
        if idx == 4 then
            ele.content.text = i18NStr.ai_study_mahjong_learning_option_budingxiang
        end
    end
    return ele
end

function M:SetCustomTxtOptions(go,msg,idx)
    local ele = CommonHelper.GetUIElemBinder(go)
    for k,cardGo in pairs(ele.cards or {}) do
        cardGo:SetActive(false)
    end
    for k,state in pairs(ele.states or {}) do
        state:SetActive(false)
    end
    ele.content.text = msg
    if ele.correctNode then
        ele.correctNode:SetActive(false)
        ele.correctTxt.text = i18NStr.ai_study_academy_pk_review_rightanswer
    end

    --是否要補充：以上都不是的選項
    if self.cur_qa_cfg.append_none then
        if idx == 4 then
            ele.content.text = i18NStr.ai_study_mahjong_learning_option_budingxiang
        end
    end
    
    return ele
end

function M:SetCardFlag(go,flag,line)
    local cardBinder = CommonHelper.GetUIElemBinder(go)
    if GameHelper.IsBaiBan(flag) then
        cardBinder.cardFlag.gameObject:SetActive(false)
    else
        cardBinder.cardFlag.gameObject:SetActive(true)
        local path = EnumDefine.AtlasName.Cards.."/card_26001"
        local tex  = GameHelper.GetTexNameByFlag(flag)
        cardBinder.cardFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path,tex)
    end

    if GameParam.ShowMjTileWG then
        local sprite_name = GameHelper.GetTexWGNameByFlag(flag)
        if sprite_name then
            cardBinder.cardWG.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CardsWG",sprite_name)
            cardBinder.cardWG.gameObject:SetActive(true)
        end
    else
        cardBinder.cardWG.gameObject:SetActive(false)
    end
    return cardBinder
end

function M:SetCardBack(go)
    local cardBinder = CommonHelper.GetUIElemBinder(go)
    local card_bg_res = "back_" .. 14001
    local path = EnumDefine.AtlasName.CardsBg
    local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(path, card_bg_res)
    cardBinder.cardBg.sprite = cardBg
    cardBinder.cardFlag.gameObject:SetActive(false)
    cardBinder.cardWG.gameObject:SetActive(false)
end

function M:SetOptionState(ele,state)
    for _,go in pairs(ele.states or {}) do
        if _ == state then
            go:SetActive(true)
            if state == OptionsState.Success then
                --选中效果
                local select_type = self.cur_qa_cfg.select_type
                if select_type == SelectType.Match then
                    ele.animator:Play("correctly_all")
                else
                    ele.animator:Play("correctly_single")
                end
            end
        else
            go:SetActive(false)
        end
    end
end


function M:OnSelectMatch(go,idx)

    if not self.can_select then
        return
    end

    if self.cur_qa_cfg == nil then
        return
    end

    if self.disables_matchs[idx] then 
        return
    end

    local select_type = self.cur_qa_cfg.select_type
    if select_type == SelectType.Match then
        for k,ele in pairs(self.matchsEle or {}) do
            if not self.disables_matchs[k] then
                ele.states[OptionsState.Normal]:SetActive(false)
            end
        end
        local target = self.matchsEle[idx]
        target.states[OptionsState.Normal]:SetActive(true)
        self.matched = {idx}

        if #self.selected >= 1 then
            self:CheckMatched()
        end
    
    end
end

function M:OnSelectOption(go,idx)
    
    if self.parent:IsPreview() then
        return 
    end

    if not self.can_select then
        return
    end

    if self.cur_qa_cfg == nil then
        return
    end

    local select_type = self.cur_qa_cfg.select_type
    if select_type == SelectType.Single or  select_type == SelectType.Check then
        --单选，牌效选择不太一样
       if self.parent.is_study_paixiao or self.parent.is_challenge_paixiao then
            for k,ele in pairs(self.optionsEle or {}) do
                ele.root.anchoredPosition = Vector3.New(0,0,0)
            end
            local target = self.optionsEle[idx]
            target.root.anchoredPosition = Vector3.New(0,30,0)
            self.selected = {idx}
            self.parent:RefreshBtnByOptionsCount(select_type,#self.selected)
       else
            for k,ele in pairs(self.optionsEle or {}) do
                ele.states[OptionsState.Normal]:SetActive(false)
            end
            local target = self.optionsEle[idx]
            target.states[OptionsState.Normal]:SetActive(true)
            self.selected = {idx}
            self.parent:RefreshBtnByOptionsCount(select_type,#self.selected)
       end
    
    elseif select_type == SelectType.Match then
       --匹配题
       for k,ele in pairs(self.optionsEle or {}) do
            if not self.disables_options[idx] then
                ele.states[OptionsState.Normal]:SetActive(false)
            end
       end
       
       if not self.disables_options[idx] then
          local target = self.optionsEle[idx]
          target.states[OptionsState.Normal]:SetActive(true)
          self.selected = {idx}
       end
    --    //直接判断是否正确
        if #self.matched >= 1 then
            self:CheckMatched()
        end  
    else

        if self.cur_qa_cfg.append_none then
            --含有以上均不是的選項
            if idx == 4 then
                for idx,ele in pairs(self.optionsEle or {}) do
                    local st = ele.states[OptionsState.Normal]
                    st:SetActive(false)
                end
                self.selected = {}
                local target = self.optionsEle[idx]
                local select = target.states[OptionsState.Normal]
                select:SetActive(true)
                self.selected = {4}
                self.parent:RefreshBtnByOptionsCount(select_type,#self.selected)
            else
                --關掉以上均不是選項
                local noneEle = self.optionsEle[4]
                local none_select = noneEle.states[OptionsState.Normal]
                none_select:SetActive(false)
                
                for k,v in ipairs(self.selected or {}) do
                    if v == 4 then
                        table.remove(self.selected,k)
                        break
                    end
                end
                local need_select = true
                for k,v in ipairs(self.selected or {}) do
                    if v == idx then
                        table.remove(self.selected,k)
                        need_select = false
                        break
                    end
                end

                local target = self.optionsEle[idx]
                local select = target.states[OptionsState.Normal]
                if need_select then
                    select:SetActive(true)
                    table.insert(self.selected,idx)
                else
                    select:SetActive(false)
                end
                self.parent:RefreshBtnByOptionsCount(select_type,#self.selected)
            end
        else

            local need_select = true
            for k,v in ipairs(self.selected or {}) do
                if v == idx then
                    table.remove(self.selected,k)
                    need_select = false
                    break
                end
            end

            local target = self.optionsEle[idx]
            local select = target.states[OptionsState.Normal]
            if need_select then 
                select:SetActive(true)
                table.insert(self.selected,idx)
            else
                select:SetActive(false)
            end
            self.parent:RefreshBtnByOptionsCount(select_type,#self.selected)
        end
    end
end

function M:GetQingYiSeOptions(flag_type)
    local list = {}
    local vr_start_idx = 1
    if flag_type == 3 then
        vr_start_idx = 33
    elseif flag_type == 2 then
        vr_start_idx = 17
    end
    for i = 0,8 do
        local flag = vr_start_idx + i
        table.insert(list,flag)
    end
    return list
end

--回顾状态下设置结果
function M:SetPreviewQAResult(result,player_choice)


    if self.parent.is_review_paixiao then
        --牌效预览需要做不同的处理
        local data = self.data

        if result == 1 then
            --答对了
            local idxs = {}
            for k,flag in pairs(data.questionChoice or {}) do             
                idxs[flag] = k
            end
            
            local answerChoice = data.answerChoice
            local kv_list = {}
            for k,v in pairs(answerChoice or {}) do
                kv_list[v] = true
            end
            for k,val in pairs(player_choice or {}) do
                local idx = idxs[val]
                if idx then
                    local ele = self.optionsEle[idx]
                    ele.correctMask:SetActive(true)
                end
            end
            for idx,val in pairs(data.questionChoice or {}) do
                if kv_list[val] then
                    local ele = self.optionsEle[idx]
                    ele.correctTag.gameObject:SetActive(true)
                end
            end
        else
            --答错了
            local idxs = {}
            for k,flag in pairs(data.questionChoice or {}) do             
                idxs[flag] = k
            end

            local answerChoice = data.answerChoice
            local kv_list = {}
            for k,v in pairs(answerChoice or {}) do
                kv_list[v] = true
            end

            for idx,val in pairs(data.questionChoice or {}) do
                if kv_list[val] then
                    local ele = self.optionsEle[idx]
                    ele.correctTag.gameObject:SetActive(true)
                end
            end
            for k,val in pairs(player_choice or {}) do
                local idx = idxs[val]
                if idx then
                    local ele = self.optionsEle[idx]
                    ele.mistakeMask:SetActive(true) 
                end
    
            end
        end
        return
    end

    if result == 1 then
        if self.cur_qa_cfg.append_none then
            if #player_choice == 0 then                
                player_choice = {4}
            end
        end
        --回答正确。玩家选择什么显示什么
        for k,idx in pairs(player_choice or {}) do
            local ele = self.optionsEle[idx]
            self:SetOptionState(ele,OptionsState.Success)
        end
        return
    end

    local data = self.data
    local select_type = self.cur_qa_cfg.select_type
    
    if result == 2 then
        --答错了
        if self.cur_qa_cfg.append_none then
            if #player_choice == 0 then                
                player_choice = {4}
            end
        end
    end


    if (result == 0 or result == 2) and #player_choice > 0 then
        --回答错误
        if select_type == SelectType.Check or select_type == SelectType.Single then
            local truely_idx = data.answerChoice[1]
            local miss_idx = player_choice[1]
            local miss_ele = self.optionsEle[miss_idx]
            local truely_ele = self.optionsEle[truely_idx]
            self:SetOptionState(miss_ele,OptionsState.Error)
            self:SetOptionState(truely_ele,OptionsState.None)
            truely_ele.correctNode:SetActive(true)
        elseif select_type == SelectType.Mult then
            --多选题
            local truelys = {}
            local count = 0
            for k,v in pairs(data.answerChoice or {}) do
                truelys[v] = true
                count = count + 1
            end

            if self.cur_qa_cfg.append_none then
                if count == 0 then                
                    truelys[4] = true
                end
            end

            for k,idx in pairs(player_choice or {}) do
                if truelys[idx] then
                    --选择正确的
                    local ele = self.optionsEle[idx]
                    truelys[idx] = false
                    ele.correctNode:SetActive(true)
                    self:SetOptionState(ele,OptionsState.Normal)
                else
                    --选错的
                    local ele = self.optionsEle[idx]
                    self:SetOptionState(ele,OptionsState.Normal)
                end
            end

            --没选完的
            for idx,flag in pairs(truelys or {}) do
                if flag then
                local ele = self.optionsEle[idx]
                    self:SetOptionState(ele,OptionsState.None)
                    ele.correctNode:SetActive(true)
                end
            end
        end
        return
    end

    if self.cur_qa_cfg.append_none then
        if #data.answerChoice == 0 then                
            data.answerChoice = {4}
        end
    end

    --超时了
    for k,idx in pairs(data.answerChoice or {}) do
        local ele = self.optionsEle[idx]
        self:SetOptionState(ele,OptionsState.None)
        ele.correctNode:SetActive(true)
    end

end


function M:SetPlayerSelect(selected)
    self.selected = selected
    for k,idx in pairs(self.selected or {}) do
        local ele = self.optionsEle[idx]
        self:SetOptionState(ele,OptionsState.Normal)
    end
end

function M:SetPkResult(answer_flag)

    local data = self.data
    if answer_flag then
        local select_type = self.cur_qa_cfg.select_type
        if select_type ~= SelectType.Match then
            for k,idx in pairs(self.selected or {}) do
                local ele = self.optionsEle[idx]
                self:SetOptionState(ele,OptionsState.Success)
            end
        end
        self.elemsBinder.effImg:SetActive(true)
        self.elemsBinder.pkCorrectTxt.gameObject:SetActive(true)
    else

        if #self.selected > 0 then
            local select_type = self.cur_qa_cfg.select_type
            if select_type == SelectType.Check or select_type == SelectType.Single then
                local truely_idx = data.answerChoice[1]
                local truely_ele = self.optionsEle[truely_idx]
                local my_idx = self.selected[1]
                local my_ele = self.optionsEle[my_idx]
                self:SetOptionState(my_ele,OptionsState.Error)

            elseif select_type == SelectType.Mult then

                local truelys = {}
                for k,v in pairs(data.answerChoice or {}) do
                    truelys[v] = true
                end

                for k,idx in pairs(self.selected or {}) do
                    if truelys[idx] then
                        local ele = self.optionsEle[idx]
                        truelys[idx] = false
                    else
                        local ele = self.optionsEle[idx]
                    end
                end

                for idx,flag in pairs(truelys or {}) do
                    if flag then
                        local ele = self.optionsEle[idx]
                    end
                end
            end
        end
        self.elemsBinder.pkErrorTxt.gameObject:SetActive(true)
    end
    self.can_select = false
end

--设置答题状态
function M:SetPkAnswerState(state)
    local elemsBinder = self.elemsBinder
    local msg = ""
    if state == PKAnswerStatus.WaitNext then
        --等待对手答题 
        msg = i18NStr.ai_study_academy_pk_pk_wait_1
    end

    if state == PKAnswerStatus.EnterNext then
        msg =i18NStr.ai_study_academy_pk_pk_wait_2
    end

    if state == PKAnswerStatus.WaitEnd or state == PKAnswerStatus.EnterEnd then
        msg = i18NStr.ai_study_academy_pk_pk_wait_3
    end
    elemsBinder.pkWaitTxt.gameObject:SetActive(true)  
    elemsBinder.pkWaitTxt.text = msg
    elemsBinder.pkTimeOutTxt.gameObject:SetActive(false) 
end

--设置超时状态
function M:SetPkTimeOutState()
    local elemsBinder = self.elemsBinder
    if not elemsBinder.pkWaitTxt.gameObject.activeSelf then
        elemsBinder.pkTimeOutTxt.gameObject:SetActive(true) 
        SoundManager.Play(EnumDefine.SoundName.AK2P_Wrong, SoundType.UI)
    end
    elemsBinder.disableBtn:SetActive(false)
    self.can_select = false
end

--设置牌效练习超时
function M:SetPxTimeOutState()
    local elemsBinder = self.elemsBinder
    SoundManager.Play(EnumDefine.SoundName.AK2P_Wrong, SoundType.UI)
    elemsBinder.errorTxt.gameObject:SetActive(true)
    elemsBinder.errorTxt.text = i18NStr.ai_study_mahjong_learning_feedback_wrong_4
end

--设置结果
function M:SetQAResult(answer_flag,answerChoice)

    local data = self.data
    if answer_flag then
        --牌效练习
        if self.parent.is_study_paixiao or self.parent.is_challenge_paixiao then
            for k,idx in pairs(self.selected or {}) do
                local ele = self.optionsEle[idx]
                ele.correctMask:SetActive(true)
                ele.correctTag.gameObject:SetActive(true)
            end

            if self.parent.is_study_paixiao then 
                local kv_list = {}
                for k,v in pairs(answerChoice or {}) do
                    kv_list[v] = true
                end
                
                for idx,val in pairs(data.questionChoice or {}) do
                    if kv_list[val] then
                        local ele = self.optionsEle[idx]
                        ele.correctTag.gameObject:SetActive(true)
                    end
                end
            end

        else
            local select_type = self.cur_qa_cfg.select_type
            if select_type ~= SelectType.Match then
                for k,idx in pairs(self.selected or {}) do
                    local ele = self.optionsEle[idx]
                    self:SetOptionState(ele,OptionsState.Success)
                end
            end
        end
        self.elemsBinder.effImg:SetActive(true)
        if self.parent.is_challenge_paixiao then
            self.elemsBinder.correctTxt.gameObject:SetActive(false)
        else
            self.elemsBinder.correctTxt.gameObject:SetActive(true)
        end

    else
        if self.parent.is_study_paixiao  then
            
            local kv_list = {}
            for k,v in pairs(answerChoice or {}) do
                kv_list[v] = true
            end

            for idx,val in pairs(data.questionChoice or {}) do
                if kv_list[val] then
                    local ele = self.optionsEle[idx]
                    ele.correctTag.gameObject:SetActive(true)
                end
            end

            for k,idx in pairs(self.selected or {}) do
                local ele = self.optionsEle[idx]
                ele.mistakeMask:SetActive(true)
            end
        elseif self.parent.is_challenge_paixiao then
            --牌效挑战
            for k,idx in pairs(self.selected or {}) do
                local ele = self.optionsEle[idx]
                ele.mistakeMask:SetActive(true)
            end
        else
            local select_type = self.cur_qa_cfg.select_type
            if select_type == SelectType.Check or select_type == SelectType.Single then
                local truely_idx = data.answerChoice[1]
                local truely_ele = self.optionsEle[truely_idx]
                local my_idx = self.selected[1]
                local my_ele = self.optionsEle[my_idx]
                self:SetOptionState(my_ele,OptionsState.Error)
    
            elseif select_type == SelectType.Mult then
    
                local truelys = {}
                for k,v in pairs(data.answerChoice or {}) do
                    truelys[v] = true
                end
    
                for k,idx in pairs(self.selected or {}) do
                    if truelys[idx] then
                        local ele = self.optionsEle[idx]
                        truelys[idx] = false
                    else
                        local ele = self.optionsEle[idx]
                    end
                end
    
                for idx,flag in pairs(truelys or {}) do
                    if flag then
                        local ele = self.optionsEle[idx]
                    end
                end
            end
        end
    end
    self.can_select = false
end

--最后一题，修改按钮文本
function M:SetLastQABtnName(str1,str2)
    local elemsBinder = self.elemsBinder
    elemsBinder.nextTxt.text = str1
    elemsBinder.knownTxt.text = str2
end

function M:GetQuestionID()
    return self.root_data.questionID
end

function M:GetPracticeID()
    return self.root_data.practiceID
end

function M:GetModuleID()
    return self.root_data.moduleID
end

function M:GetIsComplate()
    return self.root_data.isComplete
end

function M:GetQuestionType()
    return self.data.questionType
end

function M:GetSelect()    

    local select_type = self:GetSelectType()
    if select_type == SelectType.Mult then
        if self.cur_qa_cfg.append_none then 
            if #self.selected == 1 and self.selected[1] == 4 then
                return nil
            end
        else
            if #self.selected <= 0 then
                return nil
            end
        end
    end

    table.sort(self.selected,function (a,b)
        return b > a
    end)

    local other_back = nil
    if self.data.questionChoice then
        other_back = self.data.questionChoice[self.selected[1]]
    end
    return self.selected,  other_back
end

function M:GetMatched()

    return self.data.answerChoice
end

function M:IsMatch()
    if self.cur_qa_cfg.select_type == SelectType.Match then
        return true
    else
        return false
    end
end

function M:GetSelectType()

    local select_type = self.cur_qa_cfg.select_type
    return select_type
end

function M:GetAninPlayDone()
    return self.anim_play_done 
end

function M:GetIsAnimationPage()
    if self.root_data == nil then
        return false
    end
    local is_error = self.root_data.error
    local is_keep = self.root_data.keep
    return is_error or is_keep
end

function M:CheckMatched()
    local megr = {}
    for idx,v in pairs(self.data.answerChoice or {}) do
        megr[idx] = v
    end
    local m_idx = self.matched[1]
    local select_idx = self.selected[1]

    if select_idx == nil then
        return
    end

    if megr[m_idx] == select_idx then
        --正确
        self.disables_matchs[m_idx] = true
        self.disables_options[select_idx] = true
        local m_ele = self.matchsEle[m_idx]
        table.insert(self.truly_matched,select_idx)
        if #self.truly_matched >= 4 then
            self.parent:SendMatchDone()
        else
            self.selected = {}
            self.parent:MatchSuccess()
        end
        self.matched = {}

        self:SetOptionState(m_ele,OptionsState.Success)
        local s_ele = self.optionsEle[select_idx]
        self:SetOptionState(s_ele,OptionsState.Success)

        self.display_timer = self.timerTable:Append(function()
            self:SetOptionState(m_ele,OptionsState.Disable)
            local s_ele = self.optionsEle[select_idx]
            self:SetOptionState(s_ele,OptionsState.Disable)
        end,0.35,1)

    else
        --错误
        self.has_match_error = true
        self.can_select = false
        self.parent:MatchErr()
        local s_ele = self.optionsEle[select_idx]
        self:SetOptionState(s_ele,OptionsState.Error)
    end
end


function M:RefreshMatch()
    self.can_select = true
    local select_idx = self.selected[1]
    local s_ele = self.optionsEle[select_idx]
    s_ele.states[OptionsState.Error]:SetActive(false)
    self.selected = {}
end

function M:GetQACfg()
    return self.cur_qa_cfg
end

function M:GetData()
    return self.data
end


function M:RefreshLayout(pos)

    local rtf = self.go:GetComponent("RectTransform")
    csharp.Util.ForceRebuildLayoutImmediate(rtf)
    self.go.transform.localPosition = pos
end


function M:UpdateLanguage()
    local elemsBinder   = self.elemsBinder
    local mistakeBinder = self.mistakeBinder
    local gameBinder    = self.gameBinder
    elemsBinder.disableTxt.text    = i18NStr.ai_study_mahjong_learning_answer_btn_1
    elemsBinder.knownTxt.text      = i18NStr.ai_study_mahjong_learning_answer_btn_2
    elemsBinder.checkTxt.text      = i18NStr.ai_study_mahjong_learning_answer_btn_1
    elemsBinder.emptyTxt.text      = i18NStr.ai_study_mahjong_learning_answer_btn_3
    elemsBinder.nextTxt.text       = i18NStr.ai_study_mahjong_learning_answer_btn_4
    elemsBinder.correctTxt.text    = i18NStr.ai_study_mahjong_learning_feedback_right_1
    elemsBinder.pkCorrectTxt.text  = i18NStr.ai_study_mahjong_learning_feedback_right_1
    elemsBinder.pkErrorTxt.text    = i18NStr.ai_study_mahjong_learning_feedback_wrong_3
    elemsBinder.pkTimeOutTxt.text  = i18NStr.ai_study_academy_pk_review_noanswer
    gameBinder.doraName.text       = i18NStr.ai_study_mahjong_learning_mahjong_dora
    gameBinder.liDoraName.text     = i18NStr.ai_study_mahjong_learning_mahjong_uradora
    gameBinder.lizhiName.text      = i18NStr.ai_study_mahjong_learning_mahjong_riichi
    gameBinder.selfWindName.text   = i18NStr.ai_study_mahjong_learning_mahjong_seatwind
    gameBinder.changeWindName.text = i18NStr.ai_study_mahjong_learning_mahjong_prvailingwind
    mistakeBinder.tipTxt.text      = i18NStr.ai_study_academy_exercise_mistake_text
    mistakeBinder.keepTxt.text     = i18NStr.t_continue
    LocalizationUtil.UpdateUILanguage(gameBinder)
end

function M:SetLocalPosX(x)
    local pos = Vector2.New(x,0)
    self.go.transform.localPosition = pos
end

function M:SetContentSize(x,y)
    self.go:GetComponent("RectTransform").sizeDelta = Vector2.New(x,y)
end
function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.timerTable2 then
        self.timerTable2:Clear()
        self.timerTable2 = nil
    end
    self:StopPlayingTimer()
    self:StopTimer()
end

return M