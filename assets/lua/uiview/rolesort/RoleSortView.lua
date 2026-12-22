--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local RoleSortItem = require "UIView/RoleSort/RoleSortItem"
local Time = Time

local TopOffset = 70
local DownOffset = 20
local LeftOffset = 95
local RightOffset = 95
local ItemOffsetX = 30
local ItemOffsetY = 20
local ItemWeight = 200
local ItemHeight = 260

local AreaWeight = 1768
local AreaOffset = 20
local AreaMinHeight = 350

local scroolSpace = 625

local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0, 0)

local Input = csharp.Input
local isMobilePlatform = csharp.Application.isMobilePlatform
local TouchPhase = TouchPhase

local role_config = Configuration.role_config
local function RoleSortFun(a, b)
    if a.priority == b.priority then --第三优先有优先级>0的
        local a_cfg = role_config[a.roleID]
        local b_cfg = role_config[b.roleID]
        if a_cfg ~= nil and b_cfg ~= nil and a_cfg.sort ~= b_cfg.sort then
            return a_cfg.sort < b_cfg.sort
        else
            return a.roleID < b.roleID
        end
        return false
    else
        if a.priority == 0 then
            return false
        end
        if b.priority == 0 then
            return true
        end
        return a.priority < b.priority
    end
end

---@class RoleSortBinder
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class RoleSortViewBinder
---@field closeBtn UnityEngine.GameObject
---@field okBtn UnityEngine.GameObject
---@field starEmpty UnityEngine.GameObject
---@field noStarEmpty UnityEngine.GameObject
---@field roleItem UnityEngine.GameObject
---@field animator UnityEngine.Animator
---@field starArea UnityEngine.RectTransform
---@field noStarArea UnityEngine.RectTransform
---@field starContent UnityEngine.RectTransform
---@field noStarContent UnityEngine.RectTransform
---@field roleContent UnityEngine.RectTransform

function M:OnBindVariable()
    ---@type RoleSortViewBinder
    self.uiElemsBinder = self.uiElemsBinder

end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type RoleSortModel
    self.roleSortModel = GameModules.ModelMgr:GetModel(EModelType.RoleSortModel)

    self.dragRoleItemBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.dragRoleItem)
    ---@type RoleSortItem[]
    self.curRoleSortItems = {}
    self.UICmera = GameModules.UIMgr:GetCamera()
    self.isChangeSort = false
    LateUpdateBeat:Add(self.OnDragScrool, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.upScroolTimer = TimerTable.new()
    self.starRoleList,self.noStarRoleList = self.playerModel:GetRoleStartStateList()
    table.sort(self.starRoleList, RoleSortFun)
    table.sort(self.noStarRoleList, RoleSortFun)
    self:RefershView()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOkBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.resetBtn, self.OnClickResetBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefershView()
    self:CalculateSize()
    self:RefershRoleShow(self.starRoleList,self.uiElemsBinder.starArea,true)
    self:RefershRoleShow(self.noStarRoleList,self.uiElemsBinder.noStarArea,false)
    self:RefeshEmpty()
end

function M:RefeshEmpty()
    self.uiElemsBinder.starEmpty:SetActive(#self.starRoleList <= 0)
    self.uiElemsBinder.noStarEmpty:SetActive(#self.noStarRoleList <= 0)
end

function M:RefershRoleShow(roleList,roleArea,isStar)
    for index,roleData in pairs(roleList or {}) do
        ---@type RoleSortItem
        local curRoleSortItem = self.curRoleSortItems[roleData.roleID]
        if curRoleSortItem then
            curRoleSortItem:SetData(roleData,index,isStar)
        else
            local itemGo = FunctionUtil.newObject(self.uiElemsBinder.roleItem, roleArea)
            self.curRoleSortItems[roleData.roleID] = RoleSortItem.new(itemGo,roleData,self,self.uiResLoaderCmptCache)
            curRoleSortItem = self.curRoleSortItems[roleData.roleID]
            curRoleSortItem:SetData(roleData,index,isStar)
        end
    end
end

function M:CalculateSize(starAddNum)
    self:CalculateRoleSize(self.starRoleList,self.uiElemsBinder.starContent,self.uiElemsBinder.starArea,nil,starAddNum)
    local noStarConentOffset = self.uiElemsBinder.starContent.sizeDelta.y + AreaOffset
    self:CalculateRoleSize(self.noStarRoleList,self.uiElemsBinder.noStarContent,self.uiElemsBinder.noStarArea,-noStarConentOffset)
    self.uiElemsBinder.roleContent.sizeDelta = cache_vec2:Set(AreaWeight,self.uiElemsBinder.starContent.sizeDelta.y + self.uiElemsBinder.noStarContent.sizeDelta.y + AreaOffset)
end

function M:CalculateRoleSize(roleList,contentTrans,areaTrans,noStarConentOffset,starAddNum)
    starAddNum = starAddNum or 0
    local itemNum = #(roleList or {})
    local columnNum = (itemNum + starAddNum - 1) // 7 + 1
    local noStarConentOffset = noStarConentOffset or 0
    if columnNum <= 1 then
        contentTrans.anchoredPosition = cache_vec3:Set(0,noStarConentOffset,0)
        contentTrans.sizeDelta = cache_vec2:Set(AreaWeight,AreaMinHeight + AreaOffset)

        areaTrans.anchoredPosition = cache_vec3:Set(0,-AreaOffset,0)
        areaTrans.sizeDelta = cache_vec2:Set(AreaWeight,AreaMinHeight)
    else
        contentTrans.anchoredPosition = cache_vec3:Set(0,noStarConentOffset,0)
        contentTrans.sizeDelta = cache_vec2:Set(AreaWeight,TopOffset + columnNum * ItemHeight + (columnNum - 1) * ItemOffsetY + DownOffset +  AreaOffset)
        areaTrans.anchoredPosition = cache_vec3:Set(0,-AreaOffset,0)
        areaTrans.sizeDelta = cache_vec2:Set(AreaWeight,TopOffset + columnNum * ItemHeight + (columnNum - 1) * ItemOffsetY + DownOffset)
    end
end

function M:CalculateRolePos(index)
    if index <= 0 then
        return
    end
    --计算出该index的行列数
    local row = (index - 1) // 7 + 1  --行
    local col = (index - 1) % 7 + 1   --列

    local posX = LeftOffset + (col - 1) * (ItemWeight + ItemOffsetX)
    local posY = TopOffset + (row - 1) * (ItemHeight + ItemOffsetY)
    return posX,-posY
end

function M:OnClickResetBtn()
    self.isChangeSort = true
    for i,v in pairs(self.starRoleList) do
        table.insert(self.noStarRoleList,v)
        --这些星级角色的父节点也要重新设置
        local roleSortItem = self.curRoleSortItems[v.roleID]
        roleSortItem.elemsBinder.itemRect.transform.parent = self.uiElemsBinder.noStarArea
    end
    self.starRoleList = {}
    for i,v in pairs(self.noStarRoleList) do
        v.priority = 0
    end
    table.sort(self.noStarRoleList,RoleSortFun)
    self:RefershView()
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.CommonPopupRegular, i18NStr.PROMPT_TITLE, i18NStr.CHARACTER_SORT_RULE)
end

function M:OnClickOkBtn()
    local sortRoleList = {}
    for i,roleData in pairs(self.starRoleList) do
        local data = {}
        data.isStar = true
        data.roleID = roleData.roleID
        data.priority = i
        table.insert(sortRoleList,data)
    end
    for i,roleData in pairs(self.noStarRoleList) do
        local data = {}
        data.isStar = false
        data.roleID = roleData.roleID
        data.priority = i
        table.insert(sortRoleList,data)
    end
    self.playerModel:updateRoleSort(sortRoleList)
    CommonHelper.GameFlowLog("character_sort_finish")
    self:Close()
end

function M:RefershDragRoleInfo(star)
    local elemsBinder = self.dragRoleItemBinder
    local data = self.curDragRoleSortItem.itemData
    star = star or self.curDragRoleSortItem.isStar
    elemsBinder.starTag:SetActive(star)
    elemsBinder.star:SetActive(not star)
    elemsBinder.select:SetActive(false)
    elemsBinder.use:SetActive(false)
    elemsBinder.radomFlag:SetActive(false)
    elemsBinder.select:SetActive(false)
    elemsBinder.roleRed:SetActive(false)
    elemsBinder.awakeFlag:SetActive(data.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken)
    elemsBinder.userDesc.text = ""
    elemsBinder.avatar.sprite = UIHelper.LoadBigHead(data.roleID, data.recentSkinId,data.model, self.uiResLoaderCmptCache)
    elemsBinder.unlock:SetActive(false)
    elemsBinder.nickName.text = self.playerModel:GetRoleRealName(data)
end

---@param roleSortItem RoleSortItem
function M:OnBeginDrag(eventData,roleSortItem)
    --self.curMousePos = self.UICmera:ScreenToWorldPoint(cache_vec3:Set(eventData.position.x, eventData.position.y, 0)) --mousePos
    --[[local a,pos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.elemsBinder.itemRect.transform, eventData.position)
    self.offsetX = pos.x
    self.offsetY = pos.y]]
    self.uiElemsBinder.roleScrollView.enabled = false
    self.isDrag = true
    self.curDragRoleSortItem = roleSortItem

    --隐藏该元素，激活拖拽版
    roleSortItem.elemsBinder.root:SetActive(false)
    self.uiElemsBinder.dragRoleItem:SetActive(true)
    self:RefershDragRoleInfo()
    local pos = roleSortItem.elemsBinder.itemRect.transform.position
    self.dragRoleItemBinder.itemRect.transform.position = pos
    local mousePos = Input.mousePosition
    local w_pos =  self.UICmera:ScreenToWorldPoint(mousePos)
    local g_pos = self.dragRoleItemBinder.itemRect.transform.position
    self.offsetPos =  g_pos - w_pos

    --设置初始的拖动item返回信息
    local returnInfo = {}
    returnInfo.isStar = roleSortItem.isStar  --返回区域
    returnInfo.index = roleSortItem.index  --返回区域对应的编号，如果没有 那就是返回到最后
    self.returnInfo = returnInfo
end

---@param roleSortItem RoleSortItem
function M:OnDrag(eventData)
    --跟随
    local mousePos = Input.mousePosition
    local worldPos = self.UICmera:ScreenToWorldPoint(mousePos)
    local offsetWPos = worldPos + self.offsetPos
    self.dragRoleItemBinder.itemRect.transform.position = offsetWPos

    --判断有没有挪item的范围
    local isOutRange,isStar = self:IsItemOutRange()
    --判断有没有挪出去所属星标范围
    local isDragInOtherArea,curIsStar = self:IsItemDragInOtherArea()
    --判断有没有和其他item进行了交换
    local changeItem = self:IsChangeItem()

    --拖动时的一帧因玩家速度过快，有多种可能，比如直接从非星标拖动到星标进行交互，直接绕过挪出范围部分逻辑
    if changeItem ~= nil then
        --若是直接交换，不用考虑挪出Item范围的回弹，在交换的时候会一起做了，但是需要额外考虑下挪出所属星标范围的更换星标(把拖动图标的星标变更下)
        if isDragInOtherArea then
            self:OnDragInOtherArea(curIsStar)
        end
        self:OnExChangeItem(changeItem)
        return
    end

    if isDragInOtherArea then
        --若是拖出星级范围的同时也拖出了item范围，那么优先处理item范围
        if isOutRange then
            self:OnItemOutRange(true)
        end
        self:OnDragInOtherArea(curIsStar)
    elseif isOutRange then
        self:OnItemOutRange()
    end
end

function M:IsItemOutRange(changeStar)
    local isStar = changeStar
    if changeStar == nil then
        isStar = self.returnInfo.isStar
    end
    local aimArea = isStar and self.uiElemsBinder.starArea or self.uiElemsBinder.noStarArea
    local posX,posY = self:CalculateRolePos(self.returnInfo.index)
    local aimLocalPos = cache_vec2:Set(posX,posY)
    local dragLocalPos = aimArea.transform:InverseTransformPoint(self.dragRoleItemBinder.itemRect.transform.position)
    dragLocalPos.x = dragLocalPos.x + AreaWeight / 2
    local offsetX = math.abs(aimLocalPos.x - dragLocalPos.x)
    local offsetY = math.abs(aimLocalPos.y - dragLocalPos.y)
    if offsetX >= 160 or offsetY >= 140 then
        return true
    end
    return false,isStar
end

function M:OnItemOutRange(ignore)
    if self.returnInfo and self.returnInfo.index < 0 then
        return
    end
    if not ignore then
        local isJump = false
        for i,curDragRoleSortItem in pairs(self.curRoleSortItems) do
            if curDragRoleSortItem.isMoveing then -- and ((not self.curDragRoleSortItem.isStar) == (not self.returnInfo.isStar))
                --print("DEbug:有正在移动的")
                isJump = true
            end
        end
        if isJump then
            return
        end
    end

    --一旦挪出此头像范围，那么执行删除列表内的数据，其他头像依次归位
    self.isDragHeading = true
    self.returnInfo.index = -1
    --[[ self:RemoveRoleIsInList(self.curDragRoleSortItem.itemData,isStar)
     self:ReloadItemPos(isStar)]]
    self:RemoveRoleIsInList(self.curDragRoleSortItem.itemData,true)
    self:RemoveRoleIsInList(self.curDragRoleSortItem.itemData,false)
    self:ReloadItemPos(true)
    self:ReloadItemPos(false)
    --self:ReloadItemPos(isStar)

end

function M:IsItemDragInOtherArea()
    local isDragInOtherArea = false
    local curIsStar
    --判断当前是否进入了其他区域，给拖拽item变更星标属性
    if self.returnInfo then
        local starArea = self.uiElemsBinder.starArea.transform:InverseTransformPoint(self.dragRoleItemBinder.itemRect.transform.position)
        local curIsStar = starArea.y >= 30-self.uiElemsBinder.starArea.sizeDelta.y
        if (not curIsStar) ~= (not self.returnInfo.isStar) then
            isDragInOtherArea = true
            curIsStar = curIsStar
        end
    end
    return isDragInOtherArea,curIsStar
end


function M:OnDragInOtherArea(curIsStar)
    --local name1 = self.returnInfo.isStar and "true" or "false"
    --local name2 = (not self.returnInfo.isStar) and "true" or "false"
    --print("Debug:改变了区域，改变前isStar："..name1.."改变后isStar："..name2)
    local starAddNum = curIsStar and 1 or 0
    self:CalculateSize(starAddNum)
    self.returnInfo.isStar = not self.returnInfo.isStar
    self.returnInfo.index = -1
    self.curDragRoleSortItem:SetStarInfo(self.returnInfo.isStar)
    self:RefershDragRoleInfo(self.returnInfo.isStar)
    --[[changeStar = not self.returnInfo.isStar
    self:CheckItemOutRange(changeStar)]]
    --self:CheckItemOutRange(false)

end

function M:IsChangeItem()
    local changeItem
    ---@param roleBinder RoleSortItem
    for i,curRoleSortItem in pairs(self.curRoleSortItems) do
        if curRoleSortItem.itemData.roleID ~= self.curDragRoleSortItem.itemData.roleID and not curRoleSortItem.isMoveing then
            local curItemPos = self.uiElemsBinder.roleContent.transform:InverseTransformPoint(self.dragRoleItemBinder.itemRect.transform.position)
            local itemPos = self.uiElemsBinder.roleContent.transform:InverseTransformPoint(curRoleSortItem.elemsBinder.itemRect.transform.position)
            local offsetX = math.abs(curItemPos.x - itemPos.x)
            local offsetY = math.abs(curItemPos.y - itemPos.y)
            if offsetX <= 110 and offsetY <= 140 then
                --print("插入：offsetX:"..offsetX.."   offsetY:"..offsetY)
                changeItem = curRoleSortItem
                break
            end
        end
    end
    return changeItem
end

function M:OnExChangeItem(curRoleSortItem)
    --一旦挪到某头像范围，那么执行插入操作
    self:InsertRoleIsInList(curRoleSortItem)
    self:CalculateSize()
end

function M:CheckItemOutRange(changeStar)
    if self.returnInfo and self.returnInfo.index < 0 then
        return
    end
    local isStar = changeStar
    if changeStar == nil then
        isStar = self.returnInfo.isStar
    end
    local aimArea = isStar and self.uiElemsBinder.starArea or self.uiElemsBinder.noStarArea
    local posX,posY = self:CalculateRolePos(self.returnInfo.index)
    local aimLocalPos = cache_vec2:Set(posX,posY)
    local dragLocalPos = aimArea.transform:InverseTransformPoint(self.dragRoleItemBinder.itemRect.transform.position)
    dragLocalPos.x = dragLocalPos.x + AreaWeight / 2
    local offsetX = math.abs(aimLocalPos.x - dragLocalPos.x)
    local offsetY = math.abs(aimLocalPos.y - dragLocalPos.y)
    --print("DEbug:offsetX:"..offsetX.."/n offsetY:"..offsetY)
    if offsetX >= 160 or offsetY >= 140 then
        --一旦挪出此头像范围，那么执行删除列表内的数据，其他头像依次归位
        self.isDragHeading = true
        self.returnInfo.index = -1
       --[[ self:RemoveRoleIsInList(self.curDragRoleSortItem.itemData,isStar)
        self:ReloadItemPos(isStar)]]

        self:RemoveRoleIsInList(self.curDragRoleSortItem.itemData,true)
        self:RemoveRoleIsInList(self.curDragRoleSortItem.itemData,false)
        --self:ReloadItemPos(true)
        --self:ReloadItemPos(false)
        self:ReloadItemPos(isStar)
    end

end

---@param roleSortItem RoleSortItem
function M:OnEndDrag(eventData,roleSortItem)
    self.isChangeSort = true
    self.isDragHeading = false
    self.isDrag = false
    self.uiElemsBinder.roleScrollView.enabled = true

    local finalArea = self.returnInfo.isStar and self.uiElemsBinder.starArea or self.uiElemsBinder.noStarArea
    self.curDragRoleSortItem.elemsBinder.itemRect.transform.parent = finalArea

    if self.returnInfo.index and self.returnInfo.index > 0 then
        self.curDragRoleSortItem.elemsBinder.itemRect.transform:SetSiblingIndex(self.returnInfo.index - 1)
        self.curDragRoleSortItem:SetBaseInfo(self.returnInfo.index,self.returnInfo.isStar)
    else
        local roleList = self.returnInfo.isStar and self.starRoleList or self.noStarRoleList
        table.insert(roleList,self.curDragRoleSortItem.itemData)
        self.curDragRoleSortItem.elemsBinder.itemRect.transform:SetAsLastSibling()
        self.returnInfo.index = #roleList
        self.curDragRoleSortItem:SetBaseInfo(self.returnInfo.index,self.returnInfo.isStar)
    end

    --如果不在列表内了，那么根据此roleSortItem内的index回归位置
    --roleSortItem.elemsBinder.itemRect.transform.parent = roleSortItem.isStar and self.uiElemsBinder.starArea or self.uiElemsBinder.noStarArea
    --roleSortItem.elemsBinder.itemRect.transform:SetSiblingIndex(roleSortItem.index - 1)
    self.uiElemsBinder.dragRoleItem.transform.parent = finalArea
    local posX,posY = self:CalculateRolePos(self.returnInfo.index)
    self.uiElemsBinder.dragRoleItem.transform:DOLocalMove(cache_vec3:Set(posX - AreaWeight/2,posY,0),0.1):OnComplete(function()
        self.curDragRoleSortItem:SetSelfPosImmediate()
        self.curDragRoleSortItem.elemsBinder.root:SetActive(true)
        self.uiElemsBinder.dragRoleItem.transform.parent = self.uiElemsBinder.centerTrans.transform
        self.uiElemsBinder.dragRoleItem:SetActive(false)
    end)

    if self.upScroolTimer then
        self.upScroolTimer:Clear()
    end
    self:RefeshEmpty()
    --roleSortItem:MoveToPos(cache_vec3:Set(posX - AreaWeight/2,posY,0))
    --self.curDragRoleSortItem = nil
    self:CalculateSize()
end

function M:FindExchangeItem()
    ---@param roleBinder RoleSortItem
    for i,curRoleSortItem in pairs(self.curRoleSortItems) do
        if curRoleSortItem.itemData.roleID ~= self.curDragRoleSortItem.itemData.roleID and not curRoleSortItem.isMoveing then
            --local b, curItemPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.roleContent, roleSortItem.elemsBinder.itemRect.transform.position)
            --local b, itemPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.roleContent, curRoleSortItem.elemsBinder.itemRect.transform.position)
            local curItemPos = self.uiElemsBinder.roleContent.transform:InverseTransformPoint(self.dragRoleItemBinder.itemRect.transform.position)
            local itemPos = self.uiElemsBinder.roleContent.transform:InverseTransformPoint(curRoleSortItem.elemsBinder.itemRect.transform.position)
            local offsetX = math.abs(curItemPos.x - itemPos.x)
            local offsetY = math.abs(curItemPos.y - itemPos.y)
            if offsetX <= 110 and offsetY <= 140 then
                --print("插入：offsetX:"..offsetX.."   offsetY:"..offsetY)
                --一旦挪到某头像范围，那么执行插入操作
                self:InsertRoleIsInList(curRoleSortItem)
                self:CalculateSize()
            end
        end
    end
end

function M:ReloadItemPos(isStar)
    local roleList = isStar and self.starRoleList or self.noStarRoleList
    for index,roleData in pairs(roleList or {}) do
        ---@type RoleSortItem
        local curRoleSortItem = self.curRoleSortItems[roleData.roleID]
        if self.curDragRoleSortItem.itemData.roleID ~= roleData.roleID then
            curRoleSortItem.elemsBinder.root:SetActive(true)
            local posX,posY = self:CalculateRolePos(index)
            curRoleSortItem:ReSetPos(index,cache_vec3:Set(posX - AreaWeight/2,posY ,0))
        else
            curRoleSortItem.elemsBinder.root:SetActive(false)
        end
    end
end
---@param beInsertRoleSortItem RoleSortItem
function M:InsertRoleIsInList(beInsertRoleSortItem)
    self.isDragHeading = false
    --print("操作：执行了一次插入！！！")
    local insertIndex = beInsertRoleSortItem.index
    local insertStar = beInsertRoleSortItem.isStar
    local insertRoleList = insertStar and self.starRoleList or self.noStarRoleList
    --local starArea = beInsertRoleSortItem.isStar and self.uiElemsBinder.starArea or self.uiElemsBinder.noStarArea
    --插入前判定下该元素有木有
    local removeIndex
    for i,v in pairs(insertRoleList) do
        if v.roleID == self.curDragRoleSortItem.itemData.roleID then
            removeIndex = i
            break
        end
    end
    if removeIndex then
        table.remove(insertRoleList,removeIndex)
    end
    table.insert(insertRoleList,insertIndex,self.curDragRoleSortItem.itemData)


    --稳妥起见，额外检查下另一列表是否存在此元素，有的话删除（玩家过快闪现操作可能会出现）
    local exraRemoveId
    local insertRoleList2 = (not insertStar) and self.starRoleList or self.noStarRoleList
    for i,v in pairs(insertRoleList2) do
        if v.roleID == self.curDragRoleSortItem.itemData.roleID then
            exraRemoveId = i
            break
        end
    end
    if exraRemoveId then
        table.remove(insertRoleList2,exraRemoveId)
    end

    --self.curDragRoleSortItem:SetBaseInfo(insertIndex,insertStar)
    --如果不在列表内了，那么根据此roleSortItem内的index回归位置
    --insertRoleSortItem.elemsBinder.itemRect.transform.parent = starArea
    --insertRoleSortItem.elemsBinder.itemRect.transform:SetSiblingIndex(insertIndex - 1)
    self.returnInfo.isStar = insertStar
    self.returnInfo.index = insertIndex
    self:ReloadItemPos(true)
    self:ReloadItemPos(false)
    --self:ReloadItemPos(beInsertRoleSortItem.isStar)
end

---@param roleSortItem RoleSortItem
function M:RemoveRoleIsInList(itemData,isStar)
    --print("操作：执行了一次删除！！！")
    local checkList = isStar and self.starRoleList or self.noStarRoleList
    --roleSortItem:SetBaseInfo(#checkList)
    local removeIndex
    for i,v in pairs(checkList) do
        if v.roleID == itemData.roleID then
            removeIndex = i
        end
    end
    if removeIndex then
        table.remove(checkList,removeIndex)
    end
    --roleSortItem.elemsBinder.itemRect.transform.parent = self.uiElemsBinder.roleContent
end

---@param roleSortItem RoleSortItem
function M:CheckRoleIsInList(roleSortItem)
    local checkList = roleSortItem.isStar and self.starRoleList or self.noStarRoleList
    for i,v in pairs(checkList) do
        if v.roleID == roleSortItem.itemData.roleID then
            return true
        end
    end
    return false
end

---@param roleSortItem RoleSortItem
function M:OnClickActiveStar(roleSortItem)
    self:ChangeItemStar(roleSortItem,true,self.noStarRoleList,self.starRoleList,self.uiElemsBinder.starArea)
end

---@param roleSortItem RoleSortItem
function M:OnClickCancleStar(roleSortItem)
    self:ChangeItemStar(roleSortItem,false,self.starRoleList,self.noStarRoleList,self.uiElemsBinder.noStarArea)
end


---@param roleSortItem RoleSortItem
function M:ChangeItemStar(roleSortItem,isStar,removeList,insertList,aimArea)
    if not roleSortItem.isStar == not isStar then
        return
    end
    self.curDragRoleSortItem = roleSortItem
    local starAddNum = isStar and 1 or 0
    local removeIndex
    for i,v in pairs(removeList) do
        if v.roleID == roleSortItem.itemData.roleID then
            removeIndex = i
        end
    end
    if removeIndex then
        table.remove(removeList,removeIndex)
    end
    table.insert(insertList,roleSortItem.itemData)
    self:ReloadItemPos(not isStar)

    roleSortItem.elemsBinder.itemRect.parent = aimArea
    roleSortItem.elemsBinder.itemRect.transform:SetAsLastSibling()
    roleSortItem:SetBaseInfo(#insertList,isStar)
    roleSortItem:SetSelfPosImmediate()

    self:CalculateSize()
    self:RefeshEmpty()
    self.isChangeSort = true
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

function M:OnDragScrool()
    --print("Drag is Enter!!")
    if self.isDrag then
        --print("IsDrag is True!!",self:IsTouchUp())
        if self:IsTouchUp() then
            self:OnEndDrag()
            return
        end
        self:OnDrag()
        local mousePos = Input.mousePosition
        --如果正在处于下拉区域，那么往下拉
        local isOnDown = UnityEngine.RectTransformUtility.RectangleContainsScreenPoint(self.uiElemsBinder.dragDownArea,mousePos,self.UICmera)
        local isOnUp = UnityEngine.RectTransformUtility.RectangleContainsScreenPoint(self.uiElemsBinder.dragUpArea,mousePos,self.UICmera)
        --[[if self.upScroolTimer then
            self.upScroolTimer:Clear()
        end]]
        --print("Drag is Downing!!："..(isOnDown and "true" or "false")   .."Drag is Uping!!：" .. (isOnUp and "true" or "false"))
        if isOnDown then
            local curPos = self.uiElemsBinder.roleContent.anchoredPosition
            local to = curPos.y + scroolSpace * Time.deltaTime
            local limitY = self.uiElemsBinder.roleContent.sizeDelta.y - 720--self.uiElemsBinder.roleScrollViewRect.sizeDelta.y
            if limitY < 0 then
                limitY = 0
            end
            if to > limitY then
                to = limitY
            end
            --print("Drag Down Pos Y :" .. to .. "   curPos.y :"..curPos.y .."   limitY:"..limitY)
            self.uiElemsBinder.roleContent.anchoredPosition = cache_vec3:Set(self.uiElemsBinder.roleContent.anchoredPosition.x,to,0)

            --[[self.upScroolTimer:Append(function()

            end,0.01,-1,nil,nil,true)]]
        elseif isOnUp then
            local curPos = self.uiElemsBinder.roleContent.anchoredPosition
            local to = curPos.y - scroolSpace * Time.deltaTime
            if to < 0 then
                to = 0
            end
            --print("Drag Up Pos Y :" .. to .. "   curPos.y :"..curPos.y)
            self.uiElemsBinder.roleContent.anchoredPosition = cache_vec3:Set(self.uiElemsBinder.roleContent.anchoredPosition.x,to,0)
            --[[self.upScroolTimer:Append(function()

            end,0.01,-1,nil,nil,true)]]
        end

        if self.isDeleayOnDrag then
            self.deleayTime = self.deleayTime or 0
            self.deleayTime = self.deleayTime - Time.deltaTime
            if self.deleayTime <= 0 then
                self.isDeleayOnDrag = true
                local data = {}
                data.position = Input.mousePosition
                self:OnDrag(data)
            end
        end

    end
end


function M:DelayOnDrag()
    self.isDeleayOnDrag = true
    self.deleayTime = 0.1
end


function M:OnClickClose()
    if self.isChangeSort then
        UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.CHARACTER_SORT_EXIT_CONFIRM, function()
            --self.hallDiyDesignModel:editHomePage(self.hallDiyDesignModel:GetCurEditorDesignData())
            self.isChangeSort = false
            self:Close()
        end,nil,nil,i18NStr.EMAIL_REGIST_BTN_NAME,i18NStr.scale_setting_cancel)
    else
        self:Close()
    end
end

function M:OnClose()
    LateUpdateBeat:Remove(self.OnDragScrool, self)
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.upScroolTimer then
        self.upScroolTimer:Clear()
        self.upScroolTimer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
