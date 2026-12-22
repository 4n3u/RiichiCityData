--[[
    Copyright(c) HappyWoods
    Creator     : chase.chen
    Date        : 2023/2/20 12:11:13
    Comment: 大奖赛详情界面
]]
local TimerTable = require "Common/TimerTable"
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

local commonIcon = {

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
    self.signItemBinder = {}
    for k,v in pairs(self.panel_binders[1].costList) do
        self.signItemBinder[k] = CommonHelper.GetUIElemBinder(v);
    end
    local awardBinder = self.panel_binders[3]
    self.award_list_view = SimpleListView.new(awardBinder.content, awardBinder.item, self.OnInitAwardItem, self.OnUpdateAwardItem, self)
    local rankBinder = self.panel_binders[4]
    self.rank_list_view = SimpleListView.new(rankBinder.content, rankBinder.item, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.preRankInfo = nil;
    self.timerTable = TimerTable.new();
    self.is_auto_sign = false;
end

function M:OnShow(match_info,is_auto_sign)
    self.topcurrencyView:Show()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    self.match_info = match_info
    self:OnTabChange(1)
    self.preRankInfo = nil;
    self.is_recv_sign_office = false
    self.uiElemsBinder.ignoreMask:SetActive(false)
    self.timerTable:Append(self.OnMinuteTimer, 1, -1, self)
    self:OnMinuteTimer();
    self.matchModel:readTimingMatch();
    self.is_auto_sign = is_auto_sign;
    --检测是否有役满对局，跳转到排行榜役满周榜的
    GameModules.ModelMgr:GetModel(EModelType.Broadcast):CheckIsYiman()

end

function M:OnMinuteTimer()
    if self.match_info ~= nil then
        local serverTime = CommonHelper.GetCurrSrvTime();
        if serverTime < self.match_info.startTime then--未开赛
            local d,h,m,s = DateUtil.TimeToDMS(self.match_info.startTime);
            local time = string.format(i18NStr.GRAND_PRIX_TEXT_REMAIN_TIME,d,h,m,s);
            self.uiElemsBinder.startTimeDesc.text = i18NStr.GRAND_PRIX_TEXT_16.." <color=#ffb629>"..time.."</color>";
        else
            self:CheckSignUpState();
        end
    end
end


--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    local ruleBinder = self.panel_binders[1]
    UITools.AddSelfButtonClick(self, uiElemsBinder.signUpBtn, self.OnClickSignBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.exitBtn, self.OnClickExitBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.limitPlayersBtn, self.OnClickLimitPlayersBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.signEndBtn, self.OnClickSignEndBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.signFinishEtn, self.OnClickSignFinishEtn)

    UITools.AddSelfClickHandle(self, ruleBinder.costIcon.gameObject, self.OnClickCostIcon)

    Event.AddSelfListener(self, NetEvt.signTimingMatch, self.OnSignTimingMatch)
    Event.AddSelfListener(self, NetEvt.lastTimingRank, self.OnLastTimingRank)
    Event.AddSelfListener(self, NetEvt.readTimingMatch, self.OnReadTimingMatch)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnS2CCMDEnterRoom)
    Event.AddSelfListener(self, NetEvt.cmd_timing_match_going_start, self.OnGrandPrixGoingStart)

    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnLevelLoaded)
    Event.AddSelfListener(self, InternalEvt.updateLiveModelSetting,self.OnUpdateLiveModelSetting)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:UnloadMatchingScene()
    self:StopStartMatchingTimer()
    self.is_receive_enter_room = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
    end
    self.matchModel:readTimingMatch();
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnClickExitBtn( go )
    local tips = i18NStr.GRAND_PRIX_BUTTON_TIPS_3;
    if self.match_info.signTimes > 1 then
        tips = i18NStr.GRAND_PRIX_BUTTON_TIPS_4;
    end
    UIHelper.ShowView(UIViewDef.CommonConfirm,tips,function ( ... )
        self.matchModel:signTimingMatch(self.match_info.officialID, true,0);
    end);
end

function M:OnClickLimitPlayersBtn( go )
   CommonHelper.ShowTips(i18NStr.GRAND_PRIX_BUTTON_TOAST_3);
end
function M:OnClickSignEndBtn( go )
    CommonHelper.ShowTips(i18NStr.GRAND_PRIX_BUTTON_TOAST_4);
end
function M:OnClickSignFinishEtn( go )
    CommonHelper.ShowTips(i18NStr.GRAND_PRIX_BUTTON_5);
end

function M:OnClickSignBtn(go)
    if self.is_recv_sign_office then
        return
    end
    --检测报名费用是否足够
    local enoughIndex = 0;
    for i,v in ipairs(self.match_info.signItemList) do
        local signItemID = v.itemID
        if signItemID ~= nil and signItemID ~= 0 then
            local has_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(signItemID)
            if has_num ~= nil then
                if has_num >= v.num then
                    enoughIndex = i;
                    break;
                end
            end
        end
    end
    if enoughIndex == 0 then
        CommonHelper.JumpBuyItem(self.match_info.signItemList[1].itemID, function() end)
    else
        UIHelper.ShowView(UIViewDef.CommonWithIconConfirm,i18NStr.GRAND_PRIX_BUTTON_TIPS_1,i18NStr.GRAND_PRIX_BUTTON_TIPS_2,self.match_info.signItemList[1],function ( ... )
            self.matchModel:signTimingMatch(self.match_info.officialID, false,self.match_info.signItemList[enoughIndex].itemID,function ( ... )
                self.matchModel:readTimingMatch();
            end);
        end,nil,nil,nil,nil,nil,true);
    end
end

function M:PlayViewCloseAnim()

end

function M:OnClickClose()
    self.uiElemsBinder.animRoot:Play("TournamentOfficeDetailPanel(Close)")
    self:DelayClose(0.5)
end

function M:OnTabChange(idx, pre_idx)
    self:ShowPanel(idx);
end

--检测报名状态
function M:CheckSignUpState( ... )
    self.uiElemsBinder.signUpBtn.gameObject:SetActive(false);
    self.uiElemsBinder.exitBtn.gameObject:SetActive(false);
    self.uiElemsBinder.limitPlayersBtn.gameObject:SetActive(false);
    self.uiElemsBinder.signEndBtn.gameObject:SetActive(false);
    self.uiElemsBinder.signFinishEtn.gameObject:SetActive(false);
    local serverTime = CommonHelper.GetCurrSrvTime();
    if serverTime > self.match_info.startTime then--已开赛
        self.uiElemsBinder.signFinishEtn.gameObject:SetActive(true);
        UITools.GrayGraphics(self.uiElemsBinder.signFinishEtn.gameObject);
        self.uiElemsBinder.startTimeDesc.text = i18NStr.GRAND_PRIX_BUTTON_5;
    else
        local d,h,m,s = DateUtil.TimeToDMS(self.match_info.startTime);
        local time = string.format(i18NStr.GRAND_PRIX_TEXT_REMAIN_TIME,d,h,m,s);
        self.uiElemsBinder.startTimeDesc.text = i18NStr.GRAND_PRIX_TEXT_16.." <color=#ffb629>"..time.."</color>";
        if serverTime < self.match_info.signUpEndTime then--可以报名
            if self.match_info.isSign == true then
                self.uiElemsBinder.exitBtn.gameObject:SetActive(true);
            else
                if self.match_info.matchJoinNum <= self.match_info.signNum then--超过人数限制
                    self.uiElemsBinder.limitPlayersBtn.gameObject:SetActive(true);
                    UITools.GrayGraphics(self.uiElemsBinder.limitPlayersBtn.gameObject);
                else
                    self.uiElemsBinder.signUpBtn.gameObject:SetActive(true);
                end
            end
        else--过了时间不可以报名
            self.uiElemsBinder.signEndBtn.gameObject:SetActive(true);
            UITools.GrayGraphics(self.uiElemsBinder.signEndBtn.gameObject);
        end
    end
    self.uiElemsBinder.signUpState.text = i18NStr.GRAND_PRIX_TEXT_18..(self.match_info.signNum.."/"..self.match_info.matchJoinNum);
end

function M:ShowPanel( idx )
    local uiElemsBinder = self.uiElemsBinder
    if self.select_tab_idx ~= nil then
        uiElemsBinder.tab_roots[self.select_tab_idx]:SetActive(false)
    end
    self.select_tab_idx = idx
    uiElemsBinder.tab_roots[idx]:SetActive(true)
    self:CheckSignUpState();
    if self.select_tab_idx == 1 then--报名
        self:UpdateSignUpPanel()
    elseif self.select_tab_idx == 2 then--规则
        self:UpdateRulePanel()
    elseif self.select_tab_idx == 3 then--奖励
        self:UpdateAwardPanel()
    elseif self.select_tab_idx == 4 then--排名
        if self.preRankInfo == nil then
            self.matchModel:lastTimingRank(self.match_info.officialID);
        else
            self:UpdateRankPanel()
        end
    end
end

function M:OnClickCostIcon(go)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = self.match_info.signItemList[1].itemID}, go.transform.position)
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
    [1] = "grand_icon_first",
    [2] = "grand_icon_second",
    [3] = "grand_icon_third"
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
        elemsBinder.rankImg.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentGrandPrix", rank_to_icon[data_idx])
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

function M:OnClickItem(go, item_info)
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
    if item_info.data.userID == userID then
        --return;
    end
    UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userID,4);
end

function M:OnInitRankItem(item_info)
    local elemsBinder = item_info.elemsBinder;
    UITools.AddSelfClickHandle(self, elemsBinder.item, self.OnClickItem, item_info)
end

function M:OnUpdateRankItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder;
    --item_info.elemsBinder.nickName.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
    local playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,data.userTag,EnumDefine.NameTagLayoutType.Left)
    if data_idx <= 3 then
        elemsBinder.rankImg.gameObject:SetActive(true)
        elemsBinder.rankBg:SetActive(false)
        elemsBinder.rankImg.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentGrandPrix", rank_to_icon[data_idx])
    else
        elemsBinder.rankImg.gameObject:SetActive(false)
        elemsBinder.rankBg:SetActive(true)
        elemsBinder.rankTxt.text = data_idx
    end
    item_info.elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.roleModule, self.uiResLoaderCmptCache);
    CommonHelper.LoadTitle(item_info.elemsBinder.title, data.titleID, self.uiResLoaderCmptCache)
    local frame_id = data.profileFrameId;
    CommonHelper.SetAvatarFrame(frame_id,item_info.elemsBinder.frame,nil,Vector3.New(0.7,0.7,0.7));
end

function M:UpdateSignUpPanel( ... )
    local panel_binder = self.panel_binders[1];
    local date = DateUtil.FormatUnixTime2Date(self.match_info.signUpStartTime);
    local endDate = DateUtil.FormatUnixTime2Date(self.match_info.signUpEndTime);
    
    panel_binder.signTimetTxt.text = string.format(i18NStr.GRAND_PRIX_TEXT_END_TIME,date.month,date.day,date.hour..":"..date.minute,endDate.month,endDate.day,endDate.hour..":"..endDate.minute);
    date = DateUtil.FormatUnixTime2Date(self.match_info.startTime);

    panel_binder.startTimeTxt.text =  string.format(i18NStr.GRAND_PRIX_TEXT_START_TIME,date.month,date.day,date.hour..":"..date.minute);
    for i,v in ipairs(panel_binder.costList) do
        v:SetActive(false);
    end
    local config;
    for i,v in ipairs(self.match_info.signItemList) do
        panel_binder.costList[i]:SetActive(true);
        config = Configuration.item_config[v.itemID];
        self.signItemBinder[i].costIcon.sprite = UIHelper.LoadCostIcon(v.itemID, self.uiResLoaderCmptCache);
        self.signItemBinder[i].costTxt.text = v.num;
    end
end

function M:UpdateRankPanel( ... )
    if self.preRankInfo ~= nil then
        local rankBinder = self.panel_binders[4];
        if #self.preRankInfo <= 0 then
            rankBinder.empty_node:SetActive(true);
        else
            rankBinder.empty_node:SetActive(false);
        end
        self.rank_list_view:UpdateListData(self.preRankInfo)
    end
end

function M:UpdateRulePanel()
    
end

function M:UpdateAwardPanel()
    self.award_list_view:UpdateListData(self.match_info.rankAwardList)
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

function M:Show3DScene()
    self:StopStartMatchingTimer()
    self.start_matching_timer = Timer.New(function()
        self:UnloadMatchingScene()
         --进入匹配界面
        -- if self.match_info.rule.playerCount == 3 then
        --     UIHelper.ShowView(UIViewDef.OfficeMatching3P, self.match_info, true, self.is_receive_enter_room)
        -- else
            UIHelper.ShowView(UIViewDef.OfficeMatching, self.match_info, true, self.is_receive_enter_room)
        -- end
        self:Close()
        --恢復到大廳音效
        --GameModules.ModelMgr:GetModel(EModelType.Bagpack):PlayHallBGM()
        local bgm_res = EnumDefine.SoundName.BGMatch
        if not SoundManager.IsPlayBgMusic(bgm_res) then
            SoundManager.PlayBgMusic(bgm_res)
        end
    end, 4.3, 1, true)
    self.start_matching_timer:Start()

    --加载场景,播放场景动画
    self.is_load_scene = true
    UnityEngine.RenderSettings.ambientLight = Color.New(0, 0, 0, 1)
    local LoadSceneMode = typeof("UnityEngine.SceneManagement.LoadSceneMode")
    local Additive = System.Enum.ToObject(LoadSceneMode, 1)
    LoadingSceneHelper.LoadPreview(SceneType.TournamentMatchingResult,Additive) 

    local ruleBinder = self.panel_binders[1]
    ruleBinder.signUpBtn.gameObject:SetActive(false)
    self.uiElemsBinder.rTPanel:SetActive(false)
end

function M:OnLastTimingRank( rsp_data )
    self.preRankInfo = rsp_data;
    self:UpdateRankPanel();
end

function M:OnGrandPrixGoingStart(data)
    local serverTime = CommonHelper.GetCurrSrvTime();
    self.match_info.startTime = serverTime + data.leftTime;
end

function M:OnReadTimingMatch( rsp_data )
    local list = self.matchModel:GetGrandPrixData();
    for i,v in ipairs(list) do
        if v.officialID == self.match_info.officialID then
            self.match_info = v;
            break;
        end
    end
    self:ShowPanel(self.select_tab_idx);
    if self.is_auto_sign then
        self.is_auto_sign = false;
        self:OnClickSignBtn();
    end
end

function M:OnSignTimingMatch(rsp_data, req_data)
    -- self.matchModel:readTimingMatch();
    self.is_recv_sign_office = req_data.isCancel==false;
    if req_data.isCancel then
        CommonHelper.ShowTips(i18NStr.GRAND_PRIX_BUTTON_TOAST_2);
    else
        CommonHelper.ShowTips(i18NStr.GRAND_PRIX_BUTTON_TOAST_1);
    end
    self:OnReadTimingMatch()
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
   
end

function M:OnUpdateLiveModelSetting()
    self.rank_list_view:ReloadDatas()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    for _, binder in ipairs(self.panel_binders) do
        LocalizationUtil.UpdateUILanguage(binder, self.uiResLoaderCmptCache)
    end
    local tab_names = {i18NStr.GRAND_PRIX_TAB_3, i18NStr.GRAND_PRIX_TAB_4, i18NStr.GRAND_PRIX_TAB_5, i18NStr.GRAND_PRIX_TAB_6}
    self.tab_list_comp:UpdateName(tab_names)
    if self.IsShow then
        if self.select_tab_idx == 1 then--报名
            self:UpdateSignUpPanel()
        elseif self.select_tab_idx == 2 then--规则
            self:UpdateRulePanel()
        end
        self:CheckSignUpState();
        self.rank_list_view:ReloadDatas()
    end
end

return M
