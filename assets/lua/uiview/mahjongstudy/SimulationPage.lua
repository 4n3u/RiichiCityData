
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local M = class()

local tab_clolors = {
    Color.New(255/255, 255/255, 255/255, 1),
    Color.New(209/255, 225/255, 246/255, 1),
}

local itemcfg = {

    [1] = {
        name = "ai_study_academy_training_easy",
        desc = "ai_study_academy_training_easy_text1",
        suggestion = "ai_study_academy_training_easy_text2",
    },
    [2] = {
        name = "ai_study_academy_training_normal",
        desc = "ai_study_academy_training_normal_text1",
        suggestion = "ai_study_academy_training_normal_text2"
    },
    [3] = {
        name = "ai_study_academy_training_hard",
        desc = "ai_study_academy_training_hard_text1",
        suggestion = "ai_study_academy_training_hard_text2"
    },
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.redDotModel          = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    self.parent = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.matching_tab = nil
    self.select_tab_idx = 1
    self.select_player_count = 4
    self.itemEles = {}
    self.pre_binder = nil
    self.game_data = {}
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self:InitEvent()
    self:Init()
    self:UpdateLanguage()
end

function M:Init()
    local idx = self.mahjongStudyModel:GetCacheSimulationTabIdx(self.my_user_id)
    self.multi_tab:SetSelect(idx)
    self:OnTabChange(idx)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    self.multi_tab = MultiToggleComp.new(elemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)    
    for idx,go in pairs(elemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        local cfg = itemcfg[idx]
        ele.name.text = i18NStr[cfg.name]
        ele.desc.text = i18NStr[cfg.desc]
        ele.info.text = i18NStr[cfg.suggestion]
        table.insert(self.itemEles,ele)
        FunctionUtil.SetKeepAnimatorStateOnDisable(ele.animator,true)
        UITools.AddSelfClickHandle(self, go, self.OnClickMatchItem,idx)
        --
        ele.infoNode1:SetActive(true)
        ele.infoNode2:SetActive(true)
        ele.locked1:SetActive(false)
        ele.locked2:SetActive(false)
        ele.dongImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudySimulation","center_dfzbutton_image")
        UITools.AddSelfClickHandle(self, ele.dongBtn, self.OnClickGameItem,idx,1)
        UITools.AddSelfClickHandle(self, ele.banBtn, self.OnClickGameItem,idx,2)
    end

    Event.AddSelfListener(self, NetEvt.getPracticeRule, self.OnGetPracticeRule)
    
end


function M:SetData(data)
    self.game_data = data
end


function M:SetActive(flag)
    self.go:SetActive(flag)
    if flag then 
        local rule_data = self.mahjongStudyModel:GetCacheRuleData()
        if rule_data == nil then
            self.mahjongStudyModel:getPracticeRule()
        end
    end
end

function M:HideOpeningItem()
    if self.pre_binder then 
        if self.pre_binder.open then
            self.pre_binder.animator:Play("MSMP_MatchItem_close")
            self.pre_binder.animator:Update(9)
            self.pre_binder.open = false
            self.pre_binder = nil
        end
    end
end

function M:GetSelectTabIdx()
    return self.select_tab_idx
end

function M:SetSelectTab(idx)
    self.select_tab_idx = idx
    self:OnTabChange(idx)
end

function M:OnTabChange(idx,pre_idx)
    local old_idx = self.select_tab_idx
    self.select_tab_idx = idx
    self.select_player_count = idx == 1 and 4 or 3
    self:UpdateInfo(self.select_player_count)
    self.mahjongStudyModel:SetCacheSimulationTabIdx(self.my_user_id,idx)
    if old_idx ~= self.select_tab_idx then
        local elemsBinder = self.elemsBinder
        if self.pre_binder then
            self.pre_binder.animator:Play("MSMP_MatchItem_close")
            self.pre_binder.animator:Update(9)
            self.pre_binder.open = false
            self.pre_binder = nil
        end
        elemsBinder.matchList:SetActive(false)
        elemsBinder.matchList:SetActive(true)
        csharp.Util.ForceRebuildLayoutImmediate(elemsBinder.scrollRoot)
    end
end

function M:SetSelectGame(idx)
    self:OnClickMatchItem(nil,idx)
end

function M:OnClickMatchItem(go,idx)
    local elemsBinder = self.elemsBinder
    local ele = self.itemEles[idx]
    --展开
    if ele.open == true then
        ele.open = false
        ele.animator:Play("MSMP_MatchItem_close")
    else
        if self.pre_binder then
            self.pre_binder.animator:Play("MSMP_MatchItem_close")
            self.pre_binder.open = false
        end
        ele.open = true
        ele.animator:Play("MSMP_MatchItem_open")
        self.pre_binder = ele
    end
end

function M:OnClickGameItem(go,game_idx,round_idx)

    local flag = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.WuYiHintSwitch)
    if  flag then
        self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.WuYiHintSwitch,false)
        self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.WuYiHintSwitch})
        UIHelper.ShowView(UIViewDef.GuideWuYiHint, function()
            self:OnClickGameItem(nil,game_idx,round_idx)
        end)
        return
    end

    local log_key_1 = "study_academy_%sp_%s_east"
    local log_key_2 = "study_academy_%sp_%s_south"
    if round_idx == 1 then
        local key = string.format(log_key_1,self.select_player_count,game_idx)
        CommonHelper.GameFlowLog(key)
    else
        local key = string.format(log_key_2,self.select_player_count,game_idx)
        CommonHelper.GameFlowLog(key)
    end

    if game_idx == 3 then
        --困难，打开求学之心
        local cur_data = self.game_data.four
        if self.select_player_count ==  3 then
            cur_data = self.game_data.three
        end
        local send_data = nil
        local level_data = cur_data[game_idx]
        for k,v in pairs(level_data or {}) do
            if v.round == round_idx then
                send_data = v
                break
            end
        end
        if send_data == nil then
          return
        end
        local msg = string.format(i18NStr.ai_study_academy_training_hard_text3,send_data.joinItemNum)
        -- UIHelper.ShowView(UIViewDef.MahjongStudyDifficulty,msg,send_data.joinItemNum,function()
        --     --开始练习
        --   self:StartStudy(game_idx,round_idx)
        -- end)
        self:StartStudy(game_idx,round_idx)
    else
        self:StartStudy(game_idx,round_idx)
    end
end

function M:StartStudy(game_idx,round_idx)
    local cur_data = self.game_data.four
    if self.select_player_count ==  3 then
        cur_data = self.game_data.three
    end
    local send_data = nil
    local level_data = cur_data[game_idx]
    for k,v in pairs(level_data or {}) do
        if v.round == round_idx then
            send_data = v
            break
        end
    end
    if send_data == nil then
        return
    end

    local arg = {
        id = send_data.id,
        count = self.select_player_count,
        round = round_idx,
        level = game_idx,
    }
    
    UIHelper.ShowView(UIViewDef.MahjongStudyCreate,arg,false,true,nil)
    -- self.mahjongStudyModel:startPracticeGame(send_data.id)
    CommonHelper.GameFlowLog("aciton_academy_practicematch")
end

function M:Destroy()

end

function M:UpdateInfo(count)
    if count == 4 then
        for k,ele in pairs(self.itemEles or {}) do
            ele.info1.text = i18NStr.ai_study_academy_training_eastonly
            ele.info2.text = i18NStr.ai_study_academy_training_hanchan
        end
    else
        for k,ele in pairs(self.itemEles or {}) do
            ele.info1.text = i18NStr.ai_study_academy_training_eastonly_3
            ele.info2.text = i18NStr.ai_study_academy_training_hanchan_3
        end
    end
end

function M:OnGetPracticeRule(data,req_data)
    
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    self.multi_tab:UpdateName({i18NStr.MATCHING_VIEW_PLYAER_4,i18NStr.MATCHING_VIEW_PLYAER_3})
    elemsBinder.tipTxt.text = i18NStr.ai_study_academy_training_note
    for k,ele in pairs(self.itemEles or {}) do
        ele.name1.text = i18NStr.MATCHING_VIEW_ROUND_1
        ele.name2.text = i18NStr.MATCHING_VIEW_ROUND_2
        ele.lockedTxt1.text = i18NStr.MATCH_WORKING
        ele.lockedTxt2.text = i18NStr.MATCH_WORKING
    end
end

return M