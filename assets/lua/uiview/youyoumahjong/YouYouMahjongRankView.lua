local UIListView = require "UIView/Common/UIListView"
local PlayerHead = require "UIView/Common/PlayerHead"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type YouYouMahjongModel
    self.youYouMahjongModel = GameModules.ModelMgr:GetModel(EModelType.YouYouMahjongModel)

    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self.rankListView = UIListView.new(self.uiElemsBinder.rankListView, self.OnInitRankItem, self.OnUpdateRankItem, self)

    self.selfRankItem = CommonHelper.GetUIElemBinder(self.uiElemsBinder.rankItem)

    local playerHead = PlayerHead.new(self.selfRankItem.playerHead, self.uiResLoaderCmptCache)

    local userBaseData = self.playerModel:GetHomeUserBaseData(4)
    playerHead:SetDataByUserBaseData(userBaseData)

    UIHelper.SetCommNameTagShow(self.selfRankItem.commNameShow, self.uiResLoaderCmptCache, userBaseData.nickname, userBaseData.userTag, EnumDefine.NameTagLayoutType.Left)
end

function M:OnInitRankItem(itemGo)
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    local itemInfo = {
        elemsBinder = elemsBinder
    }
    itemInfo.playerHead = PlayerHead.new(elemsBinder.playerHead, self.uiResLoaderCmptCache)
    UITools.AddSelfClickHandleSafe(self, itemGo, self.OnRankItemClick, itemInfo)
    return itemInfo
end

function M:OnRankItemClick(go, itemInfo)
    local data = itemInfo.data
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userID)
end

function M:OnUpdateRankItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    itemInfo.playerHead:SetDataByUserBaseData(data)

    local isTop3 = data.rank <= 3
    elemsBinder.rankIcon.gameObject:SetActive(isTop3)
    elemsBinder.rankBg:SetActive(not isTop3)

    if isTop3 then
        elemsBinder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("YouYouMahjongRank", "rankings_icon_" .. data.rank)
    else
        elemsBinder.rankText.text = data.rank
    end

    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow, self.uiResLoaderCmptCache, data.nickName, data.userTag, EnumDefine.NameTagLayoutType.Left)
    elemsBinder.scoreText.text = FormatUtil.FormatAmout7(data.score)

    elemsBinder.line:SetActive(index < #self.rankListView.list_data)
end

function M:OnShow(data)
    if data then
        self:RefreshRankList(data)
    end
    self.youYouMahjongModel:unoActivityRankAll()
end

function M:RefreshRankList(data)
    self.rankListView:UpdateListData(data.rankList)

    local isTop3 = data.rank > 0 and data.rank <= 3
    self.selfRankItem.waitRanking:SetActive(data.rank <= 0)
    self.selfRankItem.rankIcon.gameObject:SetActive(isTop3)
    self.selfRankItem.rankBg:SetActive(data.rank > 0 and not isTop3)

    if data.rank > 0 then
        if isTop3 then
            self.selfRankItem.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("YouYouMahjongRank", "rankings_icon_" .. data.rank)
        else
            if data.rank > 999 then
                self.selfRankItem.rankText.text = "999+"
            else
                self.selfRankItem.rankText.text = data.rank
            end
        end
    end
    self.selfRankItem.scoreText.text = FormatUtil.FormatAmout7(data.score)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.mask, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.unoActivityRankAll, self.OnUnoActivityRankAll)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("YYMRP_Retract")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnUnoActivityRankAll(data)
    self:RefreshRankList(data)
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

return M