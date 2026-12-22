--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

--dora的显示形象
local show_cfg = {
    [1] = {
        remark = "当错题数=0，且时长≤2分钟",
        icons = {
            [1] = {
                --"center_dora_02",
                pos = {x = -34,y = -217.4,z = 0},
                spine = "SgDora6",
            },
            [2] = {
                -- "center_dora_03",
                pos = {x = -53.432,y = -186,z = 0 },
                spine = "SgDora1",
            }
        },
        contents = {
            [1] = {
                title = "ai_study_academy_exercise_result_A_title1",
                desc = "ai_study_academy_exercise_result_A_text1"
            },
            [2] = {
                title = "ai_study_academy_exercise_result_A_title2",
                desc = "ai_study_academy_exercise_result_A_text2",
            },
            [3] = {
                title = "ai_study_academy_exercise_result_A_title3",
                desc = "ai_study_academy_exercise_result_A_text3"
            },
            [4] = {
                title = "ai_study_academy_exercise_result_A_title4",
                desc = "ai_study_academy_exercise_result_A_text4"
            },
            [5] = {
                title = "ai_study_academy_exercise_result_A_title5",
                desc = "ai_study_academy_exercise_result_A_text5"
            },
        }
    },
    [2] = {
        remark = "当错题数=0，且时长＞2分钟",
        icons = {
            [1] = {
                -- "center_dora_01",
                pos = {x = -52,y = -248,z = 0},
                spine = "SgDora5",
            },
            [2] = {
                -- "center_dora_03",
                pos = {x =-53.432,y = -186,z = 0},
                spine = "SgDora1",
            },
            [3] = {
                -- "center_dora_06"
                pos = {x =-40,y = -243.49,z = 0},
                spine = "SgDora4",
            }
        },
        contents = {
            [1] = {
                title = "ai_study_academy_exercise_result_B_title1",
                desc = "ai_study_academy_exercise_result_B_text1"
            },
            [2] = {
                title = "ai_study_academy_exercise_result_B_title2",
                desc = "ai_study_academy_exercise_result_B_text2"
            },
            [3] = {
                title = "ai_study_academy_exercise_result_B_title3",
                desc = "ai_study_academy_exercise_result_B_text3"
            }
        }
    },

    [3] = {
        remark = "时间≤2分钟",
        icons = {
            [1] = {
                -- "center_dora_01",
                spine = "SgDora5",
                pos = {x = -52,y = -248,z = 0},
            },
            [2] = {
                -- "center_dora_05",
                spine = "SgDora3",
                pos = {x = -65.461,y = -251.51,z = 0},
            }
        },
        contents = {
            [1] = {
                title = "ai_study_academy_exercise_result_C_title1",
                desc = "ai_study_academy_exercise_result_C_text1",
            },
            [2] = {
                title = "ai_study_academy_exercise_result_C_title2",
                desc = "ai_study_academy_exercise_result_C_text2",
            },
            [3] = {
                title = "ai_study_academy_exercise_result_C_title3",
                desc = "ai_study_academy_exercise_result_C_text3",
            }
        }
    },
    [4] = {
        remark = "当错题重练≥3时",
        icons = {
            [1] = {
                -- "center_dora_02",
                spine = "SgDora6",
                pos = {x = -34,y = -217.4,z = 0 }
            },
            [2] = {
                -- "center_dora_05",
                spine = "SgDora3",
                pos = {x = -65.461,y = -251.51,z = 0},
            }
        },
        contents = {
            [1] = {
                title = "ai_study_academy_exercise_result_D_title1",
                desc = "ai_study_academy_exercise_result_D_text1",
            },
            [2] = {
                title = "ai_study_academy_exercise_result_D_title2",
                desc = "ai_study_academy_exercise_result_D_text2",
            },
            [3] = {
                title = "ai_study_academy_exercise_result_D_title3",
                desc = "ai_study_academy_exercise_result_D_text3",
            }
        }
    },
    [5] = {
        remark = "不属于ABCD",
        icons = {
            [1] = {
                -- "center_dora_01",
                spine = "SgDora5",
                pos = {x = -52,y = -248,z = 0},
            },
            [2] = {
                -- "center_dora_04",
                pos = {x = -20.662,y =-266.11,z = 0 },
                spine = "SgDora2"
            },
            [3] = {
                -- "center_dora_06",
                spine = "SgDora4",
                pos = {x =-40,y = -243.49,z = 0},
            }
        },
        contents = {
            [1] = {
                title = "ai_study_academy_exercise_result_E_title1",
                desc = "ai_study_academy_exercise_result_E_text1",
            },
            [2] = {
                title = "ai_study_academy_exercise_result_E_title2",
                desc = "ai_study_academy_exercise_result_E_text2",
            },
            [3] = {
                title = "ai_study_academy_exercise_result_E_title3",
                desc = "ai_study_academy_exercise_result_E_text3",
            }
        }
    },
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.prefabLoader         = PrefabLoader.new()
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.infoBinder            = CommonHelper.GetUIElemBinder(uiElemsBinder.infoPanel2)
    self.timerTable           = nil
    self.call_back            = nil
    self.data                 = nil
    self.unlockeds            = {}
    self.old_idx              = 1
    self.is_paixiao_study     = false
    self.is_paixiao_challenge = false
end

function M:OnShow(data,old_idx,call_back,is_paixiao_study,is_paixiao_challenge)
    self.is_paixiao_study     = is_paixiao_study
    self.is_paixiao_challenge = is_paixiao_challenge
    self.data                 = data
    self.old_idx              = old_idx
    self.call_back            = call_back
    self.timerTable = TimerTable.new()
    self:RefreshDisplay(data)
    self.mahjongStudyModel:TryPopReward()
    self.mahjongStudyModel:TryPop()
    SoundManager.PlayWithPath("mahjongstudy", "ts_res", SoundType.UIBg)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    local infoBinder = self.infoBinder
    UITools.AddSelfClickHandle(self, infoBinder.reBtn, self.OnClickRe)
    UITools.AddSelfClickHandle(self, infoBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    local unlockeds = self.mahjongStudyModel:GetJumpUnLockeds()
    Event.Brocast(InternalEvt.check_dora_jump,false,self.old_idx,unlockeds)
    Event.Brocast(InternalEvt.mahjong_px_qa_end,self.is_paixiao_study,self.is_paixiao_challenge)
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickRe()
    --牌效练习回顾
    self.mahjongStudyModel:mjEffectDailyReview()
end

function M:OnClickOk()
    GameModules.ModelMgr:GetModel(EModelType.ReviewGuide):CheckPracticeGuidePop(self.data, self.is_paixiao_study or self.is_paixiao_challenge)
    self:Close()
end

function M:RefreshDisplay(data)
    local uiElemsBinder  = self.uiElemsBinder
    if self.is_paixiao_study then
        uiElemsBinder.infoPanel:SetActive(true)
        uiElemsBinder.infoPanel2:SetActive(false)
        self:CommonSpineAndDisplay(data.total - data.right,data.cost)
        local chapter_spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyEvaluate","center_icon_jsq")
        uiElemsBinder.icon.sprite = chapter_spr
        uiElemsBinder.icon:SetNativeSize()
        uiElemsBinder.item_01:SetActive(false)
        uiElemsBinder.progressrate:SetActive(false)
        uiElemsBinder.itemVal2.text = DateUtil.FormatServerTime5(data.cost)
        uiElemsBinder.itemVal3.text = string.format("%.1f",(data.right / data.total) * 100 ) .."%"
        uiElemsBinder.infoName.text = i18NStr.ai_study_efficiency_title
    elseif self.is_paixiao_challenge then
        uiElemsBinder.infoPanel:SetActive(false)
        uiElemsBinder.infoPanel2:SetActive(true)
        --设置数值
        local infoBinder = self.infoBinder
        self:CommonSpineAndDisplay(data.total - data.right,data.cost)
        infoBinder.pxVal1.text = data.userAvgRight.."%"
        infoBinder.pxVal2.text = DateUtil.FormatServerTime5(data.cost) 
        infoBinder.pxVal3.text = data.avgRight.."%" 
        infoBinder.pxVal4.text = DateUtil.FormatServerTime5(data.avgCost)
    else
        uiElemsBinder.infoPanel:SetActive(true)
        uiElemsBinder.infoPanel2:SetActive(false)
        local main_page_data = self.mahjongStudyModel:GetMainPageData()
        if main_page_data  == nil then
            return
        end
        local user_data = main_page_data.user
        local moduleID = data.moduleID or 1
        local module_data = user_data.moduleProgressList[moduleID]
        local show_idx = 5
        local miss_count = data.wrongCount
        local use_time = data.time
        if miss_count >= 3 then
            show_idx = 4
        end
    
        if use_time <= 2 * 60 then
            show_idx = 3
        end
    
        if miss_count == 0 and use_time > 2 * 60 then
            show_idx = 2
        end
    
        if miss_count == 0 and use_time <= 2 * 60 then
            show_idx = 1
        end

        uiElemsBinder.infoName.text = i18NStr["ai_study_academy_exercise_module"..moduleID]
        local cfg = show_cfg[show_idx]
        local random_idx = math.random(1,#cfg.icons)
        local random_ct = math.random(1,#cfg.contents)
        local show_content = cfg.contents[random_ct]
        local cur_rate = math.min(1,data.afterPoint / module_data.maxPoints)
        local bef_rate = math.min(1,data.beforePoint / module_data.maxPoints)
        local origin_rate = module_data.points / module_data.maxPoints 
        if origin_rate >= 1 then
            uiElemsBinder.item_01:SetActive(false)
        else
            uiElemsBinder.item_01:SetActive(true)
        end
    
        local csprite_name = string.format("center_btn_item0%sbutton_bookicon",moduleID)
        local chapter_spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyMain",csprite_name)
        local random_spine = cfg.icons[random_idx]
        if random_spine then
            local role_prfab = self.prefabLoader:Load(EResType.NormalSpine, random_spine.spine)
            local go  = FunctionUtil.newObject(role_prfab, uiElemsBinder.dora.transform)
            go.transform.localPosition = Vector3.New(random_spine.pos.x,random_spine.pos.y,random_spine.pos.z)
        end
    
        uiElemsBinder.msgTitle.text = i18NStr[show_content.title]
        uiElemsBinder.msgContent.text = i18NStr[show_content.desc]
        uiElemsBinder.itemVal1.text = string.format("+%s",data.afterPoint - data.beforePoint)
        uiElemsBinder.itemVal2.text = DateUtil.FormatServerTime5(data.time)
        local rate = math.floor((data.rightCount / (data.rightCount + data.wrongCount)) * 100 )
        uiElemsBinder.itemVal3.text = rate.."%"
        uiElemsBinder.fill.fillAmount = bef_rate
        uiElemsBinder.icon.sprite = chapter_spr
        uiElemsBinder.progressTxt.text = string.format("%s : %s/%s",i18NStr.ai_study_academy_exercise_result_progress,math.min(data.afterPoint,module_data.maxPoints),module_data.maxPoints)
        uiElemsBinder.starIcon.anchoredPosition = Vector2.New(504 * bef_rate - 42,0.5) 
        self.timerTable:Append(function ()
            csharp.Util.DOTweenFloatTo(function(x)
                uiElemsBinder.fill.fillAmount = x
                uiElemsBinder.starIcon.anchoredPosition = Vector2.New(504 * x - 42,0.5)
            end,bef_rate,cur_rate,0.5)
        end,0.55,1)
    end
end

function M:CommonSpineAndDisplay(miss_count,use_time)
    local uiElemsBinder = self.uiElemsBinder
    local show_idx = 5
    if miss_count >= 3 then
        show_idx = 4
    end

    if use_time <= 1 * 60 then
        show_idx = 3
    end

    if miss_count == 0 and use_time > 1 * 60 then
        show_idx = 2
    end

    if miss_count == 0 and use_time <= 2 * 60 then
        show_idx = 1
    end

    local cfg = show_cfg[show_idx]
    local random_idx = math.random(1,#cfg.icons)
    local random_ct = math.random(1,#cfg.contents)
    local show_content = cfg.contents[random_ct]
    uiElemsBinder.msgTitle.text = i18NStr[show_content.title]
    uiElemsBinder.msgContent.text = i18NStr[show_content.desc]
    local random_spine = cfg.icons[random_idx]
    if random_spine then
        local role_prfab = self.prefabLoader:Load(EResType.NormalSpine, random_spine.spine)
        local go  = FunctionUtil.newObject(role_prfab, uiElemsBinder.dora.transform)
        go.transform.localPosition = Vector3.New(random_spine.pos.x,random_spine.pos.y,random_spine.pos.z)
    end
end

function M:UpdateLanguage()

    local uiElemsBinder  = self.uiElemsBinder
    uiElemsBinder.okTxt.text     = "OK"
    uiElemsBinder.itemName1.text = i18NStr.ai_study_academy_exercise_result_progress
    uiElemsBinder.itemName2.text = i18NStr.ai_study_academy_exercise_result_time
    uiElemsBinder.itemName3.text = i18NStr.ai_study_academy_exercise_result_correct

    local infoBinder = self.infoBinder
    infoBinder.infoName.text = i18NStr.ai_study_efficiency_rule_title_3
    infoBinder.pxName1.text  = i18NStr.ai_study_efficiency_accurarcy
    infoBinder.pxName2.text  = i18NStr.ai_study_review_ai_me
    infoBinder.pxName3.text  = i18NStr.ai_study_efficiency_practice_global
    infoBinder.pxName4.text  = i18NStr.ai_study_efficiency_time
    infoBinder.pxName5.text  = i18NStr.ai_study_review_ai_me
    infoBinder.pxName6.text  = i18NStr.ai_study_efficiency_practice_global
    infoBinder.okTxt.text    = "OK"
    infoBinder.reTxt.text    = i18NStr.ai_study_efficiency_practice_review
end

return M
