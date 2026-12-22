--[[
    %@des
]]
local DropDownListComp = require "UIView/Common/DropDownListComp"
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityCampMeleeRankViewBinder
---@field listView UnityEngine.UI.ListView
---@field selfPlayer UnityEngine.GameObject
---@field empty UnityEngine.GameObject
---@field viewBg UnityEngine.GameObject
---@field classFlyNode UnityEngine.GameObject
---@field ruleTipsBtn UnityEngine.GameObject
---@field title UnityEngine.RectTransform
---@field refreshBtnRect UnityEngine.RectTransform
---@field refreshBtn UnityEngine.UI.Image
---@field scrollbarVertical UnityEngine.GameObject

---@class CampMeleePlayerBinder
---@field headImg UnityEngine.UI.Image
---@field specialRank UnityEngine.UI.Image
---@field teamImg UnityEngine.UI.Image
---@field name_txt UnityEngine.UI.Text
---@field rank UnityEngine.UI.Text
---@field title UnityEngine.UI.Image
---@field val UnityEngine.UI.Text
---@field specialRankObj UnityEngine.GameObject
---@field rankObj UnityEngine.GameObject
---@field fix UnityEngine.UI.Text
---@field bg UnityEngine.UI.Image
---@field body UnityEngine.GameObject
---@field self UnityEngine.GameObject
---@field frame UnityEngine.RectTransform
---@field animation UnityEngine.GameObject
---@field campFlag UnityEngine.GameObject
---@field campLogoImg UnityEngine.UI.Image
---@field campName UnityEngine.UI.Text
---@field headRect UnityEngine.RectTransform
---@field nameRect UnityEngine.RectTransform
---@field valRect UnityEngine.RectTransform

function M:OnBindVariable()
    ---@type ActivityCampMeleeRankViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
local tab_idx_tab_type = {
    [1] = EnumDefine.CampMeleeTabType.All,
    [2] = EnumDefine.CampMeleeTabType.Camp1,
    [3] = EnumDefine.CampMeleeTabType.Camp2,
    [4] = EnumDefine.CampMeleeTabType.Camp3,
    [5] = EnumDefine.CampMeleeTabType.Camp4,
    [6] = EnumDefine.CampMeleeTabType.Camp5,
    [7] = EnumDefine.CampMeleeTabType.Camp6,
    [8] = EnumDefine.CampMeleeTabType.Camp7,
    [9] = EnumDefine.CampMeleeTabType.Camp8,
}

local tab_idx_tab_name = {
    [1] = i18NStr.title_tab_0,
    [2] = i18NStr.TEAM_NAME_1,
    [3] = i18NStr.TEAM_NAME_2,
    [4] = i18NStr.TEAM_NAME_3,
    [5] = i18NStr.TEAM_NAME_4,
    [6] = i18NStr.TEAM_NAME_5,
    [7] = i18NStr.TEAM_NAME_6,
    [8] = i18NStr.TEAM_NAME_7,
    [9] = i18NStr.TEAM_NAME_8,
}
local space = 0.015

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.classFlyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.classFlyNode)
    self.classfly_nav = DropDownListComp.new(self.classFlyBinder.navItem, 1, nil, self.OnClassFlySelect, self)
    self.rank_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.selfPlayerBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.selfPlayer)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow()
    self.imgFillAmount = 1
    self.select_nav_idx = 1
    self.timerTable = TimerTable.new()
    self.fillTimerTable = TimerTable.new()
    self:UpdateNavNames()
    self:OnClassFlySelect(self.select_nav_idx)
    CommonHelper.GameFlowLog("activity_camp_confrontation_click", 2)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.refreshBtn.gameObject, self.OnClickRefreshBtn)
    Event.AddSelfListener(self, NetEvt.teamBattleTeamRank, self.OnRefershView)
    Event.AddSelfListener(self, NetEvt.teamBattleUserRank, self.OnRefershView)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnRefershView()
    local curTeamId = tab_idx_tab_type[self.select_nav_idx]
    if curTeamId == EnumDefine.CampMeleeTabType.All then
        CommonHelper.GameFlowLog("activity_camp_confrontation_ranking_camp_click", 9)
        ---@type TeamBattleTeamRankInfo
        local teamBattleTeamRankInfoData = self.activityModel:GetTeamBattleTeamRankInfoData()
        self.rankData = teamBattleTeamRankInfoData.rank
        self.selfRankData = teamBattleTeamRankInfoData.selfInfo
    else
        CommonHelper.GameFlowLog("activity_camp_confrontation_ranking_camp_click", curTeamId)
        ---@type TeamBattleUserRankInfo
        local teamBattleUserRankInfoData = self.activityModel:GetTeamBattleUserRankInfoData()
        self.rankData = teamBattleUserRankInfoData.rank
        self.selfRankData = teamBattleUserRankInfoData.selfInfo
    end
    if self.rankData and #self.rankData > 0 then
        self.uiElemsBinder.selfPlayer:SetActive(true)
        self:ActiveAnimator(#self.rankData)
        self.uiElemsBinder.empty:SetActive(false)
        self:SetSelfPlayer(self.selfRankData)
    else
        self.uiElemsBinder.selfPlayer:SetActive(false)
        self.uiElemsBinder.empty:SetActive(true)
    end
    self.rank_list_view:UpdateListData(self.rankData)
    self:UpdateNavSelect()
end

---@param selfRankData TeamBattleUserRankSelfEntity|TeamBattleTeamRankSelfEntity
function M:SetSelfPlayer(selfRankData)
    if selfRankData.teamId and selfRankData.teamId == 0 then
        self.selfPlayerBinder.root.gameObject:SetActive(false)
        self.selfPlayerBinder.notCampText.gameObject:SetActive(true)
        self.selfPlayerBinder.notCampText.text = i18NStr.ACTIVITY_RIVALRY_ADD_NOT_1
        return
    else
        local teamBattleInfo = self.activityModel:GetTeamBattleInfoData()
        local teamBattleSelfInfo = teamBattleInfo.selfInfo
        local curTeamId = tab_idx_tab_type[self.select_nav_idx]
        local isNotSelf
        if curTeamId == 0 and teamBattleSelfInfo.teamId == 0 then
            isNotSelf = true
        end
        if curTeamId ~= 0 and teamBattleSelfInfo.teamId ~= curTeamId then
            isNotSelf = true
        end
        if isNotSelf then
            self.selfPlayerBinder.root.gameObject:SetActive(false)
            self.selfPlayerBinder.notCampText.gameObject:SetActive(true)
            self.selfPlayerBinder.notCampText.text = i18NStr.ACTIVITY_RIVALRY_ADD_NOT
            return
        end
    end

    self.selfPlayerBinder.root.gameObject:SetActive(true)
    self.selfPlayerBinder.notCampText.gameObject:SetActive(false)
    local elemsBinder = self.selfPlayerBinder
    self:SetRankItemInfo(elemsBinder,selfRankData,true)
end


function M:ActiveAnimator(num)
    self.isShowAnimator = true
    self.animatorDelayTime = 0.01
    self.animatorPlayNum = 1
    self.timerTable:Clear()
    self.timerTable:Append(function()
        self.isShowAnimator = false
    end,space * num,1)
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.ActivityCampMeleeRule)
end

function M:OnClassFlySelect(idx)
    self.select_nav_idx = idx
    local curTeamId = tab_idx_tab_type[self.select_nav_idx]
    if curTeamId == EnumDefine.CampMeleeTabType.All then
        self.activityModel:teamBattleTeamRank()
    else
        self.activityModel:teamBattleUserRank(curTeamId)
    end
    self:UpdateNavSelect()
end

function M:GetIsShowTeamType()
    local curTeamId = tab_idx_tab_type[self.select_nav_idx]
    if curTeamId == EnumDefine.CampMeleeTabType.All then
        return true
    else
        return false
    end
end

function M:OnClickRefreshBtn()
    --cd时间
    if self.imgFillAmount and self.imgFillAmount < 1 then
        CommonHelper.ShowTips(i18NStr.WATCH_VIEW_BUTTON_REFRESH_ERROR)
        return
    end
    self:OnClassFlySelect(self.select_nav_idx)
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

function M:UpdateNavSelect()
    for k,v in pairs(self.classFlyBinder.navselects or {}) do
        v:SetActive(k ==self.select_nav_idx)
    end
end

function M:UpdateNavNames()
    self.classfly_nav:UpdateNames(tab_idx_tab_name)
end


function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.body, self.OnClickItemInfo, item_info)
    return item_info
end

function M:OnClickItemInfo(go,item_info)
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
    local playerId = item_info.data.userID or item_info.data.leaderId
    if playerId == userID then
        return
    end
    if playerId and playerId > 0 then
        UIHelper.ShowView(UIViewDef.PersonalPopup, playerId,4)
    end
end

---@param data TeamBattleUserRankEntity|TeamBattleTeamRankEntity
function M:OnUpdateRankItem(item_info, data, data_idx)
    self:UpdateRankItemInfo(item_info.elemsBinder, data,data_idx)
end

---@param data TeamBattleUserRankEntity|TeamBattleTeamRankEntity
---@param elemsBinder CampMeleePlayerBinder
function M:UpdateRankItemInfo(elemsBinder,data,data_idx)
    if data_idx % 2 == 0 then
        elemsBinder.bg.gameObject:SetActive(true)
    else
        elemsBinder.bg.gameObject:SetActive(false)
    end
    if (data.userID and data.userID == self.selfRankData.userID) or (data.teamId and data.teamId == self.selfRankData.teamId) then
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_di_ziji_1");
    else
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_di_tongyong_1")
    end
    self:SetRankItemInfo(elemsBinder,data)
    if self.isShowAnimator and self.animatorPlayNum and self.animatorPlayNum <= 5 then
        elemsBinder.itemRootRect.gameObject:SetActive(false)
        self.timerTable:Append(function()
            if nil == elemsBinder.animation then
                return
            end
            elemsBinder.animation.enabled = true
            elemsBinder.itemRootRect.gameObject:SetActive(true)
            elemsBinder.animation:Play("ItemRoot",0,0)
        end,self.animatorDelayTime,1)
        self.animatorDelayTime = self.animatorDelayTime + 0.02
        self.animatorPlayNum = self.animatorPlayNum + 1
    else
        elemsBinder.itemRootRect.gameObject:SetActive(true)
    end
end

function M:SetRankItemInfo(elemsBinder,data,selfItemFlag)
    if type(data.rank) == "number" and data.rank > 0 then
        if elemsBinder.notRankText then
            elemsBinder.notRankText.gameObject:SetActive(false)
        end
        if data.rank <= 3 then
            elemsBinder.rankObj:SetActive(false)
            elemsBinder.specialRank.gameObject:SetActive(true)
            elemsBinder.specialRank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_icon_rank"..data.rank)
            elemsBinder.specialRank:SetNativeSize()
        else
            if data.rank > 100 and elemsBinder.notRankText then
                elemsBinder.notRankText.gameObject:SetActive(true)
                elemsBinder.specialRank.gameObject:SetActive(false)
                elemsBinder.rankObj:SetActive(false)
                elemsBinder.notRankText.text = string.format(i18NStr.ACTIVITY_RIVALRY_REWARD_RANK_2,data.surpass)
            else
                elemsBinder.specialRank.gameObject:SetActive(false)
                elemsBinder.rankObj:SetActive(true)
                elemsBinder.rankText.text = data.rank
            end
        end
    else
        elemsBinder.rankObj:SetActive(false)
        elemsBinder.specialRank.gameObject:SetActive(false)
        if data.rank <= 0 then
            if elemsBinder.notRankText then
                elemsBinder.notRankText.gameObject:SetActive(true)
                elemsBinder.notRankText.text = i18NStr.RANK_UNRANKING
            end
        else
            if elemsBinder.notRankText then
                elemsBinder.notRankText.gameObject:SetActive(false)
            end
            elemsBinder.rankText.gameObject:SetActive(true)
            elemsBinder.rankText.text = data.rank
        end
    end
    elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(data.headId,data.roleId, data.skinId,data.model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(data.frameId,elemsBinder.frame)
    elemsBinder.nameTxt.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
    elemsBinder.val.text = data.point
    local isShowTeamType = self:GetIsShowTeamType()
    self:SetTypeLayout(elemsBinder,data,isShowTeamType,selfItemFlag)
end

---@param elemsBinder CampMeleePlayerBinder
function M:SetTypeLayout(elemsBinder,data,isAll,selfItemFlag)
    if isAll then
        elemsBinder.teamImg.gameObject:SetActive(true)
        elemsBinder.title.gameObject:SetActive(false)
        elemsBinder.campFlag.gameObject:SetActive(true)
        if selfItemFlag then
            elemsBinder.valRect.anchoredPosition = Vector2.New(-591.05,3.8)
        else
            elemsBinder.valRect.anchoredPosition = Vector2.New(-588.5,3.8)
        end
        elemsBinder.headRect.anchoredPosition = Vector2.New(342.4,-3.3)
        elemsBinder.teamImg.sprite = LocalizationUtil.GetLanSprite("daluandou_rank_icon2", "CampMelee", self.uiResLoaderCmptCache)
        elemsBinder.teamImg:SetNativeSize()
        ---@type TeamBattleTeamRankEntity
        local campTypeData = data
        elemsBinder.campLogoImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CampMelee", "center_selecttoggle_logo_"..campTypeData.teamId)
        elemsBinder.campLogoImg:SetNativeSize()
        elemsBinder.campName.text = i18NStr["TEAM_NAME_"..campTypeData.teamId]
        elemsBinder.val.text = FormatUtil.FormatAmout7(campTypeData.point)
    else
        elemsBinder.teamImg.gameObject:SetActive(false)
        elemsBinder.title.gameObject:SetActive(true)
        elemsBinder.campFlag.gameObject:SetActive(false)
        if selfItemFlag then
            elemsBinder.valRect.anchoredPosition = Vector2.New(-157.6,3.8)
        else
            elemsBinder.valRect.anchoredPosition = Vector2.New(-156.1,3.8)
        end
        elemsBinder.headRect.anchoredPosition = Vector2.New(-407.89,-3.3)
        ---@type TeamBattleUserRankEntity
        local allTypeData = data
        CommonHelper.LoadTitle(elemsBinder.title, allTypeData.titleId, self.uiResLoaderCmptCache)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local names = {
        [1] = i18NStr.title_tab_0,
        [2] = i18NStr.TEAM_NAME_1,
        [3] = i18NStr.TEAM_NAME_2,
        [4] = i18NStr.TEAM_NAME_3,
        [5] = i18NStr.TEAM_NAME_4,
        [6] = i18NStr.TEAM_NAME_5,
        [7] = i18NStr.TEAM_NAME_6,
        [8] = i18NStr.TEAM_NAME_7,
        [9] = i18NStr.TEAM_NAME_8,
    }
    self.classfly_nav:UpdateNames(names)
    tab_idx_tab_name = names
end

function M:OnClose()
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
end

--界面销毁
function M:OnDestroy()
end

return M
