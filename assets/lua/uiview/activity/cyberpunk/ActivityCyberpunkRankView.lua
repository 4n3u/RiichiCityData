local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"

---@class ActivityCyberpunkRankView:UIViewBase
local M = class(UIViewBase)

local tabColors = {
    Color.New(82 / 255, 62 / 255, 2 / 255, 1),
    Color.New(147 / 255, 133 / 255, 204 / 255, 1),
}

function M:ctor()

end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityCyberpunkRankViewBinder
---@field rankListView UnityEngine.UI.ListView
---@field scoreText UnityEngine.UI.Text
---@field tipText UnityEngine.UI.Text
---@field nameText UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field avatar UnityEngine.GameObject
---@field head UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type ActivityCyberpunkRankViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.selectIndex = 1
    self.getRank = false
    self.getRankAll = false

    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type CyberpunkModel
    self.cyberpunkModel = GameModules.ModelMgr:GetModel(EModelType.CyberpunkModel)
    self.rankList = UIListView.new(uiElemsBinder.rankListView, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.rankTab = MultiToggleComp.new(uiElemsBinder.tabList, 1, tabColors, self.OnTabChange, self)
    self.userId = self.playerModel:GetUserID()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.cyberGameRank, self.OnCyberGameRank)
    Event.AddSelfListener(self, NetEvt.cyberGameRankAll, self.OnCyberGameRankAll)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

--region 注册事件

function M:OnClickClose()
    self:Close()
end

function M:OnTabChange(idx, pre_idx)
    self.selectIndex = idx
    if idx == 1 then
        if self.getRank then
            self.rankList:UpdateListData(self.gameRankData.friendList)
        else
            self.cyberpunkModel:cyberGameRank()
            self.getRank = true
        end
    else
        if self.getRankAll then
            self.rankList:UpdateListData(self.gameRankAllData)
        else
            self.cyberpunkModel:cyberGameRankAll()
            self.getRankAll = true
        end
    end
end

function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateRankItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local colorStr = data.userId ~= self.userId and "%s" or "<color=#FFF04D>%s</color>"

    local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend, data)
    local playerName = string.format(colorStr, show_nick_name)
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow, self.uiResLoaderCmptCache, playerName, data.userTag, EnumDefine.NameTagLayoutType.Mid)

    elemsBinder.scoreText.text = string.format(colorStr, data.score)
    elemsBinder.index1:SetActive(data.rank == 1)
    elemsBinder.index2:SetActive(data.rank == 2)
    elemsBinder.index3:SetActive(data.rank == 3)
    local rank = data.rank >= 4 and data.rank or ""
    elemsBinder.indexText.text = string.format(colorStr, rank)
end

--endregion

--region 网络事件

--endregion

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    local skin_id = self.playerModel:GetHallSkinID()
    local role_id = self.playerModel:GetHallRoleID()
    local model = self.playerModel:GetHallModel()
    local frame_id = user_base_data.profileFrameID
    uiElemsBinder.head.sprite = UIHelper.LoadHeadSimple(role_id, skin_id, model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(frame_id, uiElemsBinder.avatar.transform)
    uiElemsBinder.nameText.text = self.playerModel:GetNickName()

    self:OnTabChange(1)
    CommonHelper.GameFlowLog("activity_sg_cpm_game_rank_display")
end

function M:OnCyberGameRank(data, req_data)
    local gameRankData = self.cyberpunkModel:GetGameRankData()
    if gameRankData then
        self.gameRankData = gameRankData
        self.uiElemsBinder.scoreText.text = gameRankData.score
        local colorStr = string.format(i18NStr.STAR_GAME_STAT, "<color=#80FFFF>%s</color>")
        self.uiElemsBinder.tipText.text = string.format(colorStr, gameRankData.beyondRatio .. "%")
        self.rankList:UpdateListData(gameRankData.friendList)
    end
end

function M:OnCyberGameRankAll(data, req_data)
    local gameRankAllData = self.cyberpunkModel:GetGameRankAllData()
    if gameRankAllData then
        self.gameRankAllData = gameRankAllData
        self.rankList:UpdateListData(gameRankAllData)
    end
end

return M
