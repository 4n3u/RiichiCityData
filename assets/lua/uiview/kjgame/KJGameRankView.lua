local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

---@class KJGameRankView:UIViewBase
local M = class(UIViewBase)

local tab_select_color         = Color.New(235 / 255,223 / 255,212 / 255,1)
local tab_defalut_color         = Color.New(142 / 255,142 / 255,142 / 255,1)

-- 绑定排行榜预设字段。
function M:OnBindVariable()
    self.uiElemsBinder = self.uiElemsBinder
end

-- 初始化排行榜列表、页签和数据模型。
function M:OnInit()
    ---@type KJGameModel
    self.model = GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.rankListView = UIListView.new(self.uiElemsBinder.rankList, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.tabs = {}
    for index, go in ipairs(self.uiElemsBinder.tabs) do
        self.tabs[index] = CommonHelper.GetUIElemBinder(go)
    end
end

-- 显示本人信息，并默认请求最高得点榜。
function M:OnShow(activityId)
    self.activityId = activityId or self.model:ResolveActivityId()
    local player = self.playerModel
    local baseData = player:GetHomeUserBaseData(4)
    self.uiElemsBinder.myHead.sprite = UIHelper.LoadHeadSimple(player:GetHallRoleID(), player:GetHallSkinID(), player:GetHallModel(), self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(baseData.profileFrameID, self.uiElemsBinder.myAvatar)
    self.uiElemsBinder.myName.text = player:GetNickName()
    self:OnClickTab(nil, 1)
end

-- 注册关闭、切换页签和排行榜响应事件。
function M:OnInitEvent()
    local ui = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, ui.mask, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, ui.closeBtn, self.OnClickClose)
    for index, go in ipairs(ui.tabs) do
        UITools.AddSelfClickHandleSafe(self, go.gameObject, self.OnClickTab, index)
    end
    Event.AddSelfListener(self, NetEvt.kjGameRank, self.OnKjGameRank)
end

-- 移除事件监听。
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

-- 刷新本地化资源。
function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

-- 播放关闭动画并关闭界面。
function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

-- 按协议页签类型请求对应排行榜，避免显示上一页的旧数据。
function M:OnClickTab(go, index)
    self.selectIndex = index
    for tabIndex, binder in ipairs(self.tabs) do
        binder.select:SetActive(tabIndex == index)
        binder.normal:SetActive(tabIndex ~= index)
        binder.name_txt.color = tabIndex == index and tab_select_color or tab_defalut_color
    end
    self.rankListView:UpdateListData({})
    self.model:kjGameRank(self.activityId, index - 1)
end

-- 初始化排行榜行并注册玩家详情入口。
function M:OnInitRankItem(itemGo)
    local itemInfo = {itemGo = itemGo, elemsBinder = CommonHelper.GetUIElemBinder(itemGo)}
    UITools.AddSelfClickHandleSafe(self, itemGo, self.OnClickRankItem, itemInfo)
    return itemInfo
end

-- 打开排行榜玩家资料。
function M:OnClickRankItem(go, itemInfo)
    UIHelper.ShowView(UIViewDef.PersonalPopup, itemInfo.data.userId)
end

-- 根据真实协议字段刷新排行榜条目。
---@param data kjGameRankItem
function M:OnUpdateRankItem(itemInfo, data, index)
    local binder = itemInfo.elemsBinder
    local format = data.userId == self.playerModel:GetUserID() and "<color=#F2BD6F>%s</color>" or "%s"
    binder.no1:SetActive(data.rank == 1)
    binder.no2:SetActive(data.rank == 2)
    binder.no3:SetActive(data.rank == 3)
    binder.num.text = string.format(format, data.rank >= 4 and data.rank or "")
    binder.name.text = string.format(format, data.nickname)
    binder.score.text = string.format(format, data.value)
    binder.line:SetActive(self.rankDataMaxNum and self.rankDataMaxNum > index)
end

-- 只应用当前活动、当前页签的响应，防止切换页签后旧请求覆盖新列表。
---@param data kjGameRankData
---@param request kjGameRankReq
function M:OnKjGameRank(data, request)
    if request.activityId ~= self.activityId or request.rankType ~= self.selectIndex - 1 then
        return
    end
    self.uiElemsBinder.maxScoreText.text = tostring(data.bestScore)
    self.uiElemsBinder.winNumText.text = tostring(data.winTimes)
    self.uiElemsBinder.myDesc.text = string.format(i18NStr.Kj_Game_Entrance_Rank_Text, tostring(data.beyondRatio) .. "%")
    self.rankDataMaxNum = data.list and #data.list
    self.rankListView:UpdateListData(data.list)
end

return M
