--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/10/25 15:35:50
    Comment: 大会战入口界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local CommLeisureRankShow      = require "UIView/Common/CommLeisureRankShow"
local M = class(UIViewBase)
local ViewType = 
{
    GrandPrixGame=1,--大奖赛
    DailyGame=2,--每日赛
}
local tab_clolors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(209 / 255, 225 / 255, 246 / 255),
}

local tab_clolors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(209 / 255, 225 / 255, 246 / 255),
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.commLeisureRankShow  = CommLeisureRankShow.new(uiElemsBinder.commLeisureRankShow,EnumDefine.LeisureModelType.Match,self,self.uiResLoaderCmptCache)

    local uiElemsBinder = self.uiElemsBinder
    self.office_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitOfficeItem, self.OnUpdateOfficeItem, self)
    self.tab_list = MultiToggleComp.new(uiElemsBinder.tagList, 1, tab_clolors, self.OnSelectTab, self)
    self.curSelectTag = 1;
    self.viewBinder = {};
    for k,v in pairs(ViewType) do
        self.viewBinder[v] = CommonHelper.GetUIElemBinder(uiElemsBinder.viewList[v]);
    end
    self.grand_list_view = SimpleListView.new(self.viewBinder[ViewType.GrandPrixGame].content, self.viewBinder[ViewType.GrandPrixGame].item, self.OnInitGrandItem, self.OnUpdateGrandItem, self)
    self.auto_sign_game_type = nil;
    self.needPlayAnimator = true;
end

function M:OnInitChildView()
    self.topcurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, self.uiElemsBinder.rTPanel)
end

--[[
    officialID:自动报名的id
]]
function M:OnShow(auto_sign_official_id,type,isShowRuler)
    self.needPlayAnimator = true;
    self.timerTable = TimerTable.new();
    self.topcurrencyView:Show()
    self.auto_sign_official_id = auto_sign_official_id
    self.auto_sign_game_type = type
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    if self.auto_sign_game_type == EnumDefine.MatchType.GrandPrix or self.auto_sign_game_type == nil then
        self:OnSelectTab(ViewType.GrandPrixGame);
        self.tab_list:SetSelect(ViewType.GrandPrixGame);
    else
        self:OnSelectTab(ViewType.DailyGame);
        self.tab_list:SetSelect(ViewType.DailyGame);
    end
    local bgm_res = EnumDefine.SoundName.BGMatch
    if not SoundManager.IsPlayBgMusic(bgm_res) then
        SoundManager.PlayBgMusic(bgm_res)
    end
    if isShowRuler then
        self:OnClickRuleTipsBtn();
    end
    --检测是否有役满对局，跳转到排行榜役满周榜的
    GameModules.ModelMgr:GetModel(EModelType.Broadcast):CheckIsYiman()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.buildBtn, self.OnClickEnterBuild)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.btn_lobby,self.OnBackLobby)

    Event.AddSelfListener(self, NetEvt.readOfficialMatch, self.OnReadOfficeMatch)
    Event.AddSelfListener(self, NetEvt.readTimingMatch, self.OnReadTimingMatch)


end

function M:OnBackLobby()
    self:Close();
    UIHelper.HideView(UIViewDef.LeisureGames);
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnSelectTab(idx)
    local totalCount = #self.uiElemsBinder.tagList
    for k,tag in pairs(self.uiElemsBinder.tagList) do
        local rect = tag.transform;
        if idx == k then
            rect:SetSiblingIndex(totalCount)
        else
            rect:SetSiblingIndex(totalCount-k);
        end
    end
    self.curSelectTag = idx;
    for k,v in pairs(ViewType) do
        if self.curSelectTag == v then
            self.uiElemsBinder.viewList[v]:SetActive(true);
        else
            self.uiElemsBinder.viewList[v]:SetActive(false);
        end
    end

    if self.curSelectTag == ViewType.DailyGame then
        local lang = LocalizationUtil.GetLanguageCode() 
        self.matchModel:readOfficialMatch(lang)
        self:UpdateOfficeData()
    elseif self.curSelectTag == ViewType.GrandPrixGame then
        self.matchModel:readTimingMatch();
        --self.grand_list_view:UpdateListData({{name=1}});
    end
    self:CheckAutoSignUp()
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.commLeisureRankShow then
        self.commLeisureRankShow:Destroy()
        self.commLeisureRankShow = nil
    end
    GameModules.ModelMgr:GetModel(EModelType.Bagpack):PlayHallBGM()
    Event.Brocast(InternalEvt.on_tournament_office_close)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    -- self.uiElemsBinder.animRoot:Play("TournamentOfficePanel(Close)")
    -- self:DelayClose(0.5)
    UIHelper.ShowView(UIViewDef.LeisureGames)
    self:Close();
end

function M:OnClickRuleTipsBtn()
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.ViewMatchRule);
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.Meeting,self.tab_list:GetSelectIdx())
end

function M:OnClickEnterBuild()
    UIHelper.ShowView(UIViewDef.TournamentBuildHall)
    self:Close()
end

function M:OnClickOfficeItem(go, item_info)
   -- print("OnClickOfficeItem "..TableUtil.ToStr(item_info.data))
    UIHelper.ShowView(UIViewDef.TournamentOfficeDetail, item_info.data)
end

function M:OnInitOfficeItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickOfficeItem, item_info)
end

local office_config = {
    [3] = {
        bg = "tournament_tag_3pmode",
        icon = "tournament_icon_3p01",
        [9] = {
            icon = "tournament_icon_3pmode_9p",
        },
        [27] = {
            icon = "tournament_icon_3pmode_27p",
        }
    },
    [4] = {
        bg = "tournament_tag_4pmode",
        icon = "tournament_icon_4p01",
        [8] = {
            icon = "tournament_icon_4pmode_8p"
        },
        [32] = {
            icon = "tournament_icon_4pmode_32p",
        }
    }
}
function M:OnUpdateOfficeItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    item_info.data = data
    local playerCount = data.rule.playerCount
    local matchJoinNum = data.matchJoinNum

    local offfice_playercount_cfg = office_config[playerCount]
    if offfice_playercount_cfg == nil then
        logError("offfice_playercount_cfg is %s", playerCount)
        return
    end
    
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.TournamentOffice, offfice_playercount_cfg.bg)
    if offfice_playercount_cfg[matchJoinNum] ~= nil then
        --elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.TournamentOffice, offfice_playercount_cfg[matchJoinNum].icon)
        elemsBinder.icon.sprite = LocalizationUtil.GetLanSprite(offfice_playercount_cfg[matchJoinNum].icon, EnumDefine.AtlasName.TournamentOffice, self.uiResLoaderCmptCache)
        elemsBinder.icon2.sprite = LocalizationUtil.GetLanSprite(offfice_playercount_cfg.icon, EnumDefine.AtlasName.TournamentOffice, self.uiResLoaderCmptCache)
    else
        logError("matchJoinNum is errr %s", matchJoinNum)
    end
    
    elemsBinder.awardName.text = i18NStr.TOURNAMENT_OFFICE_AWARD_NAME
    --冠军奖励
    local award = data.rankAwardList[1].awardList[1]
    if award ~= nil then
        elemsBinder.awardIcon.sprite = UIHelper.LoadCostIcon(award.itemID, self.uiResLoaderCmptCache)
        elemsBinder.awardNum.text = award.num
    else
        elemsBinder.awardNum.text = 0
    end
end

function M:UpdateOfficeData()
    local office_list_data = self.matchModel:GetOfficeListData()
    if office_list_data == nil then
        office_list_data = {}
    end
    self.office_list_view:UpdateListData(office_list_data)
end

function M:UpdateGrandPrixData()
    local list_data = self.matchModel:GetGrandPrixData()
    if list_data == nil then
        list_data = {}
   end
    if #list_data <= 0 then
        self.viewBinder[ViewType.GrandPrixGame].empty:SetActive(true);
    else
        self.viewBinder[ViewType.GrandPrixGame].empty:SetActive(false);
    end
    self.grand_list_view:UpdateListData(list_data)
end

function M:CheckAutoSignUp()
    if self.auto_sign_official_id ~= nil then
        if self.auto_sign_game_type == EnumDefine.MatchType.GrandPrix then
            local office_list_data = self.matchModel:GetGrandPrixLastRankData()
            if office_list_data ~= nil then
                for _, office_data in ipairs(office_list_data) do
                    if self.auto_sign_official_id == office_data.officialID then
                        self.auto_sign_official_id = nil
                        UIHelper.ShowView(UIViewDef.TournamentGrandPrixDetail, office_data, true)
                        break
                    end
                end
            end
        else
            local office_list_data = self.matchModel:GetOfficeListData()
            if office_list_data ~= nil then
                for _, office_data in ipairs(office_list_data) do
                    if self.auto_sign_official_id == office_data.officialID then
                        self.auto_sign_official_id = nil
                        UIHelper.ShowView(UIViewDef.TournamentOfficeDetail, office_data, true)
                        break
                    end
                end
            end
        end 
        
    end
    
end

function M:OnClickGrandItem(go, item_info)
    UIHelper.ShowView(UIViewDef.TournamentGrandPrixDetail, item_info.data)
end

function M:OnInitGrandItem( item_info )
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickGrandItem, item_info)
end

function M:OnUpdateGrandItem( item_info, data, data_idx )
    if self.needPlayAnimator then
        item_info.elemsBinder.animator:SetActive(false);
        self.timerTable:Append(function ( ... )
            item_info.elemsBinder.animator:SetActive(true);
        end, 0.08*data_idx, 1)
    end
    local list_data = self.matchModel:GetGrandPrixData()
    if data_idx >= #list_data then
        self.needPlayAnimator = false;
    end
    LocalizationUtil.UpdateUILanguage(item_info.elemsBinder);
    item_info.elemsBinder.playerCount.text = data.signNum;
    local date = DateUtil.FormatUnixTime2Date(data.startTime);
    item_info.elemsBinder.time.text = string.format(i18NStr.GRAND_PRIX_TEXT_START_TIME,date.month,date.day,date.hour..":"..date.minute);
    if data.isSign == true then
        item_info.elemsBinder.signTag:SetActive(true);
    else
        item_info.elemsBinder.signTag:SetActive(false);
    end
    if data.label ~= nil and data.label ~= 0 then
        item_info.elemsBinder.activity:SetActive(true);
    else
        item_info.elemsBinder.activity:SetActive(false);
    end
    if data.signItemList ~= nil then
        local id = data.signItemList[1].itemID;
        if id == EnumDefine.VirtualItemID.Coin then
            item_info.elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentGrandPrix","grand_img_enter_silver");
            item_info.elemsBinder.icon.sprite = LocalizationUtil.GetLanSprite("grand_text_enter_silver", "TournamentGrandPrix", self.uiResLoaderCmptCache)
            item_info.elemsBinder.time.color = Color.New(89/255, 116/255, 195/255, 1)
            item_info.elemsBinder.peopleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentGrandPrix","grand_icon_enter_silver_people");
        else
            item_info.elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentGrandPrix","grand_img_enter");
            item_info.elemsBinder.icon.sprite = LocalizationUtil.GetLanSprite("grand_text_enter", "TournamentGrandPrix", self.uiResLoaderCmptCache)--self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentGrandPrix","grand_text_enter");
            item_info.elemsBinder.time.color = Color.New(210/255, 98/255, 80/255, 1)
            item_info.elemsBinder.peopleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentGrandPrix","grand_icon_enter_people");
        end
    end
end

function M:OnReadOfficeMatch(data, req_data)
    self:UpdateOfficeData()
    self:CheckAutoSignUp()
end

function M:OnReadTimingMatch(data, req_data)
    self:UpdateGrandPrixData();
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.tab_list:UpdateName({i18NStr.GRAND_PRIX_TAB_2,i18NStr.GRAND_PRIX_TAB_1});
    uiElemsBinder.createBuildTxt.text = i18NStr.TOURNAMENT_OFFICE_ENTER_BUILD
    if self.IsShow then
        if self.curSelectTag == ViewType.GrandPrixGame then
            self.grand_list_view:ReloadDatas()
        else
            self.office_list_view:ReloadDatas()
        end
    end
end

return M
