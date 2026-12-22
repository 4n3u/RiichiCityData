--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/7/27 13:08:53
    Comment: 匹配界面的介绍框
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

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

function M:ctor()
end

function M:OnInit(viewGo)

    local uiElemsBinder = self.uiElemsBinder
    self.stageBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.stagePt)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.stage_name_binders = {} 
    self.stage_binders = {}
    self.pt_binders = {}
    self.is_tw = false
end

function M:OnShow(cfg, player_count,is_tw)

    local uiElemsBinder = self.uiElemsBinder
    self.is_tw = is_tw
    --半庄
    if is_tw then
        uiElemsBinder.titleTxt.text = i18NStr.TAI_MAHJONG_RANK_MATCH1_TITLE
        uiElemsBinder.contentText.text = i18NStr.TAI_MAHJONG_RANK_MATCH1_TEXT
        self:CreateTable(1,player_count,is_tw)
        uiElemsBinder.titleText3.gameObject:SetActive(true)
        uiElemsBinder.titleText4.gameObject:SetActive(true)
        uiElemsBinder.layout3:SetActive(true)
        uiElemsBinder.titleText3.text = i18NStr.TAI_MAHJONG_RANK_HELP_TAB_1_SUBTITLE_2
        uiElemsBinder.titleText4.text = i18NStr.TAI_MAHJONG_RANK_MATCH1_TITLE_1
        uiElemsBinder.contentText3.text = i18NStr.TAI_MAHJONG_RANK_HELP_TAB_1_TEXT_2
    else

        local round_name = ""
        if cfg.round == 2 then
            round_name = "_round2"
        end
        local suffix = ""
        if player_count == 3 then
            suffix = "_3"
        end

        uiElemsBinder.contentText.text = i18NStr["ranked_rules_" .. cfg.stageType .. suffix .. round_name]
        local playcount = i18NStr["MATCHING_VIEW_PLYAER_" ..player_count]
        local stage = i18NStr["MATCHING_VIEW_STATE_TYPE_" .. cfg.stageType]
        for i,go in pairs(self.uiElemsBinder.matchProtectList) do
            go:SetActive(cfg.stageType == 3 and player_count == 4)
        end
        for i,go in pairs(self.uiElemsBinder.matchProtectList3P) do
            go:SetActive(cfg.stageType == 3 and player_count == 3)
        end
        uiElemsBinder.titleTxt.text = playcount..stage
        self:CreateTable(cfg.stageType,player_count,is_tw)
    end


end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.maskEvent, self.OnClickClose)
    
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:CreateTable(stageType,player_count,is_tw)
    local prefix = ""
    if is_tw then
        prefix = "tai"
        self:InitRound(stageType,1,self.stageBinder,self.pt_binders,self.stage_name_binders,prefix,is_tw)
    else
        if player_count == 3 then
            prefix = 3
        end
        for round = 1,2 do
            self:InitRound(stageType,round,self.stageBinder,self.pt_binders,self.stage_name_binders,prefix)
        end
    end
 
end

function M:InitRound(stageType,round, stageBinder, pt_binders, stage_name_binders, prefix,is_tw)
    local stage_r_config = Configuration.stage_r_config
    if is_tw then
        stage_r_config = Configuration.stage_r_tw_config
    end
    local stage_id_to_num = {0, 0, 0, 0}
    local round_pt_binders = {}
    pt_binders[round] = round_pt_binders


    for idx, r_cfg_item in ipairs(stage_r_config) do
        if r_cfg_item.round == round  and stageType == r_cfg_item.stage_id  then
            if not(r_cfg_item.stage_id == 2 and r_cfg_item.id > 16) then
                local pt_go = FunctionUtil.newObject(stageBinder.stage_content, stageBinder.stages)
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
    local go = FunctionUtil.newObject(stageBinder.stage_name, stageBinder.stage_name.transform.parent)
    local elemsBinder = CommonHelper.GetUIElemBinder(go)
    if is_tw then
        elemsBinder.text.text = i18NStr.TAI_MAHJONG_RANK_TYPE_1
    else
        elemsBinder.text.text = string.format("%s · %s", i18NStr["RULE_STATE_TYPE_"..stageType], i18NStr["RULE_ROUND_"..round])
    end
  
    local color_info = stage_id_2_title[stageType]
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Set, color_info.bg_img)
    elemsBinder.trans.sizeDelta = Vector2.New(170, 39 * stage_id_to_num[stageType])
    round_stage_name_binders[stageType] = elemsBinder

    
end


function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local stageBinder =  self.stageBinder
    LocalizationUtil.UpdateUILanguage(stageBinder)
    if self.uiElemsBinder.matchProtectPt then
        local matchProtectPtBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.matchProtectPt)
        LocalizationUtil.UpdateUILanguage(matchProtectPtBinder)
    end
    if self.uiElemsBinder.matchProtectPt3P then
        local matchProtectPtBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.matchProtectPt3P)
        LocalizationUtil.UpdateUILanguage(matchProtectPtBinder)
    end
end

return M
