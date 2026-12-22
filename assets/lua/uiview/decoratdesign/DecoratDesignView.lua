--[[
    %@des
]]
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local Time = Time
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DecoratDesignViewBinder
---@field onlySavebtn UnityEngine.GameObject
---@field item UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field decoratListContent UnityEngine.RectTransform
---@field selectRoot UnityEngine.RectTransform
---@field viewScrollRect UnityEngine.UI.ScrollRect
---@field designText UnityEngine.UI.Text
---@field animator UnityEngine.Animator
---@field verticalLayout UnityEngine.UI.VerticalLayoutGroup
---@field sizeFitter UnityEngine.UI.ContentSizeFitter



---@class DesignMainItemBinder
---@field exchangeIcon UnityEngine.GameObject
---@field deleteButton UnityEngine.UI.Button
---@field yesButton UnityEngine.UI.Button
---@field grayBtnGo UnityEngine.GameObject
---@field normalBtnGo UnityEngine.GameObject
---@field designItem UnityEngine.GameObject
---@field itemShow UnityEngine.GameObject
---@field newDesignBtn UnityEngine.GameObject
---@field dragBtn UnityEngine.GameObject
---@field amiPos UnityEngine.GameObject
---@field designText UnityEngine.UI.Text
---@field signName UnityEngine.UI.Text
---@field bgImg UnityEngine.UI.Image
---@field curDesignListContent UnityEngine.RectTransform
---@field itemShowRect UnityEngine.RectTransform
---@field animator UnityEngine.Animator
---@field canvas UnityEngine.CanvasGroup
---@field posRect UnityEngine.RectTransform
---@field itemRect UnityEngine.RectTransform
---@field canvasGroup UnityEngine.CanvasGroup

---@class DecoratMainItemBinder
---@field icon UnityEngine.UI.Image
---@field frame UnityEngine.UI.Image
---@field radomPoolNumText UnityEngine.UI.Text
---@field radomFlag UnityEngine.GameObject
---@field clickGo UnityEngine.GameObject

function M:OnBindVariable()
    ---@type DecoratDesignViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
local cache_vec3 = Vector3.New(0, 0, 0)
local space = 0.015
local animatorSpace = 0.1
local scroolSpace = 0.05
local isMobilePlatform = csharp.Application.isMobilePlatform
local Input = csharp.Input
local TouchPhase = TouchPhase

local tabColors = {
    Color.New(255 / 255, 255 / 255, 255 / 255, 1),
    Color.New(28 / 255, 110 / 255, 157 / 255, 1),
}

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    ---@type DecoratDesignModel
    self.decoratDesignModel = GameModules.ModelMgr:GetModel(EModelType.DecoratDesignModel)
    self.designList = SimpleListView.new(uiElemsBinder.decoratListContent, uiElemsBinder.item, self.OnInitDesignItem, self.OnUpdateDesignItem, self)

    self.pageTab = MultiToggleComp.new(uiElemsBinder.pageTabList, 1, tabColors, self.OnTabChange, self)

    self.UICmera = GameModules.UIMgr:GetCamera()
    LateUpdateBeat:Add(self.OnDrag, self)
end


function M:OnTabChange(idx, pre_idx)
    self.selectIndex = idx
    self.decoratDesignModel:userEquipSuit(self.selectIndex - 1)
    self.isNeedRestPos = true
end

function M:OnShow(maidianId)
    if maidianId then
        CommonHelper.GameFlowLog("decoration_plan_open",maidianId)
    end
    self.timerTable = TimerTable.new()
    self.upScroolTimer = TimerTable.new()
    self.isRefershAnimator = true
    self.selectIndex = 1
    self.isDraging = false
    self.timerTable:Append(function()
        self:OnTabChange(self.selectIndex)
    end,0.22,1)
    self.bagpackModel:userItemList()
    self.playerModel:getTitleList()
    self.decoratDesignModel:suitSkins()
end

function M:OnAddItemRefershView()
    self:OnRefershView()
end

function M:OnRefershView()
    local uiElemsBinder = self.uiElemsBinder
    local curDesignData = TableUtil.DeepCopy(self.decoratDesignModel:GetDecoratDesignDatas())
    local suitLimit = self.hallDiyDesignModel:GetSuitLimit()
    local curDesignNum = #curDesignData
    local totleDesignNum = self.decoratDesignModel:GetCurTotal()
    uiElemsBinder.designText.text = string.format(i18NStr.DECORATION_NUM_LIMIT_1,totleDesignNum,suitLimit)
    uiElemsBinder.designPageText.text = string.format(i18NStr.DECORATION_NUM_LIMIT_2,curDesignNum,15)
    if curDesignNum < 15 then
        local specialData = {isAddBtn = true}
        table.insert(curDesignData, specialData)
    end
    if self.isRefershAnimator then
        --self:ActiveAnimator(#curDesignData)
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.contentCanvas,0)
        self.timerTable:Append(function()
            uiElemsBinder.panelAnimator.enabled = true
            uiElemsBinder.panelAnimator:Play("TitleItem",0,0)
        end,0.26,1)
        self.isRefershAnimator = false
    else
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.contentCanvas,1)
    end
    self.itemBinderMap = {}
    self.itemOrignPos = {}
    self.itemPosIds = {}
    self.itemIdDatas = {}
    for i,data in pairs(curDesignData) do
        if data.id then
            self.itemIdDatas[data.id] = data
        end
    end

    self.designList:UpdateListData(curDesignData)
    if self.isNeedRestPos then
        self.designList:ScrollTo(1)
        self.isNeedRestPos = false
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.userEquipSuit, self.OnRefershView)
    Event.AddSelfListener(self, NetEvt.addEquipSuit, self.OnRefershView)
    Event.AddSelfListener(self, NetEvt.removeEquipSuit, self.OnRefershView)
    Event.AddSelfListener(self, NetEvt.useEquipSuit, self.OnRefershView)
    Event.AddSelfListener(self, NetEvt.editEquipSuit, self.OnRefershView)
    Event.AddSelfListener(self, NetEvt.equipSuitSort, self.OnRefershView)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnBeginDrag(go,itemInfo)
    self.isDraging = true
    self.uiElemsBinder.verticalLayout.enabled = false
    self.uiElemsBinder.sizeFitter.enabled = false
    --self.uiElemsBinder.viewScrollRect.vertical = false
    ---@type DecoratDesignData 装饰品数据
    local decoratDesignData = itemInfo.data
    ---@type DesignMainItemBinder
    self.curSelectBinder = self.itemBinderMap[itemInfo.data_idx]
    --self.curSelectBinder.canvasGroup.enabled = true
    --self.curSelectBinder.canvasGroup2.enabled = false
    self.newDragGo = FunctionUtil.newObject(self.curSelectBinder.itemRect.gameObject,self.uiElemsBinder.selectRoot)
    ---@type DesignMainItemBinder
    self.newDragGoBidner = CommonHelper.GetUIElemBinder(self.newDragGo)
    self.newDragGoBidner.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesign", "right_piyolist_item1_image_frame_choose")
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
        local curPos = Vector3.New(self.lastPos.x, self.curMousePos.y,0)
        local localPos = self.newDragGoBidner.itemRect.parent:InverseTransformPoint(curPos)
        localPos.y = localPos.y - 200
        self.newDragGoBidner.itemRect.localPosition = localPos
        self.lastPos = curPos
        self.lastMousePos = self.curMousePos
        local screenPoint = self.UICmera:WorldToScreenPoint(self.newDragGoBidner.itemRect.transform.position)
        self:FindNearPos(screenPoint)

        --如果正在处于下拉区域，那么往下拉
        local isOnDown = UnityEngine.RectTransformUtility.RectangleContainsScreenPoint(self.uiElemsBinder.dragDownArea,mousePos,self.UICmera)
        local isOnUp = UnityEngine.RectTransformUtility.RectangleContainsScreenPoint(self.uiElemsBinder.dragUpArea,mousePos,self.UICmera)
        --self.upScroolTimer:Clear()
        if isOnDown then
            local curPos = self.uiElemsBinder.viewScrollRect.verticalNormalizedPosition
            local to = curPos - scroolSpace * Time.deltaTime
            if to < 0 then
                to = 0
            end
            if to <= 0 then
                self.upScroolTimer:Clear()
            end
            self.uiElemsBinder.viewScrollRect.verticalNormalizedPosition = to
            --[[self.upScroolTimer:Append(function()

            end,0.01,-1)]]
        elseif isOnUp then
            local curPos = self.uiElemsBinder.viewScrollRect.verticalNormalizedPosition
            local to = curPos + scroolSpace * Time.deltaTime
            if to > 1 then
                to = 1
            end
            if to >= 1 then
                self.upScroolTimer:Clear()
            end
            self.uiElemsBinder.viewScrollRect.verticalNormalizedPosition = to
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

    self.uiElemsBinder.viewScrollRect.vertical = true
    self.uiElemsBinder.verticalLayout.enabled = true
    self.uiElemsBinder.sizeFitter.enabled = true

    csharp.GameObject.Destroy(self.newDragGo)
    self.newDragGoBidner = nil
    self.curSelectBinder = nil
    self.nullPos = nil
    self.isDraging = false
    self.curMovingIdx = nil

    local sortList = {}
    local sortItemData = {}
    for i,v in pairs(self.itemPosIds) do
        table.insert(sortList,v.id)
        table.insert(sortItemData,self.itemIdDatas[v.id])
    end
    self.decoratDesignModel:equipSuitSort(sortList,sortItemData)
    if self.upScroolTimer then
        self.upScroolTimer:Clear()
    end
end

function M:FindNearPos(screenPoint)
    ---@param itemBinder DesignMainItemBinder
    for idx,itemBinder in pairs(self.itemBinderMap) do
        if idx ~= self.curSelectBinderIdx and idx ~= self.curMovingIdx then
            local UICmera = GameModules.UIMgr:GetCamera()
            local itemRectScreenPoint = UICmera:WorldToScreenPoint(itemBinder.itemRect.transform.position)
            local dis = math.abs(screenPoint.y - itemRectScreenPoint.y)
            if dis < 100 then--and self.curMovingIdx == nil then
                self:ExchangeItem(self.curSelectBinderIdx,idx)
                break
            end
        end
    end
end

---pos1 是当前选择的位置
function M:ExchangeItem(pos1,pos2)
    print("做了一次交换:位置1："..pos1..'" 位置2:"'..pos2..'"')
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
    self:ChangeItemPosIds(exchangePos1,exchangePos2)
    --位置互换
    if pos1Binder and pos2Binder then
        pos1Binder.itemRect.transform:SetSiblingIndex(exchangePos2 - 1)
        pos2Binder.itemRect.transform:SetSiblingIndex(exchangePos1 - 1)
        pos1Binder.itemRect.transform:DOKill()
        pos2Binder.itemRect.transform:DOKill()
        --local pos1Pos = pos1Binder.itemRect.transform.position
        --local pos2Pos = pos2Binder.itemRect.transform.position
        local localPos1 = self.itemOrignPos[exchangePos1]--pos1Binder.itemRect.parent:InverseTransformPoint(pos1Pos)--
        local localPos2 = self.itemOrignPos[exchangePos2]--pos2Binder.itemRect.parent:InverseTransformPoint(pos2Pos)--
        pos1Binder.itemRect.transform:DOLocalMove(cache_vec3:Set(localPos2.x,localPos2.y,localPos2.z),0.3)
        pos2Binder.itemRect.transform:DOLocalMove(cache_vec3:Set(localPos1.x,localPos1.y,localPos1.z),0.3)
    end

    self.timerTable:Append(function()
        self.curMovingIdx = nil
    end, 0.3,1)
end

function M:ChangeItemPosIds(exchangePos1,exchangePos2)
    local pos1Data = self.itemPosIds[exchangePos1]
    self.itemPosIds[exchangePos1] = self.itemPosIds[exchangePos2]
    self.itemPosIds[exchangePos2] = pos1Data
    local printStr = "打印顺序："
    for i,v in pairs(self.itemPosIds) do
        printStr = printStr..v.name..","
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
    local suitLimit = self.hallDiyDesignModel:GetSuitLimit()
    local totleDesignNum = self.decoratDesignModel:GetCurTotal()
    if totleDesignNum >= suitLimit then
        CommonHelper.ShowTips(i18NStr.DECORATION_NUM_LIMIT_ERROR)
        return
    end
    CommonHelper.GameFlowLog("decoration_plan_reate")
    local curDesignData = self.decoratDesignModel:GetDecoratDesignDatas()
    local newDesignName = string.format(i18NStr.DECORATION_PLAN_NAME_DEFAULT, #curDesignData + 1)
    self.decoratDesignModel:addEquipSuit(newDesignName,self.selectIndex - 1)
end

function M:OnInitDesignItem(itemInfo, data)
    local item_info = itemInfo
    ---@type DesignMainItemBinder
    local elemsBinder = itemInfo.elemsBinder
    item_info.elemsBinder = elemsBinder
    elemsBinder.designList = SimpleListView.new(elemsBinder.curDesignListContent, elemsBinder.designItem, self.OnInitDecoratItem, self.OnUpdateDecoratItem, self)
    UITools.AddSelfClickHandle(self, elemsBinder.yesButton, self.OnClickYesButton, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.deleteButton, self.OnClickDeleteButton, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.exchangeIcon, self.OnClickExchangeBtn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.newDesignBtn, self.OnClickNewDesignBtn)
    UITools.AddSelfLongPressHandle(self, elemsBinder.dragBtn, self.OnBeginDrag, item_info)
    return item_info
end

---@param data DecoratDesignData 装饰品数据
function M:OnUpdateDesignItem(item_info, data, data_idx)
    ---@type DesignMainItemBinder
    local uiElemsBinder = item_info.elemsBinder
    if data.isAddBtn then
        uiElemsBinder.itemShow:SetActive(false)
        uiElemsBinder.newDesignBtn:SetActive(true)
        uiElemsBinder.designText.text = i18NStr.DECORATION_PLAN_NEW_BTN
        return
    end
    self.itemBinderMap[data_idx] = uiElemsBinder
    self.itemBinderMap[data_idx].index = data_idx
    local posData = {}
    posData.name = data.name
    posData.id = data.id
    posData.orginIndex = data_idx
    self.itemPosIds[data_idx] = posData

    uiElemsBinder.itemShow:SetActive(true)
    uiElemsBinder.newDesignBtn:SetActive(false)
    for i,itemData in pairs(data.items) do
        itemData.designId = data.id
    end
    uiElemsBinder.designList:UpdateListData(data.items)
    uiElemsBinder.signName.text = data.name
    if data.usable then
        uiElemsBinder.grayBtnGo:SetActive(false)
        uiElemsBinder.normalBtnGo:SetActive(true)
    else
        uiElemsBinder.grayBtnGo:SetActive(true)
        uiElemsBinder.normalBtnGo:SetActive(false)
    end
    if data.id == self.decoratDesignModel:GetShowAnimatorItemId() then
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,0)
        uiElemsBinder.animator:Play("TitleItem",0,0)
        self.decoratDesignModel:ClearShowAnimatorItemId()
    else
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
    end
    --[[if self.isShowAnimator then
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,0)
        self.timerTable:Append(function()
            uiElemsBinder.itemShow:SetActive(true)
            uiElemsBinder.animator:Play("TitleItem",0,0)
        end,space * item_info.data_idx,1)
    else

    end]]
end

function M:OnInitDecoratItem(itemInfo, data)
    local item_info = itemInfo
    ---@type DecoratMainItemBinder
    local elemsBinder = itemInfo.elemsBinder
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.clickGo, self.OnClickDecoratItem, item_info)
    return item_info
end

---@param data DecoratData
function M:OnUpdateDecoratItem(item_info, data, data_idx)
    ---@type DecoratMainItemBinder
    local uiElemsBinder = item_info.elemsBinder
    local itemId,roleId,model
    if data.IsRand then
        uiElemsBinder.radomFlag:SetActive(true)
        uiElemsBinder.useText.text = i18NStr.DECORATION_PLAN_RANDOM_BTN
        uiElemsBinder.radomPoolNumText.text = self:GetRandItemNum(data)
        if data.Category == EnumDefine.Category.Skin then
            local randRoleInfo = data.RandSkinItems[1]
            itemId = randRoleInfo.skinId
            roleId = randRoleInfo.roleId
            model = randRoleInfo.model
        else
            itemId = data.RandItemIDs[1] or data.ItemID
        end
    else
        uiElemsBinder.radomFlag:SetActive(false)
        itemId = data.ItemID
        if data.Category == EnumDefine.Category.Skin then
            roleId = data.ItemType
            model = data.Model
        end
    end
    uiElemsBinder.icon.gameObject:SetActive(true)
    uiElemsBinder.avatarFrame.gameObject:SetActive(false)
    uiElemsBinder.titleRoot.gameObject:SetActive(false)
    if data.Category == EnumDefine.Category.Skin then
        uiElemsBinder.audioFlag:SetActive(false)
        uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        uiElemsBinder.icon.sprite = UIHelper.LoadHeadSimple(roleId,itemId,model, self.uiResLoaderCmptCache)
    elseif data.Category == EnumDefine.Category.Title then
        uiElemsBinder.audioFlag:SetActive(false)
        uiElemsBinder.icon.gameObject:SetActive(false)
        uiElemsBinder.titleRoot.gameObject:SetActive(true)
        CommonHelper.LoadTitle(uiElemsBinder.titleRoot,itemId,self.uiResLoaderCmptCache)
    else
        local item_type = data.ItemType
        if item_type == EnumDefine.ItemType.Tablecloth then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect or item_type == EnumDefine.ItemType.MingpaiEff then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.TableEdge then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.75, 0.75, 0.75)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        else
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end
        if item_type == EnumDefine.ItemType.AvatarFrame then
            uiElemsBinder.icon.gameObject:SetActive(false)
            uiElemsBinder.avatarFrame.gameObject:SetActive(true)
            CommonHelper.SetAvatarFrame(itemId, uiElemsBinder.avatarFrame.transform)
        else
            --装饰品
            local item_cfg = Configuration.item_config[itemId]
            uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        end
        if item_type == EnumDefine.ItemType.RankBGM then
            uiElemsBinder.audioFlag:SetActive(true)
            uiElemsBinder.audioModelImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignMain",self.hallDiyDesignModel:GetAudioPlayModelImg(data.Model))
            local randItemIDNum = #data.RandItemIDs
            if data.Model > 0 then
                uiElemsBinder.audioModelText.text = randItemIDNum
            else
                uiElemsBinder.audioModelText.text = ""
            end
        else
            uiElemsBinder.audioFlag:SetActive(false)
        end
    end
    uiElemsBinder.icon:SetNativeSize()
end

function M:GetRandItemNum(decoratData)
    local randItemNum = 0
    if decoratData.Category == EnumDefine.Category.Skin and decoratData.RandSkinItems then
        randItemNum = decoratData.RandSkinItems and #decoratData.RandSkinItems or 0
    else
        randItemNum = decoratData.RandItemIDs and #decoratData.RandItemIDs or 0
    end
    return randItemNum
end

---@param data DecoratData 装饰品数据
function M:OnClickDecoratItem(go,data)
    local param = TableUtil.DeepCopy(data.data)
    UIHelper.ShowView(UIViewDef.DecoratDesignDetail,param)
end

---@param data DecoratDesignData 装饰品数据
function M:OnClickYesButton(go,data)
    if data.data.usable then
        self.decoratDesignModel:useEquipSuit(data.data.id,data.data.name,data.data.items)
    else

    end
end

---@param data DecoratDesignData 装饰品数据
function M:OnClickDeleteButton(go,data)
    UIHelper.ShowView(UIViewDef.CommonConfirm,i18NStr.DECORATION_PLAN_DELETE_TIPS,function()
        --确定
        self.decoratDesignModel:removeEquipSuit(data.data.id)
    end,function()
        --取消
    end)
end

---@param data DecoratDesignData 装饰品数据
function M:OnClickExchangeBtn(go,data)
    UIHelper.ShowView(UIViewDef.DecoratDesignChangeName,data.data)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("DecoratDesignPanel_close")
    self.timerTable:Append(function()
        self:Close()
    end,0.4,1)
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
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

--界面销毁
function M:OnDestroy()
end

return M
