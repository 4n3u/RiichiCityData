
local M = class()
local SkipNum = 20000
--表现配置
local actionCfg = {
    [EMjActionType.ActionCheck + SkipNum] = { --全跳过
        name = "ai_study_review_ai_pass",  
        iconstate = 2, --1有背景，2没背景
        card = 0,
    },
    [EMjActionType.ActionOutCard] = {  --出牌
        name = "ai_study_review_ai_discard",
        iconstate = 2, --1有背景，2没背景
        card = 1,
    },
    [EMjActionType.ActionZuoChi] = { --左吃
        name = "ai_study_chi",
        iconstate = 1,
        icon = "righ_chi",
        card = 2,
    },
    [EMjActionType.ActionZhongChi] = { --中吃
        name = "ai_study_chi",
        iconstate = 1,
        icon = "righ_chi",
        card = 2,
    },
    [EMjActionType.ActionYouChi] = { --右吃
        name = "ai_study_chi",
        iconstate = 1,
        icon = "righ_chi",
        card = 2,
    },
    [EMjActionType.ActionPeng] = { --碰
        name = "ai_study_peng",
        iconstate = 1,
        icon = "righ_pon",
        card = 2,
    },
    [EMjActionType.ActionMingGang] = { --明杠
        name = "ai_study_gang",
        iconstate = 1,
        icon = "righ_kan",
        card = 1,
    },
    [EMjActionType.ActionAnGang] = { --暗杠
        name = "ai_study_gang",
        iconstate = 1,
        icon = "righ_kan",
        card = 1,
    },
    [EMjActionType.ActionBuGang] = { --补杠
        name = "ai_study_gang",
        iconstate = 1,
        icon = "righ_kan",
        card = 1,
    },
    [EMjActionType.ActionLiZhi] = { --立直
        name = "ai_study_overview_title1_table_riichi",
        iconstate = 2,
        card = 0,
    },
    [EMjActionType.ActionZiMo] = { --自摸
        name = "ai_study_overview_title1_table_Tsumo",
        iconstate = 2,
        card = 1,
    },
    [EMjActionType.ActionChiHu] = { --荣和
        name = "ai_study_overview_title1_table_ron",
        iconstate = 2,
        card = 1,
    },
    [EMjActionType.ActionEndGame] = { --流局
        name = "ai_study_overview_title1_table_ryuukyoku",
        iconstate = 2,
        card = 0,
    },
    [EMjActionType.ActionPullNorth] = { --拔北
        name = "study_lexicon_title_dictionary_9",
        iconstate = 1,
        icon = "righ_kita",
        card = 1,
    },
    ----Other Action-------

    [EMjActionType.ActionZuoChi + SkipNum] = {
        skip = true,
        name = "ai_study_review_ai_pass",
        iconstate = 2,
        card = 0,
    },
    [EMjActionType.ActionYouChi + SkipNum] = {
        skip = true,
        name = "ai_study_review_ai_pass",
        iconstate = 2,
        card = 0,
    },
    [EMjActionType.ActionZhongChi + SkipNum] = {
        skip = true,
        name = "ai_study_review_ai_pass",
        iconstate = 2,
        card = 0,
    },
    [EMjActionType.ActionPeng + SkipNum] = {
        skip = true,
        name = "ai_study_review_ai_pass",
        iconstate = 2,
        card = 0,
    },
    [EMjActionType.ActionAnGang + SkipNum] = {
        skip = true,
        name = "ai_study_review_ai_pass",
        iconstate = 2,
        card = 0,
    },
    [EMjActionType.ActionMingGang + SkipNum] = {
        skip = true,
        name = "ai_study_review_ai_pass",
        iconstate = 2,
        card = 0,
    },
    [EMjActionType.ActionBuGang + SkipNum] = {
        skip = true,
        name = "ai_study_review_ai_pass",
        iconstate = 2,
        card = 0,
    },
    [EMjActionType.ActionChiHu + SkipNum] = {
        skip = true,
        name = "ai_study_review_ai_pass",
        iconstate = 2,
        card = 0,
    },
    [EMjActionType.ActionZiMo + SkipNum] = {
        skip = true,
        name = "ai_study_review_ai_pass",
        iconstate = 2,
        card = 0,
    },
    [EMjActionType.ActionLiZhi + SkipNum ] = { --1000跳过立直
        skip = true,
        name = "ai_study_review_ai_pass",
        iconstate = 2,
        card = 0,
    },

}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.cur_action           = nil
    self.card_face_id         = 26001
    self.cache_data           = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    
end

function M:InitEvent()
    
end

function M:SetCardFaceId(id)
    self.card_face_id = id
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetCurActionType()
    return self.cur_action
end

function M:UpdateLanguage()
    if self.cache_data then
        self:SetAction(self.cache_data.action_type,self.cache_data.skip,self.cache_data.flags)
    end
end

function M:Destroy()

end

-----------------------------------ACTION-----------------------

function M:SetAction(action_type,skip,flags)

    local elemsBinder = self.elemsBinder
    if action_type == nil then
        --重置
        self.cache_data = nil
        for k,go in pairs(elemsBinder.cards or {}) do
            go:SetActive(false)
        end
        elemsBinder.skip:SetActive(false)
        elemsBinder.action:SetActive(false)
        elemsBinder.actionNoBg:SetActive(true)
        elemsBinder.actionNameNoBg.text = "--"
        return
    end
    self.cache_data = {action_type = action_type,skip = skip,flags = flags}
    if skip then
        action_type = action_type + SkipNum
    end
    
    self.cur_action = action_type

    local act_cfg = actionCfg[action_type]
    if act_cfg == nil then
        return
    end
    elemsBinder.skip:SetActive(false)
    -- elemsBinder.skipName.text = i18NStr.ai_study_review_ai_pass

    local lan_name = i18NStr[act_cfg.name] and i18NStr[act_cfg.name] or act_cfg.name

    if act_cfg.iconstate == 1 then
        elemsBinder.actionNoBg:SetActive(false)
        elemsBinder.action:SetActive(true)
        elemsBinder.actionName.text = ""
        local lan_spr = LocalizationUtil.GetLanSprite(act_cfg.icon,"LogAnalyze", self.uiResLoaderCmptCache)
        elemsBinder.actionIcon.sprite = lan_spr
    else
        elemsBinder.actionNoBg:SetActive(true)
        elemsBinder.action:SetActive(false)
        elemsBinder.actionNameNoBg.text = lan_name
    end

    --显示牌
    for k,go in pairs(elemsBinder.cards or {}) do
        if k <= act_cfg.card then
            go:SetActive(true)
            local flag = flags[k]
            if flag then
                local ele = CommonHelper.GetUIElemBinder(go)
                local path = EnumDefine.AtlasName.Cards.."/card_"..self.card_face_id
                --白？
                if GameHelper.IsBaiBan(flag) then
                    ele.flag.gameObject:SetActive(false)
                else
                    ele.flag.gameObject:SetActive(true)
                    ele.flag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path, GameHelper.GetTexNameByFlag(flag))
                end
            else
                go:SetActive(false)
            end
           
        else
            go:SetActive(false)
        end
    end
end

function M:Reset()

end

return M