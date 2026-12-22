--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/7/31 12:06:59
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIListView = require "UIView.Common.UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local M = class(UIViewBase)

local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(197 / 255, 197 / 255, 197 / 255, 1),
}

local tabInitNames = {" "," "," "}
local tabName1 = {i18NStr.FLKZ_RANKING_FIRST_LABEL_1,i18NStr.FLKZ_RANKING_FIRST_LABEL_2}
local tabName2 = {i18NStr.FLKZ_RANKING_FIRST_LABEL_3,i18NStr.FLKZ_RANKING_FIRST_LABEL_4,i18NStr.FLKZ_RANKING_FIRST_LABEL_5}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type EXTeamRankItemData[]
    self.rankItemData = nil
    ---@type EXTeamRankItemData
    self.curSelfItemData = nil
    self.selfItemBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.selfRankItem)
    self.selfItemBinder1 = CommonHelper.GetUIElemBinder(self.selfItemBinder.rankStyle1)
    self.selfItemBinder2 = CommonHelper.GetUIElemBinder(self.selfItemBinder.rankStyle2)

    self.rankItemLsitBinder = {}
    self.rankItemLsitData = {}
    for index,item in pairs(self.uiElemsBinder.rankItemLsit) do
        self.rankItemLsitBinder[index] = CommonHelper.GetUIElemBinder(item)
    end

    self.itemListView = UIListView.new(self.uiElemsBinder.listView, self.OnInitItem, self.OnUpdateItem, self)
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.curTabSelectIndex = 1
    self.tabList = MultiToggleComp.new(self.uiElemsBinder.tabList, self.curTabSelectIndex, tab_clolors, self.OnTabChange, self)
   --[[ self.uiElemsBinder.listView.onScrolling = function ( ... )
        self:ClearTimers()
    end]]
end

---@param showItemData EXTeamRankItemData
function M:OnShow(showItemData)
    if nil == showItemData then
        local pageData = self.starActivityModel:GetEXTeamRankPageData()
        showItemData = pageData.items[EnumDefine.EXTeamRankKind.NewerPlayerPT]
    end
    self.timerTable = TimerTable.new()
    self.rankDatas = {}
    self.curShowRankType = showItemData.kind
    self.curTabSelectIndex = 1
    self.isShowReward = false
    self.isPlayEnterAnimator = true
    self:RefershBgView()
    self:OnTabChange()
    self:SetTabPageState()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickRankRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHomeBtn)

    UITools.AddSelfClickHandleSafe(self, self.selfItemBinder1.headClick, self.OnClickRankSelfHead)
    UITools.AddSelfClickHandleSafe(self, self.selfItemBinder2.headClick, self.OnClickRankSelfHead)

    UITools.AddSelfClickHandle(self, uiElemsBinder.leftBtn, self.OnClickChangeLeftBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightBtn, self.OnClickChangeRightBtn)

    for index,binder in pairs(self.rankItemLsitBinder) do
        UITools.AddSelfClickHandleSafe(self, binder.headGo, self.OnClickRankListItemHead,index)
    end
    Event.AddSelfListener(self, NetEvt.eXTeamRank, self.eXTeamRank)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

---@param eXTeamRankResultData EXTeamRankResultData
function M:eXTeamRank(eXTeamRankResultData)
    self.curShowEXTeamRankResultData = self.starActivityModel:GetEXTeamRankResultData(eXTeamRankResultData.kind)
    self:RefershView()
end

function M:RefershBgView()
    self.uiElemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivity", self.starActivityModel:GetBgStrByKind(self.curShowRankType))
    self.uiElemsBinder.roleGoImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivity", self.starActivityModel:GetRoleImgStrByKind(self.curShowRankType))
    self.uiElemsBinder.roleGoImg:SetNativeSize()
end

function M:RefershView()
    self:RefershBgView()
    self:SetListViewRect()
    local eXTeamRankResultData = self.curShowEXTeamRankResultData
    if eXTeamRankResultData.items == nil or #eXTeamRankResultData.items <= 0 then
        self:SetListEmpty(true)
    else
        self:SetListEmpty(false)
        self:RefershListAnimatorStart()
        self.itemListView:ScrollTo(1)
        self.itemListView:UpdateListData(eXTeamRankResultData.items)
        self:SetMainRankItem(eXTeamRankResultData.items[1],eXTeamRankResultData.items[2],eXTeamRankResultData.items[3])
        self:SetSelfPlayerData(eXTeamRankResultData.selfItem)
    end
    if self.changeDetail then
        self.uiElemsBinder.panelAnimator:Play("StarActivityRankDetailPanel",0,0)
        self.changeDetail = false
    end
end

function M:SetListEmpty(isEmpty,isRewardShow)
    self.uiElemsBinder.empty:SetActive(isEmpty)
    self.uiElemsBinder.rankListGo:SetActive(not isEmpty)
    if not isRewardShow then
        self.uiElemsBinder.leftNodeLsitGo:SetActive(not isEmpty)
    end
    if isEmpty then
        self.uiElemsBinder.selfRankItem:SetActive(false)
    end
end

function M:SetListViewRect(isReward)
    if isReward then
        self.uiElemsBinder.listViewRect.sizeDelta = Vector2.New(982,784.81)
        self.uiElemsBinder.listViewRect.localPosition = Vector3.New(0,5.59,0)
    else
        self.uiElemsBinder.listViewRect.sizeDelta = Vector2.New(982,626.8745)
        self.uiElemsBinder.listViewRect.localPosition = Vector3.New(0,84.56274,0)
    end
end

function M:SetMainRankItem(itemData1,itemData2,itemData3)
    self:UpdateMainRankItem(1,itemData1)
    self:UpdateMainRankItem(2,itemData2)
    self:UpdateMainRankItem(3,itemData3)
end

---@param itemData EXTeamRankItemData
function M:UpdateMainRankItem(index,itemData)
    local itemBinder = self.rankItemLsitBinder[index]
    self.rankItemLsitData[index] = itemData
    if nil == itemData then
        itemBinder.notText.text = i18NStr.RANK_EMPTY
        itemBinder.headGo:SetActive(false)
        itemBinder.notHeadGo:SetActive(true)
        return
    end
    itemBinder.headGo:SetActive(true)
    itemBinder.notHeadGo:SetActive(false)
    itemBinder.rankValueText.text = itemData.value
    UIHelper.SetCommNameTagShow(itemBinder.commNameShow,self.uiResLoaderCmptCache,CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,itemData),itemData.userTag,EnumDefine.NameTagLayoutType.Mid)
    --itemBinder.nameText.text =  CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,itemData)
    itemBinder.headImg.sprite = UIHelper.LoadCustomHead(itemData.headID,itemData.roleID, itemData.skinID,itemData.model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(itemData.profileFrameID,itemBinder.frameTrans)
    local bgPath
    if itemData.kind == EnumDefine.EXTeamRankKind.NewerPlayerPT then
        bgPath = "flhs_phb_feng_qizhi_"..index
    elseif itemData.kind == EnumDefine.EXTeamRankKind.OldPlayerPT then
        bgPath = "flhs_phb_lin_qizhi_"..index
    elseif itemData.kind == EnumDefine.EXTeamRankKind.MaxPoint then
        bgPath = "flhs_phb_huo_qizhi_"..index
    elseif itemData.kind == EnumDefine.EXTeamRankKind.IncrExp or itemData.kind == EnumDefine.EXTeamRankKind.MaxExp then
        bgPath = "flhs_phb_shan_qizhi_"..index
    end
    itemBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivity", bgPath)
end

---@param selfItemData EXTeamRankItemData
function M:SetSelfPlayerData(selfItemData)
    if selfItemData.kind == EnumDefine.EXTeamRankKind.Reward or selfItemData.kind == EnumDefine.EXTeamRankKind.Unknown then
        self.uiElemsBinder.selfRankItem:SetActive(false)
        return
    end
    self.curSelfItemData = selfItemData
    self.uiElemsBinder.selfRankItem:SetActive(true)
    if type(selfItemData.rank) == "number" then
        if selfItemData.rank == 0 then
            self.selfItemBinder.rankIcon.gameObject:SetActive(false)
            self.selfItemBinder.rankText.gameObject:SetActive(true)
            self.selfItemBinder.rankText.text = i18NStr.RANK_UNRANKING
        elseif selfItemData.rank <= 3 then
            self.selfItemBinder.rankText.gameObject:SetActive(false)
            self.selfItemBinder.rankIcon.gameObject:SetActive(true)
            self.selfItemBinder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_icon_rank"..selfItemData.rank)
            self.selfItemBinder.rankIcon:SetNativeSize();
        else
            self.selfItemBinder.rankIcon.gameObject:SetActive(false)
            self.selfItemBinder.rankText.gameObject:SetActive(true)
            self.selfItemBinder.rankText.text = selfItemData.rank
            if selfItemData.rank > 100 then
                self.selfItemBinder.rankText.text = "100+"
            end
        end
    else
        self.selfItemBinder.rankIcon.gameObject:SetActive(false)
        self.selfItemBinder.rankText.gameObject:SetActive(true)
        self.selfItemBinder.rankText.text = selfItemData.rank
    end

    if selfItemData.kind == EnumDefine.EXTeamRankKind.MaxExp then
        self.selfItemBinder.rankStyle1:SetActive(false)
        self.selfItemBinder.rankStyle2:SetActive(true)
        local itemBinder = self.selfItemBinder2
        --itemBinder.playerName.text = selfItemData.nickname
        local playerName = selfItemData.nickname
        UIHelper.SetCommNameTagShow(itemBinder.commNameShow,self.uiResLoaderCmptCache,playerName,selfItemData.userTag,EnumDefine.NameTagLayoutType.Left)
        itemBinder.exLvText.text = "Lv." .. selfItemData.user.level
        if selfItemData.user.exp >= selfItemData.user.levelExp then
            itemBinder.progressTxt.text = string.format("<color=#8F4B15>%s</color>",selfItemData.user.exp)
        else
            itemBinder.progressTxt.text = string.format("<color=#8F4B15>%s</color>/<color=#909090>%s</color>",selfItemData.user.exp,selfItemData.user.levelExp)
        end
        itemBinder.headImg.sprite = UIHelper.LoadCustomHead(selfItemData.headID,selfItemData.roleID, selfItemData.skinID,selfItemData.model, self.uiResLoaderCmptCache)
        itemBinder.progress.fillAmount = selfItemData.user.exp/selfItemData.user.levelExp
        itemBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivity", self.starActivityModel:GetLevelImgStrByTitle(selfItemData.user.title))
    else
        self.selfItemBinder.rankStyle1:SetActive(true)
        self.selfItemBinder.rankStyle2:SetActive(false)
        local itemBinder = self.selfItemBinder1
        local color
        if selfItemData.kind == EnumDefine.EXTeamRankKind.NewerPlayerPT then
            color = "<color=#2A63C1>%s</color>"
        elseif selfItemData.kind == EnumDefine.EXTeamRankKind.OldPlayerPT then
            color = "<color=#136E5B>%s</color>"
        elseif selfItemData.kind == EnumDefine.EXTeamRankKind.MaxPoint then
            color = "<color=#AB2D2D>%s</color>"
        elseif selfItemData.kind == EnumDefine.EXTeamRankKind.IncrExp then
            color = "<color=#8F4B15>%s</color>"
        end
        --itemBinder.playerName.text = selfItemData.nickname
        local playerName = selfItemData.nickname
        UIHelper.SetCommNameTagShow(itemBinder.commNameShow,self.uiResLoaderCmptCache,playerName,selfItemData.userTag,EnumDefine.NameTagLayoutType.Left)
        itemBinder.sourceText.text = string.format(color, selfItemData.value)
        itemBinder.headImg.sprite = UIHelper.LoadCustomHead(selfItemData.headID,selfItemData.roleID, selfItemData.skinID,selfItemData.model, self.uiResLoaderCmptCache)
    end
end

function M:OnInitItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    --[[for i,headGo in pairs(elemsBinder.headItemList) do
        --UITools.RemoveSelfClickHandle(self, headGo)
        UITools.AddSelfClickHandleSafe(self, headGo, self.OnClickRankHead, item_info)
    end]]
    UITools.AddSelfClickHandleSafe(self, elemsBinder.clickGo, self.OnClickRankHead, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.icon1, self.OnClickExIcon)
    UITools.AddSelfClickHandle(self, elemsBinder.icon2, self.OnClickExIcon2)
    return item_info
end

---@param data EXTeamRankItemData
function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local itemKind = data.kind
    for i,v in pairs(elemsBinder.itemStyleList) do
        v:SetActive(false)
    end
    elemsBinder.itemStyleList[itemKind]:SetActive(true)
    local itemBinder = CommonHelper.GetUIElemBinder(elemsBinder.itemStyleList[itemKind])
    if self.playerModel:GetUserID() == data.userID then
        elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivity", "flhs_phb_tongyong_di3_wo")
    else
        elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivity", "flhs_phb_tongyong_di"..(data_idx % 2 + 1) % 2 + 1)
    end
    if type(data.rank) == "number" then
        if data.rank <= 3 then
            elemsBinder.rankText.gameObject:SetActive(false)
            elemsBinder.rankIcon.gameObject:SetActive(true)
            elemsBinder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_icon_rank"..data.rank)
            elemsBinder.rankIcon:SetNativeSize();
        else
            elemsBinder.rankIcon.gameObject:SetActive(false)
            elemsBinder.rankText.gameObject:SetActive(true)
            elemsBinder.rankText.text = data.rank
            if data.rank > 100 then
                elemsBinder.rankText.text = "100+"
            end
        end
    else
        elemsBinder.rankIcon.gameObject:SetActive(false)
        elemsBinder.rankText.gameObject:SetActive(true)
        elemsBinder.rankText.text = data.rank
    end

    if itemKind == EnumDefine.EXTeamRankKind.NewerPlayerPT or itemKind == EnumDefine.EXTeamRankKind.OldPlayerPT or itemKind == EnumDefine.EXTeamRankKind.MaxPoint or itemKind == EnumDefine.EXTeamRankKind.IncrExp then
        --强豪榜 / 精锐榜 / 气势榜 / 应援榜 （月榜）
        --itemBinder.playerName.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
        local playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
        UIHelper.SetCommNameTagShow(itemBinder.commNameShow,self.uiResLoaderCmptCache,playerName,data.userTag,EnumDefine.NameTagLayoutType.Left)
        itemBinder.sourceText.text = data.value
        itemBinder.headImg.sprite = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
    elseif itemKind == EnumDefine.EXTeamRankKind.MaxExp then   --应援榜（总榜）
        --itemBinder.playerName.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
        local playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
        UIHelper.SetCommNameTagShow(itemBinder.commNameShow,self.uiResLoaderCmptCache,playerName,data.userTag,EnumDefine.NameTagLayoutType.Left)
        itemBinder.exLvText.text = "Lv." .. data.user.level
        if data.user.exp >= data.user.levelExp then
            itemBinder.progressTxt.text = string.format("<color=#8F4B15>%s</color>",data.user.exp)
        else
            itemBinder.progressTxt.text = string.format("<color=#8F4B15>%s</color>/<color=#909090>%s</color>",data.user.exp,data.user.levelExp)
        end
        itemBinder.headImg.sprite = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
        itemBinder.progress.fillAmount = data.user.exp/data.user.levelExp
        itemBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivity", self.starActivityModel:GetLevelImgStrByTitle(data.user.title))
    elseif itemKind == EnumDefine.EXTeamRankKind.Reward then    --纯奖励展示
        itemBinder.exp1Text.text = data.exp1Value or 0
        itemBinder.exp2Text.text = data.exp2Value or 0
    end
    if self.isReadyPlayAnimator and self.animatorPlayNum and self.animatorPlayNum <= 5 then
        elemsBinder.itemRootRect.gameObject:SetActive(false)
        self.timerTable:Append(function()
            if nil == elemsBinder.animator then
                return
            end
            elemsBinder.animator.enabled = true
            elemsBinder.itemRootRect.gameObject:SetActive(true)
            elemsBinder.animator:Play("ItemRoot",0,0)
        end,self.animatorDelayTime,1)
        self.animatorDelayTime = self.animatorDelayTime + 0.02
        self.animatorPlayNum = self.animatorPlayNum + 1
    else
        elemsBinder.itemRootRect.gameObject:SetActive(true)
    end
end

function M:OnClickRankHead(go,item_info)
    if self.isShowReward then
        return
    end
    ---@type EXTeamRankItemData
    local data = item_info.data
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userID)
end

function M:OnClickExIcon(go)
    local postion = go.transform.position
    postion.y = postion.y - 0.09
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 10040, num = 1}, postion)
end

function M:OnClickExIcon2(go)
    local postion = go.transform.position
    postion.y = postion.y - 0.09
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 10502, num = 1}, postion)
end

function M:OnClickChangeLeftBtn()
    local isRaceEnd = self.starActivityModel:CheckIsActivityEnd(1,true)
    if isRaceEnd then
        return
    end
    local nextKind
    if self.curShowRankType == EnumDefine.EXTeamRankKind.NewerPlayerPT then
        nextKind = EnumDefine.EXTeamRankKind.IncrExp
    elseif self.curShowRankType == EnumDefine.EXTeamRankKind.OldPlayerPT then
        nextKind = EnumDefine.EXTeamRankKind.NewerPlayerPT
    elseif self.curShowRankType == EnumDefine.EXTeamRankKind.MaxPoint then
        nextKind = EnumDefine.EXTeamRankKind.OldPlayerPT
    elseif self.curShowRankType == EnumDefine.EXTeamRankKind.IncrExp or self.curShowRankType == EnumDefine.EXTeamRankKind.MaxExp then
        nextKind = EnumDefine.EXTeamRankKind.MaxPoint
    end
    self.changeDetail = true
    self:ClearTimers()
    self.curShowRankType = nextKind
    self.curTabSelectIndex = 1
    self.tabList:SetSelect(self.curTabSelectIndex)
    self.isPlayEnterAnimator = true
    self:OnTabChange()
end

function M:OnClickChangeRightBtn()
    local isRaceEnd = self.starActivityModel:CheckIsActivityEnd(1,true)
    if isRaceEnd then
        return
    end
    local nextKind
    if self.curShowRankType == EnumDefine.EXTeamRankKind.NewerPlayerPT then
        nextKind = EnumDefine.EXTeamRankKind.OldPlayerPT
    elseif self.curShowRankType == EnumDefine.EXTeamRankKind.OldPlayerPT then
        nextKind = EnumDefine.EXTeamRankKind.MaxPoint
    elseif self.curShowRankType == EnumDefine.EXTeamRankKind.MaxPoint then
        nextKind = EnumDefine.EXTeamRankKind.IncrExp
    elseif self.curShowRankType == EnumDefine.EXTeamRankKind.IncrExp or self.curShowRankType == EnumDefine.EXTeamRankKind.MaxExp then
        nextKind = EnumDefine.EXTeamRankKind.NewerPlayerPT
    end
    self.changeDetail = true
    self:ClearTimers()
    self.curShowRankType = nextKind
    self.curTabSelectIndex = 1
    self.tabList:SetSelect(self.curTabSelectIndex)
    self.isPlayEnterAnimator = true
    self:OnTabChange()
end

function M:OnClickRankSelfHead()
    --[[---@type EXTeamRankItemData
    local data = self.curSelfItemData
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userID)]]
end

function M:OnClickRankListItemHead(go,index)
    ---@type EXTeamRankItemData
    local data = self.rankItemLsitData[index]
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userID)
end

function M:OnTabChange(idx,pre_idx)
    local isRaceEnd = self.starActivityModel:CheckIsActivityEnd(1,true)
    if isRaceEnd then
        return
    end
    self.curTabSelectIndex = idx or self.curTabSelectIndex
    local itemKind = self.curShowRankType
    self.uiElemsBinder.titleText.text = self.starActivityModel:GetRankNameByKind(itemKind)
    if itemKind == EnumDefine.EXTeamRankKind.NewerPlayerPT or itemKind == EnumDefine.EXTeamRankKind.OldPlayerPT or itemKind == EnumDefine.EXTeamRankKind.MaxPoint then
        --强豪榜 精锐榜 气势榜
        --idex=1是榜单数据，2是奖励数据
        if self.curTabSelectIndex == 1 then
            self:RefershListData(itemKind)
        elseif self.curTabSelectIndex == 2 then
            self:RefershRewardData()
        end
    elseif itemKind == EnumDefine.EXTeamRankKind.IncrExp or itemKind == EnumDefine.EXTeamRankKind.MaxExp then
        --应援榜 （月榜） 应援榜 （总榜）
        --idex=1/2是榜单数据，3是奖励数据
        if self.curTabSelectIndex == 3 then
            self:RefershRewardData()
        else
            if self.curTabSelectIndex == 1 then
                itemKind = EnumDefine.EXTeamRankKind.IncrExp
            elseif self.curTabSelectIndex == 2 then
                itemKind = EnumDefine.EXTeamRankKind.MaxExp
            end
            self:RefershListData(itemKind)
        end
    end
end

function M:RefershListData(itemKind)
    self.curShowRankType = itemKind
    self.isShowReward = false
    local eXTeamRankResultData = self.starActivityModel:GetEXTeamRankResultData(itemKind)
    if eXTeamRankResultData then
        --若是有缓存直接显示缓存
        self.curShowEXTeamRankResultData = eXTeamRankResultData
        self:RefershView()
    else
        --若是没有临时申请
        self.starActivityModel:eXTeamRank(self.curShowRankType)
    end
    self:SetTabPageState()
end

function M:RefershRewardData()
    self:SetListViewRect(true)
    local rewardData = self.starActivityModel:GetClientRankRewardData()
    self:RefershListAnimatorStart()
    self.itemListView:ScrollTo(1)
    self.itemListView:UpdateListData(rewardData)
    self.uiElemsBinder.selfRankItem:SetActive(false)
    self:SetListEmpty(false,true)
    self.isShowReward = true
    self:SetTabPageState()
    self:RefershMounthRewardRankData()
end

function M:RefershMounthRewardRankData()
    if self.curShowRankType == EnumDefine.EXTeamRankKind.IncrExp or self.curShowRankType == EnumDefine.EXTeamRankKind.MaxExp then
        local showEXTeamRankResultData = self.starActivityModel:GetEXTeamRankResultData(EnumDefine.EXTeamRankKind.IncrExp)
        if showEXTeamRankResultData and showEXTeamRankResultData.items and #showEXTeamRankResultData.items > 0 then
            self:SetMainRankItem(showEXTeamRankResultData.items[1],showEXTeamRankResultData.items[2],showEXTeamRankResultData.items[3])
        else
            self.uiElemsBinder.leftNodeLsitGo:SetActive(false)
        end
    end
end

function M:RefershListAnimatorStart()
    local time
    if self.isPlayEnterAnimator then
        time = 0.3
        self.isPlayEnterAnimator = false
    else
        time = 0.01
    end
    self.isReadyPlayAnimator = true
    self.animatorDelayTime = time
    self.animatorPlayNum = 1
    self.timerTable:Append(function()
        self.isReadyPlayAnimator = false
        self.animatorDelayTime = time
        self.animatorPlayNum = 1
    end,3,1)
end

function M:SetTabNames(itemKind)
    local rankType = itemKind or self.curShowRankType
    if rankType then
        if rankType == EnumDefine.EXTeamRankKind.IncrExp or rankType == EnumDefine.EXTeamRankKind.MaxExp then
            self.tabList:UpdateName(tabName2)
        else
            self.tabList:UpdateName(tabName1)
        end
    end
end

---@param itemKind EXTeamRankKind
function M:SetTabPageState(itemKind)
    itemKind = itemKind or self.curShowRankType
    if nil == itemKind then
        return
    end
    self:SetTabNames(itemKind)
    if itemKind == EnumDefine.EXTeamRankKind.NewerPlayerPT or itemKind == EnumDefine.EXTeamRankKind.OldPlayerPT or itemKind == EnumDefine.EXTeamRankKind.MaxPoint then
        --强豪榜 精锐榜 气势榜
        self:SetTabState(2)
        if self.isShowReward then
            self:SetTabPageNumState(2)
            self.uiElemsBinder.pageTextList[1].text = i18NStr.FLKZ_RANKING_SECOND_LABEL_6
            self.uiElemsBinder.pageTextList[2].text = i18NStr.FLKZ_RANKING_FIRST_LABEL_2
        else
            self:SetTabPageNumState(3)
            self.uiElemsBinder.pageTextList[1].text = i18NStr.FLKZ_RANKING_SECOND_LABEL_6
            self.uiElemsBinder.pageTextList[2].text = i18NStr.FLKZ_RANKING_SECOND_LABEL_1
            if itemKind == EnumDefine.EXTeamRankKind.NewerPlayerPT or itemKind == EnumDefine.EXTeamRankKind.OldPlayerPT then
                self.uiElemsBinder.pageTextList[3].text = i18NStr.FLKZ_RANKING_SECOND_LABEL_2
            else
                self.uiElemsBinder.pageTextList[3].text = i18NStr.FLKZ_RANKING_SECOND_LABEL_3
            end
        end
    elseif itemKind == EnumDefine.EXTeamRankKind.IncrExp or itemKind == EnumDefine.EXTeamRankKind.MaxExp then
        --应援榜 （月榜） 应援榜 （总榜）
        self:SetTabState(3)
        if self.isShowReward then
            self:SetTabPageNumState(2)
            self.uiElemsBinder.pageTextList[1].text = i18NStr.FLKZ_RANKING_SECOND_LABEL_6
            self.uiElemsBinder.pageTextList[2].text = i18NStr.FLKZ_RANKING_FIRST_LABEL_2
        else
            self:SetTabPageNumState(3)
            self.uiElemsBinder.pageTextList[1].text = i18NStr.FLKZ_RANKING_SECOND_LABEL_6
            self.uiElemsBinder.pageTextList[2].text = i18NStr.FLKZ_RANKING_SECOND_LABEL_1
            if itemKind == EnumDefine.EXTeamRankKind.IncrExp then
                self.uiElemsBinder.pageTextList[3].text = i18NStr.FLKZ_RANKING_SECOND_LABEL_4
            else
                self.uiElemsBinder.pageTextList[3].text = i18NStr.FLKZ_RANKING_SECOND_LABEL_5
            end
        end
    end
end

function M:SetTabState(typeNum)
    if typeNum == 2 then
        self.uiElemsBinder.tabList[1]:SetActive(true)
        self.uiElemsBinder.tabList[2]:SetActive(true)
        self.uiElemsBinder.tabList[3]:SetActive(false)
        self.uiElemsBinder.tabRectList[1].sizeDelta = Vector2.New(463,62)
        self.uiElemsBinder.tabRectList[2].sizeDelta = Vector2.New(463,62)
        self.uiElemsBinder.tabRectList[1].localPosition = Vector3(-238.7,0,0)
        self.uiElemsBinder.tabRectList[2].localPosition = Vector3(233.6094,0,0)
    elseif typeNum == 3 then
        self.uiElemsBinder.tabList[1]:SetActive(true)
        self.uiElemsBinder.tabList[2]:SetActive(true)
        self.uiElemsBinder.tabList[3]:SetActive(true)
        self.uiElemsBinder.tabRectList[1].sizeDelta = Vector2.New(306.2678,62)
        self.uiElemsBinder.tabRectList[2].sizeDelta = Vector2.New(301.7503,62)
        self.uiElemsBinder.tabRectList[3].sizeDelta = Vector2.New(302.2235,62)
        self.uiElemsBinder.tabRectList[1].localPosition = Vector3(-317.0661,0,0)
        self.uiElemsBinder.tabRectList[2].localPosition = Vector3(-2.7143,0,0)
        self.uiElemsBinder.tabRectList[3].localPosition = Vector3(310.3002,0,0)
    end
end

function M:SetTabPageNumState(typeNum)
    if typeNum == 2 then
        self.uiElemsBinder.pageTextRectList[1].gameObject:SetActive(true)
        self.uiElemsBinder.pageTextRectList[2].gameObject:SetActive(true)
        self.uiElemsBinder.pageTextRectList[3].gameObject:SetActive(false)
        self.uiElemsBinder.pageTextRectList[1].sizeDelta = Vector2.New(231.0306,52)
        self.uiElemsBinder.pageTextRectList[2].sizeDelta = Vector2.New(231.0306,52)
        self.uiElemsBinder.pageTextRectList[1].localPosition = Vector3(-348.4847,-2.2,0)
        self.uiElemsBinder.pageTextRectList[2].localPosition = Vector3(123.1,-2.2,0)
    else
        self.uiElemsBinder.pageTextRectList[1].gameObject:SetActive(true)
        self.uiElemsBinder.pageTextRectList[2].gameObject:SetActive(true)
        self.uiElemsBinder.pageTextRectList[3].gameObject:SetActive(true)
        self.uiElemsBinder.pageTextRectList[1].sizeDelta = Vector2.New(232,52)
        self.uiElemsBinder.pageTextRectList[2].sizeDelta = Vector2.New(232,52)
        self.uiElemsBinder.pageTextRectList[3].sizeDelta = Vector2.New(240,52)
        self.uiElemsBinder.pageTextRectList[1].localPosition = Vector3(-348.4847,-2.2,0)
        self.uiElemsBinder.pageTextRectList[2].localPosition = Vector3(-48.1,-2.2,0)
        self.uiElemsBinder.pageTextRectList[3].localPosition = Vector3(303.3,-2.2,0)
    end
end

function M:OnClickRankRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.StarActivityRankRule,self.curShowRankType)
end

function M:OnClickHomeBtn()
    self:Close()
    self.starActivityModel:CloseAllFLHSPanel()
end

function M:OnClickClose()
    self:Close()
end

function M:ClearTimers()
    if self.timerTable then
        self.timerTable:Clear()
    end
end

function M:OnClose()
    self:ClearTimers()
    self.timerTable = nil
    self.starActivityModel:ClearEXTeamRankResultData()
    self.starActivityModel:eXTeamRankPage()
    Event.Brocast(InternalEvt.starActivityRankPlayAnimator)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    tabName1 = {i18NStr.FLKZ_RANKING_FIRST_LABEL_1,i18NStr.FLKZ_RANKING_FIRST_LABEL_2}
    tabName2 = {i18NStr.FLKZ_RANKING_FIRST_LABEL_3,i18NStr.FLKZ_RANKING_FIRST_LABEL_4,i18NStr.FLKZ_RANKING_FIRST_LABEL_5}

    --self:SetTabPageState()
end

return M
