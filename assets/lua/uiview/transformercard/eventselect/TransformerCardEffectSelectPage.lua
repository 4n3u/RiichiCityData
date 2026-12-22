local TransformerCardEventSelectPageBase = require "UIView/TransformerCard/EventSelect/TransformerCardEventSelectPageBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local TransformerCardRenderer = require "UIView/TransformerCard/TransformerCardRenderer"

local Scale = Vector3.New(1.23, 1.23, 1.23)

---@class TransformerCardEffectSelectPage:TransformerCardEventSelectPageBase
local M = class(TransformerCardEventSelectPageBase)

---@class TransformerCardEffectMoveItem
local TransformerCardEffectMoveItem = class()

function M:OnInit()
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    self.selectListView = SimpleListView.new(self.uiElemsBinder.selectListView, self.uiElemsBinder.mjItem, self.OnInitMjItem, self.OnUpdateMjItem, self)
    self.effectListView = SimpleListView.new(self.uiElemsBinder.effectListView, self.uiElemsBinder.effectItem, self.OnInitEffectItem, self.OnUpdateEffectItem, self)
    self.tweenListView = SimpleListView.new(self.uiElemsBinder.tweenListView, self.uiElemsBinder.tweenItem, nil, nil, self)

    self.effectTweenType = {
        [EnumDefine.TransformerEffectCardType.Empty] = EnumDefine.TransformerEffectCardTweenType.Empty,
        [EnumDefine.TransformerEffectCardType.ChangeWangSameNum] = EnumDefine.TransformerEffectCardTweenType.Replace,
        [EnumDefine.TransformerEffectCardType.ChangeTongSameNum] = EnumDefine.TransformerEffectCardTweenType.Replace,
        [EnumDefine.TransformerEffectCardType.ChangeSuoSameNum] = EnumDefine.TransformerEffectCardTweenType.Replace,
        [EnumDefine.TransformerEffectCardType.ChangeShuPaiRandType] = EnumDefine.TransformerEffectCardTweenType.Replace,
        [EnumDefine.TransformerEffectCardType.ChangeShuPaiRandNum] = EnumDefine.TransformerEffectCardTweenType.Replace,
        [EnumDefine.TransformerEffectCardType.SubCardsNum] = EnumDefine.TransformerEffectCardTweenType.Sub,
        [EnumDefine.TransformerEffectCardType.PlusCardsNum] = EnumDefine.TransformerEffectCardTweenType.Add,
        [EnumDefine.TransformerEffectCardType.RandZiPai] = EnumDefine.TransformerEffectCardTweenType.Replace,
        [EnumDefine.TransformerEffectCardType.RandFengPai] = EnumDefine.TransformerEffectCardTweenType.Replace,
        [EnumDefine.TransformerEffectCardType.RandSanYuanPai] = EnumDefine.TransformerEffectCardTweenType.Replace,
        [EnumDefine.TransformerEffectCardType.RemoveCardsFive] = EnumDefine.TransformerEffectCardTweenType.Remove,
        [EnumDefine.TransformerEffectCardType.RemoveCardsThree] = EnumDefine.TransformerEffectCardTweenType.Remove,
        [EnumDefine.TransformerEffectCardType.RemoveCardsTwo] = EnumDefine.TransformerEffectCardTweenType.Remove,
        [EnumDefine.TransformerEffectCardType.RemoveCardsOne] = EnumDefine.TransformerEffectCardTweenType.Remove,
        [EnumDefine.TransformerEffectCardType.CopyCard] = EnumDefine.TransformerEffectCardTweenType.Copy,
        [EnumDefine.TransformerEffectCardType.DestoryAndNewNumCards] = EnumDefine.TransformerEffectCardTweenType.Random,
        [EnumDefine.TransformerEffectCardType.DestoryAndNewZiCards] = EnumDefine.TransformerEffectCardTweenType.Random,
        [EnumDefine.TransformerEffectCardType.AddRedFengLa] = EnumDefine.TransformerEffectCardTweenType.Upgrade,
        [EnumDefine.TransformerEffectCardType.AddGoldFengLa] = EnumDefine.TransformerEffectCardTweenType.Upgrade,
        [EnumDefine.TransformerEffectCardType.AddZhaDan] = EnumDefine.TransformerEffectCardTweenType.Upgrade,
        [EnumDefine.TransformerEffectCardType.AddLianJi] = EnumDefine.TransformerEffectCardTweenType.Upgrade,
        [EnumDefine.TransformerEffectCardType.AddWanShu] = EnumDefine.TransformerEffectCardTweenType.Upgrade,
        [EnumDefine.TransformerEffectCardType.AddBiZhong] = EnumDefine.TransformerEffectCardTweenType.Upgrade,
        [EnumDefine.TransformerEffectCardType.AddLucky] = EnumDefine.TransformerEffectCardTweenType.Upgrade,
    }
    self.effectTweenInfo = {
        [EnumDefine.TransformerEffectCardTweenType.Replace] = "OnReplaceEffectTween",
        [EnumDefine.TransformerEffectCardTweenType.Sub] = "OnSubEffectTween",
        [EnumDefine.TransformerEffectCardTweenType.Add] = "OnAddEffectTween",
        [EnumDefine.TransformerEffectCardTweenType.Remove] = "OnRemoveEffectTween",
        [EnumDefine.TransformerEffectCardTweenType.Copy] = "OnCopyEffectTween",
        [EnumDefine.TransformerEffectCardTweenType.Random] = "OnRandomEffectTween",
        [EnumDefine.TransformerEffectCardTweenType.Upgrade] = "OnUpgradeEffectTween",
    }

    self.moveItemList = {}
    for i, v in ipairs(self.uiElemsBinder.moveList) do
        self.moveItemList[i] = TransformerCardEffectMoveItem.new(v, self)
    end

    self.poolPos = self.mainView.uiElemsBinder.deckButton.transform.position
end

function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.transformerHandleMapEventEffectSelect, self.OnTransformerHandleMapEventEffectSelect)
end

function M:OnInitMjItem(itemInfo, params, index)
    itemInfo.mjItem = TransformerCardRenderer.new(itemInfo.itemGo, self.uiResLoaderCmptCache)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnMjItemClick, index)
    if self.transformerCardModel.isPcPlatform then
        UITools.AddSelfOnPointerEnterHandle(self, itemInfo.itemGo, self.OnTipsOpen, index)
        UITools.AddSelfOnPointerExitHandle(self, itemInfo.itemGo, self.OnTipsClose)
    end
end

function M:OnUpdateMjItem(itemInfo, data, index)
    itemInfo.mjItem:UpdateData(data)
    itemInfo.mjItem:SetSelected(self.selectedMjIndexs[index])
    itemInfo.mjItem.uiElemsBinder.transBg.transform.localPosition = Vector3(0, self.selectedMjIndexs[index] and 25 or 0, 0)
    itemInfo.mjItem.uiElemsBinder.maskBgObj:SetActive(self.curEffectIndex == nil)
end

function M:OnTipsOpen(go, index)
    local cardInfo = self.nodeInfo.effectOptCardList[index]

    if cardInfo.singleEffect > 0 or #cardInfo.multiEffect > 0 then
        local args = { cardInfo = cardInfo }
        local offset = Vector2(0, go.transform.rect.height * 0.5 * go.transform.localScale.y)
        Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN, go, EnumDefine.TransformerCardTipsType.Card, args, offset)
    else
        Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
    end
end

function M:OnTipsClose()
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
end

function M:OnMjItemClick(go, index)
    if self.curEffectIndex then
        local isSelected = self.selectedMjIndexs[index]
        self.selectedMjIndexs[index] = not isSelected and true or nil
        self.selectListView:ReloadDatas()
        self.effectListView:ReloadDatas()
        self:UpdateTitleText()
    else
        CommonHelper.ShowTips(self.transformerCardModel:GetLanguage("t_event_select_tips"))
    end
    if not self.transformerCardModel.isPcPlatform then
        self:OnTipsOpen(go, index)
    end
end

function M:OnInitEffectItem(itemInfo, params, index)
    local elemsBinder = itemInfo.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.content, self.OnEffectItemClick, index)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.selectedBtn, self.OnEffectSelectedBtnClick, index)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.useBtn, self.OnEffectUseBtnClick)
    if self.transformerCardModel.isPcPlatform then
        UITools.AddSelfOnPointerEnterHandle(self, elemsBinder.content, self.OnEffectTipsOpen, index)
        UITools.AddSelfOnPointerExitHandle(self, elemsBinder.content, self.OnTipsClose)
    end
end

function M:OnUpdateEffectItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    elemsBinder.nameText.text = self.transformerCardModel:GetLanguage("t_effect_name_" .. data.id)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardEffect", "card_" .. data.id)
    elemsBinder.icon:SetNativeSize()

    if self.curEffectIndex then
        elemsBinder.selectedBg:SetActive(false)
        elemsBinder.unselectedBg:SetActive(false)
        elemsBinder.selectedBtn:SetActive(false)

        local isCanUse = self:IsCanUse()
        elemsBinder.canUseBg:SetActive(isCanUse)
        elemsBinder.canNotUseBg:SetActive(not isCanUse)
        elemsBinder.useBtn:SetActive(true)
    else
        elemsBinder.canUseBg:SetActive(false)
        elemsBinder.canNotUseBg:SetActive(false)
        elemsBinder.useBtn:SetActive(false)

        local isSelected = self.selectedEffectIndex == index
        elemsBinder.selectedBg:SetActive(isSelected)
        elemsBinder.unselectedBg:SetActive(not isSelected)
        elemsBinder.selectedBtn:SetActive(isSelected)
    end
end

function M:OnEffectItemClick(go, index)
    if self.selectedEffectIndex ~= index then
        self.selectedEffectIndex = index
        self.effectListView:ReloadDatas()
    end
    if not self.transformerCardModel.isPcPlatform then
        self:OnEffectTipsOpen(go, index)
    end
end

function M:OnEffectSelectedBtnClick(go, index)
    self.curEffectIndex = index
    local data = self.nodeInfo.effectList[index]
    self.mjMaxSelectedCnt = data.num
    self.effectListView:UpdateListData({ data })
    self.selectListView:ReloadDatas()
    self:UpdateTitleState()
end

function M:OnEffectUseBtnClick()
    if not self:IsCanUse() then
        return
    end

    local effectData = self.nodeInfo.effectList[self.curEffectIndex]
    local mjSelectedIds = {}
    for index, _ in pairs(self.selectedMjIndexs) do
        table.insert(mjSelectedIds, self.nodeInfo.effectOptCardList[index].id)
    end
    local eventType = effectData.category == 1 and EnumDefine.TransformerAwardEventType.EffectA or EnumDefine.TransformerAwardEventType.EffectB
    self.transformerCardModel:transformerHandleMapEvent(eventType, nil, nil, nil, effectData.id, mjSelectedIds)
end

function M:OnEffectTipsOpen(go, index)
    local data = self.curEffectIndex and self.nodeInfo.effectList[self.curEffectIndex] or self.nodeInfo.effectList[index]
    local title = self.transformerCardModel:GetLanguage("t_effect_name_" .. data.id)
    local desc = self.transformerCardModel:GetLanguage("t_effect_des_" .. data.id)
    local args = { title = title, desc = desc }
    local offset = Vector2(0, go.transform.rect.height * 0.5)
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN, go, EnumDefine.TransformerCardTipsType.Event, args, offset)
end

function M:IsCanUse()
    local selectedCnt = TableUtil.GetLength(self.selectedMjIndexs)
    return next(self.selectedMjIndexs) ~= nil and selectedCnt <= self.mjMaxSelectedCnt
end

function M:UpdateTitleText()
    -- TODO 多语言
    local selectedCnt = TableUtil.GetLength(self.selectedMjIndexs)
    self.uiElemsBinder.titleText.text = string.format("%s（<color=#%s>%s</color>/%s）", string.format(self.transformerCardModel:GetLanguage("t_reward_shop_disk_des"), self.mjMaxSelectedCnt), selectedCnt > self.mjMaxSelectedCnt and "ff6666" or "ffffff", selectedCnt, self.mjMaxSelectedCnt)
end

function M:UpdateTitleState()
    local isSelectedEffect = self.curEffectIndex ~= nil
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.mjTitleBg:SetActive(isSelectedEffect)
    uiElemsBinder.effectTitleBg:SetActive(not isSelectedEffect)
    uiElemsBinder.selectTrans.anchoredPosition = Vector3.New(0, isSelectedEffect and 180 or 236, 0)
    uiElemsBinder.effectTrans.anchoredPosition = Vector3.New(0, isSelectedEffect and -100 or -137, 0)
    if isSelectedEffect then
        self:UpdateTitleText()
    end
end

function M:UpdateView(nodeInfo)
    self.nodeInfo = nodeInfo
    self.selectedMjIndexs = {}
    self.selectedEffectIndex = nil
    self.curEffectIndex = nil
    self.mjMaxSelectedCnt = 0
    self.uiElemsBinder.selectTrans.gameObject:SetActive(true)
    self.uiElemsBinder.effectTrans.gameObject:SetActive(true)
    self.uiElemsBinder.tweenTrans.gameObject:SetActive(false)
    self.selectListView:UpdateListData(nodeInfo.effectOptCardList)
    self.effectListView:UpdateListData(nodeInfo.effectList)
    self:UpdateTitleState()
    self.uiElemsBinder.effectTitleText.text = self.transformerCardModel:GetLanguage("t_reward_shop_disk_title")
end

function M:OnShow()
    if self.closeTimer ~= nil then
        self.closeTimer:Stop()
        self.closeTimer = nil
    end
    self.uiElemsBinder.rootAnimator:Play("BuffSelectPage_Into", 0, 0)
end

function M:OnTransformerHandleMapEventEffectSelect(ret_data, req_data)
    if req_data.chooseEffectId and req_data.effectCardIds then
        local effectData = self.nodeInfo.effectList[self.curEffectIndex]
        local effectType = self.effectTweenType[effectData.id]
        --local effectType = 0
        if effectType > 0 then
            self:OnCenterEffectTween(effectType, ret_data, req_data)
        else
            self:OnCloseTween()
        end
    else
        self:OnCloseTween()
    end
end

function M:OnCloseTween()
    self.uiElemsBinder.rootAnimator:Play("BuffSelectPage_Close", 0, 0)
    self.closeTimer = Timer.New(function()
        Event.Brocast(NetEvt.transformerHandleMapEventFinish)
    end, 25 / 60, 1, true)
    self.closeTimer:Start()
end

--region 动画效果

function M:OnCenterEffectTween(effectType, ret_data, req_data)
    local uiElemsBinder = self.uiElemsBinder
    local selectedCnt = TableUtil.GetLength(self.selectedMjIndexs)
    local tweenList = {}
    local tweenInfo = {}
    local curMoveItemList = {}

    --存动画数据
    for index, _ in pairs(self.selectedMjIndexs) do
        local itemInfo = self.selectListView:GetItemInfoByIdx(index)
        table.insert(tweenList, index)
        table.insert(tweenInfo, itemInfo)
    end

    --设置目标移动列表
    uiElemsBinder.selectTrans.gameObject:SetActive(false)
    uiElemsBinder.effectTrans.gameObject:SetActive(false)
    uiElemsBinder.tweenTrans.gameObject:SetActive(true)
    self.tweenListView:UpdateListData(tweenList)

    local timer = Timer.New(function()
        --移动子项到中央
        ---@param v TransformerCardEffectMoveItem
        for i, v in ipairs(self.moveItemList) do
            v.transform.localScale = Vector3.New(1, 1, 1)
            v.uiElemsBinder.specialBg.gameObject:SetActive(false)
            v.uiElemsBinder.numAnim.text = ""
            v:SetActive(i <= selectedCnt)
            if i <= selectedCnt then
                table.insert(curMoveItemList, v)
                local curItemInfo = self.tweenListView:GetItemInfoByIdx(i)
                v.transform.position = tweenInfo[i].itemGo.transform.position
                v:UpdateData(tweenInfo[i].data)
                v:DOMove(curItemInfo.itemGo.transform.position, 0.5, function()
                    v:PlayTween("MjItemFX_Scale")
                    local timer1 = Timer.New(function()
                        v.uiElemsBinder.transBg.localScale = Scale
                        --执行后面的效果
                        if i == selectedCnt then
                            self[self.effectTweenInfo[effectType]](self, ret_data, req_data, curMoveItemList, function()
                                self:OnCloseTween()
                            end)
                        end
                    end, 13 / 60, 1, true)
                    timer1:Start()

                end)
            end
        end
    end, 0.1, 1, true)
    timer:Start()
end

---移动到池子中
function M:OnMoveToPool(curMoveItemList, callback)
    local tarScale = Vector3.New(0.2, 0.2, 0.2)
    ---@param item TransformerCardEffectMoveItem
    local func = function(item, duration, tweenCallback)
        item:DOScale(tarScale, duration, tweenCallback)
        item:DOMove(self.poolPos, duration, function()
            item:SetActive(false)
        end)
    end

    for i, v in ipairs(curMoveItemList) do
        if i == #curMoveItemList then
            func(v, 0.5, function()
                if i == 1 and #curMoveItemList and callback then
                    callback()
                end
            end)
        else
            local duration = 0.2 * (#curMoveItemList - i)
            local duration1 = 0.5 + duration
            local timer = Timer.New(function()
                func(v, duration1, function()
                    if i == 1 and callback then
                        callback()
                    end
                end)
            end, duration, 1, true)
            timer:Start()
        end
    end
end

function M:OnReplaceEffectTween(ret_data, req_data, curMoveItemList, callback)
    --先消失
    ---@param v TransformerCardEffectMoveItem
    for i, v in ipairs(curMoveItemList) do
        v:PlayTween("MjItemFX_DisappearEffect")
    end

    local timer = Timer.New(function()
        --赋值新值，再出现
        ---@param v TransformerCardEffectMoveItem
        for i, v in ipairs(curMoveItemList) do
            if ret_data.effectModifyCardList[i] then
                v:UpdateData(ret_data.effectModifyCardList[i])
            else
                logError("OnReplaceEffectTween = nil, %s", i)
            end
            v:PlayTween("MjItemFX_AppearEffect")
        end

        local timer1 = Timer.New(function()
            self:OnMoveToPool(curMoveItemList, callback)
        end, 0.5, 1, true)
        timer1:Start()
    end, 1, 1, true)
    timer:Start()
end

function M:OnSubEffectTween(ret_data, req_data, curMoveItemList, callback)
    --先消失
    ---@param v TransformerCardEffectMoveItem
    for i, v in ipairs(curMoveItemList) do
        v.uiElemsBinder.numAnim.text = "-1"
        v:PlayTween("MjItemFX_DisappearEffect")
        v:PlayNumTween()
    end

    local timer = Timer.New(function()
        --赋值新值，再出现
        ---@param v TransformerCardEffectMoveItem
        for i, v in ipairs(curMoveItemList) do
            if ret_data.effectModifyCardList[i] then
                v:UpdateData(ret_data.effectModifyCardList[i])
            else
                logError("OnSubEffectTween = nil, %s", i)
            end
            v:PlayTween("MjItemFX_AppearEffect")
        end

        local timer1 = Timer.New(function()
            self:OnMoveToPool(curMoveItemList, callback)
        end, 0.5, 1, true)
        timer1:Start()
    end, 1, 1, true)
    timer:Start()
end

function M:OnAddEffectTween(ret_data, req_data, curMoveItemList, callback)
    --先消失
    ---@param v TransformerCardEffectMoveItem
    for i, v in ipairs(curMoveItemList) do
        v.uiElemsBinder.numAnim.text = "+1"
        v:PlayTween("MjItemFX_DisappearEffect")
        v:PlayNumTween()
    end

    local timer = Timer.New(function()
        ---@param v TransformerCardEffectMoveItem
        for i, v in ipairs(curMoveItemList) do
            if ret_data.effectModifyCardList[i] then
                v:UpdateData(ret_data.effectModifyCardList[i])
            else
                logError("OnAddEffectTween = nil, %s", i)
            end
            v:PlayTween("MjItemFX_AppearEffect")
        end

        local timer1 = Timer.New(function()
            self:OnMoveToPool(curMoveItemList, callback)
        end, 0.5, 1, true)
        timer1:Start()
    end, 1, 1, true)
    timer:Start()
end

function M:OnRemoveEffectTween(ret_data, req_data, curMoveItemList, callback)
    ---@param v TransformerCardEffectMoveItem
    for i, v in ipairs(curMoveItemList) do
        v:PlayTween("MjItemFX_DisappearEffect")
    end

    local timer = Timer.New(callback, 1, 1, true)
    timer:Start()
end

function M:OnCopyEffectTween(ret_data, req_data, curMoveItemList, callback)
    --赋值新列表
    local newMoveItemList = {}
    local newItem = self.moveItemList[2]
    table.insert(newMoveItemList, curMoveItemList[1])
    table.insert(newMoveItemList, newItem)
    newItem:UpdateData(ret_data.effectAddCardList[2])
    newItem.transform.position = curMoveItemList[1].transform.position
    newItem.uiElemsBinder.transBg.localScale = Scale

    self.tweenListView:UpdateListData(newMoveItemList)

    --移动子项到中央
    local timer = Timer.New(function()
        --展示新列表
        ---@param v TransformerCardEffectMoveItem
        for i, v in ipairs(newMoveItemList) do
            local curItemInfo = self.tweenListView:GetItemInfoByIdx(i)
            v:SetActive(true)
            v:DOMove(curItemInfo.itemGo.transform.position, 0.3, function()
                if i == #newMoveItemList then
                    self:OnMoveToPool(newMoveItemList, callback)
                end
            end)
        end
    end, 0.1, 1, true)
    timer:Start()
end

function M:OnRandomEffectTween(ret_data, req_data, curMoveItemList, callback)
    --先消失
    ---@param v TransformerCardEffectMoveItem
    for i, v in ipairs(curMoveItemList) do
        v:PlayTween("MjItemFX_DisappearEffect")
    end

    local timer = Timer.New(function()
        local newMoveItemList = {}

        --赋值新移动列表
        ---@param v TransformerCardEffectMoveItem
        for i, v in ipairs(self.moveItemList) do
            if i <= #ret_data.effectAddCardList then
                v:UpdateData(ret_data.effectAddCardList[i])
                table.insert(newMoveItemList, v)
            end
        end
        self.tweenListView:UpdateListData(newMoveItemList)

        local timer1 = Timer.New(function()
            --展示新列表
            ---@param v TransformerCardEffectMoveItem
            for i, v in ipairs(newMoveItemList) do
                local curItemInfo = self.tweenListView:GetItemInfoByIdx(i)
                v.transform.position = curItemInfo.itemGo.transform.position
                v:SetActive(true)
                v:PlayTween("MjItemFX_AppearEffect")
            end

            local timer2 = Timer.New(function()
                self:OnMoveToPool(newMoveItemList, callback)
            end, 0.5, 1, true)
            timer2:Start()
        end, 0.1, 1, true)
        timer1:Start()

    end, 1, 1, true)
    timer:Start()
end

function M:OnUpgradeEffectTween(ret_data, req_data, curMoveItemList, callback)
    ---@param v TransformerCardEffectMoveItem
    for i, v in ipairs(curMoveItemList) do
        if ret_data.effectModifyCardList[i] then
            v:SetSpecialBg(ret_data.effectModifyCardList[i])
        else
            logError("OnUpgradeEffectTween = nil, %s", i)
        end

        v:PlayTween("MjItemFX_Special")
    end

    local timer = Timer.New(function()
        self:OnMoveToPool(curMoveItemList, callback)
    end, 1, 1, true)
    timer:Start()
end

--endregion

------内部类

function TransformerCardEffectMoveItem:ctor(go, view)
    self.itemGo = go
    self.transform = go.transform
    self.uiResLoaderCmptCache = view.uiResLoaderCmptCache
    ---@type TransformerCardItem
    self.uiElemsBinder = CommonHelper.GetUIElemBinder(go)
    self.mjItem = TransformerCardRenderer.new(go, self.uiResLoaderCmptCache)
end

function TransformerCardEffectMoveItem:SetActive(isActive)
    self.itemGo:SetActive(isActive)
    if not isActive then
        self.uiElemsBinder.rootAnimator.enabled = false
    end
end

function TransformerCardEffectMoveItem:SetSpecialBg(cardInfo)
    self.uiElemsBinder.specialBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMain", "teshumajiang_" .. cardInfo.singleEffect)
end

function TransformerCardEffectMoveItem:UpdateData(itemInfo)
    self.mjItem:UpdateData(itemInfo)
end

function TransformerCardEffectMoveItem:DOMove(pos, duration, callback)
    self.transform:DOMove(pos, duration):OnComplete(callback)
end

function TransformerCardEffectMoveItem:DOScale(scale, duration, callback)
    self.transform:DOScale(scale, duration):OnComplete(callback)
end

function TransformerCardEffectMoveItem:PlayTween(name)
    self.uiElemsBinder.rootAnimator.enabled = true
    self.uiElemsBinder.rootAnimator:Play(name, 0, 0)
end

function TransformerCardEffectMoveItem:PlayNumTween()
    self.uiElemsBinder.numAnimator:Play("NumAnimRoot", 0, 0)
end

return M