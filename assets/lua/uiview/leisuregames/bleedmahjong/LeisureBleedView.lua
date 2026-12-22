--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/8/20 14:47:37
    Comment     : 怒涛战-常驻
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local UIListView      = require "UIView.Common.UIListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local TimerTable      = require "Common/TimerTable"
local CommLeisureRankShow      = require "UIView/Common/CommLeisureRankShow"
local M               = class(UIViewBase)

local simpleRankIcon = { "one_round_icon_1st", "one_round_icon_2nd", "one_round_icon_3rd" }
local detailRankIcon = { "one_round_rankings_icon_rank1", "one_round_rankings_icon_rank2", "one_round_rankings_icon_rank3" }

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.lobbyModel           = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.detailRankBinder     = CommonHelper.GetUIElemBinder(uiElemsBinder.detailAnimRoot)
    self.selfRankBinder       = CommonHelper.GetUIElemBinder(self.detailRankBinder.selfRank)
    self.timerTable           = TimerTable.new()
    self.bleedMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.BleedMahjongModel)
    self.simpleRankList       = UIListView.new(uiElemsBinder.simple_list, self.OnInitSimpleRank, self.OnUpdateSimpleRank, self)
    self.detailRankList       = UIListView.new(self.detailRankBinder.list, self.OnInitDetailRank, self.OnUpdateDetailRank, self)
    self.curShowRankType = 2
    self.rankTab              = MultiToggleComp.new(self.detailRankBinder.tabList, self.curShowRankType, nil, self.OnRankTab, self)
    self.rankTab:SetSelect(self.curShowRankType)
    self.commLeisureRankShow  = CommLeisureRankShow.new(uiElemsBinder.commLeisureRankShow,EnumDefine.LeisureModelType.Bleeding,self,self.uiResLoaderCmptCache)
    self.itemEles             = {}
    for k, go in pairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.itemEles,ele)
        ele.go:SetActive(false)
    end

    self.isRankShow      = false
end

function M:OnShow()
    self:OnRefreshCoin()
    self.bleedMahjongModel:bleedingGameConfig()

    local is_first_enter = self.bleedMahjongModel:GetIsFirstEnter()
    if is_first_enter then
        UIHelper.ShowView(UIViewDef.BleedGuide)
        self.bleedMahjongModel:EnterDone()
    end
    self.bleedMahjongModel:bleedingGameRank(self.curShowRankType)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    
    UITools.AddSelfClickHandle(self, uiElemsBinder.startBtn, self.OnClickStart,1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.startBtn2, self.OnClickStart,2)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHome)
    UITools.AddSelfClickHandle(self, uiElemsBinder.coinAddBtn, self.OnClickCoinAdd)
    UITools.AddSelfClickHandle(self, uiElemsBinder.coinBtn, self.OnCoinBgClick) 
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip) 
    UITools.AddSelfClickHandle(self, uiElemsBinder.guideBtn, self.OnClickGuide) 
    UITools.AddSelfClickHandle(self, uiElemsBinder.dongFenBtn, self.OnClickDongFeng) 
    UITools.AddSelfClickHandle(self, uiElemsBinder.showRank, self.OnShowRank)

    UITools.AddSelfClickHandle(self, self.detailRankBinder.close, self.CloseRank)
    UITools.AddSelfClickHandle(self, self.detailRankBinder.mask, self.CloseRank)

    Event.AddSelfListener(self,  NetEvt.bleedingGameConfig,self.OnBleedingGameConfig)
    Event.AddSelfListener(self, NetEvt.bleedingGameSign, self.OnBleedingGameSign)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnRefreshCoin)
    Event.AddSelfListener(self, NetEvt.bleedingGameCancel,self.OnBleedingGameCancel)
    Event.AddSelfListener(self, NetEvt.bleedingGameRank,self.OnBleedingGameRank)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.bleedMahjongModel:CleanRankData()
    if self.commLeisureRankShow then
        self.commLeisureRankShow:Destroy()
        self.commLeisureRankShow = nil
    end
end

function M:OnClickClose()
    self:Close()
end

--界面销毁
function M:OnDestroy()
    
end

function M:OnClickStart(go,idx)
    local main_page_data = self.bleedMahjongModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local has_matching = false
    local data = main_page_data[idx]
    local _,list = self.lobbyModel:IsBleedMahjongMatch()
    for k,v in pairs(list or {}) do
        if v.is_matching then
            if  data.id == v.configID then
                self.bleedMahjongModel:bleedingGameCancel(v.matchID,v.configID,v.chang_ci)
                return
            else
                has_matching = true
            end
        end
    end

    if has_matching then
        CommonHelper.ShowTips(i18NStr.error_code_1312)
        return
    end

    local itemNum = self.bagpackModel:GetItemNum(data.chargeItemId)
    if itemNum < (data.chargeItemNum + data.coinsNeed) then
        local tip = string.format(i18NStr.Fury_Waves_Match_Error or "%s",data.chargeItemNum + data.coinsNeed)
        CommonHelper.ShowTips(tip)
        return
    end

    self.bleedMahjongModel:bleedingGameSign(data.id,1,idx)
end

function M:OnClickHome()
    self:Close()
    UIHelper.HideView(UIViewDef.LeisureGames)
    UIHelper.HideView(UIViewDef.Activity)
end

function M:OnClickCoinAdd()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin)
end

function M:OnCoinBgClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.OwlCoin], pos)
end

function M:OnClickTip()
    local datas = {
        title = i18NStr.Fury_Waves_rule_title,
        tabs = {i18NStr.Fury_Waves_rule2_tab4,i18NStr.Fury_Waves_rule_tab1,i18NStr.Fury_Waves_rule2_tab2,i18NStr.Fury_Waves_rule2_tab3},
        contents = {
            {
                {
                    title = i18NStr.Fury_Waves_rule2_tab4_title1,
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.Fury_Waves_rule2_tab4_title1_des)
                },
                {
                  title = DateUtil.TransLocalTimeByStr(i18NStr.Fury_Waves_rule2_tab4_title2)
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.Fury_Waves_rule2_tab4_title2_des)
                },
                {
                  title = DateUtil.TransLocalTimeByStr(i18NStr.Fury_Waves_rule2_tab4_title3)
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.Fury_Waves_rule2_tab4_title3_des)
                },
                {
                  title = DateUtil.TransLocalTimeByStr(i18NStr.Fury_Waves_rule2_tab4_title4)
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.Fury_Waves_rule2_tab4_title4_des)
                },
                {
                  title = DateUtil.TransLocalTimeByStr(i18NStr.Fury_Waves_rule2_tab4_title5)
                },
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.Fury_Waves_rule2_tab4_title5_des)
                },
            },
            {
              {
                content = DateUtil.TransLocalTimeByStr(i18NStr.Fury_Waves_rule2_tab1_des)
              },
            },
            {
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.Fury_Waves_rule2_tab2_des)
                },
            },
            {
                {
                  content = DateUtil.TransLocalTimeByStr(i18NStr.Fury_Waves_rule2_tab3_des)
                },
            },
        }
    }
    UIHelper.ShowView(UIViewDef.CommonDisplayRule,datas)
end

function M:OnClickGuide()

    UIHelper.ShowView(UIViewDef.BleedGuide)
end

function M:OnClickDongFeng()
    
    local main_page_data = self.bleedMahjongModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local data = main_page_data[2]
    local _,list = self.lobbyModel:IsBleedMahjongMatch()
    for k,v in pairs(list or {}) do
        if data.id == v.configID and v.is_matching then
            self.bleedMahjongModel:bleedingGameCancel(v.matchID,v.configID,v.chang_ci)
            return
        end
    end
    local itemNum = self.bagpackModel:GetItemNum(data.chargeItemId)
    if itemNum < data.chargeItemNum then
        CommonHelper.ShowTips(i18NStr.EXCHANGE_COST_LIMIT)
        return
    end
    self.bleedMahjongModel:bleedingGameSign(data.id,2)
end

function M:OnShowRank()
    self.rankTab:SetSelect(self.curShowRankType)
    self:OnRankTab(self.curShowRankType)
end

function M:OnRankTab(idx)
    local tab = self.detailRankBinder.tabList[idx]
    tab.transform:SetAsLastSibling()
    self.curShowRankType = idx
    self:ShowRank()
end

function M:ShowRank()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.detailAnimRoot:SetActive(true)
    self.isRankShow = true
    local rank_data = self.bleedMahjongModel:GetRankData(self.curShowRankType)
    if rank_data == nil then
        self.bleedMahjongModel:bleedingGameRank(self.curShowRankType)
        return
    end
    self.detailRankList:UpdateListData(rank_data.userRanks)
    if rank_data == nil or #rank_data.userRanks <= 0 then
        self.detailRankBinder.empty:SetActive(true)
    else
        self.detailRankBinder.empty:SetActive(false)
    end
    self:FillSelfRank()
end


function M:FillSelfRank()
    self.detailRankBinder.selfRank:SetActive(true)
    local rank_data = self.bleedMahjongModel:GetRankData(self.curShowRankType)
    if rank_data == nil then
        return
    end

    local data = rank_data.selfRank;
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

    elemsBinder.reward.text = FormatUtil.FormatAmout7(data.value);
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local user_base_data = playerModel:GetHomeUserBaseData(4)
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow, self.uiResLoaderCmptCache, user_base_data.nickname, user_base_data.userTag, EnumDefine.NameTagLayoutType.Left)
    local frame_id = user_base_data.profileFrameID;
    CommonHelper.SetAvatarFrame(frame_id, elemsBinder.frame, nil, Vector3.New(0.6, 0.6, 0.6));
    elemsBinder.avator.sprite = UIHelper.LoadCustomHead(user_base_data.headID, user_base_data.roleID, user_base_data.skinID, user_base_data.model, self.uiResLoaderCmptCache);
end



function M:CloseRank()
    
    self.isRankShow = false
    self.timerTable:Append(function()
        self.uiElemsBinder.detailAnimRoot:SetActive(false)
    end, 0.2, 1)
    self.detailRankBinder.detailAnim:Play("DetailAnimRoot_Close", 0, 0);
    self:ShowSimpleRank()
end

function M:ShowSimpleRank()
   
    local list = {}
    local rank_data = self.bleedMahjongModel:GetRankData(self.curShowRankType)
    if rank_data == nil then
        return
    end
    for i = 1, 4 do
        if rank_data ~= nil and rank_data.userRanks[i] ~= nil then
            list[i] = rank_data.userRanks[i]
        else
            list[i] = { rank = i, userID = 0 }
        end
    end
    self.simpleRankList:UpdateListData(list)
end

function M:OnRefreshCoin()
    local uiElemsBinder = self.uiElemsBinder
    local coinNum = self.bagpackModel:GetCoinNum()
    uiElemsBinder.coinText.text = FormatUtil.FormatAmout7(coinNum)
end

function M:RefreshStartBtnState(chang_ci)
    local uiElemsBinder = self.uiElemsBinder
    local main_page_data = self.bleedMahjongModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local _,list = self.lobbyModel:IsBleedMahjongMatch()
    local data = main_page_data[chang_ci]
    if data then
        local is_matching = false
        for k,v in pairs(list or {}) do
            if v.configID == data.id and v.is_matching then
                is_matching = true
                break
            end
        end
        
        local txtCmp  = uiElemsBinder.startTxt
        local match_name = i18NStr.Fury_Waves_Match_Button_1
        if chang_ci == 2 then
            txtCmp= uiElemsBinder.startTxt2
            match_name = i18NStr.Fury_Waves_Match_Button_2
        end

        if is_matching then
            txtCmp.text = i18NStr.activity_3_5anniv_btn_010
        else
            txtCmp.text = match_name
        end
    end
end

function M:OnBleedingGameConfig(data,req_data)

end

function M:OnBleedingGameSign(data,req_data)
    local chang_ci = req_data.chang_ci
    self:RefreshStartBtnState(chang_ci)
end

function M:OnBleedingGameCancel(data,req_data)
    local chang_ci = req_data.chang_ci
    self:RefreshStartBtnState(chang_ci)
end

function M:OnBleedingGameRank(data,req_data)
    local rank_data = self.bleedMahjongModel:GetRankData(self.curShowRankType)
    if rank_data == nil then
        return
    end

    local simple_list = {}
    for  i = 1, 4 do
        if rank_data ~= nil and rank_data.userRanks[i] ~= nil then
            simple_list[i] = rank_data.userRanks[i]
        else
            simple_list[i] = { rank = i, userID = 0 }
        end
    end
    self.simpleRankList:UpdateListData(simple_list)
    if self.isRankShow then 
        self.detailRankList:UpdateListData(rank_data.userRanks) 
        if  #rank_data.userRanks <= 0 then
            self.detailRankBinder.empty:SetActive(true)
        else
            self.detailRankBinder.empty:SetActive(false)
        end
    end

    self:FillSelfRank()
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

    elemsBinder.reward.text = FormatUtil.FormatAmout7(data.value)
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityOneRoundFight", string.format("one_round_rewards_bg_%s", data_idx % 2 == 0 and 2 or 1))
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local userID = playerModel:GetUserID()
    if userID == data.userID then
        elemsBinder.selfBG:SetActive(true)
        elemsBinder.bg.gameObject:SetActive(false)
        local user_base_data = playerModel:GetHomeUserBaseData(4)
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
        local playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank, data)
        UIHelper.SetCommNameTagShow(elemsBinder.commNameShow, self.uiResLoaderCmptCache, playerName, data.userTag, EnumDefine.NameTagLayoutType.Left)
    end
end

function M:OnClickSimpleHead(go, item_info)
    UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userID, 3);
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.titleText.text = i18NStr.activity_3_5anniv_tip_004
    uiElemsBinder.startTxt.text = i18NStr.Fury_Waves_Match_Button_1
    uiElemsBinder.startTxt2.text = i18NStr.Fury_Waves_Match_Button_2
    uiElemsBinder.lineNum2.text = i18NStr.Fury_Waves_Match_Button_Tips_1
    uiElemsBinder.lineNum.text = i18NStr.Fury_Waves_Match_Button_Tips_2
    uiElemsBinder.title.text = i18NStr.ONE_ROUND_RANK

    local detailRankBinder = self.detailRankBinder
    detailRankBinder.text2.text = i18NStr.Fury_Waves_Rank_Tab_2
    detailRankBinder.select_Text2.text = i18NStr.Fury_Waves_Rank_Tab_2
    detailRankBinder.text.text = i18NStr.Fury_Waves_Rank_Tab_1
    detailRankBinder.select_Text.text =  i18NStr.Fury_Waves_Rank_Tab_1
    detailRankBinder.textTitle.text =  i18NStr.ONE_ROUND_RANK
    uiElemsBinder.emptyTips.text = i18NStr.RANK_EMPTY
end 

return M
