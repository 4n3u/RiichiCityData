--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/9/6 18:17:15
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIListView = require "UIView.Common.UIListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local CommLeisureRankShow      = require "UIView/Common/CommLeisureRankShow"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local TimerTable = require "Common/TimerTable"

local simpleRankIcon = { "one_round_icon_1st", "one_round_icon_2nd", "one_round_icon_3rd" }
local detailRankIcon = { "one_round_rankings_icon_rank1", "one_round_rankings_icon_rank2", "one_round_rankings_icon_rank3" }
local SimpleRankCount = 4

local tagConfig = {
    EnumDefine.OneRoundFightRankType.FangCoupon,
    EnumDefine.OneRoundFightRankType.OwlCoin,
}
local cost = {
    [EnumDefine.OneRoundFightRankType.FangCoupon] = EnumDefine.ItemID.FangCoupon,
    [EnumDefine.OneRoundFightRankType.OwlCoin] = EnumDefine.ItemID.OwlCoin,
}
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.commLeisureRankShow  = CommLeisureRankShow.new(self.uiElemsBinder.commLeisureRankShow,EnumDefine.LeisureModelType.OneGame,self,self.uiResLoaderCmptCache)

    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type OneRoundFightModel
    self.oneRoundFightModel = GameModules.ModelMgr:GetModel(EModelType.OneRoundFightModel)
    self.simpleRankListData = {};

    self.currencyNodeBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.currencyNode)

    self.detailRankBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.detailAnimRoot)
    self.selfRankBinder = CommonHelper.GetUIElemBinder(self.detailRankBinder.selfRank)

    self.simpleRankList = UIListView.new(self.uiElemsBinder.simple_list, self.OnInitSimpleRank, self.OnUpdateSimpleRank, self)
    self.detailRankList = UIListView.new(self.detailRankBinder.list, self.OnInitDetailRank, self.OnUpdateDetailRank, self)

    self.curShowSwitchIndex = 1
    self.switchTab = MultiToggleComp.new(self.uiElemsBinder.switchList, 1, nil, self.OnSwitchTab, self)

    self.curShowRankType = EnumDefine.OneRoundFightRankType.FangCoupon
    self.rankTab = MultiToggleComp.new(self.detailRankBinder.tabList, 1, nil, self.OnRankTab, self)

    self.rootUiBinder=UITools.GetVarBinderTab(self.uiElemsBinder.activityroot)
end

function M:OnShow(isShowRuler,fromRoom)
    self.timerTable = TimerTable.new()
    if fromRoom then
        self.curShowSwitchIndex = csharp.PlayerPrefs.GetInt(PrefsKey.ONE_ROUND_INDEX, 1)
        csharp.PlayerPrefs.SetInt(PrefsKey.ONE_ROUND_INDEX, 1)
        if self.oneRoundFightModel.againSignItemID then
            local isQuan = self.oneRoundFightModel.againSignItemID == EnumDefine.ItemID.FangCoupon
            self.curShowSwitchIndex = isQuan and 1 or 2
            self:OnBtnGame()
            self.oneRoundFightModel.againSignItemID = nil
        end
    else
        self.curShowSwitchIndex = 1
    end
    self.oneRoundFightModel:readOneGame()
    self.isRankShow = false
    self.oneRoundFightModel:oneGameRank(self.curShowRankType)
    self.switchTab:SetSelect(self.curShowSwitchIndex)
    self:OnSwitchTab(self.curShowSwitchIndex)
    self:RefreshCurrencyCount()
    if isShowRuler == 1 then
        self:OnClickRuleTipsBtn()
        GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.ViewRoundChallenge);
    end

    --检测是否有役满对局，跳转到排行榜役满周榜的
    GameModules.ModelMgr:GetModel(EModelType.Broadcast):CheckIsYiman()

    self:RefershSignBtn()
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.help, self.OnClickRuleTipsBtn, 1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.iconTip, self.OnClickRuleTipsBtn, 2)

    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ticketAddBtn, self.OnAddTicket)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.goldenAddBtn, self.OnAddGolden)

    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ticketBg, self.OnClickTicketBg)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.coinBg, self.OnClickGoldenBg)

    UITools.AddSelfClickHandle(self, self.uiElemsBinder.showRank, self.OnShowRank)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.btn_lobby, self.OnBackLobby)

    UITools.AddSelfClickHandle(self, self.detailRankBinder.close, self.CloseRank)
    UITools.AddSelfClickHandle(self, self.detailRankBinder.mask, self.CloseRank)

    UITools.AddSelfClickHandle(self, self.uiElemsBinder.btnGame, self.OnBtnGame)
    UITools.AddSelfClickHandle(self,self.rootUiBinder.icon,self.OnOneRewardIconClick)
    UITools.AddSelfClickHandle(self,self.rootUiBinder.btn,self.OnOneRewardIconClick)

    Event.AddSelfListener(self, NetEvt.oneGameRank, self.OnOneGameRank)
    Event.AddSelfListener(self, NetEvt.readOneGame, self.OnReadOneGame)
    Event.AddSelfListener(self, NetEvt.oneGameSign, self.RefershSignBtn)
    Event.AddSelfListener(self, NetEvt.oneGameCancel, self.RefershSignBtn)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnS2CCMDEnterRoom)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self,NetEvt.receiveOneGameBonus,self.OnReceiveOneGameBonus)
end

function M:OnBackLobby()
    self:Close();
    UIHelper.HideView(UIViewDef.LeisureGames);
end

function M:OnShowRank()
    self.rankTab:SetSelect(self.curShowRankType)
    self:OnRankTab(self.curShowRankType)
end

function M:OnClickTicketBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_" .. EnumDefine.ItemID.FangCoupon], pos)
end

function M:OnClickGoldenBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_" .. EnumDefine.ItemID.OwlCoin], pos)
end

function M:OnS2CCMDEnterRoom()
    self.is_receive_enter_room = true
    self.oneRoundFightModel:ClearRankData()
end

function M:OnBtnGame()
    local room_data = self.oneRoundFightModel.roomData[self.curShowSwitchIndex]
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    local isOneGameMatch,list = lobbyModel:IsOneGameMatch()
    local state = list[1]
    if isOneGameMatch then
        if state and state.configID == room_data.id then
            self.oneRoundFightModel:oneGameCancel(state.configID)
        else
            CommonHelper.ShowTips(i18NStr.error_code_330)
        end
        return
    end

    local signItemID = room_data.signItemID
    local item_num = room_data.signItemNum
    local own = self.bagpackModel:GetItemNumDir(signItemID)
    if own ~= nil and own >= item_num then
        --UIHelper.HideView(UIViewDef.MatchingStatus)
        self.match_info = room_data
        csharp.PlayerPrefs.SetInt(PrefsKey.ONE_ROUND_INDEX, self.curShowSwitchIndex)
        self.oneRoundFightModel:oneGameSign(room_data.id, function(...)

        end, 0,signItemID == EnumDefine.ItemID.FangCoupon)
    else
        if signItemID == EnumDefine.ItemID.FangCoupon then
            CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10001, function()
                UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
            end)
        else
            CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10002, function()
                UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin)
            end)
        end
    end
end

--报名成功
function M:OnOneGameSign(data, req_data)
    --[[self.match_info.rule = { playerCount = 3 };
    UIHelper.ShowView(UIViewDef.OneRoundFightMatch3P, self.match_info, true, self.is_receive_enter_room)]]
    self:RefershSignBtn()
end

function M:RefershSignBtn()
    if not self.oneRoundFightModel.roomData then
        self.uiElemsBinder.btnText.text = i18NStr.FLKZ_DUEL_MATCH
        return
    end
    local room_data = self.oneRoundFightModel.roomData[self.curShowSwitchIndex]
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    local isOneGameMatch,list = lobbyModel:IsOneGameMatch()
    local state = list[1]
    if room_data and state and isOneGameMatch and state.configID == room_data.id then
        self.uiElemsBinder.btnText.text = i18NStr.activity_3_5anniv_btn_010
    else
        self.uiElemsBinder.btnText.text = i18NStr.FLKZ_DUEL_MATCH
    end
end

function M:OnAddGolden(...)
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin)
end

function M:OnAddTicket(...)
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
end

function M:OnClickSimpleHead(go, item_info)
    UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userID, 3);
end

function M:OnRankTab(idx)
    local tab = self.detailRankBinder.tabList[idx]
    tab.transform:SetAsLastSibling()
    self.curShowRankType = tagConfig[idx];
    if self.oneRoundFightModel.rankData == nil or self.oneRoundFightModel.rankData[self.curShowRankType] == nil then
        self.oneRoundFightModel:oneGameRank(self.curShowRankType)
    else
        self:ShowRank()
    end
end

function M:OnSwitchTab(idx)
    self.curShowSwitchIndex = idx
    for i, v in ipairs(self.uiElemsBinder.typeList) do
        v:SetActive(idx == i)
    end
    for i, v in ipairs(self.uiElemsBinder.iconList) do
        v.sprite = UIHelper.LoadCostIcon(cost[tagConfig[idx]], self.uiResLoaderCmptCache)
    end
    self:RefreshActivityMsg(idx)
    self:RefershSignBtn()
end

function M:FillSelfRank()
    self.detailRankBinder.selfRank:SetActive(true)
    local data = self.oneRoundFightModel.rankData[self.curShowRankType].selfRank;
    local elemsBinder = self.selfRankBinder
    if data.rank <= 3 and data.rank > 0 then
        elemsBinder.normalRank:SetActive(false)
        elemsBinder.rank.gameObject:SetActive(true)
        elemsBinder.waitRanking.gameObject:SetActive(false)
        local rankRes = detailRankIcon[data.rank];
        elemsBinder.rank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityOneRoundFight", rankRes)
        elemsBinder.rank:SetNativeSize()
    else
        elemsBinder.normalRank:SetActive(true)
        elemsBinder.rank.gameObject:SetActive(false)
        elemsBinder.waitRanking.gameObject:SetActive(false)
        if data.rank > 0 then
            if data.rank > 100 then
                elemsBinder.rankCount.text = "100+";
            else
                elemsBinder.rankCount.text = data.rank;
            end

        else
            elemsBinder.waitRanking.text = i18NStr.RANK_UNRANKING;
            elemsBinder.waitRanking.gameObject:SetActive(true)
            elemsBinder.normalRank:SetActive(false)
        end
    end
    local config;
    if self.curShowRankType == EnumDefine.OneRoundFightRankType.FangCoupon then
        config = Configuration.item_config[EnumDefine.ItemID.FangCoupon];
    else
        config = Configuration.item_config[EnumDefine.ItemID.OwlCoin];
    end
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(config.icon)
    elemsBinder.reward.text = FormatUtil.FormatAmout7(data.value);
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local user_base_data = playerModel:GetHomeUserBaseData(4)
    --elemsBinder.nickName.text = user_base_data.nickname
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow, self.uiResLoaderCmptCache, user_base_data.nickname, user_base_data.userTag, EnumDefine.NameTagLayoutType.Left)
    local frame_id = user_base_data.profileFrameID;
    CommonHelper.SetAvatarFrame(frame_id, elemsBinder.frame, nil, Vector3.New(0.6, 0.6, 0.6));
    elemsBinder.avator.sprite = UIHelper.LoadCustomHead(user_base_data.headID, user_base_data.roleID, user_base_data.skinID, user_base_data.model, self.uiResLoaderCmptCache);
end

function M:OnInitDetailRank(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    UITools.AddSelfClickHandle(self, itemGo, self.OnClickSimpleHead, item_info)
    return item_info
end

function M:OnUpdateDetailRank(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data.rank <= 3 then
        elemsBinder.normalRank:SetActive(false)
        elemsBinder.rank.gameObject:SetActive(true)
        local rankRes = detailRankIcon[data.rank];
        elemsBinder.rank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityOneRoundFight", rankRes)
        elemsBinder.rank:SetNativeSize()
    else
        elemsBinder.normalRank:SetActive(true)
        elemsBinder.rank.gameObject:SetActive(false)
        elemsBinder.rankCount.text = data.rank;
    end

    elemsBinder.reward.text = FormatUtil.FormatAmout7(data.value);
    local config;
    if self.curShowRankType == EnumDefine.OneRoundFightRankType.FangCoupon then
        config = Configuration.item_config[EnumDefine.ItemID.FangCoupon];
    else
        config = Configuration.item_config[EnumDefine.ItemID.OwlCoin];
    end
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(config.icon)
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityOneRoundFight", string.format("one_round_rewards_bg_%s", data_idx % 2 == 0 and 2 or 1))
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local userID = playerModel:GetUserID();
    if userID == data.userID then
        elemsBinder.selfBG:SetActive(true)
        elemsBinder.bg.gameObject:SetActive(false)
        local user_base_data = playerModel:GetHomeUserBaseData(4)
        --elemsBinder.nickName.text = user_base_data.nickname
        UIHelper.SetCommNameTagShow(elemsBinder.commNameShow, self.uiResLoaderCmptCache, user_base_data.nickname, user_base_data.userTag, EnumDefine.NameTagLayoutType.Left)
        local frame_id = user_base_data.profileFrameID;
        CommonHelper.SetAvatarFrame(frame_id, elemsBinder.frame, nil, Vector3.New(0.6, 0.6, 0.6));
        elemsBinder.avator.sprite = UIHelper.LoadCustomHead(user_base_data.headID, user_base_data.roleID, user_base_data.skinID, user_base_data.model, self.uiResLoaderCmptCache);
    else
        elemsBinder.selfBG:SetActive(false)
        elemsBinder.bg.gameObject:SetActive(true)
        elemsBinder.avator.sprite = UIHelper.LoadCustomHead(data.headID, data.roleID, data.skinID, data.model, self.uiResLoaderCmptCache);
        local frame_id = data.profileFrameID;
        CommonHelper.SetAvatarFrame(frame_id, elemsBinder.frame, nil, Vector3.New(0.6, 0.6, 0.6));
        --elemsBinder.nickName.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
        local playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank, data)
        UIHelper.SetCommNameTagShow(elemsBinder.commNameShow, self.uiResLoaderCmptCache, playerName, data.userTag, EnumDefine.NameTagLayoutType.Left)
    end
end

function M:OnInitSimpleRank(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    UITools.AddSelfClickHandle(self, itemGo, self.OnClickSimpleHead, item_info)
    return item_info
end

function M:OnUpdateSimpleRank(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local rankRes = simpleRankIcon[data.rank]
    if rankRes == nil then
        rankRes = simpleRankIcon[3]
    end
    elemsBinder.rank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityOneRoundFight", rankRes)
    if data.userID == 0 then
        elemsBinder.none.gameObject:SetActive(true)
        elemsBinder.info.gameObject:SetActive(false)
    else
        elemsBinder.none.gameObject:SetActive(false)
        elemsBinder.info.gameObject:SetActive(true)
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local frame_id
        if playerModel:GetUserID() == data.userID then
            local user_base_data = playerModel:GetHomeUserBaseData(4)
            frame_id = user_base_data.profileFrameID;
            elemsBinder.avator.sprite = UIHelper.LoadCustomHead(user_base_data.headID, user_base_data.roleID, user_base_data.skinID, user_base_data.model, self.uiResLoaderCmptCache);
        else
            elemsBinder.avator.sprite = UIHelper.LoadCustomHead(data.headID, data.roleID, data.skinID, data.model, self.uiResLoaderCmptCache);
            frame_id = data.profileFrameID;
        end
        CommonHelper.SetAvatarFrame(frame_id, elemsBinder.frame, nil, Vector3.New(0.8, 0.8, 0.8));
    end
end

function M:OnCMDRefreshCurrency()
    local num = self.bagpackModel:GetItemNumDir(EnumDefine.ItemID.GoldenTicket)
    if self.oneRoundFightModel ~= nil then
        if num ~= nil then
            self.oneRoundFightModel.goldenCount = num
        end
    end
    self:RefreshCurrencyCount()
end

function M:RefreshCurrencyCount(...)
    local ticketNum = self.bagpackModel:GetTicketNum()
    local num = self.bagpackModel:GetCoinNum()
    if num == nil then
        num = 0
    end
    self.currencyNodeBinder.ticketText.text = FormatUtil.FormatAmout7(ticketNum)
    self.currencyNodeBinder.coinText.text = FormatUtil.FormatAmout7(num)
end
function M:RefreshActivityMsg(showSwitchIndex)

    ---@type OneGameBonusInfo
   local data= self.oneRoundFightModel:GetActivityData(showSwitchIndex)

    if data ==nil then
        self.uiElemsBinder.activityroot:SetActive(false)
        return
    else
        local startRemainTime = CommonHelper.GetRemainTime(data.startTime);
        --还没有开始
        if startRemainTime > 0 then
            self.uiElemsBinder.activityroot:SetActive(false)
            return
        end
        local endRemainTime = CommonHelper.GetRemainTime(data.endTime)
        if endRemainTime <= 0 then
            self.uiElemsBinder.activityroot:SetActive(false)
            return
        end
    end
    self.uiElemsBinder.activityroot:SetActive(true)

    self.rootUiBinder.bg1:SetActive(showSwitchIndex==1)
    self.rootUiBinder.bg2:SetActive(showSwitchIndex==2)
    local pointList=self.rootUiBinder.pointList
    for i = 1, #pointList do
        pointList[i]:SetActive(data.num>=i)
    end
    self.rootUiBinder.timetext.text=self.oneRoundFightModel:GetOneGameRemainTime(data.endTime)

    self.rootUiBinder.effGo:SetActive(data.num >= 5)

    if self.activityTimer then
        self.activityTimer:Stop()
        self.activityTimer = nil
    end
    self.activityTimer = self.timerTable:Append(function()
        local endRemainTime = CommonHelper.GetRemainTime(data.endTime)
        if endRemainTime <= 0 then
            self.uiElemsBinder.activityroot:SetActive(false)
            if self.activityTimer then
                self.activityTimer:Stop()
                self.activityTimer = nil
            end
        end
    end,1,-1)
end
function M:OnOneRewardIconClick()
    local data= self.oneRoundFightModel:GetActivityData(self.curShowSwitchIndex)
    if data.num >=data.awardNum then
        --领取奖励
        self.oneRoundFightModel:receiveOneGameBonus(self.curShowSwitchIndex)
    else
        --打开规则界面
        UIHelper.ShowView(UIViewDef.ActivityOneRoundFightActivityHelp,self.curShowSwitchIndex)

    end
end
--一次奖励
function M:OnReceiveOneGameBonus(data,req_data)

    --展示奖励
    local show_rewards = {}
    for k,v in pairs(data or {}) do
        local data = {itemId = v.itemID,num = v.num,itemType = v.itemType}
        table.insert(show_rewards,data)
    end
    CommonHelper.ShowReward(show_rewards)
    self.oneRoundFightModel:readOneGame()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.is_receive_enter_room = nil;
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.oneRoundFightModel:ClearRankData()
    if self.commLeisureRankShow then
        self.commLeisureRankShow:Destroy()
        self.commLeisureRankShow = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:ShowRank()
    self.uiElemsBinder.detailAnimRoot:SetActive(true)
    self.isRankShow = true
    local data = self.oneRoundFightModel.rankData[self.curShowRankType]
    self.detailRankList:UpdateListData(data.userRanks);
    if data.userRanks == nil or #data.userRanks <= 0 then
        self.detailRankBinder.empty:SetActive(true)
    else
        self.detailRankBinder.empty:SetActive(false)
    end
    self:FillSelfRank()
end

function M:CloseRank()
    self.isRankShow = false;
    self.timerTable:Append(function()
        self.uiElemsBinder.detailAnimRoot:SetActive(false)
    end, 0.2, 1);
    self.detailRankBinder.detailAnim:Play("DetailAnimRoot_Close", 0, 0);
    self:ShowSimpleRank();
end

function M:ShowSimpleRank()
    local data = self.oneRoundFightModel.rankData[self.curShowRankType]
    self.simpleRankListData = {}
    for i = 1, SimpleRankCount do
        if data ~= nil and data.userRanks[i] ~= nil then
            self.simpleRankListData[i] = data.userRanks[i]
        else
            self.simpleRankListData[i] = { rank = i, userID = 0 }
        end
    end
    self.simpleRankList:UpdateListData(self.simpleRankListData)
end

--排行榜返回
function M:OnOneGameRank(data, req_data)
    if self.isRankShow == false then
        self:ShowSimpleRank()
    else
        self:ShowRank()
    end
    self:RefreshActivityMsg(self.curShowSwitchIndex)
end

function M:OnReadOneGame(data)
    self:RefreshActivityMsg(self.curShowSwitchIndex)
end

function M:OnClickRuleTipsBtn(go, index)
    UIHelper.ShowView(UIViewDef.GameHelpDetail, EnumDefine.GameHelpType.OneRoundFight, index)
end

function M:OnClickClose()
    if self.isRankShow then
        self:CloseRank()
        return
    end
    UIHelper.ShowView(UIViewDef.LeisureGames)
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    LocalizationUtil.UpdateUILanguage(self.detailRankBinder)
end

return M
