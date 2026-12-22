local UIListView = require "UIView.Common.UIListView"

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local Self_Color = Color.New(0.3019608,0.4156863,1,1)
local Other_Color = Color.New(0.4313726,0.4156863,0.5372549,1)

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DropMjGameRankBinder
---@field friendButton ButtonAnimation
---@field allrankButton ButtonAnimation
---@field friendSelected UnityEngine.GameObject
---@field friendUnselected UnityEngine.GameObject
---@field allrankSelected UnityEngine.GameObject
---@field allrankUnselected UnityEngine.GameObject
---@field tipsText UnityEngine.UI.Text
---@field userNameText UnityEngine.UI.Text
---@field rankListView UnityEngine.UI.ListView
---@field closeButton ButtonAnimation
function M:OnBindVariable()
    ---@type DropMjGameRankBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type DropMjGameModel
    self.dropMjGameModel = GameModules.ModelMgr:GetModel(EModelType.DropMjGameModel)

    local uiElemsBinder = self.uiElemsBinder
    self.rankListView = UIListView.new(uiElemsBinder.rankListView, self.OnInitRankItem, self.OnUpdateRankItem, self)
end

function M:OnShow(isEndless)
    self.isFriend = true
    self.rankDataDict = {}
    self:SwitchGameType(isEndless)

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animRoot:Update(0)

    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    uiElemsBinder.roleNameTxt.text = user_base_data.nickname
    local frame_id = user_base_data.profileFrameID;
    CommonHelper.SetAvatarFrame(frame_id,uiElemsBinder.frameRTran,nil,Vector3.New(1,1,1));
    uiElemsBinder.avatarImg.sprite = UIHelper.LoadHeadSimple(user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache);
end

function M:SwitchGameType(isEndless)
    if isEndless == nil then
        isEndless = not self.isEndless
    end
    self.isEndless = isEndless

    self.uiElemsBinder.gameTypeText.text = isEndless and i18NStr.Mahjong_Meldscape_btn_008 or i18NStr.Mahjong_Meldscape_btn_009

    if self.isFriend then
        self:OnFriendRankBtnClick()
    else
        self:OnAllRankBtnClick()
    end
end

function M:GetGameType()
    return self.isEndless and EnumDefine.DropMjGameType.Endless or EnumDefine.DropMjGameType.Normal
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.friendButton, self.OnFriendRankBtnClick)
    UITools.AddSelfButtonClick(self, uiElemsBinder.allrankButton, self.OnAllRankBtnClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.gameTypeSwitchBtn, self.OnGameTypeSwitchBtnClick)

    Event.AddSelfListener(self, NetEvt.mjTetrisRank, self.OnMjTetrisRank)
    Event.AddSelfListener(self, NetEvt.mjTetrisRankAll, self.OnMjTetrisRankAll)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnFriendRankBtnClick()
    self:UpdateRankBtnState(true)

    local gameType = self:GetGameType()
    local rankData = self.rankDataDict[gameType]
    if rankData == nil or rankData[true] == nil then
        self.dropMjGameModel:mjTetrisRank(gameType)
    else
        self:RefreshView()
    end
end

function M:OnAllRankBtnClick()
    self:UpdateRankBtnState(false)

    local gameType = self:GetGameType()
    local rankData = self.rankDataDict[gameType]

    local isLocal = true

    if rankData == nil or rankData[true] == nil then
        isLocal = false
        self.dropMjGameModel:mjTetrisRank(gameType)
    end

    if rankData == nil or rankData[false] == nil then
        isLocal = false
        self.dropMjGameModel:mjTetrisRankAll(gameType)
    end

    if isLocal then
        self:RefreshView()
    end
end

function M:OnGameTypeSwitchBtnClick()
    self:SwitchGameType()
end

function M:OnMjTetrisRank(data, req_data)
    local gameType = req_data.gameType
    local rankData = self.rankDataDict[gameType]

    if not rankData then
        rankData = {}
        self.rankDataDict[gameType] = rankData
    end
    rankData[true] = data.friendList

    rankData.score = data.score
    rankData.beyondRatio = data.beyondRatio

    self:RefreshView()
end

function M:OnMjTetrisRankAll(data, req_data)
    local gameType = req_data.gameType
    local rankData = self.rankDataDict[gameType]

    if not rankData then
        rankData = {
            score = 0,
            beyondRatio = 0,
        }
        self.rankDataDict[gameType] = rankData
    end
    rankData[false] = data

    self:RefreshView()
end

function M:RefreshView()
    local rankData = self.rankDataDict[self:GetGameType()]
    local data = rankData[self.isFriend]
    self.rankListView:UpdateListData(data, true)

    self.uiElemsBinder.tipsText.text = string.format(i18NStr.activity_2_5anniv_tip_017, rankData.beyondRatio)
    self.uiElemsBinder.scoreText.text = rankData.score
end

function M:UpdateRankBtnState(isFriend)
    self.isFriend = isFriend
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.friendSelected:SetActive(isFriend)
    uiElemsBinder.friendUnselected:SetActive(not isFriend)

    uiElemsBinder.allrankSelected:SetActive(not isFriend)
    uiElemsBinder.allrankUnselected:SetActive(isFriend)
end

function M:OnInitRankItem(itemGo)
    local itemInfo = {}

    ---@class DropMjGameRankItem
    ---@field nameText UnityEngine.UI.Text
    ---@field rankText UnityEngine.UI.Text
    ---@field rankIcon UnityEngine.UI.Image
    ---@field scoreText UnityEngine.UI.Text
    ---@field line UnityEngine.GameObject
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)

    itemInfo.elemsBinder = elemsBinder
    itemInfo.itemGo = itemGo
    UITools.AddSelfClickHandle(self, itemGo, self.OnClickSimpleHead, itemInfo)
    return itemInfo
end

function M:OnUpdateRankItem(itemInfo, data, index)
    ---@type DropMjGameRankItem
    local elemsBinder = itemInfo.elemsBinder

    local color = data.userId == self.playerModel:GetUserID() and Self_Color or Other_Color
    elemsBinder.nameText.color = color
    elemsBinder.scoreText.color = color
    elemsBinder.roundText.color = color

    elemsBinder.nameText.text = data.nickname
    elemsBinder.scoreText.text = data.score
    elemsBinder.roundText.text = data.gameTimes

    local isTop3 = data.rank <= 3

    elemsBinder.rankIcon.gameObject:SetActive(isTop3)
    elemsBinder.rankText.gameObject:SetActive(not isTop3)

    if isTop3 then
        local rankRes = "rank_icon_" .. data.rank
        elemsBinder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DropMjGameRankPanel",rankRes)
        elemsBinder.rankIcon:SetNativeSize()
    else
        elemsBinder.rankText.text = data.rank
        elemsBinder.rankText.color = color
    end

    elemsBinder.roundRoot:SetActive(self.isEndless)

    elemsBinder.line:SetActive(#self.rankListView.list_data ~= index)
end

function M:OnClickSimpleHead(go, itemInfo)
    UIHelper.ShowView(UIViewDef.PersonalPopup, itemInfo.data.userId, 3)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    local isEngLan = LocalizationUtil.GetLanguage() == LanguageType.English
    local sizeIndex = isEngLan and 2 or 1
    self.uiElemsBinder.gameTypeSwitchBtnTrans.sizeDelta = self.uiElemsBinder.gameTypeBtnSize[sizeIndex]
end

function M:OnClose()
    self.rankDataDict = nil
end

return M