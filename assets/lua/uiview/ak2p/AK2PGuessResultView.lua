require 'tolua.reflection'

local ObjectPool = require "Common/ObjectPool"
local UIViewBase = require "Modules/UIView/UIViewBase"

local TipsType = {
    GuardContinue = 1,
    AttackContinue = 2,
    GuessSuccess = 3,
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    self.gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)

    self.guardRootElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.guardRoot)
    self.attackRootElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.attackRoot)

    self.mjItemPool = ObjectPool.new(self, self.OnMjItemCreate, self.OnMjItemGet, self.OnMjItemCache)

    local itemGo = self.guardRootElemsBinder.mjItem
    self.guardMjItem = {
        elemsBinder = CommonHelper.GetUIElemBinder(itemGo),
        itemGo = itemGo,
    }

    self.mjListViewWidth = self.attackRootElemsBinder.mjListView.rect.width
    self.mjItemWidth = self.attackRootElemsBinder.mjItem.transform.rect.width
    self.mjItemHeight = self.attackRootElemsBinder.mjItem.transform.rect.height

    tolua.loadassembly('UnityEngine.TextRenderingModule')
    local t = typeof("UnityEngine.TextAnchor")
    local instance = tolua.createinstance(t)
    local middleCenterEnumField = tolua.getfield(t,"MiddleCenter")
    self.middleCenter = middleCenterEnumField:Get(instance)

    local middleRightEnumField = tolua.getfield(t,"MiddleRight")
    self.middleRight = middleRightEnumField:Get(instance)

    self.tipsData = nil
    self.tingList = {}
    self.mjItems = {}
    self.selfIsAttack = false
end

function M:OnMjItemCreate()
    local go = FunctionUtil.newObject(self.attackRootElemsBinder.mjItem)
    local mjItem = {
        elemsBinder = CommonHelper.GetUIElemBinder(go),
        transform = go.transform,
        itemGo = go,
    }
    return mjItem
end

function M:OnMjItemGet(mjItem)
    FunctionUtil.setParent(mjItem.itemGo, self.attackRootElemsBinder.mjListView, true)
end

function M:OnMjItemCache(mjItem)
    FunctionUtil.setParent(mjItem.itemGo, self.attackRootElemsBinder.mjItemCacheRoot, true)
    FunctionUtil.setParent(mjItem.elemsBinder.selected, mjItem.itemGo, true)
end

function M:SetMjItemData(mjItem, flag)
    if flag == 0 then
        UIHelper.ShowCardBack(mjItem.itemGo, self.uiResLoaderCmptCache, self.card_bg_id)
    else
        UIHelper.ShowCardFlag(mjItem.itemGo, flag, self.uiResLoaderCmptCache, self.card_bg_id, self.card_face_id)
        mjItem.elemsBinder.cardWG.gameObject:SetActive(GameParam.ShowMjTileWG)
    end
end

function M:OnShow(data)
    self.data = data
    self:UpdatePlayerInfo()
    self:UpdateGuessInfo(data)
    self:UpdateTips(data)
end

function M:UpdatePlayerInfo()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local enterRoomData = game:GetEnterRoomData()
    local gameTable = game:GetGameTable()

    self.card_bg_id = self.gameModel:GetMyShowIdByItemTypeData(enterRoomData, EnumDefine.ItemType.CardBack)
    self.card_face_id = self.gameModel:GetMyShowIdByItemTypeData(enterRoomData, EnumDefine.ItemType.CardFace)

    local attackPlayer, guardPlayer

    for chairID, player in pairs(gameTable.playerChairList) do
        if player:GetIsXuanGaoTing() then
            attackPlayer = game:GetPlayerDataByChairID(chairID).user
            self.selfIsAttack = gameTable:GetLookChairID() == chairID
        else
            guardPlayer = game:GetPlayerDataByChairID(chairID).user
        end
    end

    self.attackRootElemsBinder.headIcon.sprite = UIHelper.LoadHeadSimple(attackPlayer.role_id, attackPlayer.skin_id, attackPlayer.model, self.uiResLoaderCmptCache)
    self.guardRootElemsBinder.headIcon.sprite = UIHelper.LoadHeadSimple(guardPlayer.role_id, guardPlayer.skin_id, guardPlayer.model, self.uiResLoaderCmptCache)
end

function M:ShowGuessInfo()
    local data = self.data
    local isGuessSuccess = data.guess_success

    local elemsBinder = self.guardMjItem.elemsBinder
    elemsBinder.wrongIcon:SetActive(not isGuessSuccess)
    elemsBinder.selected:SetActive(isGuessSuccess)

    if isGuessSuccess then
        SoundManager.Play(EnumDefine.SoundName.AK2P_Right, SoundType.GameAct)
    else
        SoundManager.Play(EnumDefine.SoundName.AK2P_Wrong, SoundType.GameAct)
    end

    local selectedMjItem = nil
    for i, v in ipairs(self.tingList) do
        local mjItem = self.mjItems[i]
        local isSelected = data.card == v
        mjItem.elemsBinder.selected:SetActive(isSelected)
        if isSelected then
            selectedMjItem = mjItem
        end
    end

    if selectedMjItem then
        csharp.Util.ForceRebuildLayoutImmediate(self.attackRootElemsBinder.mjListView)
        selectedMjItem.elemsBinder.selected.transform:SetParent(self.attackRootElemsBinder.selectedRoot)
    end

    --self.guardRootElemsBinder.hightlight:SetActive(isGuessSuccess)
    --self.attackRootElemsBinder.hightlight:SetActive(not isGuessSuccess)
end

function M:TryPlayGuessSound()
    local data = self.data
    if not data.guess_success then
        return
    end

    SoundManager.Play(EnumDefine.SoundName.AK2P_GuessSuccess, SoundType.GameAct)
end

function M:UpdateGuessInfo(data)
    local isGuessSuccess = data.guess_success

    self:SetMjItemData(self.guardMjItem, data.card)

    local tingList = not FunctionUtil.IsLuaNil(data.attack_ting_list) and data.attack_ting_list or {}
    local tingCnt = #tingList

    -- 如果自己是攻方，和猜中一样会显示
    local animName
    if self.selfIsAttack then
        animName = "AK2PGuessResult_AttackContinue"
    elseif isGuessSuccess then
        animName = "AK2PGuessResult_GuardGuess"
    else
        animName = "AK2PGuessResult_GuardContinue"
    end
    self.uiElemsBinder.rootAnimator:Play(animName, 0, 0)
    SoundManager.Play(EnumDefine.SoundName.AK2P_GuessResult, SoundType.GameAct)

    -- 1、1~5个时，麻将以原大小居中展示
    -- 2、6~8个时，麻将以动态大小居中撑满（计算方式为：总宽度/麻将个数/原麻将宽度）
    -- 3、9以上时，固定双行排列，动态单行数量，麻将固定大小为 55%
    local scale = 1
    local childAlignment = self.middleCenter
    local constraintCount = 1
    if tingCnt <= 5 then
        self:SortTings(tingList)
    elseif tingCnt <= 8 then
        scale = self.mjListViewWidth / tingCnt / self.mjItemWidth
        self:SortTings(tingList)
    else
        scale = 0.55
        childAlignment = self.middleRight
        constraintCount = 2

        -- 因为Layout的居右原因，排序要分开两行反向排序
        local colCnt = math.ceil(tingCnt / 2)
        local tempTingListRow = { {}, {} }
        for i, v in ipairs(tingList) do
            local row = math.ceil(i / colCnt)
            table.insert(tempTingListRow[row], v)
        end
        tingList = {}
        for _, tempTingList in ipairs(tempTingListRow) do
            self:SortTings(tempTingList)
            for i, v in ipairs(tempTingList) do
                table.insert(tingList, v)
            end
        end
    end

    ---@type UnityEngine.UI.GridLayoutGroup
    local mjListViewLayout = self.attackRootElemsBinder.mjListViewLayout
    mjListViewLayout.cellSize = Vector2(self.mjItemWidth * scale, self.mjItemHeight * scale)
    mjListViewLayout.childAlignment = childAlignment
    mjListViewLayout.constraintCount = constraintCount

    self.tingList = tingList
    self.mjItems = {}

    for i, v in ipairs(tingList) do
        local mjItem = self.mjItemPool:Get()
        self.mjItems[i] = mjItem
        self:SetMjItemData(mjItem, v)
        mjItem.transform.localScale = Vector3.New(scale, scale, 1)
        mjItem.elemsBinder.selected:SetActive(false)
    end
end

function M:SortTings(tingList)
    local sortMap = GameHelper.GetSortTable(1)
    table.sort(tingList, function(a, b)
        local aValue = sortMap[a]
        local bValue = sortMap[b]
        return aValue > bValue
    end)
end

function M:UpdateTips(data)
    self.tipsData = data
    self.uiElemsBinder.roundText.text = string.format(i18NStr.act_ak_2p_guess_text3, data.stage_b_round_num, data.round_action_current_times, data.round_action_max_times)

    local tipsType
    if data.guess_success then
        tipsType = TipsType.GuessSuccess
    elseif data.round_action_current_times < data.round_action_max_times then
        tipsType = TipsType.GuardContinue
    else
        tipsType = TipsType.AttackContinue
    end

    for i, v in ipairs(self.uiElemsBinder.tipsNodes) do
        v.gameObject:SetActive(i == tipsType)
    end
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.cmd_game_end, self.OnCmdGameEnd)
    Event.AddSelfListener(self, NetEvt.cmd_send_current_action, self.Close)
    Event.AddSelfListener(self, NetEvt.cmd_guess_card_start, self.Close)
    Event.AddSelfListener(self, NetEvt.cmd_in_card_brc, self.Close)

    self.uiElemsBinder.rootEventHelper.onIntArgEvent = function(value)
        if value == 0 then
            self:ShowGuessInfo()
        else
            self:TryPlayGuessSound()
        end
    end
end

function M:OnCmdGameEnd(data)
    if data.end_type == EMjGameEndType.AK2PGuessSuccess then
        return
    else
        self:Close()
    end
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

    if self.tipsData then
        local data = self.tipsData
        self.uiElemsBinder.roundText.text = string.format(i18NStr.act_ak_2p_guess_text3, data.stage_b_round_num, data.round_action_current_times, data.round_action_max_times)
    end
end

return M