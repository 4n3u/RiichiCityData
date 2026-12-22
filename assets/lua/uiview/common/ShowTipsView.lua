local Instantiate_Func = FunctionUtil.newObject
local vector3_cache = Vector3.New(0, 0, 0)
local TimerTable = require "Common/TimerTable"
local DOTween = csharp.DOTween
local UIViewBase = require "Modules/UIView/UIViewBase"
InternalEvt.SHOWTIPVIEW_ADD_TIPS = "SHOWTIPVIEW_ADD_TIPS"

local ShowTipView = class(UIViewBase)

local flyHeight = 110
local itemHeight = 110
local tips_interval = 0.7 -- 间隔时间
local total_time = 2 -- 总时间
local stay_time = 0.5 -- 停留时间
local move_fly_time = 0.2 -- 位移时间
local move_item_height_time = move_fly_time / flyHeight * itemHeight -- 
local reach_time = 0.5 -- 碰撞时间
flyHeight = 0

function ShowTipView:ctor()
    -- self.ObjName = "ShowTipsPanel";
    -- self.ViewLayer = UILAYER.NOTICE
    self.IsDestoryOnClose = false
end

function ShowTipView:OnInit(go)
    self.itemPoolList = {}
    self.showingItemInfoList = {}
end

function ShowTipView:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.SHOWTIPVIEW_ADD_TIPS, self.OnInnerEvtAddTips)
end

function ShowTipView:OnShow(content)
    self.tipsContentList = {}
    self.timerTable = TimerTable.new()
    self.timerTable:Append(self.OnTimerCheck, 0.1, -1, self)

    self:AddTips(content)
end

function ShowTipView:OnClose()
    self.timerTable:Clear()
end

function ShowTipView:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function ShowTipView:OnDestroy()
end

function ShowTipView:AddTips(content)
    if self.tipsContentList[#self.tipsContentList] == content then
        return
    end
    
    table.insert(self.tipsContentList, content)
end

function ShowTipView:OnTimerCheck()
    self:OnTimerCheckShowNextTips()
    self:OnTimerCheckMove()
    self:OnTimerCheckShowingItemInvalid()
end

function ShowTipView:OnTimerCheckShowingItemInvalid()
    local tmpCurrTime = Time.time

    for i = #self.showingItemInfoList, 1, -1 do
        local tmpShowingItemInfo = self.showingItemInfoList[i]

        if tmpCurrTime > tmpShowingItemInfo.endTime then
            tmpShowingItemInfo.uiItem.itemGo:SetActive(false)
            tmpShowingItemInfo.moveTween:Kill()
            table.insert(self.itemPoolList, tmpShowingItemInfo.uiItem)
            table.remove(self.showingItemInfoList, i)
        end
    end

    if not next(self.showingItemInfoList) and not next(self.tipsContentList) then
        self:Close()
    end
end

function ShowTipView:OnTimerCheckShowNextTips()
    local tmpCurrTime = Time.time

    if not self.lastShowTipsTime or tmpCurrTime > self.lastShowTipsTime + tips_interval then
        local tmpSucceed = self:ShowNextTips()

        if tmpSucceed then
            self.lastShowTipsTime = tmpCurrTime
        end
    end
end

function ShowTipView:OnTimerCheckMove()
    local tmpCurrTime = Time.time

    for i, v in ipairs(self.showingItemInfoList) do
        if not v.moveTween and v.showTime + stay_time < tmpCurrTime then
            local tmpMoveYTween = v.uiItem.itemGo.transform:DOLocalMoveY(flyHeight, move_fly_time)
            tmpMoveYTween:SetRelative(true)
            v.moveTween = tmpMoveYTween
        end
    end

    local tmpIndex = 0

    for i = #self.showingItemInfoList, 1, -1 do
        local tmpShowingItemInfo = self.showingItemInfoList[i]

        if tmpCurrTime >= tmpShowingItemInfo.showTime + reach_time then
            if not tmpShowingItemInfo.replaced then
                tmpIndex = i
                tmpShowingItemInfo.replaced = true
            end

            break
        end
    end

    if tmpIndex <= 1 then
        return
    end

    for i = 1, tmpIndex - 1 do
        local tmpShowingItemInfo = self.showingItemInfoList[i]
        local tmpUIItem = tmpShowingItemInfo.uiItem
        local tmpMoveYTween = tmpUIItem.itemGo.transform:DOLocalMoveY(itemHeight, move_item_height_time)
        tmpMoveYTween:SetRelative(true)
        tmpShowingItemInfo.moveTween = tmpMoveYTween
    end
end

function ShowTipView:ShowNextTips()
    local tmpTipsData = self.tipsContentList[1]

    if tmpTipsData then
        self:ShowOneTips(tmpTipsData)
        table.remove(self.tipsContentList, 1)
    end
    
    return tmpTipsData ~= nil
end

function ShowTipView:ShowOneTips(content)
    local tmpUIItem = self.itemPoolList[#self.itemPoolList]

    if not tmpUIItem then
        tmpUIItem = {}
        local tmpItemGo = Instantiate_Func(self.uiElemsBinder.tipsItemGo, self.uiElemsBinder.tipsListTrans)
        tmpUIItem.itemGo = tmpItemGo
        tmpUIItem.contentText = tmpItemGo.transform:Find("Text_Content"):GetComponent("Text")
        --tmpUIItem.bgCSF = tmpItemGo:GetComponent("ContentSizeFitter")
        --tmpUIItem.contentCSF = tmpUIItem.contentText.gameObject:GetComponent("ContentSizeFitter")
    else
        table.remove(self.itemPoolList)
    end

    tmpUIItem.itemGo:SetActive(true)
    tmpUIItem.itemGo.transform.localPosition = vector3_cache:Set(0, 0, 0)
    tmpUIItem.contentText.text = content
    --tmpUIItem.contentCSF:SetLayoutHorizontal()
    --tmpUIItem.bgCSF:SetLayoutHorizontal()

    local tmpShowingItemInfo = {}
    tmpShowingItemInfo.uiItem = tmpUIItem
    tmpShowingItemInfo.showTime = Time.time
    tmpShowingItemInfo.endTime = Time.time + total_time
    table.insert(self.showingItemInfoList, tmpShowingItemInfo)
    SoundManager.Play(EnumDefine.SoundName.Tips, SoundType.UIBg)
end

function ShowTipView:OnInnerEvtAddTips(content)
    self:AddTips(content)
end

return ShowTipView