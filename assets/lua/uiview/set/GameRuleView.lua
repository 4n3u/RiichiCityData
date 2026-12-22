--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/17 19:31:27
    Comment: 游戏规则
]]
  local TimerTable = require "Common/TimerTable"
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
            color = Color.New(46 / 255, 39 / 255, 136 / 255),
        },
        [2] = {
            bg_img = "set_bar_excel06",
            color = Color.New(122 / 255, 135 / 255, 187 / 255),
        }
    },
    [2] = {
        [1] = {
            bg_img = "set_bar_excel08",
            color = Color.New(46 / 255, 39 / 255, 136 / 255),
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

    local grandPrixBinder = self.childBinders[5];
    self.introduceBg_Binder1 = CommonHelper.GetUIElemBinder(grandPrixBinder.introduceBg_1) 
    self.introduceBg_Binder2 = CommonHelper.GetUIElemBinder(grandPrixBinder.introduceBg_2) 
    -- grandPrixBinder.contentSize.enabled = false;
    -- grandPrixBinder.introduceBgContentSize.enabled = false;
    self.grandPrixBinder = grandPrixBinder;

    self.TimerTable = TimerTable.new();
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.tab_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 1, tab_clolors, self.OnTabChange, self)
end

function M:InitStage(stageBinder, stage_binders, pt_binders, stage_name_binders, player_count)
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
        elemsBinder.stageImg.sprite = self.uiResLoaderCmptCache:LoadRankedIcon(idx, player_count)
        stage_binders[idx] = elemsBinder
        local init = stage_cfg_item.init
        if player_count == 3 then
            init = stage_cfg_item.init3
        end
        local upgrage = stage_cfg_item.upgrage
        if player_count == 3 then
            upgrage = stage_cfg_item.upgrage3
        end
        local is_down = stage_cfg_item.is_down
        if player_count == 3 then
            is_down = stage_cfg_item.is_down3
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
    if player_count == 3 then
        prefix = 3
    end
    for round = 1, 2 do
        self:InitRound(round, stageBinder, pt_binders, stage_name_binders, prefix)
    end
end

function M:InitRound(round, stageBinder, pt_binders, stage_name_binders, prefix)
    local stage_r_config = Configuration.stage_r_config
    local stage_id_to_num = {0, 0, 0, 0}
    local round_pt_binders = {}
    pt_binders[round] = round_pt_binders
    for idx, r_cfg_item in ipairs(stage_r_config) do
        if r_cfg_item.round == round then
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
               local c_idx = i % 2 + 1
               elemsBinder.pts[i].color = color_info[c_idx].color
               elemsBinder.bgs[i].sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Set, color_info[c_idx].bg_img)
            end
            stage_id_to_num[r_cfg_item.stage_id] = stage_id_to_num[r_cfg_item.stage_id] + 1
            elemsBinder.stage_name.text = i18NStr["STAGE_NAME_" .. r_cfg_item.id]
            elemsBinder.stage_name.color = color_info[2].color
            
            elemsBinder.item_1.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Set, color_info[2].bg_img)
        end
    end
    local round_stage_name_binders = {}
    stage_name_binders[round] = round_stage_name_binders
    for i = 1, 4 do
        --local trans = stageBinder.stage_trans[i]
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

function M:UpdateStageLan(stageBinder, pt_binders, player_count, round, stage_name_binders)
    local suffix = ""
    if player_count == 3 then
        suffix = "_3"
    end
    stageBinder.contentTxt.text = i18NStr["SET_GAME_RULE_1"..suffix]
    stageBinder.contentTxt2.text = i18NStr["SET_STAGE_DES_2"..suffix]
    stageBinder.contentTxt3.text = i18NStr["SET_STAGE_DES_3"..suffix]
    local stage_r_config = Configuration.stage_r_config
    local round_pt_binders = pt_binders[round]

    for idx, r_cfg_item in ipairs(stage_r_config) do
        if r_cfg_item.round == round then
            local elemsBinder = round_pt_binders[idx]
            elemsBinder.stage_name.text = i18NStr["STAGE_NAME_" .. r_cfg_item.id]
        end
    end

    local round_stage_name_binders = stage_name_binders[round]
    for i = 1, 4 do
        local elemsBinder = round_stage_name_binders[i]
        --elemsBinder.text.text = i18NStr["RULE_STATE_TYPE_"..i]
        elemsBinder.text.text = string.format("%s · %s", i18NStr["RULE_STATE_TYPE_"..i], i18NStr["RULE_ROUND_"..round])
    end
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    for round = 1, 2 do
        self:UpdateStageLan(self.stageBinder, self.pt_binders, 4, round, self.stage_name_binders)
     self:UpdateStageLan(self.stage3pBinder, self.pt3p_binders, 3, round, self.stage3p_name_binders)
    end
    
    
    self.childBinders[2].contentTxt.text = i18NStr["SET_GAME_RULE_2"]
    self.childBinders[2].contentTxt2.text = i18NStr["SET_GAME_RULE_4"]
    self.childBinders[2].contentTxt3.text = i18NStr["SET_GAME_RULE_5"]

    self.childBinders[3].contentTxt.text = i18NStr["SET_GAME_RULE_3"]
    self:OnTabChange(1)

    local eventStr = UIHelper.CreateEventKey("game_rules");
    CommonHelper.GameFlowLog(eventStr);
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
    self.select_idx = idx
    --self.uiElemsBinder.contentTxt.text = i18NStr["SET_GAME_RULE_" .. self.select_idx]
    local count = #self.uiElemsBinder.panels;
    for i = 1,count do
        if idx ~= i then
            self.uiElemsBinder.panels[i]:SetActive(false)
        end
    end
    self.uiElemsBinder.panels[idx]:SetActive(true)
    -- self.TimerTable:Append(function()
    --     self.grandPrixBinder.contentSize.enabled = true;
    --     self.grandPrixBinder.introduceBgContentSize.enabled = true;
    -- end, 0.1, 1)
    
end

function M:UpdateLanguage()
    for k,v in pairs(self.childBinders) do
        LocalizationUtil.UpdateUILanguage(v)
    end
    LocalizationUtil.UpdateUILanguage(self.introduceBg_Binder1);
    LocalizationUtil.UpdateUILanguage(self.introduceBg_Binder2);
    -- LocalizationUtil.UpdateUILanguage(self.stageBinder)
    -- LocalizationUtil.UpdateUILanguage(self.stage3pBinder)
    -- if self.select_idx ~= nil then
    --     self.uiElemsBinder.contentTxt.text = i18NStr["SET_GAME_RULE_" .. self.select_idx]
    -- end
    self.tab_comp:UpdateName({i18NStr.GAMERULE_TAB_DUANWEI, i18NStr.HELP_TOURNAMENT_TAB1, i18NStr.PERSONAL_TAB_FRIEND, i18NStr.GAMERULE_TAB_DUANWEI_3P, i18NStr.HELP_TOURNAMENT_TAB2})
end

return M
