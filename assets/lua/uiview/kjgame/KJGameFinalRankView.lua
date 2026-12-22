local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"
local M = class(UIViewBase)

local NameTextColors = {
    Default = Color.New(232/255, 214/255, 198/255, 1),
    Light = Color.New(255/255, 179/255, 66/255, 1),
}

-- 绑定最终排名预设。
function M:OnBindVariable()
    self.uiElemsBinder = self.uiElemsBinder
end

-- 初始化最终排名列表。
function M:OnInit()
    ---@type KJGameModel
    self.model = GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local ui = self.uiElemsBinder
    self.rankList = SimpleListView.new(ui.rankConent, ui.resultItem, self.OnInitRankItem, self.OnUpdateRankItem, self)
end

-- 注册退出和再来一局按钮。
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.exitBtn, self.OnClickExit)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.againBtn, self.OnClickAgain)
end

-- 移除监听。
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

-- 展示淘汰快照或最终排名后，再弹出已经收到的活动奖励。
---@param result PurgatoryFinalRank
function M:OnShow(result)
    self.model.resultShownGameId = result.gameId
    self.rankList:UpdateListData(result.list)
    self.model:ShowPendingActivityReward()
end

-- 刷新多语言。
function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

-- 每个排名项拥有独立的手牌列表。
function M:OnInitRankItem(itemInfo)
    local binder = itemInfo.elemsBinder
    itemInfo.handList = SimpleListView.new(binder.handsRoot, binder.cardItem, nil, self.OnUpdateCard, self)
end

-- 展示玩家信息、淘汰状态和固定 13 个牌槽。
---@param data PurgatoryRankItem
function M:OnUpdateRankItem(itemInfo, data)
    local binder = itemInfo.elemsBinder
    local player = data.player
    local rank = player.rank
    local isTopThree = rank <= 3
    binder.rankBg.gameObject:SetActive(isTopThree)
    binder.rankIcon.gameObject:SetActive(isTopThree)
    binder.rankText.gameObject:SetActive(not isTopThree)
    if isTopThree then
        binder.rankBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("KJGameFinalRank", "rank_bg_" .. rank)
        binder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("KJGameFinalRank", "rank_icon_" .. rank)
        binder.rankBg:SetNativeSize()
    else
        binder.rankText.text = tostring(rank)
    end
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    local isMine = player.userId == my_user_id
    local nameColor = isMine and NameTextColors.Light or NameTextColors.Default
    binder.selfFlag:SetActive(isMine)
    binder.playerNameText.color = nameColor
    binder.playerNameText.text = player.nickname
    binder.sorceNum.text = tostring(math.max(0, player.points))
    binder.winText.text = tostring(player.crowns)
    --binder.headGo:SetActive(not player.eliminated)
    binder.noneHeadGo:SetActive(player.eliminated)
    if player.headId and player.headId > 0 then
        binder.head.sprite = UIHelper.LoadCustomHead(player.headId, player.roleId, player.skinId, player.model, self.uiResLoaderCmptCache)
    else
        binder.head.sprite = UIHelper.LoadHeadSimple(player.roleId, player.skinId, player.model, self.uiResLoaderCmptCache)
    end
    if not player.eliminated then
        CommonHelper.SetAvatarFrame(player.profileFrameId, binder.frame)
    end
    local health = self.model:GetPlayerHealth(player)
    for color, image in pairs({green = binder.greenFill, orange = binder.orangeFill, red = binder.redFill}) do
        image.gameObject:SetActive(health.color == color)
        image.fillAmount = health.fill
    end
    local deck = TableUtil.CloneTable(data.deck)
    GameHelper.SortHands(deck)
    local slots = {}
    for index = 1, 13 do
        slots[index] = {tile = deck[index], locked = index > data.unlockedSlots}
    end
    itemInfo.handList:UpdateListData(slots)
end

-- 展示牌面、锁槽或已解锁的空白位置。
function M:OnUpdateCard(itemInfo, data)
    local binder = itemInfo.elemsBinder
    binder.cardFaceItem:SetActive(data.tile ~= nil)
    binder.lockGo:SetActive(data.locked)
    binder.emptyGo:SetActive(data.tile == nil and not data.locked)
    binder.selectBg:SetActive(false)
    if data.tile then
        self.model:ShowCardFlag(itemInfo.itemGo, data.tile, self.uiResLoaderCmptCache)
    end
end

-- 先恢复外层活动主页，关闭玩法入口时即可回到该页。
function M:ReturnToGameEnter(startMatching)
    local activityId = self.model:ResolveActivityId()
    UIHelper.ShowView(UIViewDef.KJActMain, activityId and { activityId = activityId })
    UIHelper.ShowView(UIViewDef.KJGameEnter, activityId, startMatching)
    self:Close()
end

function M:OnClickExit()
    self:ReturnToGameEnter(false)
end

-- 返回入口后由入口执行报名。
function M:OnClickAgain()
    self:ReturnToGameEnter(true)
end

return M
