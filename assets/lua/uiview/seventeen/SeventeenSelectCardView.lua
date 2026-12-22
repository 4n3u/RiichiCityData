local SimpleListView = require "UIView/Common/SimpleListView"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local SelectInitCnt = 34
local SelectedMaxCnt = 13
local UpdateTime = 5

local FangFuSetting = {
    [1] = 1,
    [2] = 2,
    [3] = 4,
    [4] = 5,
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)

    local uiElemsBinder = self.uiElemsBinder

    self.selectCardListView = SimpleListView.new(uiElemsBinder.selectCardListView, uiElemsBinder.selectCardItem, self.OnInitSelectCardItem, self.OnUpdateSelectCardItem, self)
    self.selectedListView = SimpleListView.new(uiElemsBinder.selectedListView, uiElemsBinder.selectedCardItem, self.OnInitSelectedItem, self.OnUpdateSelectedItem, self)
    self.fanYiListView = SimpleListView.new(uiElemsBinder.fanYiListView, uiElemsBinder.fanYiItem, self.OnInitFanYiItem, self.OnUpdateFanYiItem, self)
    self.tingListView = SimpleListView.new(uiElemsBinder.tingListView, uiElemsBinder.tingCardItem, self.OnInitTingCardItem, self.OnUpdateTingCardItem, self)

    self.selectCardIndexs = {}
    for i = 1, SelectInitCnt do
        self.selectCardIndexs[i] = i
    end

    self.selectedIndexs = {}
    for i = 1, SelectedMaxCnt do
        self.selectedIndexs[i] = i
    end

    self.grayMat = uiElemsBinder.grayImg.material
    self.normalMat = nil

    local enterRoomData = self.normalGameModel:GetEnterRoomData()
    self.card_bg_id = self.normalGameModel:GetMyShowIdByItemTypeData(enterRoomData, EnumDefine.ItemType.CardBack)
    self.card_face_id = self.normalGameModel:GetMyShowIdByItemTypeData(enterRoomData, EnumDefine.ItemType.CardFace)

    self.game = GameModules.ProceMgr:GetCurrProce():GetGame()
    self.gameTable = self.game.gameTable
    self.isSelectedCardsChanged = false
    self.has_sha_code = false
    self.countTimer = nil
    self.wait_rsp = false
end

function M:OnInitSelectCardItem(itemInfo, params, index)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnSelectCardItemClick, index)
end

function M:OnUpdateSelectCardItem(itemInfo, data, index)
    local flag = self.selectCards[index]

    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.card:SetActive(flag ~= nil)

    if not flag then
        return
    end
    UIHelper.ShowCardFlag(itemInfo.itemGo, flag, self.uiResLoaderCmptCache, self.card_bg_id, self.card_face_id)
    self:RefreshBaoPaiEffect(flag, elemsBinder)
end

function M:RefreshBaoPaiEffect(flag, elemsBinder)
    local isBaoPai = self.gameTable:IsBaoPai(flag)
    local isShowBaoPaiEffect = isBaoPai and GameParam.BaoPaiTipType ~= EMBaoPaiDisplayType.None
    elemsBinder.baoPaiEffect:SetActive(isShowBaoPaiEffect)
    if isShowBaoPaiEffect then
        elemsBinder.effectAnim.gameObject:SetActive(GameParam.BaoPaiTipType == EMBaoPaiDisplayType.Dynamic)
        elemsBinder.staticEffect:SetActive(GameParam.BaoPaiTipType == EMBaoPaiDisplayType.Static)

        if GameParam.BaoPaiTipType == EMBaoPaiDisplayType.Dynamic then
            local effectAnim = elemsBinder.effectAnim
            effectAnim:Play("SweepFX")
            effectAnim:Rebind()
            effectAnim:Update(Time.time)
        end
    end
end

function M:OnSelectCardItemClick(go, index)
    local flag = self.selectCards[index]
    if not flag then
        return
    end
    self:AddSelectedCard(flag)
end

function M:OnInitSelectedItem(itemInfo, params, index)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnSelectedItemClick, index)
end

function M:OnUpdateSelectedItem(itemInfo, data, index)
    local flag = self.selectedCards[index]

    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.card:SetActive(flag ~= nil)

    if not flag then
        return
    end
    UIHelper.ShowCardFlag(itemInfo.itemGo, flag, self.uiResLoaderCmptCache, self.card_bg_id, self.card_face_id)
    self:RefreshBaoPaiEffect(flag, elemsBinder)
end

function M:OnSelectedItemClick(go, index)
    local flag = self.selectedCards[index]
    if not flag then
        return
    end
    self:DelSelectedCard(flag)
end

function M:OnInitFanYiItem(itemInfo, params, index)

end

function M:OnUpdateFanYiItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    elemsBinder.fanNameTxt.text = i18NStr["GAME_FANG_NAME_" .. data.fang_type]
    elemsBinder.fanNumTxt.text = data.fang_num
    local bgName = data.isConfirm and "center_details_seventeenlist_item1_seventeen_yizhong_di" or "center_details_seventeenlist_item1_seventeen_yizhong2_di"
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SeventeenSelectCard", bgName)
end

function M:OnInitTingCardItem(itemInfo, params, index)

end

function M:OnUpdateTingCardItem(itemInfo, data, index)
    UIHelper.ShowCardFlag(itemInfo.itemGo, data, self.uiResLoaderCmptCache, self.card_bg_id, self.card_face_id)
end

function M:AddSelectedCard(flag, isAutoChoose)
    if #self.selectedCards >= SelectedMaxCnt then
        CommonHelper.ShowTips(i18NStr.Seventeen_Steps_Hand_Select_Error_1)
        return
    end

    for i, v in ipairs(self.selectCards) do
        if v == flag then
            table.remove(self.selectCards, i)

            table.insert(self.selectedCards, flag)
            self:SortCards(self.selectedCards)

            self.selectedListView:ReloadDatas()
            self.selectCardListView:ReloadDatas()
            self:UpdateBtnState()

            if #self.selectedCards >= SelectedMaxCnt then
                local isChoose = isAutoChoose or false
                self:SendSelectedCards(isChoose)
            else
                self:OnSelectedCardsChanged()
            end

            break
        end
    end
end

function M:DelSelectedCard(flag)
    if #self.selectCards >= SelectInitCnt then
        return
    end

    local isMax = #self.selectedCards >= SelectedMaxCnt

    for i, v in ipairs(self.selectedCards) do
        if v == flag then
            table.remove(self.selectedCards, i)

            table.insert(self.selectCards, flag)
            self:SortCards(self.selectCards)

            self.selectedListView:ReloadDatas()
            self.selectCardListView:ReloadDatas()
            self:UpdateBtnState()

            if isMax then
                self:SendSelectedCards(false)
            else
                self:OnSelectedCardsChanged()
            end

            break
        end
    end
end

function M:ResetSelectedCard()
    if #self.selectedCards <= 0 then
        return
    end

    local isMax = #self.selectedCards >= SelectedMaxCnt

    for i, v in ipairs(self.selectedCards) do
        table.insert(self.selectCards, v)
    end
    self:SortCards(self.selectCards)

    self.selectedCards = {}
    self.chooseInfo = {}
    self.tingInfo = {}
    self.selectedListView:ReloadDatas()
    self.selectCardListView:ReloadDatas()

    self:UpdateFanInfoAndTingInfo()
    self:UpdateFanFu()
    self:UpdateBtnState()

    if isMax then
        self:SendSelectedCards(false)
    else
        self:OnSelectedCardsChanged()
    end
end

function M:OnSelectedCardsChanged()
    if self:GetRemainTime() <= 10 then
        self:SendSelectedCards(false)
    else
        self.isSelectedCardsChanged = true
    end
end

function M:SendSelectedCards(isConfirm)
    self.isSelectedCardsChanged = false
    self.rsp_select = false
    self.normalGameModel:ReqSeventeenGameChoose(self.selectedCards, isConfirm)
    self:StopCountTimer()
    self.countTimer = self.timerTable:Append(function ()
        ServerConnecter.StopConnect()
        ServerConnecter.ReconnectGame()
        self.wait_rsp = false
    end,3,1)
    if isConfirm then
        self.wait_rsp = true
    end
end

function M:StopCountTimer()
    if self.countTimer then
        self.countTimer:Stop()
        self.countTimer = nil
    end
end


function M:OnShow(isReconnect)
    self.timerTable = TimerTable.new()
    self.timerTableShaCode = TimerTable.new()

    local data = self.normalGameModel:GetSeventeenSelectCardData()
    self.selectCards = TableUtil.CloneTable(data.choose_card_pool)
    self.selectedCards = TableUtil.CloneTable(data.choose_cards)
    self.cdEndTime = data.choose_fixed_time

    self:SortCards(self.selectCards)
    self:SortCards(self.selectedCards)

    self.selectCardListView:UpdateListData(self.selectCardIndexs)
    self.selectedListView:UpdateListData(self.selectedIndexs)

    local enterRoomData = self.normalGameModel:GetEnterRoomData()
    local uiElemsBinder =  self.uiElemsBinder
    uiElemsBinder.roundText.text = i18NStr["REPLAY_VIEW_GAME_IDX_" .. self.gameTable.round_idx]
    local playerType = GameHelper.ChairIDToPlayerType(self.gameTable.banker, self.gameTable:GetLookChairID(), enterRoomData.options.player_count)
    uiElemsBinder.seatText.text = i18NStr["GAME_COMMON_POSITION_" .. playerType]

    local gameStartData = self.normalGameModel:GetGameStartData()
    self:OnUpdateShaCode(gameStartData.hand_cards_sha_256)

    self:UpdateBaoPaiInfo()

    self:UpdateContentShow(true)
    self:UpdateView(isReconnect, true)
end

function M:UpdateContentShow(isShow)
    if isShow == nil then
        isShow = not self.uiElemsBinder.selectCardContent.activeSelf
    end
    self.uiElemsBinder.selectCardContent:SetActive(isShow)
    self.uiElemsBinder.detailIcon.localRotation = Quaternion.Euler(0, 0, isShow and 180 or 0)
end

function M:SortCards(cards)
    local sortMap = GameHelper.GetSortTable(1)

    table.sort(cards, function(a, b)
        return sortMap[a] < sortMap[b]
    end)
end

function M:SortFanList(fangInfos)
    table.sort(fangInfos,function(a,b)
        if a.isConfirm ~= b.isConfirm then
            return a.isConfirm
        else
            local fang_typea = EMjFangSort[a.fang_type] or 1000
            local fang_typeb = EMjFangSort[b.fang_type] or 1000

            return fang_typea < fang_typeb
        end
    end)
end

function M:UpdateView(isReconnect, isOnShow)
    local uiElemsBinder =  self.uiElemsBinder

    local data = self.normalGameModel:GetSeventeenSelectCardData()
    self.chooseInfo = data.choose_info
    self.tingInfo = FunctionUtil.IsLuaNil(self.chooseInfo.ting_info) and {} or self.chooseInfo.ting_info
    self.maxInfo = FunctionUtil.IsLuaNil(self.chooseInfo.max_info) and {} or self.chooseInfo.max_info
    local isPlayAnim = ((not self.confirmChoose and data.confirm_choose) or isOnShow) and not isReconnect
    self.confirmChoose = data.confirm_choose

    self:UpdateFanInfoAndTingInfo()
    self:UpdateFanFu()

    self:UpdateBtnState()

    self.timerTable:StopAll()

    if isPlayAnim then
        if self.confirmChoose then
            uiElemsBinder.mainRootAnim:Play("SSCP_MainRoot_Exit", 0, 0)
        else
            uiElemsBinder.mainRoot:SetActive(not self.confirmChoose)
            uiElemsBinder.waitingRoot:SetActive(self.confirmChoose)
            uiElemsBinder.mainRootAnim:Play("SSCP_MainRoot_Into", 0, 0)
        end
    else
        uiElemsBinder.mainRoot:SetActive(not self.confirmChoose)
        uiElemsBinder.waitingRoot:SetActive(self.confirmChoose)
        -- 重连不播动画
        if self.confirmChoose then
            uiElemsBinder.waitingRootAnim:Play("ACPP_TaskItem", 0, 1)
        else
            uiElemsBinder.mainRootAnim:Play("SSCP_MainRoot_Into", 0, 1)
        end
    end

    self:UpdateCDTime()
    self.timerTable:Append(function()
        self:UpdateCDTime()
    end, 1, -1)

    if not self.confirmChoose then
        self.timerTable:Append(function()
            if self.isSelectedCardsChanged then
                self:SendSelectedCards(false)
            end
        end, UpdateTime, -1)

        -- 挂机自动选牌
        if self.game:IsTableHosting() then
            local addCnt = SelectedMaxCnt - #self.selectedCards
            if addCnt > 0 then
                for i = 1, addCnt do
                    self:AddSelectedCard(self.selectCards[1], true)
                end
            else
                self:SendSelectedCards(true)
            end
        end
    end
end

function M:UpdateFanInfoAndTingInfo()
    local uiElemsBinder =  self.uiElemsBinder

    local fangInfoTemp = {}
    local tingCards = {}
    for i, v in ipairs(self.tingInfo) do
        for fangType, fan in pairs(v.fang_info) do
            fangType = tonumber(fangType)
            if not fangInfoTemp[fangType] then
                fangInfoTemp[fangType] = {}
            end
            local cnt = fangInfoTemp[fangType][fan]
            if not cnt then
                cnt = 0
            end
            fangInfoTemp[fangType][fan] = cnt + 1
        end
        table.insert(tingCards, v.ting_card)
    end

    local maxFangInfos = FunctionUtil.IsLuaNil(self.maxInfo.fang_info) and {} or self.maxInfo.fang_info
    local fangInfos = {}
    local tingCnt = #tingCards
    for i, v in ipairs(maxFangInfos) do
        local cnt = fangInfoTemp[v.fang_type] and fangInfoTemp[v.fang_type][v.fang_num] or 0
        table.insert(fangInfos, {
            fang_type = v.fang_type,
            fang_num = v.fang_num,
            isConfirm = tingCnt == cnt,
        })
    end

    self:SortCards(tingCards)
    self:SortFanList(fangInfos)

    self.fanYiListView:UpdateListData(fangInfos)
    uiElemsBinder.fanYiListViewLayout.constraintCount = math.min(#fangInfos, 3)

    uiElemsBinder.tingRoot:SetActive(#tingCards > 0)
    self.tingListView:UpdateListData(tingCards)
end

function M:UpdateFanFu()
    local uiElemsBinder =  self.uiElemsBinder

    local all_fu = self.maxInfo.all_fu or 0
    local all_fang_num = self.maxInfo.all_fang_num or 0
    uiElemsBinder.fuNumTxt.text = all_fu
    uiElemsBinder.fanNumTxt.text = all_fang_num

    local base_a = all_fu *  (2 ^ (all_fang_num + 2))
    if self.maxInfo.bash_points ~= nil then
        base_a = self.maxInfo.bash_points
    end



    local spriteScale = 1
    if base_a >= GameParam.ManGuanNum or all_fang_num >= 5 then
        local isSpecialFan = self.maxInfo.fang_info[1] and self.maxInfo.fang_info[1].fang_num >= 13
        local sprite_name = UIHelper.GetSpecialTitleName("settlement_text_", GameParam.ManGuanNum, all_fang_num, isSpecialFan)
        uiElemsBinder.specialTitle.gameObject:SetActive(true)
        uiElemsBinder.specialTitle.sprite = LocalizationUtil.GetLanSprite(sprite_name, "RoomResultSingleNew", self.uiResLoaderCmptCache)
        spriteScale = 0.35
    elseif #self.tingInfo > 0 then
        local enterRoomData = self.normalGameModel:GetEnterRoomData()
        local fang_fu_type = enterRoomData.options.fang_fu_type
        local isFangFu = all_fang_num < FangFuSetting[fang_fu_type]
        uiElemsBinder.specialTitle.gameObject:SetActive(isFangFu)
        uiElemsBinder.specialTitle.sprite = LocalizationUtil.GetLanSprite("center_main_yizhong_ff", "SeventeenSelectCard", self.uiResLoaderCmptCache)
    else
        uiElemsBinder.specialTitle.gameObject:SetActive(true)
        uiElemsBinder.specialTitle.sprite = LocalizationUtil.GetLanSprite("center_main_yizhong_wtp", "SeventeenSelectCard", self.uiResLoaderCmptCache)
    end

    uiElemsBinder.specialTitle.transform.localScale = Vector3(spriteScale, spriteScale, spriteScale)
    uiElemsBinder.specialTitle:SetNativeSize()
end

function M:UpdateBtnState()
    local uiElemsBinder =  self.uiElemsBinder
    local tingBtnMat = #self.tingInfo <= 0 and self.grayMat or self.normalMat
    for i, v in ipairs(uiElemsBinder.detailsBtnCmps) do
        v.material = tingBtnMat
    end

    local resetMat = (self.confirmChoose or #self.selectedCards <= 0) and self.grayMat or self.normalMat
    for i, v in ipairs(uiElemsBinder.resetBtnCmps) do
        v.material = resetMat
    end

    local completeMat = (self.confirmChoose or #self.selectedCards < SelectedMaxCnt) and self.grayMat or self.normalMat
    for i, v in ipairs(uiElemsBinder.completeBtnComps) do
        v.material = completeMat
    end
end

function M:GetRemainTime()
    return math.max(0, self.cdEndTime - CommonHelper.GetCurrSrvTime())
end

function M:UpdateCDTime()
    local time = self:GetRemainTime()
    self.uiElemsBinder.cdText.text = time
    self.uiElemsBinder.waitingText.text = string.format(i18NStr.Seventeen_Steps_Hand_Start_Tips_1, time)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder =  self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.detailsButton, self.OnDetailsButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.hideDetailsButton, self.OnHideDetailsButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.resetButton, self.OnResetButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.completeButton, self.OnCompleteButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.helpBtn, self.OnHelpBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.infoBg, self.OnInfoBgClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.shaContent, self.OnShaContentClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.detailBtn, self.OnDetailBtnClick)

    Event.AddSelfListener(self, NetEvt.rsp_seventeen_game_choose, self.OnSeventeenGameChoose)
    Event.AddSelfListener(self, NetEvt.cmd_seventeen_choose_end, self.OnCmdSeventeenChooseEnd)
    Event.AddSelfListener(self, InternalEvt.update_sha_code, self.OnUpdateShaCode)
    Event.AddSelfListener(self, InternalEvt.ON_CHANGE_TILE_WG, self.OnChangeTileWG)

    uiElemsBinder.eventReaycastFilter.onPointEvent = function()
        self.uiElemsBinder.detailsRoot:SetActive(false)
    end

    uiElemsBinder.startRootEventHelper.onNotArgEvent = function()
        self:Close()
    end

    uiElemsBinder.mainRootEventHelper.onNotArgEvent = function()
        uiElemsBinder.mainRoot:SetActive(not self.confirmChoose)
        uiElemsBinder.waitingRoot:SetActive(self.confirmChoose)
    end
end

function M:OnDetailsButtonClick()
    if #self.tingInfo <= 0 then
        return
    end

    self.uiElemsBinder.detailsRoot:SetActive(true)
end

function M:OnHideDetailsButtonClick()
    self.uiElemsBinder.detailsRoot:SetActive(false)
end

function M:OnResetButtonClick()
    self:ResetSelectedCard()
end

function M:OnCompleteButtonClick()

    if #self.selectedCards < SelectedMaxCnt then
        return
    end

    if self.wait_rsp then
        return
    end

    if #self.tingInfo <= 0 then
        UIHelper.ShowView(UIViewDef.CommonConfirm,i18NStr.Seventeen_Steps_Hand_Select_Tips_1,function()
            --确定
            self:SendSelectedCards(true)
        end)
    else
        if not self.normalGameModel:IsIgnoreSeventeenNotTingTips() then
            UIHelper.ShowView(UIViewDef.CommonConfirm,i18NStr.Seventeen_Steps_Hand_Select_Tips_2,function()
                --确定
                self:SendSelectedCards(true)
            end, nil, nil, nil, nil, nil, nil, nil, {
                name = i18NStr.Seventeen_Steps_Hand_Select_Tips_3,
                default_val = false,
                call_back = function(isSelected)
                    self.normalGameModel:SetIgnoreSeventeenNotTingTips(isSelected)
                end
            })
        else
            self:SendSelectedCards(true)
        end
    end
end

function M:OnHelpBtnClick()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.FanType)
end

function M:OnInfoBgClick()
    if not self.has_sha_code then
        return
    end

    self:StartDelayTimer()

    self.uiElemsBinder.shaContent:SetActive(true)
    self.uiElemsBinder.infoBg:SetActive(false)

    local content = self.uiElemsBinder.shaCodeTxt.text
    csharp.NativeBridge.CopyTextToClipboard(content)

    local eventStr = UIHelper.CreateEventKey("sha256_code_click")
    CommonHelper.GameFlowLog(eventStr)
end

function M:OnShaContentClick()
    if not self.has_sha_code then
        return
    end

    self:StopDelayTimer()

    self.uiElemsBinder.shaContent:SetActive(false)
    self.uiElemsBinder.infoBg:SetActive(true)
end

function M:OnDetailBtnClick()
    self:UpdateContentShow()
end

function M:OnUpdateShaCode(code)
    if code and code ~= "" then
        self.uiElemsBinder.shaCodeTxt.text = code
        self.has_sha_code = true
    else
        self.has_sha_code = false
    end
end

function M:UpdateBaoPaiInfo()
    local gameStartData = self.normalGameModel:GetGameStartData()

    for idx, card in ipairs(self.uiElemsBinder.baoList) do
        local flag = nil
        if idx == 1 then
            flag = gameStartData.bao_pai_card
        end

        if flag == nil or flag == 0 then
            UIHelper.ShowCardBack(card, self.uiResLoaderCmptCache, self.card_bg_id)
        else
            UIHelper.ShowCardFlag(card, flag, self.uiResLoaderCmptCache, self.card_bg_id, self.card_face_id)
        end
    end
end

function M:OnChangeTileWG()
    local is_show_wg = GameParam.ShowMjTileWG
    for idx, card in ipairs(self.uiElemsBinder.baoList) do
        local ele = CommonHelper.GetUIElemBinder(card)
        if ele and ele.cardWG and (ele.cardFlag.gameObject.activeSelf or ele.cardWG.sprite.name == "white") then
            ele.cardWG.gameObject:SetActive(is_show_wg)
        end
    end
end

function M:OnSeventeenGameChoose(data)
    self.wait_rsp = false
    self:UpdateView()
    self:StopCountTimer()
end

function M:OnCmdSeventeenChooseEnd()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.mainRoot:SetActive(false)
    uiElemsBinder.waitingRoot:SetActive(false)
    uiElemsBinder.startRoot:SetActive(true)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:StopDelayTimer()
    self:StopCountTimer()
    if self.timerTableShaCode ~= nil then
        self.timerTableShaCode:Clear()
        self.timerTableShaCode = nil
    end

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:StopDelayTimer()
    if self.shaShowTimer then
        self.shaShowTimer:Stop()
        self.shaShowTimer = nil
    end
end

function M:StartDelayTimer()
    self:StopDelayTimer()
    self.shaShowTimer = self.timerTableShaCode:Append(function()
        self:OnShaContentClick()
    end,5,1)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)

    local enterRoomData = self.normalGameModel:GetEnterRoomData()
    local playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. enterRoomData.options.player_count]
    uiElemsBinder.gameNameTxt.text = string.format("%s · %s", playerCountName, i18NStr.Casual_Game_Seventeen_Steps)

    if self.IsShow then
        uiElemsBinder.roundText.text = i18NStr["REPLAY_VIEW_GAME_IDX_" .. self.gameTable.round_idx]
        local playerType = GameHelper.ChairIDToPlayerType(self.gameTable.banker, self.gameTable:GetLookChairID(), enterRoomData.options.player_count)
        uiElemsBinder.seatText.text = i18NStr["GAME_COMMON_POSITION_" .. playerType]
        self.fanYiListView:ReloadDatas()
        self:UpdateFanFu()
        self:UpdateCDTime()
    end
end

return M