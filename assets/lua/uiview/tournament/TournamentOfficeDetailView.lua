--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/10/28 12:11:13
    Comment: 官方赛详情界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local multi_toggle_colors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(210 / 255, 202 / 255, 1)
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.topcurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, uiElemsBinder.rTPanel)
    self.tab_list_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 1, nil, self.OnTabChange, self)
    self.panel_binders = {}
    for idx, go in ipairs(uiElemsBinder.tab_roots) do
        self.panel_binders[idx] = CommonHelper.GetUIElemBinder(go)
    end
    local awardBinder = self.panel_binders[2]
    self.award_list_view = SimpleListView.new(awardBinder.content, awardBinder.item, self.OnInitAwardItem, self.OnUpdateAwardItem, self)
    self.show_scene_anim = false
end

function M:OnShow(office_match_info, is_auto_sign)
    --self.timerTable = TimerTable.new()
    self.topcurrencyView:Show()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    self.office_match_info = office_match_info
    self:OnTabChange(1)
    self:UpdateRulePanel()
    self:UpdateAwardPanel()
    self.is_recv_sign_office = false
    self.uiElemsBinder.ignoreMask:SetActive(false)

    self.show_scene_anim = false -- self.matchModel:GetShowOfficeMatchingScene()


    if is_auto_sign then
        self:OnClickSignBtn()
    else
        --开始异步加载3d场景资源
        if self.preloading_scene_info ~= nil then
            LoadingSceneHelper.StopPreLoadScene(self.preloading_scene_info)
            self.preloading_scene_info = nil
        end
        --判断是否有必要播放场景动画
        if self.show_scene_anim then
            self.preloading_scene_info = LoadingSceneHelper.PreLoadScene(SceneType.TournamentMatchingResult, self.OnPreloadSceneFinish, self)
        else
            --直接进入游戏
            -- self:EnterGameTable()
        end 
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    local ruleBinder = self.panel_binders[1]
    UITools.AddSelfButtonClick(self, ruleBinder.signUpBtn, self.OnClickSignBtn)
    UITools.AddSelfClickHandle(self, ruleBinder.costIcon.gameObject, self.OnClickCostIcon)

    Event.AddSelfListener(self, NetEvt.signOfficialMatch, self.OnSignOfficeMatch)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnS2CCMDEnterRoom)

    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnLevelLoaded)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:UnloadMatchingScene()
    self:StopStartMatchingTimer()
    self.is_receive_enter_room = nil
    if self.preloading_scene_info ~= nil then
        LoadingSceneHelper.StopPreLoadScene(self.preloading_scene_info)
        self.preloading_scene_info = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickSignBtn(go)
    if self.is_recv_sign_office then
        return
    end
    --检测报名费用是否足够
    local signItemID = self.office_match_info.signItemID
    if signItemID ~= nil and signItemID ~= 0 then
        local has_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(signItemID)
        if has_num ~= nil and has_num < self.office_match_info.signItemNum then
            --弹框显示
            CommonHelper.JumpBuyItem(signItemID, function() end)
            return
        end
    end
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    local matchStatus,time = matchModel:GetGrandPrixSignStartWarning();
    if matchStatus then--如果正在大奖赛匹配
        local d,h,m,s = DateUtil.TimeToDMS(time);
        local desc = string.format(i18NStr.GRAND_PRIX_BUTTON_TIPS_5,i18NStr.GRAND_PRIX_TAB_2,m,s);
        UIHelper.ShowView(UIViewDef.CommonConfirm,desc,function ( ... )
            GameModules.ModelMgr:GetModel(EModelType.Broadcast):ClearOfficeMatchingChangeData()
            self.matchModel:signOfficialMatch(self.office_match_info.officialID, false)
        end);
    else
        GameModules.ModelMgr:GetModel(EModelType.Broadcast):ClearOfficeMatchingChangeData()
        self.matchModel:signOfficialMatch(self.office_match_info.officialID, false)
    end

end

function M:PlayViewCloseAnim()
end

function M:OnClickClose()
    if self.is_recv_sign_office then
        return
    end
    self.uiElemsBinder.animRoot:Play("TournamentOfficeDetailPanel(Close)")
    self:DelayClose(0.5)
end

function M:OnTabChange(idx, pre_idx)
    local uiElemsBinder = self.uiElemsBinder
    if self.select_tab_idx ~= nil then
        uiElemsBinder.tab_roots[self.select_tab_idx]:SetActive(false)
    end

    self.select_tab_idx = idx
    uiElemsBinder.tab_roots[idx]:SetActive(true)
end

function M:OnClickCostIcon(go)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = self.office_match_info.signItemID}, go.transform.position)
end

function M:OnClickAwardIcon(go, item_info, idx)
    UIHelper.ShowView(UIViewDef.ItemTips, item_info.data.awardList[idx], go.transform.position)
end

function M:OnInitAwardItem(item_info)
    local elemsBinder = item_info.elemsBinder
    for _, awardGo in ipairs(elemsBinder.award_list) do
        local awardBinder = CommonHelper.GetUIElemBinder(awardGo)
        UITools.AddSelfClickHandle(self, awardBinder.icon.gameObject, self.OnClickAwardIcon, item_info, _)
    end
end
local rank_to_icon = {
    [1] = "tournament_ion_piao_1st",
    [2] = "tournament_ion_piao_2nd",
    [3] = "tournament_ion_piao_3rd"
}
function M:OnUpdateAwardItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local item_config = Configuration.item_config
    for _, awardGo in ipairs(elemsBinder.award_list) do
        if data.awardList[_] ~= nil then
            awardGo:SetActive(true)
            local awardBinder = CommonHelper.GetUIElemBinder(awardGo)
            local cfg = item_config[data.awardList[_].itemID]
            awardBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg.icon)
            awardBinder.numTxt.text = data.awardList[_].num
        else
            awardGo:SetActive(false)
        end
    end
    if data_idx <= 3 then
        elemsBinder.rankImg.gameObject:SetActive(true)
        elemsBinder.rankBg:SetActive(false)
        elemsBinder.rankImg.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.TournamentOffice, rank_to_icon[data_idx])
    else
        elemsBinder.rankImg.gameObject:SetActive(false)
        elemsBinder.rankBg:SetActive(true)
        if data.minRank == data.maxRank then
            elemsBinder.rankTxt.text = data.minRank
        else
            elemsBinder.rankTxt.text = string.format("%s-%s", data.minRank, data.maxRank)
        end
    end
end

function M:UpdateRulePanel()
    local ruleBinder = self.panel_binders[1]
    local match_info = self.office_match_info
    local rule = match_info.rule
    -- local qualified_str
    -- for i = 1, match_info.qualifiedNum do
    --     if qualified_str == nil then
    --         qualified_str = tostring(i)
    --     else
    --         qualified_str = qualified_str .. "&" .. i
    --     end
    -- end
    ruleBinder.joinCountName.text = i18NStr.TOURNAMENT_OFFICE_RULE_1
    ruleBinder.joinCountTxt.text = string.format(i18NStr.TOURNAMENT_OFFICE_RULE_1_1, match_info.matchJoinNum)

    ruleBinder.costName.text = i18NStr.TOURNAMENT_OFFICE_RULE_2
    --ruleBinder.costTxt.text = string.format(i18NStr.TOURNAMENT_OFFICE_RULE_2_1, i18NStr["item_name_"..match_info.signItemID], match_info.signItemNum)
    ruleBinder.costTxt.text = "x" .. match_info.signItemNum
    ruleBinder.costIcon.sprite = UIHelper.LoadCostIcon(match_info.signItemID, self.uiResLoaderCmptCache)

    ruleBinder.matchDetailName.text = i18NStr.TOURNAMENT_OFFICE_RULE_3
    ruleBinder.matchDetail.text = string.format(i18NStr.TOURNAMENT_OFFICE_RULE_3_1, match_info.matchStage, match_info.qualifiedNum)

    local oper_str = string.format("%s+%s", rule.operFixedTime, rule.operVarTime)
    local rule_4
    if self.office_match_info.rule.playerCount == 3 then
        rule_4 = string.format(i18NStr.TOURNAMENT_OFFICE_RULE_4_3, oper_str)
    else
        rule_4 = string.format(i18NStr.TOURNAMENT_OFFICE_RULE_4_4, oper_str)
    end
    --local rule_4 = string.format(i18NStr.TOURNAMENT_OFFICE_RULE_4, oper_str)
    ruleBinder.playDesName.text = i18NStr.TOURNAMENT_OFFICE_RULE_4
    ruleBinder.playDes.text = rule_4
    ruleBinder.signUpBtnTxt.text = i18NStr.TOURNAMENT_OFFICE_RULE_SIGNUP
end

function M:UpdateAwardPanel()
    local awardBinder = self.panel_binders[2]
    self.award_list_view:UpdateListData(self.office_match_info.rankAwardList)
end

function M:StopStartMatchingTimer()
    if self.start_matching_timer ~= nil then
        self.start_matching_timer:Stop()
        self.start_matching_timer = nil
    end
    if self.chagne_bgm_timer ~= nil then
        self.chagne_bgm_timer:Stop()
        self.chagne_bgm_timer = nil
    end
    if self.delay_change_bgm_timer ~= nil then
        self.delay_change_bgm_timer:Stop()
        self.delay_change_bgm_timer = nil
    end
end

function M:UnloadMatchingScene()
    if self.is_load_scene then
        self.is_load_scene = nil
        UnityEngine.RenderSettings.ambientLight = Color.New(1, 1, 1, 1)
        local scene = csharp.SceneManager.GetSceneByName(SceneType.TournamentMatchingResult)
        if not FunctionUtil.IsNil(scene) then
            csharp.SceneManager.UnloadSceneAsync(scene)
        end
    end
end

function M:EnterGameTable()

    self:UnloadMatchingScene()
    --进入匹配界面
   if self.office_match_info.rule.playerCount == 3 then
       UIHelper.ShowView(UIViewDef.OfficeMatching3P, self.office_match_info, true, self.is_receive_enter_room)
   else
       UIHelper.ShowView(UIViewDef.OfficeMatching, self.office_match_info, true, self.is_receive_enter_room)
   end
   self:Close()
   --恢復到大廳音效
   --GameModules.ModelMgr:GetModel(EModelType.Bagpack):PlayHallBGM()
   local bgm_res = EnumDefine.SoundName.BGMatch
   if not SoundManager.IsPlayBgMusic(bgm_res) then
       SoundManager.PlayBgMusic(bgm_res)
   end
end


function M:Show3DScene()
    self:StopStartMatchingTimer()
    self.start_matching_timer = Timer.New(function()
       self:EnterGameTable()
    end, 4.3, 1, true)
    self.start_matching_timer:Start()

    --加载场景,播放场景动画
    self.is_load_scene = true
    UnityEngine.RenderSettings.ambientLight = Color.New(0, 0, 0, 1)
    local LoadSceneMode = typeof("UnityEngine.SceneManagement.LoadSceneMode")
    local Additive = System.Enum.ToObject(LoadSceneMode, 1)
    LoadingSceneHelper.LoadPreview(SceneType.TournamentMatchingResult,Additive) 
    self.matchModel:SetShowOfficeMatchingScene(false)
    local ruleBinder = self.panel_binders[1]
    ruleBinder.signUpBtn.gameObject:SetActive(false)
    self.uiElemsBinder.rTPanel:SetActive(false)
end

function M:OnSignOfficeMatch(rsp_data, req_data)
    if req_data.isCancel then
        self:Close()
        return
    end
    self.is_recv_sign_office = true
    self.uiElemsBinder.ignoreMask:SetActive(true)

    if self.show_scene_anim then
        if self.preloading_scene_info == nil then
            self:Show3DScene()
        else
            --等异步场景加载完成
        end
    else
        self.start_matching_timer = Timer.New(function()
            self:EnterGameTable()
        end, 0.1, 1, true)
        self.start_matching_timer:Start() 
    end
end

function M:OnS2CCMDEnterRoom()
    self.is_receive_enter_room = true
end

function M:OnLevelLoaded(scene_name)
    if scene_name == SceneType.TournamentMatchingResult then
        SoundManager.PlayWithPath(EResType.Audios_tournament, "matching_scene_bg", SoundType.back)
    end
end

function M:OnPreloadSceneFinish()
    --预加载完成
    self.preloading_scene_info = nil
    if self.is_recv_sign_office then
        self:Show3DScene()
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    for _, binder in ipairs(self.panel_binders) do
        LocalizationUtil.UpdateUILanguage(binder, self.uiResLoaderCmptCache)
    end
    local tab_names = {i18NStr.TOURNAMENT_OFFICE_TAB_RULE, i18NStr.TOURNAMENT_OFFICE_TAB_AWARD}
    self.tab_list_comp:UpdateName(tab_names)
    if self.IsShow then
        self:UpdateRulePanel()
    end
    --uiElemsBinder.createBuildTxt.text = i18NStr.TOURNAMENT_OFFICE_ENTER_BUILD
end

return M
