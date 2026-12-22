--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/7/15 14:31:59
    Comment: 
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local UIListView      = require "UIView.Common.UIListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local TimerTable      = require "Common/TimerTable"
local simpleRankIcon  = { "one_round_icon_1st", "one_round_icon_2nd", "one_round_icon_3rd" }
local detailRankIcon  = { "one_round_rankings_icon_rank1", "one_round_rankings_icon_rank2", "one_round_rankings_icon_rank3" }
local M = class(UIViewBase)
local json = require "cjson"
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.activity_data        = nil
    self.activity_id          = nil
    self.curShowRankType      = 1
    self.isRankShow           = false
    self.timerTable          = TimerTable.new()
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.set_flag             = false
    self.detailRankBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.detailAnimRoot)
    self.selfRankBinder   = CommonHelper.GetUIElemBinder(self.detailRankBinder.selfRank)
    self.detailRankList   = UIListView.new(self.detailRankBinder.list, self.OnInitDetailRank, self.OnUpdateDetailRank, self)
    self.simpleRankList   = UIListView.new(uiElemsBinder.simple_list, self.OnInitSimpleRank, self.OnUpdateSimpleRank, self)
    self.rankTab          = MultiToggleComp.new(self.detailRankBinder.tabList, self.curShowRankType, nil, self.OnRankTab, self)
    self.rankTab:SetSelect(self.curShowRankType)
    self.actXuanXueOrKeXueModel = GameModules.ModelMgr:GetModel(EModelType.ActXuanXueOrKeXueModel)
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    self.activity_id   = activity_data.activityId
    self:OnCampBattleInfo()
    self.actXuanXueOrKeXueModel:campBattleInfo(self.activity_id)
    self.actXuanXueOrKeXueModel:campBattleRank(self.activity_id,self.curShowRankType)
    self.timerTable:Append(function ()
        self.actXuanXueOrKeXueModel:campBattleInfo(self.activity_id)
    end,3,-1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.xBtn, self.OnClickX)
    UITools.AddSelfClickHandle(self, uiElemsBinder.kBtn, self.OnClickK)
    UITools.AddSelfClickHandle(self, uiElemsBinder.giftBtn, self.OnClickGift)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn, self.OnClickHelp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.showRank, self.OnShowRank)

    UITools.AddSelfClickHandle(self, self.detailRankBinder.close, self.CloseRank)
    UITools.AddSelfClickHandle(self, self.detailRankBinder.mask, self.CloseRank)

    Event.AddSelfListener(self, NetEvt.campBattleInfo, self.OnCampBattleInfo)
    Event.AddSelfListener(self, NetEvt.campBattleChoose, self.OnCampBattleChoose)
    Event.AddSelfListener(self, NetEvt.campBattleRank,self.OnCampBattleRank)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.actXuanXueOrKeXueModel:CleanRankData()
end

function M:OnClickX()
    local msg = i18NStr.ACTIVITY_OKAROJI_JOIN_LUCK_TIPS
    CommonHelper.ShowConfirm(msg,function ()
        self.actXuanXueOrKeXueModel:campBattleChoose(self.activity_id,1)
    end)
end

function M:OnClickK()
    local msg = i18NStr.ACTIVITY_OKAROJI_JOIN_SKILL_TIPS
    CommonHelper.ShowConfirm(msg,function ()
        self.actXuanXueOrKeXueModel:campBattleChoose(self.activity_id,2)
    end)
end

function M:OnClickGift()

    local datas = {
        title = i18NStr.act_dal_event_task_text_reward,
        tabs = {i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_1,i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_2,i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_3},
        contents = {
            {
                {
                    header = i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_1_TIPS
                },
                {
                    rank = { idx = 1,items = {{itemId = 32003,num = 1},{itemId = 34011,num = 5}}}
                },
                {
                    rank = { idx = 2,items = {{itemId = 32003,num = 1},{itemId = 34011,num = 2}}}
                },
            },
            {
                {
                     header = i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_2_TIPS
                },
                {
                    award = {content = i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_2_RANK_1,titles = {{id =13034},{id =13035}}, items = {{itemId = 10007,num = 1},{itemId = 10002,num = 20000}}} 
                },
                {
                    award = {content = i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_2_RANK_2,titles = {{id =13034},{id =13035}}, items = {{itemId = 10007,num = 1},{itemId = 10002,num = 10000}}} 
                },
                {
                    award = {content = i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_2_RANK_3,titles = {{id =13034},{id =13035}}, items = {{itemId = 10002,num = 10000}}} 
                },
                {
                    award = {content = i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_2_RANK_4,titles = {{id =13034},{id =13035}}, items = {{itemId = 10002,num = 5000}}} 
                },
                {
                    award = {content = i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_2_RANK_5,titles = {}, items = {{itemId = 10002,num = 3000}}} 
                },
                {
                    award = {content = i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_2_RANK_6,titles = {}, items = {{itemId = 10002,num = 2000}}} 
                },
            },
            {
                {
                    title = i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_3_1,
                },
                {
                    content = i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_3_1_TEXT
                },
                {
                    title = i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_3_2
                },
                {
                    content = i18NStr.ACTIVITY_OKAROJI_REWARD_TAB_3_2_TEXT
                }
            },
        }
    }

    UIHelper.ShowView(UIViewDef.XKDisplayRule,datas)
end

function M:OnClickHelp()
    local datas = {
        title = i18NStr.ACTIVITY_OKAROJI_RULE,
        contents = {
            {
                {
                    title = i18NStr.ACTIVITY_OKAROJI_RULE_TAB_1
                },
                {
                    content = DateUtil.TransLocalTimeByStr(i18NStr.ACTIVITY_OKAROJI_RULE_TAB_1_TEXT)
                },
                {
                    title = i18NStr.ACTIVITY_OKAROJI_RULE_TAB_2,
                },
                {
                    content = i18NStr.ACTIVITY_OKAROJI_RULE_TAB_2_TEXT
                },
                {
                    title = i18NStr.ACTIVITY_OKAROJI_RULE_TAB_3,
                },
                {
                    content2 = i18NStr.ACTIVITY_OKAROJI_RULE_TAB_3_TEXT
                }
            }
         
        }
    }
    UIHelper.ShowView(UIViewDef.XKTip,datas)
end

--界面销毁
function M:OnDestroy()

end

function M:OnCampBattleInfo(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    local page_info = self.actXuanXueOrKeXueModel:GetPageInfo()
    if page_info == nil then
        return
    end

    if page_info.team == 0 then
        uiElemsBinder.doneNode:SetActive(false)
        uiElemsBinder.normalNode:SetActive(true)
    else
        uiElemsBinder.doneNode:SetActive(true)
        uiElemsBinder.normalNode:SetActive(false)

        local k_pg_val = page_info.teamScoreInfo["2"]
        local x_pg_val = page_info.teamScoreInfo["1"]
        if page_info.team == 1 then
            uiElemsBinder.kMe:SetActive(false)
            uiElemsBinder.xMe:SetActive(true)
        else
            uiElemsBinder.kMe:SetActive(true)
            uiElemsBinder.xMe:SetActive(false)
        end

        if self.set_flag == false then
            self.curShowRankType = page_info.team 
            self.set_flag  =true
        end

        -- 玄学部分
        uiElemsBinder.xPtTxt.text = string.format("%s%s",i18NStr.ACTIVITY_OKAROJI_INFO_1 ,FormatUtil.FormatAmout8(page_info.teamScoreInfo["1"]))
        uiElemsBinder.kPtTxt.text = string.format("%s%s",i18NStr.ACTIVITY_OKAROJI_INFO_2,FormatUtil.FormatAmout8(page_info.teamScoreInfo["2"]))
        if page_info.score == 0 then
            uiElemsBinder.xScoreTxt.text = string.format("%s%s",i18NStr.ACTIVITY_OKAROJI_INFO_3,i18NStr.ai_study_challenge_rank_unranked)
        else
            uiElemsBinder.xScoreTxt.text = string.format("%s%s",i18NStr.ACTIVITY_OKAROJI_INFO_3,page_info.rank)
        end
        uiElemsBinder.kScoreTxt.text = string.format("%s%s",i18NStr.ACTIVITY_OKAROJI_INFO_4,page_info.score)
        if page_info.rank > 100 then
            local rank_str = string.format(i18NStr.SUMMER_LIVE_RANK_FORMAT_2,page_info.beyondRatio).."%"
            uiElemsBinder.xScoreTxt.text = string.format("%s%s",i18NStr.ACTIVITY_OKAROJI_INFO_3,rank_str)
        end
        
        if x_pg_val == 0 and k_pg_val == 0 then
            uiElemsBinder.xPgTxt.text = "0%"
            uiElemsBinder.kPgTxt.text = "0%"
            uiElemsBinder.xProgress.fillAmount = 0.5
        else
            local pa,pb = self:CalculatePercent(x_pg_val,k_pg_val)
            uiElemsBinder.xPgTxt.text = pa.."%"
            uiElemsBinder.kPgTxt.text = pb.."%"
            uiElemsBinder.xProgress.fillAmount = pa / 100 
        end
    end
end

function M:CalculatePercent(a, b)
    local total = a + b
    if total == 0 then
        return 0, 0
    end
    local pa = math.floor(a * 100 / total + 0.5)
    local pb = 100 - pa
    return pa, pb 
end


function M:OnCampBattleChoose(data,req_data)
    if data[1] then
        local award = data[1]
        CommonHelper.ShowReward({[1] = {itemID = award.itemId, num = award.count}})
    end
    self.actXuanXueOrKeXueModel:campBattleInfo(self.activity_id)
end

function M:OnCampBattleRank(data,req_data)
    
    local rank_data = self.actXuanXueOrKeXueModel:GetRankData(req_data.team)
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

    elemsBinder.reward.text = FormatUtil.FormatAmout8(data.value)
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


function M:FillSelfRank()
    self.detailRankBinder.selfRank:SetActive(true)
    local rank_data = self.actXuanXueOrKeXueModel:GetRankData(self.curShowRankType)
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
                elemsBinder.rankCount.text = string.format(i18NStr.SUMMER_LIVE_RANK_FORMAT_2,data.ratio).."%"
            else
                elemsBinder.rankCount.text = data.rank;
            end
        else
            elemsBinder.waitRanking.text = i18NStr.RANK_UNRANKING;
            elemsBinder.waitRanking.gameObject:SetActive(true)
            elemsBinder.normalRank:SetActive(false)
        end
    end

    elemsBinder.reward.text = FormatUtil.FormatAmout8(data.value);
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
    local rank_data = self.actXuanXueOrKeXueModel:GetRankData(self.curShowRankType)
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
    local rank_data = self.actXuanXueOrKeXueModel:GetRankData(self.curShowRankType)
    if rank_data == nil then
        self.actXuanXueOrKeXueModel:campBattleRank(self.activity_id,self.curShowRankType)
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


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)    
    uiElemsBinder.xTxt.text = i18NStr.ACTIVITY_OKAROJI_JOIN_LUCK
    uiElemsBinder.kTxt.text = i18NStr.ACTIVITY_OKAROJI_JOIN_SKILL
    uiElemsBinder.content.text = i18NStr.ACTIVITY_OKAROJI_JOIN_TIPS_1
    uiElemsBinder.desc.text = i18NStr.ACTIVITY_OKAROJI_JOIN_TIPS_2
    uiElemsBinder.titleRank.text = i18NStr.ONE_ROUND_RANK
    uiElemsBinder.timeTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.ACTIVITY_OKAROJI_TIME)
    uiElemsBinder.kMeTxt.text = i18NStr.ai_study_review_ai_me
    uiElemsBinder.xMeTxt.text = i18NStr.ai_study_review_ai_me
    local detailRankBinder = self.detailRankBinder
    detailRankBinder.text2.text = i18NStr.ACTIVITY_OKAROJI_SKILL
    detailRankBinder.select_Text2.text = i18NStr.ACTIVITY_OKAROJI_SKILL
    detailRankBinder.text.text = i18NStr.ACTIVITY_OKAROJI_LUCK
    detailRankBinder.select_Text.text = i18NStr.ACTIVITY_OKAROJI_LUCK
    detailRankBinder.textTitle.text =  i18NStr.ONE_ROUND_RANK
    detailRankBinder.emptyTips.text = i18NStr.RANK_EMPTY
    
end

return M
