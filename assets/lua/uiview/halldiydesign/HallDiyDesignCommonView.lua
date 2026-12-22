--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local cache_vec3 = Vector3.New(0, 0, 0)

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class HallDiyDesignCommonViewBinder
---@field sureBtn UnityEngine.UI.Button
---@field cancleBtn UnityEngine.UI.Button
---@field bgmModelBtn UnityEngine.GameObject
---@field allSelectBtn UnityEngine.GameObject
---@field selected UnityEngine.GameObject
---@field decoratItem UnityEngine.GameObject
---@field sureText UnityEngine.UI.Text
---@field cancleText UnityEngine.UI.Text
---@field bgmModelBtnImg UnityEngine.UI.Image
---@field decoratContent UnityEngine.RectTransform

function M:OnBindVariable()
    ---@type HallDiyDesignCommonViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

local item_config = Configuration.item_config
local function ItemSortFun(a, b)
    local item_config = Configuration.item_config
    if a.num ~= b.num then
        return a.num > b.num
    end
    local itemCfgA = item_config[a.itemID]
    local itemCfgB = item_config[b.itemID]
    return itemCfgA.id < itemCfgB.id
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    self.designList = SimpleListView.new(self.uiElemsBinder.decoratContent, self.uiElemsBinder.decoratItem, self.OnInitDecoratItem, self.OnUpdateDecoratItem, self)
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type RoleSortModel
    self.roleSortModel = GameModules.ModelMgr:GetModel(EModelType.RoleSortModel)
    self.curSelectItemID = nil
    self.curSelectItemList = {}
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self:OnRefreshData()
    if self.isNight == nil then
        local curDateTime = csharp.DateTime.Now
        local Hour = curDateTime.Hour
        local is_night = false
        if Hour <= 7 or Hour >= 19 then
            is_night = true
        end
        self.isNight = is_night
    end
    self.cacheIsNight = self.isNight
end

function M:OnRefresh()
    --防止之前数据残留
    self.designList:UpdateListData({})
    self:OnRefreshData()
end

function M:OnRefreshData()
    self.isNeedJump = true
    self.curShowDesignType =  self.ParentView.curShowDesignType
    local curEditorData = self.hallDiyDesignModel:GetCurEditorDesignData()
    self.cacheCurEditorData = TableUtil.DeepCopy(curEditorData)
    self.cacheIsNight = self.isNight
    local ItemType = self:GetItemTypeByDesignType(self.curShowDesignType)
    local itemInfo = self.hallDiyDesignModel:GetCurEitorItemInfo(ItemType)
    local info = {}
    info.roleID = self.hallDiyDesignModel:GetCurEitorRoleID()
    info.skinID = self.hallDiyDesignModel:GetEitorUseSkinID()
    info.model = self.hallDiyDesignModel:GetEitorUseModel()
    info.itemID = itemInfo and itemInfo.ItemID
    self.curSelectItemList = itemInfo and itemInfo.RandItemIDs
    self.selectInfo = info
    self:OnRefershView()
    self:OnSelectInfo(true)
end

function M:GetItemTypeByDesignType(designType)
    if designType == EnumDefine.HallDiyDesignType.HallBgm then
        return EnumDefine.ItemType.HallBGM
    elseif designType == EnumDefine.HallDiyDesignType.HallBg then
        return EnumDefine.ItemType.HallBg
    elseif designType == EnumDefine.HallDiyDesignType.HallEff then
        return EnumDefine.ItemType.SceneEffect
    elseif designType == EnumDefine.HallDiyDesignType.ClickEff then
        return EnumDefine.ItemType.ClickEff
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.sureBtn, self.OnClickSureBtn)
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.cancleBtn, self.OnClickCancleBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.bgmModelBtn, self.OnClickBgmModelBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.allSelectBtn, self.OnClickAllSelectBtn)

    UITools.AddSelfClickHandle(self, self.uiElemsBinder.changeHallBgTimeBtn, self.OnChangeHallBgTimeBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.changeLive2DHallBgTimeBtn, self.OnChangeLive2DHallBgTimeBtn)

    Event.AddSelfListener(self, NetEvt.userItemList, self.OnUserItemList)
    Event.AddSelfListener(self, NetEvt.getRoleInfo, self.OnGetRoleInfo)
    Event.AddSelfListener(self, InternalEvt.refersh_time_set, self.OnRefershView)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnUserItemList(data, req_data)
    self.curItemTypeListMap = {}
    self.curItemTypeListMap[EnumDefine.HallDiyDesignType.HallBg] = self.bagpackModel:GetItemListByType(EnumDefine.ItemType.HallBg)
    self.curItemTypeListMap[EnumDefine.HallDiyDesignType.HallBgm] = self.bagpackModel:GetItemListByType(EnumDefine.ItemType.HallBGM)
    self.curItemTypeListMap[EnumDefine.HallDiyDesignType.HallEff] = self.bagpackModel:GetItemListByType(EnumDefine.ItemType.SceneEffect)
    self.curItemTypeListMap[EnumDefine.HallDiyDesignType.ClickEff] = self.bagpackModel:GetItemListByType(EnumDefine.ItemType.ClickEff)
    --排序
    table.sort(self.curItemTypeListMap[EnumDefine.HallDiyDesignType.HallBg], ItemSortFun)
    table.sort(self.curItemTypeListMap[EnumDefine.HallDiyDesignType.HallBgm], ItemSortFun)
    table.sort(self.curItemTypeListMap[EnumDefine.HallDiyDesignType.HallEff], ItemSortFun)
    table.sort(self.curItemTypeListMap[EnumDefine.HallDiyDesignType.ClickEff], ItemSortFun)
    self:OnRefershItemList()
end

function M:OnGetRoleInfo()
    local roleList = self.playerModel:GetRoleListData()
    if roleList ~= nil then
        self.curRoleListData = TableUtil.DeepCopy(roleList)
        --table.sort(self.curRoleListData,RoleSortFun)
        self.curRoleListData = self.roleSortModel:GetNormalSortRoles(self.curRoleListData)
    end
    self:OnRefershRoleList()
end


function M:OnRefershRoleList()
    if self.curRoleListData == nil then
        return
    end
    self.designList:UpdateListData(self.curRoleListData)
    if self.isNeedJump then
        self.isNeedJump = false
        self:ScrollToByID(self.curRoleListData,true)
    end
end

function M:OnRefershItemList()
    if self.curItemTypeListMap == nil or self.curItemTypeListMap[self.curShowDesignType] == nil then
        return
    end
    self.designList:UpdateListData(self.curItemTypeListMap[self.curShowDesignType])
    self:ScrollToByID(self.curItemTypeListMap[self.curShowDesignType])
    self:OnRefershSelectState()
    self:RefershHallBgBtn()
end

function M:ScrollToByID(dataList,isRole)
    local findIndex = 1
    local findId = isRole and self.selectInfo.roleID or self.selectInfo.itemID
    for i,v in pairs(dataList) do
        if isRole then
            if v.roleID == findId then
                findIndex = i
                break
            end
        else
            if v.itemID == findId then
                findIndex = i
                break
            end
        end
    end
    self.timerTable:Append(function()
        self.designList:ScrollTo(findIndex)
    end,0.02,1)
end

function M:RefershHallBgBtn()
    if self.curShowDesignType == EnumDefine.HallDiyDesignType.HallBg then
        local bgmDesignInfo = self.hallDiyDesignModel:GetCurEitorHallBg()
        local isLive2d = GameHelper.IsLive2dBg(bgmDesignInfo.ItemID)
        self.uiElemsBinder.changeHallBgTimeBtn:SetActive(not isLive2d or bgmDesignInfo.ItemID == 25017)
        self.uiElemsBinder.changeLive2DHallBgTimeBtn:SetActive(isLive2d)
        self:RefrshSpecialHallBtn()
    else
        self.uiElemsBinder.changeHallBgTimeBtn:SetActive(false)
        self.uiElemsBinder.changeLive2DHallBgTimeBtn:SetActive(false)
    end
end

function M:OnRefershView()
    local listData
    self:RefershHallBgBtn()
    self.uiElemsBinder.bgmModelBtn:SetActive(self.curShowDesignType == EnumDefine.HallDiyDesignType.HallBgm)
    self.uiElemsBinder.allSelectBtn:SetActive(false)
    if self.curShowDesignType == EnumDefine.HallDiyDesignType.Role then
        self.uiElemsBinder.titleText.text = i18NStr.Lobby_Custom_Edit_Character_Title
        if self.curRoleListData then
            self:OnRefershRoleList()
        else
            self.playerModel:getRoleInfo(0)
        end
        return
    else
        if self.curItemTypeListMap == nil or self.curItemTypeListMap[self.curShowDesignType] == nil then
            self.bagpackModel:userItemList()
        else
            self:OnRefershItemList()
        end
    end
    if self.curShowDesignType == EnumDefine.HallDiyDesignType.HallBg then
        self.uiElemsBinder.titleText.text = i18NStr.Lobby_Custom_Edit_Background_Title
        local timeSetImg = self.hallDiyDesignModel:GetCurEditorTimeSetImg()
        self.uiElemsBinder.changeHallBgTimeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("HallDiyDesignMain",timeSetImg)
        self.uiElemsBinder.changeHallBgTimeText.text = i18NStr.Lobby_Custom_BG_Status_Button
        self.uiElemsBinder.changeLive2DHallBgTimeText.text = i18NStr.MATCHING_VIEW_RULE_CHANGE
    elseif self.curShowDesignType == EnumDefine.HallDiyDesignType.HallBgm then
        self.uiElemsBinder.titleText.text = i18NStr.Lobby_Custom_Edit_Music_Title
        local bgmDesignInfo = self.hallDiyDesignModel:GetCurEitorHallBGM()
        local bgmBtnPath = self.hallDiyDesignModel:GetAudioPlayModelBtnImg(bgmDesignInfo.Model)
        self.uiElemsBinder.bgmModelBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignMain",bgmBtnPath)
        self.uiElemsBinder.allSelectBtn:SetActive(bgmDesignInfo.Model > 0)
        --self:OnRefershSelectState()
        self.curSelectItemList = bgmDesignInfo.RandItemIDs
    elseif self.curShowDesignType == EnumDefine.HallDiyDesignType.HallEff then
        self.uiElemsBinder.titleText.text = i18NStr.Lobby_Custom_Edit_Animation_Title
    elseif self.curShowDesignType == EnumDefine.HallDiyDesignType.ClickEff then
        self.uiElemsBinder.titleText.text = i18NStr.Lobby_Custom_Edit_Click_Title
    end
end

function M:OnRefershSelectState()
    if self.curShowDesignType == EnumDefine.HallDiyDesignType.HallBgm then
        if self.curItemTypeListMap == nil then
            return
        end
        local hallBgmData = self.hallDiyDesignModel:GetCurEitorHallBGM()
        if hallBgmData.Model > 0 then
            self.uiElemsBinder.selected:SetActive(true)
            local haveNum = 0
            local curSelectNum = 0
            local itemList = self.curItemTypeListMap[self.curShowDesignType]
            for i,itemData in pairs(itemList) do
                if itemData.num > 0 then
                    haveNum = haveNum + 1
                end
            end
            curSelectNum = #self.curSelectItemList
            self.uiElemsBinder.selected:SetActive(curSelectNum == haveNum)
        else
            self.uiElemsBinder.selected:SetActive(false)
        end
    else
        self.uiElemsBinder.selected:SetActive(true)
    end
end

function M:OnSelectInfo(notChangeHallBgmData)
    if self.selectInfo then
        if self.selectInfo.itemID then
            --刷新按钮情况
            self.uiElemsBinder.sureBtn.gameObject:SetActive(true)
            self.uiElemsBinder.cancleBtn.gameObject:SetActive(not self.ParentView.isNewDesign)
            local itemInfo = self:GetItemInfo(self.selectInfo.itemID)
            local itemNum = itemInfo.num
            local itemType = itemInfo.itemType
            self.uiElemsBinder.sureBtn:SetState(itemNum > 0 and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray)
            if not notChangeHallBgmData then
                --变换大厅背景和特效
                local curEditorData = self.hallDiyDesignModel:GetCurEditorDesignData()
                for i,v in pairs(curEditorData.items) do
                    if v.ItemType == itemType then
                        v.ItemID = self.selectInfo.itemID
                        if itemType == EnumDefine.ItemType.HallBGM then
                            if v.Model > 0 then  --勾选模式下
                                local isCancleSelect = false
                                local cancleIndex
                                for i,itemID in pairs(self.curSelectItemList) do
                                    if itemID == self.selectInfo.itemID then
                                        isCancleSelect = true
                                        cancleIndex = i
                                    end
                                end
                                if isCancleSelect then
                                    if #self.curSelectItemList > 1 then
                                        table.remove(self.curSelectItemList,cancleIndex)
                                    end
                                else
                                    if itemNum > 0 then
                                        table.insert(self.curSelectItemList,self.selectInfo.itemID)
                                    end
                                end
                                v.RandItemIDs = self.curSelectItemList
                                v.ItemID = self.curSelectItemList[1]
                            else
                                self.curSelectItemList = {self.selectInfo.itemID}
                                v.RandItemIDs = {self.selectInfo.itemID}
                            end
                        else
                            v.RandItemIDs = {self.selectInfo.itemID}
                        end
                        break
                    end
                end
                self.hallDiyDesignModel:SetCurEditorDesignData(curEditorData)
            end
            self:OnRefershItemList()
        elseif self.selectInfo.roleID then
            --刷新按钮情况
            self.uiElemsBinder.sureBtn.gameObject:SetActive(true)
            self.uiElemsBinder.cancleBtn.gameObject:SetActive(not self.ParentView.isNewDesign)
            local roleInfo = self.playerModel:GetRoleInfoById(self.selectInfo.roleID)
            local isOwn = roleInfo and roleInfo.isOwn
            self.uiElemsBinder.sureBtn:SetState(isOwn and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray)

            --变化角色
            self.hallDiyDesignModel:ChangeEditorDesignRoleInfo(self.selectInfo.roleID,self.selectInfo.recentSkinId,self.selectInfo.model or 0)
            self:OnRefershRoleList()
        end

    end
end

function M:OnClickSureBtn()
    if self.selectInfo then
        if self.selectInfo.itemID then
            --改变编辑缓存
            self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.Main)
        elseif self.selectInfo.roleID then
            --改变编辑缓存
            self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.Skin)
        end
    end
end

function M:OnClickCancleBtn()
    if self.cacheCurEditorData then
        self.hallDiyDesignModel:SetCurEditorDesignData(self.cacheCurEditorData)
        self.isNight = self.cacheIsNight
    end
    local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
    if self.curShowDesignType == EnumDefine.HallDiyDesignType.HallBg then
        Event.Brocast(InternalEvt.OnChangeHallBgInfo,homeData,self.hallDiyDesignModel:GetCurEditorTimeSetValue())
    elseif self.curShowDesignType == EnumDefine.HallDiyDesignType.HallBgm then
        --self.hallDiyDesignModel:ReSetEditorPlayHallBGM()
    elseif self.curShowDesignType == EnumDefine.HallDiyDesignType.HallEff then
        Event.Brocast(InternalEvt.OnChangeHallBgInfo,homeData)
    elseif self.curShowDesignType == EnumDefine.HallDiyDesignType.ClickEff then
        Event.Brocast(InternalEvt.OnChangeHallBgInfo,homeData)
    elseif self.curShowDesignType == EnumDefine.HallDiyDesignType.Role then
        Event.Brocast(InternalEvt.OnChangeHallInfo,homeData)
    end
    self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.Main)
end

function M:OnClickBgmModelBtn()
    local hallBgmInfo = self.hallDiyDesignModel:GetCurEitorHallBGM()
    local hallBgmModel = hallBgmInfo.Model
    hallBgmModel = hallBgmModel + 1
    if hallBgmModel > 2 then
        hallBgmModel = 0
    end
    hallBgmInfo.Model = hallBgmModel
    local itemInfo = self:GetItemInfo(self.selectInfo.itemID)
    local itemNum = itemInfo.num
    if itemNum > 0 then
        self.curSelectItemList = {self.selectInfo.itemID}
    else
        local itemInfo = self.curItemTypeListMap[self.curShowDesignType][1]
        local normalItemId = itemInfo.itemID
        self.curSelectItemList = {normalItemId}
    end
    self:OnSelectInfo()
    local bgmBtnPath = self.hallDiyDesignModel:GetAudioPlayModelBtnImg(hallBgmModel)
    self.uiElemsBinder.bgmModelBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignMain",bgmBtnPath)

    self.uiElemsBinder.allSelectBtn:SetActive(hallBgmInfo.Model > 0)
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_bgm_select_mode", hallBgmModel+1)
    CommonHelper.ShowTips(i18NStr["Lobby_Custom_Music_Mode"..(hallBgmModel+1)])
end

function M:OnClickAllSelectBtn()
    local newCurSelectItemList = {}
    local itemList = self.curItemTypeListMap[self.curShowDesignType]
    for i,itemData in pairs(itemList) do
        if itemData.num > 0 then
            table.insert(newCurSelectItemList,itemData.itemID)
        end
    end
    if #self.curSelectItemList == #newCurSelectItemList then
        local itemInfo = self:GetItemInfo(self.selectInfo.itemID)
        local itemNum = itemInfo.num
        if itemNum > 0 then
            self.curSelectItemList = {self.selectInfo.itemID}
        else
            self.curSelectItemList = {self.curSelectItemList[1]}
        end
    else
        self.curSelectItemList = newCurSelectItemList
    end

    --更改编辑中的缓存
    local curEditorData = self.hallDiyDesignModel:GetCurEditorDesignData()
    for i,v in pairs(curEditorData.items) do
        if v.ItemType == EnumDefine.ItemType.HallBGM then
            curEditorData.items[i].ItemID = self.curSelectItemList[1]
            curEditorData.items[i].RandItemIDs = self.curSelectItemList
            break
        end
    end
    self.hallDiyDesignModel:SetCurEditorDesignData(curEditorData)

    self:OnRefershItemList()
end

function M:OnChangeLive2DHallBgTimeBtn()
    local bgmDesignInfo = self.hallDiyDesignModel:GetCurEitorHallBg()
    local bgId = bgmDesignInfo.ItemID
    if bgId == 25010 then
        local curLive2dBgState = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25010, 0)
        if curLive2dBgState == 0 then
            curLive2dBgState = 1
        elseif curLive2dBgState == 1 then
            curLive2dBgState = 0
        end
        csharp.PlayerPrefs.SetInt(PrefsKey.hall_bg_state_25010, curLive2dBgState)
        Event.Brocast(InternalEvt.hall_bg_state_change,bgId,curLive2dBgState)
    elseif bgId == 25017 then
        local curLive2dBgState = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25017_season, 0)
        if curLive2dBgState == 0 then
            curLive2dBgState = 1
        elseif curLive2dBgState == 1 then
            curLive2dBgState = 0
        end
        --self.swimBgSpineInteractive:SetBgState(self.curLive2dBgState == 0,not self.show_day)
        csharp.PlayerPrefs.SetInt(PrefsKey.hall_bg_state_25017_season, curLive2dBgState)
        local bgTimeState = self.hallDiyDesignModel:GetCurEditorTimeSetValue()
        Event.Brocast(InternalEvt.hall_bg_state_change,bgId,curLive2dBgState,bgTimeState)
    end

    self:RefrshSpecialHallBtn()
end

function M:RefrshSpecialHallBtn()
    local bgmDesignInfo = self.hallDiyDesignModel:GetCurEitorHallBg()
    local bgId = bgmDesignInfo.ItemID
    if bgId == 25010 then
        local curLive2dBgState = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25010, 0)
        self.uiElemsBinder.changeLive2DHallBgTimeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShopNewBackGround",curLive2dBgState == 0 and "bg_sale_change2" or "bg_sale_change")
    elseif bgId == 25017 then
        local curLive2dBgState = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25017_season, 0)
        self.uiElemsBinder.changeLive2DHallBgTimeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShopNewBackGround",curLive2dBgState == 0 and "bg_sale_change_25017_1" or "bg_sale_change_25017_2")
    end
end

function M:OnChangeHallBgTimeBtn()
    UIHelper.ShowView(UIViewDef.HallDiyTimeSet)
    --[[self.isNight = not self.isNight
    self.uiElemsBinder.changeHallBgTimeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewSkin",self.isNight and "chess_night_switch_btn" or "chess_day_switch_btn" )
    local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
    Event.Brocast(InternalEvt.OnChangeHallBgInfo,homeData,self.isNight)]]
end

function M:OnInitDecoratItem(itemInfo, data)
    local item_info = itemInfo
    ---@type DecoratMainItemBinder
    local elemsBinder = itemInfo.elemsBinder
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.clickGo, self.OnClickDecoratItem, item_info)
    return item_info
end

---@param data
function M:OnUpdateDecoratItem(item_info, data, data_idx)
    local uiElemsBinder = item_info.elemsBinder
    if self.curShowDesignType == EnumDefine.HallDiyDesignType.HallBgm then
        local curHallBgmInfo = self.hallDiyDesignModel:GetCurEitorHallBGM()
        if curHallBgmInfo.Model > 0 then
            local isLock = data.num > 0
            if isLock then
                local isSelected = false
                local index
                for i=1,#self.curSelectItemList do
                    local selectItemId = self.curSelectItemList[i]
                    if selectItemId == data.itemID then
                        index = i
                        isSelected = true
                        break
                    end
                end
                if index then
                    uiElemsBinder.audioFlagGo:SetActive(curHallBgmInfo.Model == 1)
                    uiElemsBinder.audioFlagIndexText.text = index
                else
                    uiElemsBinder.audioFlagGo:SetActive(false)
                end
                uiElemsBinder.radomSelect:SetActive(true)
                uiElemsBinder.selected:SetActive(isSelected)
            else
                uiElemsBinder.radomSelect:SetActive(false)
                uiElemsBinder.audioFlagGo:SetActive(false)
            end
        else
            uiElemsBinder.radomSelect:SetActive(false)
            uiElemsBinder.audioFlagGo:SetActive(false)
        end
    else
        uiElemsBinder.radomSelect:SetActive(false)
        uiElemsBinder.audioFlagGo:SetActive(false)
    end

    if self.curShowDesignType == EnumDefine.HallDiyDesignType.Role then
        uiElemsBinder.icon.sprite = UIHelper.LoadHeadSimple(data.roleID or data.roleId, 0,0, self.uiResLoaderCmptCache)
        uiElemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1,1)
        uiElemsBinder.lockFlag:SetActive(not data.isOwn)
        uiElemsBinder.selectFlag:SetActive(self.selectInfo.roleID == data.roleID)
    else
        local item_cfg = Configuration.item_config[data.itemID]
        uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        if self.curShowDesignType == EnumDefine.HallDiyDesignType.HallBgm then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        else
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.98, 0.98, 0.98)
        end
        local is_own = data.num > 0
        uiElemsBinder.lockFlag:SetActive(not is_own)
        uiElemsBinder.selectFlag:SetActive(self.selectInfo.itemID == data.itemID)
    end
    uiElemsBinder.icon:SetNativeSize()
end

---@param data DecoratData 装饰品数据
function M:OnClickDecoratItem(go,data)
    local itemData = data.data
    local info = {}
    info.roleID = itemData.roleID
    info.skinID = itemData.recentSkinId
    info.model = itemData.model
    info.itemID = itemData.itemID
    if (self.selectInfo.roleID and info.roleID and self.selectInfo.roleID == info.roleID) or
            (self.selectInfo.itemID and info.itemID and self.selectInfo.itemID == info.itemID)
    then
        if self.selectInfo.itemID then --
            local itemInfo = self:GetItemInfo(self.selectInfo.itemID)
            local itemType = itemInfo.itemType
            if itemType == EnumDefine.ItemType.HallBGM then
                self:OnSelectInfo()
            end
        end
        return
    end
    self.selectInfo = itemData
    self:OnSelectInfo()
    if self.selectInfo.roleID then
        local cureditorDesignData = self.hallDiyDesignModel:GetCurEditorDesignData()
        Event.Brocast(InternalEvt.OnChangeHallInfo,cureditorDesignData,true)
    end
    if self.selectInfo.itemID then
        local itemInfo = self:GetItemInfo(self.selectInfo.itemID)
        local itemType = itemInfo.itemType
        if itemType == EnumDefine.ItemType.HallBGM then
            local bg_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.HallBGM,self.selectInfo.itemID)
            ---@type ResourceLoadModel
            local resourceLoaderModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
            if not resourceLoaderModel:CheckResNeedLoadByType(EResType.Audio,bg_name,function(success)
                if success then
                    SoundManager.PlayBgMusic(bg_name)
                end
            end,true) then
                SoundManager.PlayBgMusic(bg_name)
            end
        else
            local cureditorDesignData = self.hallDiyDesignModel:GetCurEditorDesignData()
            Event.Brocast(InternalEvt.OnChangeHallBgInfo,cureditorDesignData,self.hallDiyDesignModel:GetCurEditorTimeSetValue())
        end
    end
end

function M:GetItemInfo(itemID)
    local itemInfo = self.bagpackModel:GetItem(itemID)
    if itemInfo == nil then
        local item_config = item_config[itemID]
        itemInfo = {}
        itemInfo.num = 0
        itemInfo.itemType = item_config.type
    end
    return itemInfo
end

function M:OnClose()
    self.curItemTypeListMap = nil
    self.curRoleListData = nil
    self.cacheCurEditorData = nil
    self.isNight = nil
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
