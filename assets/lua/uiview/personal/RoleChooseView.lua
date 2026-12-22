--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/2/23 11:53:21
    Comment: 
]]
Json = require "cjson"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
---@class RoleChooseView
local M = class(UIViewBase)

local cache_vec2 = Vector2.New(0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    ---@type table 已拥有的角色list
    self.havedRoleList = nil
    ---@type table 最新选择的角色idMap
    self.selectedRoleIdMap = nil
    ---@type table 最新选择的角色数量
    self.selectedRoleNum = 0
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type RoleSortModel
    self.roleSortModel = GameModules.ModelMgr:GetModel(EModelType.RoleSortModel)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    self.roleChooseSkinPopViewBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.roleChooseSkinPopPanel)

    self.curRoleSkinList = SimpleListView.new(self.roleChooseSkinPopViewBinder.content, self.roleChooseSkinPopViewBinder.headItem, self.OnInitSkinHead, self.OnUpdateSkinHead, self)
    self.curRoleListContenView = SimpleListView.new(self.uiElemsBinder.curRoleListContent, self.uiElemsBinder.headItem, self.OnInitCurRoleHead, self.OnUpdateCurRoleHead, self)
    self.selectRoleListContenView = SimpleListView.new(self.uiElemsBinder.selectRoleListContent, self.uiElemsBinder.headItem2, self.OnInitSelectRoleHead, self.OnUpdateSelectRoleHead, self)
end

---@param curSelectedRoleList FavorRole[]
function M:OnShow(curSelectedRoleList)
    curSelectedRoleList = curSelectedRoleList or {}
    self.selectedRoleNum = 0
    self.havedRoleList = {}
    self.selectedRoleIdMap = {}
    local showRoleList = {}
    self.curSelectShowRoleList = curSelectedRoleList

    for i,roleInfo in pairs(curSelectedRoleList) do
        if not roleInfo.isNull then
            self.selectedRoleIdMap[roleInfo.roleId] = roleInfo
            self.selectedRoleNum = self.selectedRoleNum + 1
        end
        table.insert(showRoleList,roleInfo)
    end
    self.curRoleListContenView:UpdateListData(showRoleList)

    for i=1,#curSelectedRoleList do --先插入上次选择的角色
        local roleInfo = curSelectedRoleList[i]
        if not roleInfo.isNull then
            ---@type FavorRole
            local data = {}
            data.roleId = roleInfo.roleId
            data.skinId = roleInfo.skinId
            data.model = roleInfo.model
            data.feelValue = roleInfo.feelValue
            data.oathValue = roleInfo.oathValue
            data.cultivateStatus = roleInfo.cultivateStatus
            data.isStar = roleInfo.isStar
            data.isHide = roleInfo.isHide
            data.priority = roleInfo.priority
            table.insert(self.havedRoleList,data)
        end
    end
    local sortRoleList = {}
    local roleList = self.playerModel:GetRoleInfo().roleList
    for i,roleInfo in pairs(roleList)do
        if roleInfo.isOwn and not self.selectedRoleIdMap[roleInfo.roleID]  then
            ---@type FavorRole
            local data = {}
            data.roleId = roleInfo.roleID
            data.skinId = roleInfo.recentSkinId
            data.model = roleInfo.model
            data.feelValue = roleInfo.FeelValue
            data.oathValue = roleInfo.oathValue
            data.cultivateStatus = roleInfo.cultivateStatus
            data.isStar = roleInfo.isStar
            data.isHide = roleInfo.isHide
            data.priority = roleInfo.priority
            table.insert(sortRoleList,data)
        end
    end
    sortRoleList = self.roleSortModel:GetNormalSortRoles(sortRoleList)
    for i,v in pairs(sortRoleList) do
        table.insert(self.havedRoleList,v)
    end
    self.selectRoleListContenView:UpdateListData(self.havedRoleList)

    local name_trans = self.uiElemsBinder.text1.transform
    local name_trans2 = self.uiElemsBinder.text2.transform
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        name_trans.localEulerAngles = Vector3.New(0, 0, 90)
        name_trans.sizeDelta = Vector2.New(176, 95.0157)

        name_trans2.localEulerAngles = Vector3.New(0, 0, 90)
        name_trans2.sizeDelta = Vector2.New(350, 95.0157)
    else
        name_trans.localEulerAngles = Vector3.New(0, 0, 0)
        name_trans.sizeDelta = Vector2.New(95.0157, 176)

        name_trans2.localEulerAngles = Vector3.New(0, 0, 0)
        name_trans2.sizeDelta = Vector2.New(95.0157, 350)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfButtonClick(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.roleChooseSkinPopViewBinder.eventMask,self.OnClickClosePop)
    UITools.AddSelfButtonClick(self,uiElemsBinder.okbtn,self.OnClickOkBtn)
    UITools.AddSelfButtonClick(self,uiElemsBinder.canclebtn,self.OnClickCancleBtn)
    Event.AddSelfListener(self, NetEvt.getSkinInfo, self.OnGetSkinInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.havedRoleList = nil
    self.selectedRoleIdMap = nil
end

--界面销毁
function M:OnDestroy()
end

--region 事件方法
function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOkBtn()
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local resultRoleList = {}
    for i,v in pairs(self.curSelectShowRoleList)do
        if not v.isNull then
            table.insert(resultRoleList,v)
        end
    end
    --[[table.sort(resultRoleList,function(a, b)
        if a.feelValue == b.feelValue then
            return a.roleId > b.roleId
        end
        return a.feelValue > b.feelValue
    end)]]
    --Json.encode_empty_table_as_object(false)
    playerModel:updateFavorRole(resultRoleList)
    self:Close()
end

function M:OnClickCancleBtn()
    self:Close()
end
--endregion

---上半部分头像
function M:OnInitCurRoleHead(item_info,aaa)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickTopRoleHead, item_info)
end

function M:OnClickTopRoleHead(go, item_info)
    local roleInfo = item_info.data
    local elemsBinder = item_info.elemsBinder
    if self.selectedRoleIdMap[roleInfo.roleId] then
        --取消
        self.selectedRoleIdMap[roleInfo.roleId] = nil
        elemsBinder.selectFlag:SetActive(false)
        self.selectedRoleNum = self.selectedRoleNum - 1
        self:DeleteCurSelectRole(roleInfo.roleId)
        self.selectRoleListContenView:UpdateListData(self.havedRoleList)
        self:UpdataCurSelectRoleList()
    end
end

function M:OnUpdateCurRoleHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.selectFlag:SetActive(false)
    if data.isNull then
        elemsBinder.bgImg.gameObject:SetActive(false)
        elemsBinder.addBtn:SetActive(true)
        return
    end
    elemsBinder.addBtn:SetActive(false)
    elemsBinder.bgImg.gameObject:SetActive(true)
    elemsBinder.roleHead.sprite = UIHelper.LoadHeadSimple(data.roleId, data.skinId,data.model, self.uiResLoaderCmptCache)

    local str,isJuexing = self.playerModel:GetFeelLvNameStr(data.cultivateStatus,data.feelValue,data.oathValue)
    local bgStr = isJuexing and "career_avatar_frame_2" or "career_avatar_frame_1"
    elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.PersonalNewInfo, bgStr)
    elemsBinder.favorText.text = str
end

function M:GetCurNewSkinId(roleId)
    local roleInfo = self.selectedRoleIdMap[roleId]
    return roleInfo and roleInfo.skinId
end

---下半部分头像
function M:OnInitSelectRoleHead(item_info)
    --local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickRoleHead, item_info)
end

function M:OnUpdateSelectRoleHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local newSkinId = self:GetCurNewSkinId(data.roleId) or data.skinId
    elemsBinder.roleHead.sprite = UIHelper.LoadHeadSimple(data.roleId, newSkinId,data.model, self.uiResLoaderCmptCache)
    elemsBinder.selectFlag:SetActive(self.selectedRoleIdMap[data.roleId] and true or false)
    --elemsBinder.addBtn:SetActive(false)
    local str,isJuexing = self.playerModel:GetFeelLvNameStr(data.cultivateStatus,data.feelValue,data.oathValue)
    local bgStr = isJuexing and "career_avatar_frame_2" or "career_avatar_frame_1"
    elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.PersonalNewInfo, bgStr)
    elemsBinder.favorText.text = str
end

function M:OnClickRoleHead(go, item_info)
    local roleInfo = item_info.data
    self.curPointHeadGo = go
    self.curPointHeadIndex = item_info.data_idx
    self.playerModel:getSkinInfo(roleInfo.roleId)
end

function M:UpdataCurSelectRoleList()
    self.curRoleListContenView:UpdateListData(self.curSelectShowRoleList)
end

function M:DeleteCurSelectRole(roleId)
    for i,info in pairs(self.curSelectShowRoleList)do
        if info.roleId == roleId then
            self.curSelectShowRoleList[i] = {}
            self.curSelectShowRoleList[i].isNull = true
            break
        end
    end
end

function M:ReplaceCurSelectRole(roleId,skinId)
    for i,info in pairs(self.curSelectShowRoleList)do
        if info.roleId == roleId and skinId then
            self.curSelectShowRoleList[i].skinId = skinId
            break
        end
    end
end

function M:AddCurSelectRole(roleData)
    for i,info in pairs(self.curSelectShowRoleList)do
        if info.isNull then
            self.curSelectShowRoleList[i] = {}
            self.curSelectShowRoleList[i] = TableUtil.DeepCopy(roleData)
            break
        end
    end
end


---新增二级选择气泡


---下半部分头像
function M:OnInitSkinHead(item_info)
    --local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickSkinHead, item_info)
end

function M:OnUpdateSkinHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.roleHead.sprite = UIHelper.LoadHeadSimple(data.roleId, data.skinId,data.model, self.uiResLoaderCmptCache)
    local isSelect = false
    if self.selectedRoleIdMap[data.roleId] and self.selectedRoleIdMap[data.roleId].skinId == data.skinId then
        isSelect = true
    end

    elemsBinder.selectFlag:SetActive(isSelect)
    --elemsBinder.addBtn:SetActive(false)
    --[[local str,isJuexing = self.playerModel:GetFeelLvNameStr(data.cultivateStatus,data.feelValue,data.oathValue)
    local bgStr = isJuexing and "career_avatar_frame_2" or "career_avatar_frame_1"
    elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.PersonalNewInfo, bgStr)
    elemsBinder.favorText.text = str]]
end

function M:OnClickSkinHead(go, item_info)
    local skinInfo = item_info.data
    local elemsBinder = item_info.elemsBinder
    if self.selectedRoleIdMap[skinInfo.roleId] then
        if self.selectedRoleIdMap[skinInfo.roleId].skinId == skinInfo.skinId then
            --取消
            self.selectedRoleIdMap[skinInfo.roleId] = nil
            elemsBinder.selectFlag:SetActive(false)
            self.selectedRoleNum = self.selectedRoleNum - 1
            self:DeleteCurSelectRole(skinInfo.roleId)
        else
            --替换
            local newInfo = self.selectedRoleIdMap[skinInfo.roleId]
            newInfo.skinId = skinInfo.skinId
            --self.selectedRoleIdMap[skinInfo.roleId] =
            elemsBinder.selectFlag:SetActive(true)
            self:ReplaceCurSelectRole(skinInfo.roleId,skinInfo.skinId)
        end
    else
        --勾选
        --如果数量超过四个 提示超出
        if self.selectedRoleNum >= 5 then
            CommonHelper.ShowTips(i18NStr.PERSONAL_RENEWAL_EDIT_CHAR_ERROR1)
        else
            self.selectedRoleIdMap[skinInfo.roleId] = TableUtil.TableDeepCopy(skinInfo)
            elemsBinder.selectFlag:SetActive(true)
            self.selectedRoleNum = self.selectedRoleNum + 1
            self:AddCurSelectRole(skinInfo)
        end
    end
    self:OnClickClosePop()
    self:UpdateAllHead()
end

function M:UpdateAllHead()
    self:UpdataCurSelectRoleList()
    self.selectRoleListContenView:UpdateListData(self.havedRoleList)
    self.curRoleSkinList:UpdateListData(self.curRoleHaveSkinList)
end

function M:OnGetSkinInfo(datas, req_data)
    local playerInfo = self.playerModel:GetRoleInfoById(req_data.roleID)
    local curRoleHaveSkinList = {}
    --原皮要加入皮肤列表
    local orignInfo = {}
    orignInfo.roleId = playerInfo.roleID
    orignInfo.skinId = 0
    orignInfo.model = playerInfo.model
    orignInfo.headID = playerInfo.headID
    orignInfo.feelValue = playerInfo.FeelValue
    orignInfo.oathValue = playerInfo.oathValue
    orignInfo.cultivateStatus = playerInfo.cultivateStatus
    table.insert(curRoleHaveSkinList,orignInfo)
    for i,skinInfo in pairs(datas) do
        if skinInfo.isOwn then
            local newInfo = {}
            newInfo.roleId = playerInfo.roleID
            newInfo.skinId = skinInfo.skinID
            newInfo.model = playerInfo.model
            newInfo.headID = playerInfo.headID
            newInfo.feelValue = playerInfo.FeelValue
            newInfo.oathValue = playerInfo.oathValue
            newInfo.cultivateStatus = playerInfo.cultivateStatus
            table.insert(curRoleHaveSkinList,newInfo)
        end
    end

    self.curRoleHaveSkinList = curRoleHaveSkinList
    self.curRoleSkinList:UpdateListData(self.curRoleHaveSkinList)
    self:CalculateBgTrans(#self.curRoleHaveSkinList)
    self.uiElemsBinder.roleChooseSkinPopPanel:SetActive(true)
end

function M:OnClickClosePop()
    self.uiElemsBinder.roleChooseSkinPopPanel:SetActive(false)
end

function M:CalculateBgTrans(itemNum)
    local pos = self.curPointHeadGo.transform.position
    pos.y = pos.y - 0.09
    self.roleChooseSkinPopViewBinder.roleListRect.position = pos
    pos.y = pos.y + 0.009
    pos.x = pos.x - 0.01
    self.roleChooseSkinPopViewBinder.arrowTrans.position = pos

    local bgWeight = (itemNum - 1) * 20 + 125 * itemNum + 40
    local heightNum = math.floor(itemNum / 9)
    local bgHeight = heightNum * 20 + 125 * (heightNum + 1) + 60
    self.roleChooseSkinPopViewBinder.bgTrans.sizeDelta = cache_vec2:Set(bgWeight, bgHeight)

    --左临界值320 右临界值1695
    --计算位置
    self.roleChooseSkinPopViewBinder.roleListRect.anchoredPosition = Vector2.New(self.roleChooseSkinPopViewBinder.roleListRect.anchoredPosition.x - bgWeight / 2,self.roleChooseSkinPopViewBinder.roleListRect.anchoredPosition.y)
    local newPopPosX = self.roleChooseSkinPopViewBinder.roleListRect.anchoredPosition.x
    local newLimitPosX = self.roleChooseSkinPopViewBinder.roleListRect.anchoredPosition.x + bgWeight
    if newPopPosX < 320 then
        self.roleChooseSkinPopViewBinder.roleListRect.anchoredPosition = Vector2.New(320,self.roleChooseSkinPopViewBinder.roleListRect.anchoredPosition.y)
    elseif newLimitPosX > 1695 then
        self.roleChooseSkinPopViewBinder.roleListRect.anchoredPosition = Vector2.New(1695 - bgWeight,self.roleChooseSkinPopViewBinder.roleListRect.anchoredPosition.y)
    end
end


function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
