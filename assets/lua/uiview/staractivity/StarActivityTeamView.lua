--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/10/12 12:19:28
    Comment: 
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIListView = require "UIView.Common.UIListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end
local simpleRankIcon = {"left_paihang_icon1","left_paihang_icon2","left_paihang_icon3"}
local detailRankIcon = {"one_round_rankings_icon_rank1", "one_round_rankings_icon_rank2", "one_round_rankings_icon_rank3"}
local SimpleRankCount = 4

local stageProgressMap = {
    [0]=0,
    [1]=0.163,
    [2]=0.42,
    [3]=0.69,
    [4]=1
}

local stageProgressPointMap = {
    [1]=4500000,
    [2]=7500000,
    [3]=15000000,
    [4]=30000000
}
local lockedMap = {
    [1]=2,
    [2]=4,
    [3]=6,
    [4]=11
}

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
    ---@type ExTeamGiftPageData
    self.exTeamGiftPageData = nil
    self.detailRankBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.detailAnimRoot)
    self.selfRankBinder = CommonHelper.GetUIElemBinder(self.detailRankBinder.selfRank)
    self.teamGiftSendBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.teamGiftSendView)
    self.rewardBinders = {}
    for i,go in pairs(self.uiElemsBinder.rewardList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        table.insert(self.rewardBinders,binder)
    end
    self.detailRankList = UIListView.new(self.detailRankBinder.list, self.OnInitDetailRank, self.OnUpdateDetailRank, self)
    self.simpleRankList = UIListView.new(self.uiElemsBinder.rankListView, self.OnInitSimpleRank, self.OnUpdateSimpleRank, self)
    self.sendRewardItemList = SimpleListView.new(self.teamGiftSendBinder.scrollRoot, self.teamGiftSendBinder.giftItem, self.OnInitSendRewardItem, self.OnUpdateSendRewardItem, self)
    self.isRankShow = false
    self.isHelpViewShow = false
    self.curSelectRewardIndex = nil
    self.buyCount = 1
    self.maxBuyCount = 999
    self.bubblecaches = {}
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.rewardGetShow:SetActive(false)
    self.starActivityModel:exTeamGiftPage()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.expBtn, self.OnClickExpBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.stageProgressShow, self.OnClickDuanRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.loveValueBtn, self.OnClickLoveValueBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHomeBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.personalRewardBtn, self.OnClickPersonalRewardBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.raceRewardBtn, self.OnClickRaceRewardBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpButton, self.OnClickHelpButton)
    UITools.AddSelfClickHandle(self, uiElemsBinder.showRankBtn, self.OnClickShowRankBtn)

    local teamGiftSendBinder = self.teamGiftSendBinder
    UITools.AddSelfClickHandle(self,teamGiftSendBinder.closeGiftSendButton,self.OnClickCloseGiftSendBtn)
    UITools.AddSelfClickHandle(self,teamGiftSendBinder.sendViewClickMask,self.OnClickCloseGiftSendBtn)
    UITools.AddSelfButtonClick(self,teamGiftSendBinder.sendGiftButton,self.OnClickSendGiftBtn)
    UITools.AddSelfClickHandle(self,teamGiftSendBinder.reducebtn,self.OnClickReduceBtn)
    UITools.AddSelfClickHandle(self,teamGiftSendBinder.addBtn,self.OnClickAddBtn)
    UITools.AddSelfClickHandle(self,teamGiftSendBinder.addTenBtn,self.OnClickAddTenBtn)
    for index,binder in pairs(self.rewardBinders) do
        UITools.AddSelfClickHandle(self, binder.rewardClick, self.OnClickRewardClick,index)
    end

    local detailRankBinder = self.detailRankBinder
    UITools.AddSelfClickHandle(self,detailRankBinder.close,self.OnClickDetailRankMask)
    UITools.AddSelfClickHandle(self, detailRankBinder.detailRankMask, self.OnClickDetailRankMask)
    UITools.AddSelfClickHandle(self,detailRankBinder.selfRank,self.OnClickSelfHead)

    Event.AddSelfListener(self, NetEvt.exTeamGiveGift, self.OnExTeamGiveGift)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.exTeamGiftPage, self.RefershView)
    Event.AddSelfListener(self, NetEvt.exTeamGiftRank, self.ShowRank)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefershView()
    self.exTeamGiftPageData = self.starActivityModel:GetExTeamGiftPageData()
    --刷新排行榜
    self:RefershRankShow()
    --刷新顶部货币什么的
    self:RefershTopShow()
    --刷新应援奖励进度
    self:RefershCenterGiftShow()
    --刷新应援奖励
    self:RefershHelpRewardShow()
    --刷新红点
    self:RefershRewardRed()
end

function M:RefershRewardRed()
    if self.exTeamGiftPageData.giftAward then
        self.uiElemsBinder.personalRewardReddot:SetActive(true)
    else
        self.uiElemsBinder.personalRewardReddot:SetActive(false)
    end
end

function M:RefershHelpRewardShow()
    if self.isHelpViewShow then
        self.curSelectRewardIndex = self.curSelectRewardIndex or 1
        self.uiElemsBinder.teamGiftSendView.gameObject:SetActive(true)
        self.teamGiftSendBinder.giftNameText.text = i18NStr["FLKZ_SUPPORT_GIFT_NAME_"..self.curSelectRewardIndex]
        self.teamGiftSendBinder.giftDesText.text = i18NStr["FLKZ_SUPPORT_GIFT_DESC_"..self.curSelectRewardIndex]
        self.teamGiftSendBinder.selectIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityTeamGift", "bottom_liwu"..self.curSelectRewardIndex)
        self:RefreshBtnState()
        self.sendRewardItemList:UpdateListData({1,2,3})
    else
        self.uiElemsBinder.teamGiftSendView.gameObject:SetActive(false)
    end
end

function M:GetNumByK(num)
    if num >= 100000 then
        return math.floor(num / 1000).."K"
    end
    return num
end

function M:RefershCenterGiftShow()
    self.uiElemsBinder.rewardGetShow:SetActive(true)
    local fullTasksData = self.exTeamGiftPageData.fullTasks
    if fullTasksData == nil then
        return
    end
    for idx,binder in pairs(self.rewardBinders or {}) do
        local task_data = fullTasksData.tasks[idx]
        binder.normalIcon:SetActive(task_data.status == EnumDefine.TaskStatus.Todo)
        binder.lightIcon:SetActive(task_data.status == EnumDefine.TaskStatus.Finish)
        binder.getedIcon:SetActive(task_data.status == EnumDefine.TaskStatus.Received)
        binder.rewardText.text = self:GetNumByK(task_data.point)
    end
    self.uiElemsBinder.serverRewardValueTxt.text = "("..self:GetNumByK(fullTasksData.curPoint) .. "/" .. self:GetNumByK(fullTasksData.maxPoint)..")"
    self.uiElemsBinder.awardSlider.value = self:GetCurSliderValue(fullTasksData.curPoint)
end

function M:GetCurSliderValue(curPoint)
    local preValue = 0
    local preStageValue = 0
    local curStageMaxValue = 0
    local curStagePrc = 0
    for i=1,#stageProgressPointMap do
        if curPoint >= stageProgressPointMap[i] then
            preValue = stageProgressMap[i]
        else
            curStageMaxValue = stageProgressPointMap[i]
            preStageValue = stageProgressPointMap[i-1] and stageProgressPointMap[i-1] or 0
            curStagePrc = stageProgressMap[i] - stageProgressMap[i-1]
            break
        end
    end
    if preValue >= 1 then
        return 1
    end
    local stageMax = curStageMaxValue - preStageValue
    local stageValue = curPoint - preStageValue
    preValue = preValue + (stageValue / stageMax) * curStagePrc
    if preValue > 0 and preValue <= 0.02 then
        preValue = 0.02
    end
    return preValue
end

function M:RefershTopShow()
    --货币刷新
    self:OnExpNumChange()
    --刷新应援值
    self.uiElemsBinder.loveValueText.text = self.exTeamGiftPageData.point
    --刷新进度值
    local userData = self.exTeamGiftPageData.user
    self.uiElemsBinder.rankImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivity", self.starActivityModel:GetLevelImgStrByTitle(userData.title))
    self.uiElemsBinder.progressTxt.text = userData.exp .. "/" .. userData.levelExp
    self.uiElemsBinder.exLvText.text = "Lv." .. userData.level
    local precent = userData.exp / userData.levelExp
    self.uiElemsBinder.stageProgress.fillAmount = precent
end

--排行榜
function M:RefershRankShow()
    if self.isRankShow == false then
        self:ShowSimpleRank()
    else
        self.starActivityModel:exTeamGiftRank()
    end
end

---@param selfUserRank UserRank
function M:FillSelfRank(selfUserRank,totalCount)
    self.detailRankBinder.selfRank:SetActive(true)
    local elemsBinder = self.selfRankBinder
    if selfUserRank.rank <= 3 and selfUserRank.rank > 0 then
        elemsBinder.normalRank:SetActive(false)
        elemsBinder.rank.gameObject:SetActive(true)
        local rankRes = detailRankIcon[selfUserRank.rank]
        elemsBinder.rank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityOneRoundFight",rankRes)
        elemsBinder.rank:SetNativeSize()
    else
        elemsBinder.normalRank:SetActive(true)
        elemsBinder.rank.gameObject:SetActive(false)
        if selfUserRank.rank > 0 then
            if selfUserRank.rank > 100 and totalCount and totalCount > 0 then
                local value = math.ceil((selfUserRank.rank / totalCount) * 100)
                elemsBinder.rankCount.text = string.format(i18NStr.STAR_LIVE_RANK_FORMAT_2,value.."%")
            else
                elemsBinder.rankCount.text = selfUserRank.rank
            end
        else
            elemsBinder.rankCount.text = i18NStr.RANK_UNRANKING
        end
    end
    elemsBinder.lovelyValue.text = FormatUtil.FormatAmout7(selfUserRank.point);
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local user_base_data = playerModel:GetHomeUserBaseData(4)
    --elemsBinder.nickName.text = user_base_data.nickname
    local playerName = user_base_data.nickname
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,user_base_data.userTag,EnumDefine.NameTagLayoutType.Left)

    local frame_id = user_base_data.profileFrameID;
    CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame,nil,Vector3.New(0.6,0.6,0.6));
    elemsBinder.avator.sprite = UIHelper.LoadCustomHead(user_base_data.headID,user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache);
end


function M:ShowRank()
    self.timerTable:Append(function()
        self.uiElemsBinder.detailAnimRoot:SetActive(true)
    end,0,1)
    local data = self.starActivityModel:GetExTeamGiftRankResultData()
    if nil == data then
        logError("exTeamGiftRankResultData is nil!!!!!!!")
        return
    end
    local rankListsData = data.rankList
    if rankListsData == nil or #rankListsData <= 0 then
        self.detailRankBinder.empty:SetActive(true)
    else
        self.detailRankBinder.empty:SetActive(false)
        self.detailRankList:UpdateListData(rankListsData)
    end
    self:FillSelfRank(data.self,data.totalCount)
end

function M:CloseRank()
    self.timerTable:Append(function()
        self.uiElemsBinder.detailAnimRoot:SetActive(false)
    end,0.2,1);
    self.detailRankBinder.detailAnim:Play("DetailAnimRoot_Close",0,0);
end

function M:ShowSimpleRank()
    --self.uiElemsBinder.detailAnimRoot:SetActive(false)
    local ranks = self.exTeamGiftPageData.ranks
    if nil == ranks or #ranks <= 0 then
        self.uiElemsBinder.simpleAnimRoot:SetActive(false)
    else
        self.timerTable:Append(function()
            self.uiElemsBinder.simpleAnimRoot:SetActive(true)
        end,0,1)

        self.simpleRankListData = {}
        for i = 1, SimpleRankCount do
            if ranks ~= nil and ranks[i] ~= nil then
                self.simpleRankListData[i] = ranks[i]
            else
                self.simpleRankListData[i] = {rank=i,id=0}
            end
        end
        self.simpleRankList:UpdateListData(self.simpleRankListData)
    end
end

function M:OnClickSendRewardItem(itemGo,data)
    self.buyCount = 1
    self.curSelectRewardIndex = data.data or 1
    --刷新选中栏
    self.sendRewardItemList:ReloadDatas()
    self:RefershHelpRewardShow()
end

function M:OnInitSendRewardItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickSendRewardItem, item_info)
    return item_info
end

function M:OnUpdateSendRewardItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityTeamGift", "bottom_liwu"..data)
    elemsBinder.priceText.text = self:GetRewardValueByGiftId(data)
    elemsBinder.selectBg.gameObject:SetActive(self.curSelectRewardIndex == data)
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
    local rankRes = simpleRankIcon[data.rank];
    if rankRes == nil then
        rankRes = simpleRankIcon[3];
    end
    elemsBinder.rank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityTeam",rankRes)
    if data.id == 0 then
        elemsBinder.mask.gameObject:SetActive(false)
        elemsBinder.frame.gameObject:SetActive(false)
        elemsBinder.bg:SetActive(true)
    else
        elemsBinder.mask.gameObject:SetActive(true)
        elemsBinder.frame.gameObject:SetActive(true)
        elemsBinder.bg:SetActive(false)
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        if playerModel:GetUserID() == data.id then
            local user_base_data = playerModel:GetHomeUserBaseData(4)
            local frame_id = user_base_data.profileFrameID;
            CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame,nil,Vector3.New(0.5,0.5,0.5));
            elemsBinder.avator.sprite = UIHelper.LoadCustomHead(user_base_data.headID,user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache);
        else
            elemsBinder.avator.sprite = UIHelper.LoadCustomHead(data.headID,data.roleId, data.skinId,data.model, self.uiResLoaderCmptCache);
            local frame_id = data.profileFrameId;
            CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame,nil,Vector3.New(0.5,0.5,0.5));
        end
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

---@param data UserRank
function M:OnUpdateDetailRank(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data.rank <= 3 then
        elemsBinder.normalRank:SetActive(false)
        elemsBinder.rank.gameObject:SetActive(true)
        local rankRes = detailRankIcon[data.rank];
        elemsBinder.rank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityOneRoundFight",rankRes)
        elemsBinder.rank:SetNativeSize()
    else
        elemsBinder.normalRank:SetActive(true)
        elemsBinder.rank.gameObject:SetActive(false)
        elemsBinder.rankCount.text = data.rank;
    end
    elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityTeam", "left_item_image"..(data_idx % 2 + 1) % 2 + 1)
    elemsBinder.lovelyValue.text = FormatUtil.FormatAmout7(data.point);
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local userID = playerModel:GetUserID();
    local playerName
    if userID == data.id then
        elemsBinder.selfBG:SetActive(true)
        elemsBinder.bg:SetActive(false)
        local user_base_data = playerModel:GetHomeUserBaseData(4)
        --elemsBinder.nickName.text = csharp.Util.GetLimitText(elemsBinder.nickName,user_base_data.nickname,277, "...")
        playerName = csharp.Util.GetLimitText(elemsBinder.nickName,user_base_data.nickname,277, "...")
        UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,user_base_data.userTag,EnumDefine.NameTagLayoutType.Left)
        local frame_id = user_base_data.profileFrameID;
        CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame,nil,Vector3.New(0.6,0.6,0.6));
        elemsBinder.avator.sprite = UIHelper.LoadCustomHead(user_base_data.headID,user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache);
    else
        elemsBinder.selfBG:SetActive(false)
        elemsBinder.bg:SetActive(true)
        elemsBinder.avator.sprite = UIHelper.LoadCustomHead(data.headID,data.roleId, data.skinId,data.model, self.uiResLoaderCmptCache);
        local frame_id = data.profileFrameId
        local show_nick_name = CommonHelper.GetPlayerNickName(EnumDefine.LiveType.Rank,data.id,data.nickname,data.roleId,nil,nil,nil,nil,data.model)
        CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame,nil,Vector3.New(0.6,0.6,0.6))
        --elemsBinder.nickName.text = csharp.Util.GetLimitText(elemsBinder.nickName,show_nick_name,277, "...")
        playerName = csharp.Util.GetLimitText(elemsBinder.nickName,show_nick_name,277, "...")
        UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,data.userTag,EnumDefine.NameTagLayoutType.Left)
    end

end

function M:OnClickSimpleHead(go,item_info)
    UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.id,4)
end

function M:OnClickSelfHead()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local playerId = playerModel:GetUserID()
    UIHelper.ShowView(UIViewDef.PersonalPopup, playerId,4)
end

function M:GetGiftVale(giftId,num)
    local val1,val2
    if giftId == 1 then
        val1,val2 = 10,10
    elseif giftId == 2 then
        val1,val2 = 55,55
    elseif giftId == 3 then
        val1,val2 = 110,110
    end
    return val1*num,val2*num
end

function M:OnExTeamGiveGift(addExp,addPoint)
    self.buyCount = 1
    self:PlayBubble(addExp,addPoint)
    self:RefershHelpRewardShow()
end

function M:PlayBubble(addExp,addPoint)
    local val1,val2 = addExp,addPoint
    local bubble = nil
    if #self.bubblecaches > 0 then
        bubble = self.bubblecaches[#self.bubblecaches]
        table.remove(self.bubblecaches)
    else
        bubble = FunctionUtil.newObject(self.uiElemsBinder.bubble, self.uiElemsBinder.ccContent)
    end
    local binder = CommonHelper.GetUIElemBinder(bubble)
    bubble:SetActive(true)
    binder.icon1Go.gameObject:SetActive(false)
    binder.icon2Go.gameObject:SetActive(false)
    if val1 then
        binder.icon1Go.gameObject:SetActive(true)
        binder.bubbleTxt1.text = string.format("+%s",val1)
    end
    if val2 then
        binder.icon2Go.gameObject:SetActive(true)
        binder.bubbleTxt2.text = string.format("+%s",val2)
    end
    self.bubble_timer = self.timerTable:Append(function()
        bubble:SetActive(false)
        table.insert(self.bubblecaches,bubble)
    end, 1.3, 1)
    SoundManager.Play(EnumDefine.SoundName.FeelBubble, SoundType.UI)
end

function M:OnExpNumChange()
    local expTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.FLHSHelp)
    self.uiElemsBinder.expText.text = FormatUtil.FormatAmout7(expTextNum)
end

function M:OnClickHomeBtn()
    self:Close()
    self.starActivityModel:CloseAllFLHSPanel()
end

function M:OnClickPersonalRewardBtn()
    CommonHelper.GameFlowLog("activity_furinkazan_gifting_self_reward_receive")
    UIHelper.ShowView(UIViewDef.StarActivityPersonalReward)
end

function M:OnClickRaceRewardBtn()
    UIHelper.ShowView(UIViewDef.StarActivityTeamRaceReward)
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.StarActivityRule,3)
end

function M:OnClickHelpButton()
    self.isHelpViewShow = true
    self.uiElemsBinder.teamGiftSendView:SetActive(true)
    self:RefershHelpRewardShow()
end

function M:OnClickRewardClick(go,index)
    ---@type FullPointTaskData
    local taskData = self.exTeamGiftPageData.fullTasks.tasks[index]
    if taskData.status == EnumDefine.TaskStatus.Finish then
        self.starActivityModel:exTeamFullGiftAward(index,taskData.awards)
    else
        if self.exTeamGiftPageData.fullTasks.curPoint >= taskData.point and taskData.status == EnumDefine.TaskStatus.Todo then
            if 20000000 <= taskData.point then
                CommonHelper.ShowTips(string.format(i18NStr.FLKZ_SUPPORT_ERROR_CODE_2,lockedMap[index]))
            else
                CommonHelper.ShowTips(string.format(i18NStr.FLKZ_SUPPORT_ERROR_CODE_1,lockedMap[index]))
            end
        end
        local rewardData = taskData.awards
        local pos = go.transform.position
        pos.y = pos.y + 0.25
        local isGeted = taskData.status == EnumDefine.TaskStatus.Received
        UIHelper.ShowView(UIViewDef.StarActivityTeamGiftTip,rewardData,pos,isGeted)
    end
end

function M:OnClickLoveValueBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.FLKZ_SUPPORT_VALUE_TIPS, pos)
end

function M:OnClickExpBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..10502], pos)
end

function M:OnClickDuanRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.StarActivityRule,1)
end

function M:OnClickShowRankBtn()
    self.isRankShow = true
    self:RefershRankShow()
end

function M:OnClickDetailRankMask()
    self.isRankShow = false
    self:CloseRank()
    self:RefershRankShow()
end

function M:OnClickCloseGiftSendBtn()
    self.isHelpViewShow = false
    self.uiElemsBinder.teamGiftSendView:SetActive(false)
end

function M:OnClickSendGiftBtn()
    local hasNumOrigin = self.bagpackModel:GetItemNum(EnumDefine.ItemID.FLHSHelp)
    local total_num =  self.buyCount * self:GetRewardValueByGiftId(self.curSelectRewardIndex)
    if total_num > hasNumOrigin then
        CommonHelper.ShowTips(i18NStr.FLKZ_SCHEDULE_PREDICTION_FAIL)
        return
    end
    CommonHelper.GameFlowLog("activity_furinkazan_gifting_give_pop_up_click")
    self.starActivityModel:exTeamGiveGift(self.curSelectRewardIndex,self.buyCount)
end

function M:OnClickReduceBtn()
    self.buyCount = math.max(self.buyCount - 1,1)
    self:RefreshBtnState()
end

function M:OnClickAddBtn()
    local singlePrice = self:GetRewardValueByGiftId(self.curSelectRewardIndex)
    local hasNumOrigin = self.bagpackModel:GetItemNum(EnumDefine.ItemID.FLHSHelp)
    local tempTotle = self.buyCount + 1
    if tempTotle * singlePrice > hasNumOrigin then
        tempTotle = math.floor(hasNumOrigin / singlePrice)
    end
    self.buyCount = math.max(tempTotle,1)
    self:RefreshBtnState()
end

function M:OnClickAddTenBtn()
    local singlePrice = self:GetRewardValueByGiftId(self.curSelectRewardIndex)
    local hasNumOrigin = self.bagpackModel:GetItemNum(EnumDefine.ItemID.FLHSHelp)
    local tempTotle = self.buyCount + 10
    if tempTotle * singlePrice > hasNumOrigin then
        tempTotle = math.floor(hasNumOrigin / singlePrice)
    end
    self.buyCount = math.max(tempTotle,1)
    self:RefreshBtnState()
end


function M:RefreshBtnState()
    local total_num =  self.buyCount * self:GetRewardValueByGiftId(self.curSelectRewardIndex)
    self.teamGiftSendBinder.mainPriceText.text = total_num
    self.teamGiftSendBinder.addNum.text = self.buyCount
end

function M:GetRewardValueByGiftId(giftId)
    if giftId == 1 then
        return 1000
    elseif giftId == 2 then
        return 5000
    elseif giftId == 3 then
        return 10000
    end
end

function M:OnClickClose()
    if self.isHelpViewShow then
        self:OnClickCloseGiftSendBtn()
    elseif self.isRankShow then
        self:OnClickDetailRankMask()
    else
        self:Close()
    end
end

function M:OnClose()
    Event.Brocast(InternalEvt.starActivityMainPlayAnimator)
    --刷新红点
    self.starActivityModel:eXTeamPage()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    if self.teamGiftSendBinder then
        LocalizationUtil.UpdateUILanguage(self.teamGiftSendBinder)
    end
end

return M
