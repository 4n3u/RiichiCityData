--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        :
    Comment:
]]
local UIListView = require "UIView/Common/UIListView"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local TabType = {
    selfType = 1,
    allType = 2
}

function M:ctor()
    self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = nil
    ---@type TeamMatchRankItemData
    self.selfRankData = nil
    ---@type TeamMatchRankItemData[]
    self.rankLists = nil
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.rank_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.selfPlayerBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.selfPlayer)
end

function M:OnShow()
    self.imgFillAmount = 1
    self.timerCDTable = TimerTable.new()
    self.fillTimerTable = TimerTable.new()
    self.timerTable = TimerTable.new()
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
    if self.curTeamMatchPageData.stage == 0 then
        self.uiElemsBinder.preTextGo:SetActive(true)
        self.uiElemsBinder.matchTextGo:SetActive(false)
    elseif self.curTeamMatchPageData.stage == 1 then
        self.uiElemsBinder.preTextGo:SetActive(false)
        self.uiElemsBinder.matchTextGo:SetActive(true)
    end
    if self.selfRankData and self.rankLists then
        self:OnRefershView()
    else
        self.starActivityModel:teamMatchRank(self.curTeamMatchPageData.classifyId)
    end
end

function M:OnRefresh()
    self:OnRefershView()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, self.selfPlayerBinder.recordBtn, self.OnClickSelfRecordBtn)
    UITools.AddSelfClickHandle(self, self.selfPlayerBinder.body, self.OnClickSelfHead)
    UITools.AddSelfClickHandle(self, uiElemsBinder.refreshBtn.gameObject, self.OnClickRefreshBtn)
    Event.AddSelfListener(self, NetEvt.teamMatchRank, self.OnTeamMatchRank)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerCDTable ~= nil then
        self.timerCDTable:Clear()
        self.timerCDTable = nil
    end
    if self.fillTimerTable ~= nil then
        self.imgFillAmount = 1
        self.uiElemsBinder.refreshBtn.fillAmount = self.imgFillAmount
        self.fillTimerTable:Clear()
        self.fillTimerTable = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.selfRankData = nil
    self.rankLists = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnTeamMatchRank()
    self.rankLists = self.starActivityModel:GetTeamMatchRankItemDatas()
    self.selfRankData = self.starActivityModel:GetCurSelfRankData()
    self:OnRefershView()
end

function M:OnRefershView()
    if nil == self.rankLists or #self.rankLists <= 0 then
        self.uiElemsBinder.emptyNode:SetActive(true)
        self.rank_list_view:UpdateListData(self.rankLists or {})
    else
        self.uiElemsBinder.emptyNode:SetActive(false)
        self:RefershListAnimatorStart()
        self.rank_list_view:UpdateListData(self.rankLists)
    end
    self:SetSelfPlayer()
end

function M:SetSelfPlayer()
    local elemsBinder = self.selfPlayerBinder
    if type(self.selfRankData.rank) == "number" then
        if self.selfRankData.rank == 0 then
            elemsBinder.rankObj.gameObject:SetActive(true)
            elemsBinder.specialRank.gameObject:SetActive(false)
            elemsBinder.rankText.text = i18NStr.RANK_UNRANKING
        elseif self.selfRankData.rank <= 3 then
            elemsBinder.rankObj.gameObject:SetActive(false)
            elemsBinder.specialRank.gameObject:SetActive(true)
            elemsBinder.specialRank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_icon_rank".. self.selfRankData.rank)
            elemsBinder.specialRank:SetNativeSize()
        else
            elemsBinder.specialRank.gameObject:SetActive(false)
            elemsBinder.rankObj.gameObject:SetActive(true)
            elemsBinder.rankText.text = self.selfRankData.rank
            if self.selfRankData.rank >= 1000 then
                elemsBinder.rankText.text = "999+"
            end
        end
    else
        elemsBinder.specialRank.gameObject:SetActive(false)
        elemsBinder.rankObj.gameObject:SetActive(true)
        elemsBinder.rankText.text = self.selfRankData.rank
    end
    local data = self.playerModel:GetMyUserBaseData()
    --elemsBinder.nameTxt.text = data.nickname
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,data.nickname,data.userTag,EnumDefine.NameTagLayoutType.Left)
    elemsBinder.gameNumText.text = self.selfRankData.gameNum
    elemsBinder.mostPointText.text = self.selfRankData.score / 10
    elemsBinder.notHaveText.text = i18NStr.FLKZ_DUEL_RANK_ABSENT
    elemsBinder.notHaveFlag:SetActive(self.selfRankData.absent)
    elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(data.profileFrameID,elemsBinder.frame)
    elemsBinder.btnText.text = i18NStr.FLKZ_DUEL_RANK_BUTTON_1
end

function M:OnClickRecordBtn(go, item_info)
    ---@type TeamMatchRankItemData
    local data = item_info.data
    UIHelper.ShowView(UIViewDef.StarActivityRecord, data.userID)
end

function M:OnClickItemInfo(go,item_info)
    UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userID);
end

function M:OnClickSelfHead()
    UIHelper.ShowView(UIViewDef.PersonalPopup, self.playerModel:GetUserID());
end


function M:OnClickSelfRecordBtn()
    UIHelper.ShowView(UIViewDef.StarActivityRecord, self.selfRankData.userID)
end

function M:OnClickRefreshBtn()
    --cd时间
    if self.imgFillAmount and self.imgFillAmount < 1 then
        CommonHelper.ShowTips(i18NStr.WATCH_VIEW_BUTTON_REFRESH_ERROR)
        return
    end
    --更新数据
    self.starActivityModel:teamMatchRank(self.curTeamMatchPageData.classifyId)

    self.imgFillAmount = 0
    self.uiElemsBinder.refreshBtn.fillAmount = self.imgFillAmount
    if self.fillTimerTable == nil then
        self.fillTimerTable = TimerTable.new()
    end
    self.fillTimerTable:Append(self.OnRefreshTimer, 0.1, -1, self)
end

function M:OnRefreshTimer()
    if self.imgFillAmount >= 1 then
        self.uiElemsBinder.refreshBtn.fillAmount = self.imgFillAmount
        self.fillTimerTable:Clear()
        self.fillTimerTable = nil
        return
    end
    self.uiElemsBinder.refreshBtn.fillAmount = self.imgFillAmount
    self.imgFillAmount = self.imgFillAmount + 1/50
end

function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.recordBtn)
    UITools.AddSelfClickHandle(self, elemsBinder.recordBtn, self.OnClickRecordBtn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.body, self.OnClickItemInfo, item_info)
    elemsBinder.btnText.text = i18NStr.FLKZ_DUEL_RANK_BUTTON_1
    return item_info
end

---@param data TeamMatchRankItemData
function M:OnUpdateRankItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data_idx % 2 == 0 then
        elemsBinder.bg.gameObject:SetActive(true)
    else
        elemsBinder.bg.gameObject:SetActive(false)
    end
    if data.userID == self.playerModel:GetUserID() then
        elemsBinder.selfBg.gameObject:SetActive(true)
    else
        elemsBinder.selfBg.gameObject:SetActive(false)
    end
    if type(data.rank) == "number" then
        if data.rank <= 3 then
            elemsBinder.rankObj:SetActive(false)
            elemsBinder.specialRank.gameObject:SetActive(true)
            elemsBinder.specialRank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_icon_rank"..data.rank)
            elemsBinder.specialRank:SetNativeSize()
        else
            elemsBinder.specialRank.gameObject:SetActive(false)
            elemsBinder.rankObj:SetActive(true)
            elemsBinder.rankText.text = data.rank
            if data.rank >= 1000 then
                elemsBinder.rankText.text = "999+"
            end
        end
    else
        elemsBinder.specialRank.gameObject:SetActive(false)
        elemsBinder.rankText.gameObject:SetActive(true)
        elemsBinder.rankText.text = data.rank
    end

    --elemsBinder.nameTxt.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data),data.userTag,EnumDefine.NameTagLayoutType.Left)
    elemsBinder.gameNumText.text = data.gameNum
    elemsBinder.mostPointText.text = data.score / 10
    elemsBinder.notHaveText.text = i18NStr.FLKZ_DUEL_RANK_ABSENT
    elemsBinder.notHaveFlag:SetActive(data.absent)
    elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(data.profileFrameID,elemsBinder.frame)
    elemsBinder.btnText.text = i18NStr.FLKZ_DUEL_RANK_BUTTON_1

    if self.isReadyPlayAnimator and self.animatorPlayNum and self.animatorPlayNum <= 4 then
        elemsBinder.itemRootRect.gameObject:SetActive(false)
        self.timerTable:Append(function()
            if nil == elemsBinder.animator then
                return
            end
            elemsBinder.animator.enabled = true
            elemsBinder.itemRootRect.gameObject:SetActive(true)
            elemsBinder.animator:Play("RankItem",0,0)
        end,self.animatorDelayTime,1)
        self.animatorDelayTime = self.animatorDelayTime + 0.02
        self.animatorPlayNum = self.animatorPlayNum + 1
    else
        elemsBinder.itemRootRect.gameObject:SetActive(true)
    end
end

function M:RefershListAnimatorStart()
    self.isReadyPlayAnimator = true
    self.animatorDelayTime = 0.01
    self.animatorPlayNum = 1
    if self.timerTable then
        self.timerTable:Clear()
    end
    self.timerTable:Append(function()
        self.isReadyPlayAnimator = false
    end,2,1)
end

function M:UpdateLanguage()
    --self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
