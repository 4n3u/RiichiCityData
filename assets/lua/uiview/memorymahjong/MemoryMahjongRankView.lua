--[[
    %@des
]]
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

---@class MemoryMahjongRankView:UIViewBase
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码,请不要手动更改----------------------------------
---@class MemoryMahjongRankViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field myTitle UnityEngine.UI.Text
---@field myName UnityEngine.UI.Text
---@field myDesc UnityEngine.UI.Text
---@field myScore UnityEngine.UI.Text
---@field title UnityEngine.UI.Image
---@field myHead UnityEngine.UI.Image
---@field myAvatar UnityEngine.RectTransform
---@field animator UnityEngine.Animator
---@field rankList UnityEngine.UI.ListView
---@field tabs table

function M:OnBindVariable()
    ---@type MemoryMahjongRankViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type MemoryMahjongModel
    self.memoryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.userId = self.playerModel:GetUserID()
    self.selectIndex = 1
    self.rankListView = UIListView.new(self.uiElemsBinder.rankList, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.tabs = {}
    for idx, go in ipairs(self.uiElemsBinder.tabs or {}) do
        self.tabs[idx] = CommonHelper.GetUIElemBinder(go)
    end
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    local userBaseData = self.playerModel:GetHomeUserBaseData(4)
    local skinId = self.playerModel:GetHallSkinID()
    local roleId = self.playerModel:GetHallRoleID()
    local model = self.playerModel:GetHallModel()

    uiElemsBinder.myHead.sprite = UIHelper.LoadHeadSimple(roleId, skinId, model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(userBaseData.profileFrameID, uiElemsBinder.myAvatar)
    uiElemsBinder.myName.text = self.playerModel:GetNickName()
    self.tabOpneMap = {}
    self:OnClickTab(nil, 1,true)
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeBtn, self.OnClickClose)
    for idx, ele in ipairs(uiElemsBinder.tabs or {}) do
        UITools.AddSelfClickHandleSafe(self, ele.gameObject, self.OnClickTab, idx)
    end

    Event.AddSelfListener(self, NetEvt.memoryMahjongGameRank, self.OnRankData)
    Event.AddSelfListener(self, NetEvt.memoryMahjongGameRankAll, self.OnRankAllData)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnClickClose()
    self.tabOpneMap = {}
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickTab(go, idx,isOpen)
    self.selectIndex = idx
    self:RefreshTabs()
    self.rankListView:ScrollTo(1)
    if idx == 1 then
        local data = self.memoryModel:GetGameRankData()
        if data and self.tabOpneMap[idx] then
            self:RefreshRank(data)
        else
            self.tabOpneMap[idx] = true
            self.memoryModel:kdzyGameRank()
        end
    else
        local data = self.memoryModel:GetGameRankAllData()
        if data and self.tabOpneMap[idx] then
            self:RefreshRankAll(data)
        else
            self.tabOpneMap[idx] = true
            self.memoryModel:kdzyGameRankAll()
        end
    end
end

function M:RefreshTabs()
    for idx, ele in ipairs(self.tabs or {}) do
        ele.select:SetActive(idx == self.selectIndex)
        ele.normal:SetActive(idx ~= self.selectIndex)
    end
end

function M:OnRankItemClick(go, itemInfo)
    local data = itemInfo.data
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userId)
end

function M:OnInitRankItem(itemGo)
    local itemInfo = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    itemInfo.elemsBinder = elemsBinder
    itemInfo.itemGo = itemGo
    UITools.AddSelfClickHandleSafe(self, itemGo, self.OnRankItemClick, itemInfo)
    return itemInfo
end

function M:OnUpdateRankItem(itemInfo, data, dataIdx)
    local elemsBinder = itemInfo.elemsBinder
    local rankNum = data.rank
    local score = data.score
    local userId = data.userId
    local colorStr = userId ~= self.userId and "%s" or "<color=#FFBF42>%s</color>"
    local name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)

    elemsBinder.no1:SetActive(rankNum == 1)
    elemsBinder.no2:SetActive(rankNum == 2)
    elemsBinder.no3:SetActive(rankNum == 3)
    elemsBinder.num.text = string.format(colorStr, rankNum >= 4 and rankNum or "")
    elemsBinder.name.text = string.format(colorStr, name or "")
    elemsBinder.score.text = string.format(colorStr, score)
end

function M:OnRankData(data)
    if self.selectIndex == 1 then
        self:RefreshRank(data)
    end
end

function M:OnRankAllData(data)
    if self.selectIndex == 2 then
        self:RefreshRankAll(data)
    end
end

function M:RefreshRank(data)
    local rankList = data and data.friendList or {}
    self.rankListView:UpdateListData(rankList)
    self:RefreshMyRank(data)
end

function M:RefreshRankAll(data)
    local rankList = data and (data.rankList or data.list or data) or {}
    self.rankListView:UpdateListData(rankList)
end

function M:RefreshMyRank(data)
    local myInfo = data
    local score = myInfo.score
    self.uiElemsBinder.myScore.text = tostring(score)
    local descFormat = i18NStr.act_kakegurui_event_mg_rank_exceed
    self.uiElemsBinder.myDesc.text = string.format(descFormat, data.beyondRatio)
end

return M
