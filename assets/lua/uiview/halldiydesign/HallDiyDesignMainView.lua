--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local Time = Time

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class HallDiyDesignMainViewBinder
---@field changeEffBtn UnityEngine.GameObject
---@field changeBGMBtn UnityEngine.GameObject
---@field changeHallBgBtn UnityEngine.GameObject
---@field changeSkinBtn UnityEngine.GameObject
---@field changeRoleBtn UnityEngine.GameObject
---@field saveBtn UnityEngine.GameObject
---@field revertBtn UnityEngine.GameObject
---@field toggle UnityEngine.GameObject
---@field rootAnimRoot UnityEngine.RectTransform
---@field roleImgRect UnityEngine.RectTransform
---@field roleNode UnityEngine.RectTransform
---@field roleImg UnityEngine.UI.Image
---@field slider UnityEngine.UI.Slider
---@field sizeVal UnityEngine.UI.Text
---@field leftVal UnityEngine.UI.Text
---@field rightVal UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type HallDiyDesignMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
local cache_vec3 = Vector3.New(0, 0, 0)
local cache_vec2 = Vector2.New(0, 0)
local space = 0.015
local animatorSpace = 0.1
local scroolSpace = 0.6
local designMaxNum = 20
local isMobilePlatform = csharp.Application.isMobilePlatform
local Input = csharp.Input
local TouchPhase = TouchPhase

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    self.designList = SimpleListView.new(uiElemsBinder.decoratListContent, uiElemsBinder.item, self.OnInitDesignItem, self.OnUpdateDesignItem, self)
    ---@type HallDiyDesignData[] 当前正在展示的装饰品数据包括顺序
    self.curShowDesignDatas = {}
    self.UICmera = GameModules.UIMgr:GetCamera()
    LateUpdateBeat:Add(self.OnDrag, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.upScroolTimer = TimerTable.new()
    self.isRefershAnimator = true

    self.isDraging = false
    self.timerTable:Append(function()
        self.hallDiyDesignModel:homePageList()
        --self:OnRefershView()
    end,0.15,1)
    self.bagpackModel:userItemList()
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.AdjustHallRole);


    local isGuide = false
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local isNewGuide = playerModel:IsGuideState()
    local isShow = playerModel:CheckRedTypeHaveRed(EnumDefine.NurturanceRedStatus.AdjustPos)
    -- self.uiElemsBinder.adjustPosBtnReddot:SetActive(false)
    if isShow and not isNewGuide then
        isGuide = true
    end
    if isGuide then
        UIHelper.ShowView(UIViewDef.HallDiyDesignGuideGame)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)

    UITools.AddSelfClickHandle(self,uiElemsBinder.radomSelectBtn,self.OnClickRadomSelectBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.synchronousSelectBtn,self.OnClickSynchronousSelectBtn)

    UITools.AddSelfClickHandle(self,uiElemsBinder.radomTipsBtn,self.OnClickRadomTipsBtnBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.synchronousTipsBtn,self.OnClickSynchronousTipsBtn)
    Event.AddSelfListener(self, NetEvt.homePageList, self.OnRefershView)
    Event.AddSelfListener(self, NetEvt.addHomePage, self.OnRefershView)
    Event.AddSelfListener(self, NetEvt.updateHomePage, self.OnRefershView)
    Event.AddSelfListener(self, InternalEvt.open_first_design, self.OnOpenFirstDesign)

    self.viceRoleItemBidner = CommonHelper.GetUIElemBinder(uiElemsBinder.doubleRoleItem)
    UITools.AddSelfButtonClick(self, self.viceRoleItemBidner.yesButton, self.OnClickViceYesButton)
    UITools.AddSelfButtonClick(self, self.viceRoleItemBidner.deleteButton, self.OnClickViceDeleteButton)
    UITools.AddSelfClickHandle(self, self.viceRoleItemBidner.newDesignBtn, self.OnClickViceNewDesignBtn)
    UITools.AddSelfClickHandle(self, self.viceRoleItemBidner.itemClick, self.OnClickViceDecoratItem)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickRadomSelectBtn()
    local isEnterRand = self.hallDiyDesignModel:GetIsEnterRand()
    self.hallDiyDesignModel:SetIsEnterRand(not isEnterRand)
    self:RefershSelectBtn()
    self:SaveEditUserHomePage()
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_random_off")
end

function M:RefershSelectBtn()
    local isEnterRand = self.hallDiyDesignModel:GetIsEnterRand()
    self.uiElemsBinder.selected:SetActive(isEnterRand)
end

function M:OnClickSynchronousSelectBtn()
    local isRoleRandom = self.hallDiyDesignModel:GetMatchRoleIsRandom()
    if isRoleRandom then
        CommonHelper.ShowTips(i18NStr.Lobby_Custom_Synchronous_Switch_Error)
        return
    end
    local isSynchronous = self.hallDiyDesignModel:GetIsSynchronous()
    self.hallDiyDesignModel:SetIsSynchronous(not isSynchronous)
    self:RefershSynchronousSelectBtn()
    self:SaveEditUserHomePage()
end

function M:RefershSynchronousSelectBtn()
    local isSynchronous = self.hallDiyDesignModel:GetIsSynchronous()
    self.uiElemsBinder.synchronousSelected:SetActive(isSynchronous)
end

function M:OnClickRadomTipsBtnBtn(go)
    local pos = go.transform.position
    pos.y = pos.y + 0.1
    UIHelper.ShowView(UIViewDef.CommUPDirectTips,i18NStr.Lobby_Custom_Random_Select_Tips,pos)
end

function M:OnClickSynchronousTipsBtn(go)
    local pos = go.transform.position
    pos.y = pos.y + 0.1
    UIHelper.ShowView(UIViewDef.CommUPDirectTips,i18NStr.Lobby_Custom_Synchronous_Switch_Tips,pos)
end

function M:OnOpenFirstDesign()
    local designData = self.curShowDesignDatas[1]
    Event.Brocast(InternalEvt.PLAY_HALL_ROLE_INTO)
    local param = TableUtil.DeepCopy(designData)
    UIHelper.ShowView(UIViewDef.HallDiyDesign,param)
    self:Close()
end



function M:OnClickViceYesButton()
    local viceRoleData = self.hallDiyDesignModel:GetViceRoleData()
    if viceRoleData == nil then
        return
    end
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_select")
    local isCurUseHallDiyDesign = self.hallDiyDesignModel:IsCurUseHallDiyDesignById(viceRoleData.id)
    if not isCurUseHallDiyDesign then
        local isSyncInGame = self.hallDiyDesignModel:GetIsSynchronous()
        self.hallDiyDesignModel:useHomePage(viceRoleData.id,"Lobby_Custom_Select_Tips3",nil,isSyncInGame)
    else
        CommonHelper.ShowTips(i18NStr.Lobby_Custom_Select_Tips1)
    end
end

function M:OnClickViceDeleteButton()
    local viceRoleData = self.hallDiyDesignModel:GetViceRoleData()
    if viceRoleData == nil then
        return
    end
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_delete")
    local isCurUseHallDiyDesign = self.hallDiyDesignModel:IsCurUseHallDiyDesignById(viceRoleData.id)
    if isCurUseHallDiyDesign then
        CommonHelper.ShowTips(i18NStr.Lobby_Custom_Select_Tips2)
        return
    end
    UIHelper.ShowView(UIViewDef.CommonConfirm,i18NStr.Lobby_Custom_Select_Tips4,function()
        --确定
        self.hallDiyDesignModel:removeHomePage(viceRoleData.id)
    end,function()
        --取消
    end)
end

function M:OnClickViceNewDesignBtn()
    local curDesignDatas = self.hallDiyDesignModel:GetAllHallDiyDesignDatas()
    if curDesignDatas and #curDesignDatas >= designMaxNum then
        CommonHelper.ShowTips(i18NStr.Lobby_Custom_Two_Plan_Error_1)
        return
    end
    local canNew = self.hallDiyDesignModel:IsCanNewDoubleDesign()
    if not canNew then
        CommonHelper.ShowTips(i18NStr.Lobby_Custom_Two_Plan_Error_2)
        return
    end
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_create")
    Event.Brocast(InternalEvt.PLAY_HALL_ROLE_INTO)
    UIHelper.ShowView(UIViewDef.HallDiyDoubleDesign)
    self:Close()
end

function M:OnClickViceDecoratItem(go,data)
    local viceRoleData = self.hallDiyDesignModel:GetViceRoleData()
    if viceRoleData == nil then
        return
    end
    Event.Brocast(InternalEvt.PLAY_HALL_ROLE_INTO)
    local param = TableUtil.DeepCopy(viceRoleData)
    UIHelper.ShowView(UIViewDef.HallDiyDoubleDesign,param)
    self:Close()
end

function M:OnRefershView(isUpdateDesignDatas)
    local uiElemsBinder = self.uiElemsBinder
    if self.curShowDesignDatas == nil or #self.curShowDesignDatas <= 0 or isUpdateDesignDatas then
        self.curShowDesignDatas = TableUtil.DeepCopy(self.hallDiyDesignModel:GetHallDiyDesignDatas())
    end
    local curDesignData = self.curShowDesignDatas
    local curDesignNum = #curDesignData
    local viceDesignData = self.hallDiyDesignModel:GetViceRoleData()
    if viceDesignData then
        curDesignNum = curDesignNum + 1
    end
    self.uiElemsBinder.titleTxt.text = i18NStr.Lobby_Custom_Name.."("..curDesignNum.."/"..designMaxNum..")"
    if curDesignNum < designMaxNum then
        local specialData = {isAddBtn = true}
        table.insert(curDesignData, specialData)
    end
    self.itemBinderMap = {}
    self.itemOrignPos = {}
    self.itemPosIds = {}
    self.itemIdDatas = {}
    local curDesignId = self.hallDiyDesignModel:GetUseHomePageId()
    local curDesignIndex = 1
    for i,data in pairs(curDesignData) do
        if data.id then
            self.itemIdDatas[data.id] = data
        end
        if curDesignId == data.id then
            curDesignIndex = i
        end
    end
    self.designList:UpdateListData(curDesignData)

    if self.isRefershAnimator then
        --self:ActiveAnimator(#curDesignData)
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.contentCanvas,0)
        self.timerTable:Append(function()
            uiElemsBinder.panelAnimator.enabled = true
            uiElemsBinder.panelAnimator:Play("TitleItem",0,0)
            local normalDesignNum = #curDesignData
            if curDesignIndex > normalDesignNum / 2 then
                self.designList:ScrollToPercent(curDesignIndex / normalDesignNum)
            else
                self.designList:ScrollToPercent((curDesignIndex - 1) / normalDesignNum)
            end
        end,0.26,1)
        self.isRefershAnimator = false
    else
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.contentCanvas,1)
    end
    self.uiElemsBinder.btnLayout:SetActive(true)
    self:RefershSelectBtn()
    self:RefershSynchronousSelectBtn()
    self:RefershDoubleItem()
end

function M:RefershDoubleItem()
    local doubleRoleData = self.hallDiyDesignModel:GetViceRoleData()
    if doubleRoleData then
        self.viceRoleItemBidner.itemShow:SetActive(true)
        self.viceRoleItemBidner.newDesignBtn:SetActive(false)
        --加载物品
        for i,v in pairs(self.viceRoleItemBidner.designItemList) do
            local itemBinder = CommonHelper.GetUIElemBinder(v)
            local info = {}
            info.data = v
            info.elemsBinder = itemBinder
            self:OnUpdateDecoratItem(info,doubleRoleData.items[i])
        end
        local isCurUseHallDiyDesign = self.hallDiyDesignModel:IsCurUseHallDiyDesignById(doubleRoleData.id)
        local isHaveOnlyOneHallDiyDesign = self.hallDiyDesignModel:IsHaveOnlyOneHallDiyDesign()
        self.viceRoleItemBidner.tagFlagImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignMain", isCurUseHallDiyDesign and "lobby_customize_stencil_subscript_yellow" or "lobby_customize_stencil_subscript_blue")
        local designCount = self.hallDiyDesignModel:GetDesignCount()
        self.viceRoleItemBidner.tagFlagText.text = designCount
        self.viceRoleItemBidner.editorTxt.text = i18NStr.CUSTOM_MATCH_PLAN_SELECT_BTN
        self.viceRoleItemBidner.deleteButton:SetState((isHaveOnlyOneHallDiyDesign or isCurUseHallDiyDesign) and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal)
        self.viceRoleItemBidner.yesButton:SetState(isCurUseHallDiyDesign and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal)

        self.viceRoleItemBidner.descFlagText.text = i18NStr.Lobby_Custom_Two_Set_Title
        self.viceRoleItemBidner.descFlagText2.text = i18NStr.Lobby_Custom_Two_Set_Title
        self.viceRoleItemBidner.roleFlagDesc1.text = i18NStr.Lobby_Custom_Two_Plan_Main
        self.viceRoleItemBidner.roleFlagDesc2.text = i18NStr.Lobby_Custom_Two_Plan_Minor
    else
        self.viceRoleItemBidner.descFlagText2.text = i18NStr.Lobby_Custom_Two_Set_Title
        self.viceRoleItemBidner.itemShow:SetActive(false)
        self.viceRoleItemBidner.newDesignBtn:SetActive(true)
    end
end

function M:OnBeginDrag(go,itemInfo)
    --检测是否非法拖动
    local contentRectX = self.uiElemsBinder.content.anchoredPosition.x
    local curDesignNum = #self.curShowDesignDatas
    local limitX
    if curDesignNum > 4 then
        limitX = -(((curDesignNum - 3.5) * 298 + ((curDesignNum - 3.5) - 1) * 17) + 150)
    else
        limitX = -10
    end
    if contentRectX > 0.01 or contentRectX <= limitX then
        return
    end

    self.isDraging = true
    self.uiElemsBinder.verticalLayout.enabled = false
    self.uiElemsBinder.sizeFitter.enabled = false
    --self.uiElemsBinder.viewScrollRect.vertical = false
    ---@type HallDiyDesignData 装饰品数据
    local decoratDesignData = itemInfo.data
    ---@type DesignMainItemBinder
    self.curSelectBinder = self.itemBinderMap[itemInfo.data_idx]
    --self.curSelectBinder.canvasGroup.enabled = true
    --self.curSelectBinder.canvasGroup2.enabled = false
    self.newDragGo = FunctionUtil.newObject(self.curSelectBinder.itemRect.gameObject,self.uiElemsBinder.selectRoot)
    ---@type DesignMainItemBinder
    self.newDragGoBidner = CommonHelper.GetUIElemBinder(self.newDragGo)
    self.newDragGoBidner.selectingFlag:SetActive(true)
    self.curSelectBinder.itemShow:SetActive(false)--先复制一份出来，然后隐藏
    self.curSelectBinderIdx = itemInfo.data_idx
    self.curSelectItemPos = itemInfo.data_idx
    self.lastPos = self.newDragGoBidner.itemRect.position
    local mousePos = Input.mousePosition
    self.lastMousePos = self.UICmera:ScreenToWorldPoint(cache_vec3:Set(mousePos.x, mousePos.y, 0)) --mousePos
    self.itemOrignPos = {}
    for data_idx,uiElemsBinder in pairs(self.itemBinderMap) do
        local posPos = uiElemsBinder.itemRect.transform.position
        local localPos = uiElemsBinder.itemRect.parent:InverseTransformPoint(posPos)
        self.itemOrignPos[data_idx] = localPos
    end
    self.orignNotChangePos = TableUtil.DeepCopy(self.itemOrignPos)
end

function M:OnDrag()
    if self.isDraging then
        if self:IsTouchUp() then
            self:OnEndDrag()
            return
        end
        local mousePos = Input.mousePosition
        self.curMousePos = self.UICmera:ScreenToWorldPoint(cache_vec3:Set(mousePos.x, mousePos.y, 0)) --mousePos
        --local y = self.curMousePos.y - self.lastMousePos.y
        local curPos = Vector3.New( self.curMousePos.x,self.lastPos.y,0)
        local localPos = self.newDragGoBidner.itemRect.parent:InverseTransformPoint(curPos)
        localPos.x = localPos.x - 100
        self.newDragGoBidner.itemRect.localPosition = localPos
        self.lastPos = curPos
        self.lastMousePos = self.curMousePos
        local screenPoint = self.UICmera:WorldToScreenPoint(self.newDragGoBidner.itemRect.transform.position)
        self:FindNearPos(screenPoint)

        --如果正在处于下拉区域，那么往下拉
        local isOnDown = UnityEngine.RectTransformUtility.RectangleContainsScreenPoint(self.uiElemsBinder.dragUpArea,mousePos,self.UICmera)
        local isOnUp = UnityEngine.RectTransformUtility.RectangleContainsScreenPoint(self.uiElemsBinder.dragDownArea,mousePos,self.UICmera)
        --self.upScroolTimer:Clear()
        if isOnDown then
            local curPos = self.uiElemsBinder.viewScrollRect.horizontalNormalizedPosition
            local to = curPos - scroolSpace * Time.deltaTime
            if to < 0 then
                to = 0
            end
            if to <= 0 then
                self.upScroolTimer:Clear()
            end
            self.uiElemsBinder.viewScrollRect.horizontalNormalizedPosition = to
           --[[ self.upScroolTimer:Append(function()

            end,0.01,-1)]]
        elseif isOnUp then
            local curPos = self.uiElemsBinder.viewScrollRect.horizontalNormalizedPosition
            local to = curPos + scroolSpace * Time.deltaTime
            if to > 1 then
                to = 1
            end
            if to >= 1 then
                self.upScroolTimer:Clear()
            end
            self.uiElemsBinder.viewScrollRect.horizontalNormalizedPosition = to
            --[[self.upScroolTimer:Append(function()

            end,0.01,-1)]]
        else


        end
    else

    end
end

function M:OnEndDrag(eventData,itemInf)
    --放回去
    self.curSelectBinder.itemShow:SetActive(true)
    --self.curSelectBinder.canvasGroup.enabled = false
    --self.curSelectBinder.canvasGroup2.enabled = true

    self.uiElemsBinder.viewScrollRect.horizontal = true
    self.uiElemsBinder.verticalLayout.enabled = true
    self.uiElemsBinder.sizeFitter.enabled = true

    csharp.GameObject.Destroy(self.newDragGo)
    self.newDragGoBidner = nil
    self.curSelectBinder = nil
    self.nullPos = nil
    self.isDraging = false
    self.curMovingIdx = nil
    self.curSelectBinderIdx = nil

    local sortList = {}
    local sortItemData = {}
    for i,v in pairs(self.itemPosIds) do
        table.insert(sortList,v.id)
        table.insert(sortItemData,self.itemIdDatas[v.id])
    end
    self.curShowDesignDatas = sortItemData
    --self.hallDiyDesignModel:editUserHomePage(sortList,sortItemData)
    self:SaveEditUserHomePage()
    if self.upScroolTimer then
        self.upScroolTimer:Clear()
    end
    local contentRectX = self.uiElemsBinder.content.anchoredPosition.x
    if contentRectX > 0 then
        self.uiElemsBinder.content.transform.anchoredPosition = cache_vec2:Set(0, 0)
    --[[elseif contentRectX < -344 then
        self.uiElemsBinder.content.transform.anchoredPosition = cache_vec2:Set(-344, 0)]]
    end
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.content)
end

function M:SaveEditUserHomePage()
    local sortList,enterRand,isSyncInGame
    enterRand = self.hallDiyDesignModel:GetIsEnterRand()
    isSyncInGame = self.hallDiyDesignModel:GetIsSynchronous()
    sortList = {}
    for i,v in pairs(self.curShowDesignDatas) do
        table.insert(sortList,v.id)
    end
    local viceDesignData = self.hallDiyDesignModel:GetViceRoleData()
    if viceDesignData then
        table.insert(sortList,viceDesignData.id)
    end
    self.hallDiyDesignModel:editUserHomePage(sortList,enterRand,isSyncInGame)
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_sort_change")
end

function M:FindNearPos(screenPoint)
    ---@param itemBinder DesignMainItemBinder
    for idx,itemBinder in pairs(self.itemBinderMap) do
        if idx ~= self.curSelectBinderIdx and idx ~= self.curMovingIdx then
            local UICmera = GameModules.UIMgr:GetCamera()
            local itemRectScreenPoint = UICmera:WorldToScreenPoint(itemBinder.itemRect.transform.position)
            local dis = math.abs(screenPoint.x - itemRectScreenPoint.x)
            if dis < 60 then--and self.curMovingIdx == nil then
                if self.count == nil then
                    self.count = 1
                else
                    self.count = self.count + 1
                end
                if self.count == 3 then
                    local a = 1
                end
                self:ExchangeItem(self.curSelectBinderIdx,idx)
                break
            end
        end
    end
end

---pos1 是当前选择的位置
function M:ExchangeItem(pos1,pos2)
    self.curMovingIdx = pos2
    local pos1Binder = self.itemBinderMap[pos1]
    local pos2Binder = self.itemBinderMap[pos2]

    --数据互换
    local exchangePos1,exchangePos2
    for i,v in pairs(self.itemPosIds) do
        if v.orginIndex == pos1Binder.index then
            exchangePos1 = i
        end
        if v.orginIndex == pos2Binder.index then
            exchangePos2 = i
        end
    end
    --位置互换
    if pos1Binder and pos2Binder then
        pos1Binder.itemRect.transform:SetSiblingIndex(exchangePos2 - 1)
        pos2Binder.itemRect.transform:SetSiblingIndex(exchangePos1 - 1)
        pos1Binder.itemRect.transform:DOKill()
        pos2Binder.itemRect.transform:DOKill()
        --local pos1Pos = pos1Binder.itemRect.transform.position
        --local pos2Pos = pos2Binder.itemRect.transform.position
        local localPos1 = self.itemOrignPos[pos1]--pos1Binder.itemRect.parent:InverseTransformPoint(pos1Pos)--
        local localPos2 = self.itemOrignPos[pos2]--pos2Binder.itemRect.parent:InverseTransformPoint(pos2Pos)--
        print("做了一次交换:\n位置1："..pos1.."\n 从posx".. pos1Binder.itemRect.transform.localPosition.x.."  到 新posx"..localPos2.x..
                "\n位置2："..pos2.."\n 从posx".. pos2Binder.itemRect.transform.localPosition.x.."  到 新posx"..localPos1.x)
        pos1Binder.itemRect.transform:DOLocalMoveX(localPos2.x,0.25)
        pos2Binder.itemRect.transform:DOLocalMoveX(localPos1.x,0.25)
    end
    self:ChangeItemPosIds(exchangePos1,exchangePos2)
    local posData = self.itemOrignPos[pos1]
    self.itemOrignPos[pos1] = self.itemOrignPos[pos2]
    self.itemOrignPos[pos2] = posData

    self.timerTable:Append(function()
        self.curMovingIdx = nil
    end, 0.3,1)
end

function M:ChangeItemPosIds(exchangePos1,exchangePos2)
    local pos1Data = self.itemPosIds[exchangePos1]
    self.itemPosIds[exchangePos1] = self.itemPosIds[exchangePos2]
    self.itemPosIds[exchangePos2] = pos1Data

    local printStr = "打印顺序：原始index"
    for i,v in pairs(self.itemPosIds) do
        printStr = printStr..v.orginIndex..","
    end
    print(printStr)
end

function M:IsTouchUp()
    if isMobilePlatform then
        if Input.touchCount > 0 then
            local touch_phase = Input.GetTouch(0).phase
            --if touch_phase ~= TouchPhase.Ended and touch_phase ~= TouchPhase.Canceled then
            if touch_phase == TouchPhase.Ended then
                return true
            end
        end
    else
        --在电脑上
        --return Input.GetMouseButton(0)
        return Input.GetMouseButtonUp(0)
    end
    return false
end

function M:OnClickNewDesignBtn()
    local roleList = self.hallDiyDesignModel:GetSortRoleList()
    if roleList and #roleList < 2 then
        CommonHelper.ShowTips("i18NStr.没有两个雀士！！")
        return
    end
    --CommonHelper.GameFlowLog("decoration_plan_reate")
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_create")
    Event.Brocast(InternalEvt.PLAY_HALL_ROLE_INTO)
    UIHelper.ShowView(UIViewDef.HallDiyDesign)
    self:Close()
end

function M:OnInitDesignItem(itemInfo, data)
    local item_info = itemInfo
    ---@type DesignMainItemBinder
    local elemsBinder = itemInfo.elemsBinder
    item_info.elemsBinder = elemsBinder
    elemsBinder.designList = SimpleListView.new(elemsBinder.curDesignListContent, elemsBinder.designItem, self.OnInitDecoratItem, self.OnUpdateDecoratItem, self)
    UITools.AddSelfButtonClick(self, elemsBinder.yesButton, self.OnClickYesButton, item_info)
    UITools.AddSelfButtonClick(self, elemsBinder.deleteButton, self.OnClickDeleteButton, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.newDesignBtn, self.OnClickNewDesignBtn)
    UITools.AddSelfLongPressHandle(self, elemsBinder.dragBtn, self.OnBeginDrag, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.itemClick, self.OnClickDecoratItem, item_info)
    return item_info
end

---@param data HallDiyDesignData 装饰品数据
function M:OnUpdateDesignItem(item_info, data, data_idx)
    ---@type DesignMainItemBinder
    local uiElemsBinder = item_info.elemsBinder
    if data.isAddBtn then
        uiElemsBinder.itemShow:SetActive(false)
        uiElemsBinder.newDesignBtn:SetActive(true)
        return
    end
    self.itemBinderMap[data_idx] = uiElemsBinder
    self.itemBinderMap[data_idx].index = data_idx
    local posData = {}
    posData.id = data.id
    posData.orginIndex = data_idx
    self.itemPosIds[data_idx] = posData
    uiElemsBinder.itemShow:SetActive(true)
    uiElemsBinder.newDesignBtn:SetActive(false)
    uiElemsBinder.designList:UpdateListData(data.items)

    local isCurUseHallDiyDesign = self.hallDiyDesignModel:IsCurUseHallDiyDesignById(data.id)
    local isHaveOnlyOneHallDiyDesign = self.hallDiyDesignModel:IsHaveOnlyOneHallDiyDesign()
    uiElemsBinder.tagFlagImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignMain", isCurUseHallDiyDesign and "lobby_customize_stencil_subscript_yellow" or "lobby_customize_stencil_subscript_blue")
    uiElemsBinder.tagFlagText.text = data_idx
    uiElemsBinder.editorTxt.text = i18NStr.CUSTOM_MATCH_PLAN_SELECT_BTN
    uiElemsBinder.deleteButton:SetState((isHaveOnlyOneHallDiyDesign or isCurUseHallDiyDesign) and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal)
    uiElemsBinder.yesButton:SetState(isCurUseHallDiyDesign and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal)
    --uiElemsBinder.selectingFlag:SetActive(isCurUseHallDiyDesign)
    if data.id == self.hallDiyDesignModel:GetShowAnimatorItemId() then
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,0)
        uiElemsBinder.animator:Play("TitleItem",0,0)
        self.hallDiyDesignModel:ClearShowAnimatorItemId()
    else
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
    end
end

function M:OnInitDecoratItem(itemInfo, data)
    local item_info = itemInfo
    ---@type DecoratMainItemBinder
    local elemsBinder = itemInfo.elemsBinder
    item_info.elemsBinder = elemsBinder
    return item_info
end

---@param data DecoratItemData
function M:OnUpdateDecoratItem(item_info, data, data_idx)
    ---@type DecoratMainItemBinder
    local uiElemsBinder = item_info.elemsBinder
    local itemId
    if data.ItemType == EnumDefine.ItemType.HallBGM and data.RandItemIDs and #data.RandItemIDs > 0 then
        uiElemsBinder.audioFlagGo:SetActive(true)
        itemId = data.RandItemIDs[1] or data.ItemID
        local randItemIDNum = #data.RandItemIDs
        uiElemsBinder.audioModelImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignMain",self.hallDiyDesignModel:GetAudioPlayModelImg(data.Model))
        if data.Model > 0 then
            uiElemsBinder.audioModelNumText.text = randItemIDNum
        else
            uiElemsBinder.audioModelNumText.text = ""
        end
    else
        uiElemsBinder.audioFlagGo:SetActive(false)
        itemId = data.ItemID
    end
    if data.Category == EnumDefine.Category.Skin then
        uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        if data.ItemID == 0 then
            uiElemsBinder.icon.sprite = UIHelper.LoadHeadSimple(data.ItemType, 0,data.Model, self.uiResLoaderCmptCache)
        else
            local skin_cfg_item = Configuration.role_skin_config[data.ItemID]
            uiElemsBinder.icon.sprite = UIHelper.LoadHeadSimple(skin_cfg_item.role_id, skin_cfg_item.skin_id,data.Model, self.uiResLoaderCmptCache)
        end
    else
        local item_type = data.ItemType
        if item_type == EnumDefine.ItemType.Tablecloth then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.HallBGM then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg or item_type == EnumDefine.ItemType.ClickEff  then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        else
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end
        local item_cfg = Configuration.item_config[itemId]
        uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
    end
    uiElemsBinder.icon:SetNativeSize()
end

---@param data DecoratItemData 装饰品数据
function M:OnClickDecoratItem(go,data)
    Event.Brocast(InternalEvt.PLAY_HALL_ROLE_INTO)
    local param = TableUtil.DeepCopy(data.data)
    UIHelper.ShowView(UIViewDef.HallDiyDesign,param)
    self:Close()
end

---@param data HallDiyDesignData 装饰品数据
function M:OnClickYesButton(go,data)
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_select")
    local isCurUseHallDiyDesign = self.hallDiyDesignModel:IsCurUseHallDiyDesignById(data.data.id)
    if not isCurUseHallDiyDesign then
        local isSyncInGame = self.hallDiyDesignModel:GetIsSynchronous()
        self.hallDiyDesignModel:useHomePage(data.data.id,"Lobby_Custom_Select_Tips3",nil,isSyncInGame)
    else
        CommonHelper.ShowTips(i18NStr.Lobby_Custom_Select_Tips1)
    end
end

---@param data HallDiyDesignData 装饰品数据
function M:OnClickDeleteButton(go,data)
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_delete")
    local isCurUseHallDiyDesign = self.hallDiyDesignModel:IsCurUseHallDiyDesignById(data.data.id)
    if isCurUseHallDiyDesign then
        CommonHelper.ShowTips(i18NStr.Lobby_Custom_Select_Tips2)
        return
    end
    UIHelper.ShowView(UIViewDef.CommonConfirm,i18NStr.Lobby_Custom_Select_Tips4,function()
        --确定
        self.hallDiyDesignModel:removeHomePage(data.data.id)
    end,function()
        --取消
    end)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:ActiveAnimator(num)
    self.isShowAnimator = true
    self.timerTable:Clear()
    self.timerTable:Append(function()
        self.isShowAnimator = false
    end,space * num + animatorSpace,1)
end

function M:OnClose()
    LateUpdateBeat:Remove(self.OnDrag, self)
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.upScroolTimer then
        self.upScroolTimer:Clear()
        self.upScroolTimer = nil
    end
    self.curShowDesignDatas = nil
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.uiElemsBinder.radomText.text = i18NStr.Lobby_Custom_Random_Select
    self.uiElemsBinder.synchronousText.text = i18NStr.Lobby_Custom_Synchronous_Switch
end
return M
