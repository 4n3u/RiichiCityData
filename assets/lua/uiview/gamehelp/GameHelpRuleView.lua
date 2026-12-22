--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/17 19:31:27
    Comment: 游戏规则
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local tab_clolors = {
    Color.New(246 / 255, 241 / 255, 1, 1),
    Color.New(163 / 255, 173 / 255, 224 / 255, 1),
}

local stage_id_2_color = {
    [1] =
    {
        [1] = {
            bg_img = "set_bar_excel05",
            color = Color.New(18 / 255, 90 / 255, 140 / 255),
        },
        [2] = {
            bg_img = "set_bar_excel06",
            color = Color.New(122 / 255, 135 / 255, 187 / 255),
        }
    },
    [2] = {
        [1] = {
            bg_img = "set_bar_excel08",
            color = Color.New(18 / 255, 90 / 255, 140 / 255),
        },
        [2] = {
            bg_img = "set_bar_excel09",
            color = Color.New(122 / 255, 135 / 255, 187 / 255),
        }
    },
    [3] = {
        [1] = {
            bg_img = "set_bar_excel07",
            color = Color.New(80 / 255, 39 / 255, 136 / 255),
        },
        [2] = {
            bg_img = "set_bar_excel10",
            color = Color.New(156 / 255, 122 / 255, 187 / 255),
        }
    },
    [4] = {
        [1] = {
            bg_img = "set_bar_excel11",
            color = Color.New(91 / 255, 49 / 255, 18 / 255),
        },
        [2] = {
            bg_img = "set_bar_excel12",
            color = Color.New(167 / 255, 113 / 255, 105 / 255),
        }
    }
}

local stage_id_2_title = {
    [1] = {
        bg_img = "set_bar_excel05",
    },
    [2] = {
        bg_img = "set_bar_excel08",
    },
    [3] = {
        bg_img = "set_bar_excel07",
    },
    [4] = {
        bg_img = "set_bar_excel11",
    },
}


local log_event = {

    [1] = "homepage3_help_rank_dan_click",
    [2] = "homepage3_help_rank_rule_click",
    [3] = "homepage3_help_rank_requirements_click",

    [4] = "homepage3_help_rank_dan_click",
    [5] = "homepage3_help_rank_rule_click",
    [6] = "homepage3_help_rank_requirements_click",

    [7] = "homepage3_help_tournament_grand_click",
    [8] = "homepage3_help_tournament_daily_click",
    [9] = "homepage3_help_tournament_custom_click",
}

function M:ctor()
    --self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.childBinders = {}
    for _, panelGo in ipairs(uiElemsBinder.panels) do
        self.childBinders[_] = CommonHelper.GetUIElemBinder(panelGo)
    end
    local stageBinder = self.childBinders[1]
    self.stageBinder = stageBinder
    self.stage_binders = {}
    self.pt_binders = {}
    self.stage_name_binders = {}
    self:InitStage(self.stageBinder, self.stage_binders, self.pt_binders, self.stage_name_binders, 4)

    local stage3pBinder = self.childBinders[4]
    self.stage3pBinder = stage3pBinder
    self.stage3p_binders = {}
    self.pt3p_binders = {}
    self.stage3p_name_binders = {}
    self:InitStage(self.stage3pBinder, self.stage3p_binders, self.pt3p_binders, self.stage3p_name_binders, 3)


    local stageTwBinder = self.childBinders[23]
    self.stageTwBinder = stageTwBinder
    self.stagetw_binders = {}
    self.pttw_binders = {}
    self.stagetw_name_binders = {}
    self:InitStage(self.stageTwBinder, self.stagetw_binders, self.pttw_binders, self.stagetw_name_binders, 4,true)

    local grandPrixBinder = self.childBinders[7];
    self.introduceBg_Binder1 = CommonHelper.GetUIElemBinder(grandPrixBinder.introduceBg_1)
    self.introduceBg_Binder2 = CommonHelper.GetUIElemBinder(grandPrixBinder.introduceBg_2)
    self.grandPrixBinder = grandPrixBinder;
end

function M:InitStage(stageBinder, stage_binders, pt_binders, stage_name_binders, player_count,is_tw)
    --stagepanel

    local stage_config = Configuration.stage_config
    for idx, stage_cfg_item in ipairs(stage_config) do

        local go
        if idx == 1 then
            go = stageBinder.content_1
        else
            go = FunctionUtil.newObject(stageBinder.content_1, stageBinder.stageDes)
        end
        local elemsBinder = CommonHelper.GetUIElemBinder(go)
        UIHelper.LoadRankedIcon(elemsBinder.stageImg,idx, player_count,self.uiResLoaderCmptCache,is_tw)
        stage_binders[idx] = elemsBinder
        local init = stage_cfg_item.init
        local upgrage = stage_cfg_item.upgrage
        local is_down = stage_cfg_item.is_down

        if is_tw then
            
            init = stage_cfg_item.initTai
            upgrage =  stage_cfg_item.upgrageTai
            is_down = stage_cfg_item.is_downTai
        else
            if player_count == 3 then
                init = stage_cfg_item.init3
            end

            if player_count == 3 then
                upgrage = stage_cfg_item.upgrage3
            end
            if player_count == 3 then
                is_down = stage_cfg_item.is_down3
            end
        end


        if idx == #stage_config then
            if init == 0 then
                elemsBinder.min.text = "--"
            else
                elemsBinder.min.text = init
            end
            if upgrage == 0 then
                elemsBinder.max.text = "--"
            else
                elemsBinder.max.text = upgrage
            end
        else
            elemsBinder.min.text = init
            elemsBinder.max.text = upgrage
        end

        elemsBinder.select:SetActive(is_down == 1)
        elemsBinder.unselect:SetActive(is_down == 0)
    end

    --pt值
    local prefix = ""
    if is_tw then
        prefix = "tai"
        self:InitRound(1, stageBinder, pt_binders, stage_name_binders, prefix,true)
    else
        if player_count == 3 then
            prefix = 3
        end
        for round = 1, 2 do
            self:InitRound(round, stageBinder, pt_binders, stage_name_binders, prefix)
        end
    end

    if stageBinder.matchProtectPt then
        local matchProtectPtBinder = CommonHelper.GetUIElemBinder(stageBinder.matchProtectPt)
        LocalizationUtil.UpdateUILanguage(matchProtectPtBinder)
    end
    if stageBinder.contentStarTxt then
        if is_tw then
            stageBinder.contentStarTxt.text = i18NStr.TAI_MAHJONG_RANK_HELP_TAB_1_LEGEND
        elseif player_count == 3 then
            stageBinder.contentStarTxt.text = i18NStr.HELP_RANKEDMATCH_TAB_DANPOINTS_TEXT1_LEGEND2
        else
            stageBinder.contentStarTxt.text = i18NStr.HELP_RANKEDMATCH_TAB_DANPOINTS_TEXT1_LEGEND1
        end
    end
end

function M:InitRound(round, stageBinder, pt_binders, stage_name_binders, prefix,is_tw)
    local stage_r_config = nil
    if is_tw then
        stage_r_config = Configuration.stage_r_tw_config
    else
        stage_r_config = Configuration.stage_r_config
    end 

    local stage_id_to_num = {0, 0, 0, 0}
    local round_pt_binders = {}
    pt_binders[round] = round_pt_binders
    for idx, r_cfg_item in ipairs(stage_r_config) do
        if r_cfg_item.round == round then
            if not(r_cfg_item.stage_id == 2 and r_cfg_item.id > 16) then
                local pt_go
                if idx == 1 and round == 1 then
                    pt_go = stageBinder.stage_content
                else
                    pt_go = FunctionUtil.newObject(stageBinder.stage_content, stageBinder.stages)
                end
                local elemsBinder = CommonHelper.GetUIElemBinder(pt_go)
                round_pt_binders[idx] = elemsBinder
                --
                local color_info = stage_id_2_color[r_cfg_item.stage_id]
                for i = 1, 4 do
                    local name = string.format("pos%s_%s", prefix, i)
                    elemsBinder.pts[i].text = r_cfg_item[name]
                    local c_idx = i % 2
                    if c_idx == 0 then
                        c_idx = 2
                    end
                    elemsBinder.pts[i].color = color_info[c_idx].color
                    elemsBinder.bgs[i].sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Set, color_info[c_idx].bg_img)
                end
                stage_id_to_num[r_cfg_item.stage_id] = stage_id_to_num[r_cfg_item.stage_id] + 1
                elemsBinder.stage_name.text = i18NStr["STAGE_NAME_" .. r_cfg_item.id]
                elemsBinder.stage_name.color = color_info[2].color

                elemsBinder.item_1.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Set, color_info[2].bg_img)
            end
        end
    end
    local round_stage_name_binders = {}
    stage_name_binders[round] = round_stage_name_binders

    if is_tw then
       local go = stageBinder.stage_name
       local elemsBinder = CommonHelper.GetUIElemBinder(go)
       elemsBinder.text.text = i18NStr.TAI_MAHJONG_RANK_TYPE_1
       local color_info = stage_id_2_title[1]
       elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Set, color_info.bg_img)
       elemsBinder.trans.sizeDelta = Vector2.New(170, 39 * stage_id_to_num[1])
       round_stage_name_binders[1] = elemsBinder
    else

        for i = 1, 4 do
            local go
            if i == 1 and round == 1 then
                go = stageBinder.stage_name
            else
                go = FunctionUtil.newObject(stageBinder.stage_name, stageBinder.stage_name.transform.parent)
            end
            local elemsBinder = CommonHelper.GetUIElemBinder(go)
            elemsBinder.text.text = i18NStr["RULE_STATE_TYPE_"..i]
            --
            local color_info = stage_id_2_title[i]
            elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Set, color_info.bg_img)
            elemsBinder.trans.sizeDelta = Vector2.New(170, 39 * stage_id_to_num[i])
            round_stage_name_binders[i] = elemsBinder
        end
    end
end

function M:UpdateStageLan(stageBinder, pt_binders, player_count, round, stage_name_binders,is_tw)
    local suffix = ""

    if is_tw then
        stageBinder.contentTxt.text = i18NStr.TAI_MAHJONG_RANK_HELP_TAB_1_TEXT
        stageBinder.contentStarTxt.text = i18NStr.TAI_MAHJONG_RANK_HELP_TAB_1_LEGEND
    else
        if player_count == 3 then
            suffix = "_3P"
        else
            suffix = "_4P"
        end
        stageBinder.contentTxt.text = i18NStr["HELP_RANKEDMATCH_TAB_DANPOINTS_TEXT1"]
        stageBinder.contentTxt2.text = i18NStr["HELP_RANKEDMATCH_TAB_DANPOINTS_TEXT2"]
        stageBinder.contentTxt3.text = i18NStr["HELP_RANKEDMATCH_TAB_DANPOINTS_TEXT3"..suffix]
        local stage_r_config = Configuration.stage_r_config
        local round_pt_binders = pt_binders[round]
    
        for idx, r_cfg_item in ipairs(stage_r_config) do
            if r_cfg_item.round == round then
                if not(r_cfg_item.stage_id == 2 and r_cfg_item.id > 16) then
                    local elemsBinder = round_pt_binders[idx]
                    elemsBinder.stage_name.text = i18NStr["STAGE_NAME_" .. r_cfg_item.id]
                end
            end
        end
        local isEnglish = LocalizationUtil.GetLanguage() == LanguageType.English
        local round_stage_name_binders = stage_name_binders[round]
        for i = 1, 4 do
            local elemsBinder = round_stage_name_binders[i]
            if isEnglish then
                elemsBinder.text.text = string.format("%s · \n%s", i18NStr["RULE_STATE_TYPE_"..i], i18NStr["RULE_ROUND_"..round])
            else
                elemsBinder.text.text = string.format("%s · %s", i18NStr["RULE_STATE_TYPE_"..i], i18NStr["RULE_ROUND_"..round])
            end
        end
    end
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    for round = 1, 2 do
        self:UpdateStageLan(self.stageBinder, self.pt_binders, 4, round, self.stage_name_binders)
        self:UpdateStageLan(self.stage3pBinder, self.pt3p_binders, 3, round, self.stage3p_name_binders)
    end

    self:UpdateStageLan(self.stageTwBinder, self.pttw_binders, 4, 1, self.stagetw_name_binders,true)
    self.childBinders[8].contentTxt.text = i18NStr["HELP_TOURNAMENT_TAB1_TEXT1"]
    self.childBinders[8].contentTxt2.text = i18NStr["HELP_TOURNAMENT_TAB1_TEXT2"]
    self.childBinders[8].contentTxt3.text = i18NStr["HELP_TOURNAMENT_TAB1_TEXT3"]
    self.childBinders[10].contentTxt.text = i18NStr["FRIEND_ROOM_RULE_TEXT_1"]
    local eventStr = UIHelper.CreateEventKey("game_rules");
    CommonHelper.GameFlowLog(eventStr);
    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewScoring)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.select_idx = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnTabChange(idx, pre_select_idx)
    if not self.uiElemsBinder then
        return
    end
    self.select_idx = idx
    for i = 1,#self.uiElemsBinder.panels do
        if idx ~= i then
            self.uiElemsBinder.panels[i]:SetActive(false)
        end
    end

    self.uiElemsBinder.panels[idx]:SetActive(true)
    local log_ev =log_event[idx]
    if log_ev then
        CommonHelper.GameFlowLog(log_ev)
    end
end

function M:UpdateRoleCharingRuleLanguage(index)
    if nil == self.childBinders then
        return
    end
    if self.childBinders[index] == nil then
        return
    end
    local stagePtBinder = CommonHelper.GetUIElemBinder(self.childBinders[index].stagePtBinder)
    local stagePt2Binder = CommonHelper.GetUIElemBinder(self.childBinders[index].stagePt2Binder)
    LocalizationUtil.UpdateUILanguage(stagePtBinder)
    LocalizationUtil.UpdateUILanguage(stagePt2Binder)
    for index,txt in pairs(stagePtBinder.title_lantext) do
        txt.text = string.format(i18NStr.ROLE_FAVORITE_STAGE,index)
    end
    for index,txt in pairs(stagePt2Binder.title_lantext) do
        txt.text = string.format(i18NStr.ROLE_FAVORITE_STAGE,index)
    end
end

function M:UpdateLanguage()
    for i,v in pairs(self.childBinders) do
        LocalizationUtil.UpdateUILanguage(v)
    end
    LocalizationUtil.UpdateUILanguage(self.introduceBg_Binder1);
    LocalizationUtil.UpdateUILanguage(self.introduceBg_Binder2);
    self:UpdateRoleCharingRuleLanguage(13)
    self:UpdateRoleCharingRuleLanguage(15)
    --LocalizationUtil.UpdateUILanguage(self.stageBinder)
    --LocalizationUtil.UpdateUILanguage(self.stage3pBinder)
    -- if self.select_idx ~= nil then
    --     self.uiElemsBinder.contentTxt.text = i18NStr["SET_GAME_RULE_" .. self.select_idx]
    -- end
    --self.tab_comp:UpdateName({i18NStr.GAMERULE_TAB_DUANWEI, i18NStr.PERSONAL_TAB_MATCH, i18NStr.PERSONAL_TAB_FRIEND, i18NStr.GAMERULE_TAB_DUANWEI_3P})
end

return M
