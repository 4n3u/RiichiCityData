--[[
    %@des
]]
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local json = require "cjson"
local M = class(UIViewBase)

function M:ctor()
end

local function ItemSortFun(a, b)
    local item_config = Configuration.item_config
    local itemCfgA = item_config[a.itemID]
    local itemCfgB = item_config[b.itemID]
    return itemCfgA.id < itemCfgB.id
end

local function TitleSortFun(a, b)
    local item_config = Configuration.title_config
    local itemCfgA = item_config[a.itemID]
    local itemCfgB = item_config[b.itemID]
    return itemCfgA.id < itemCfgB.id
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DecoratDesignDetailBinder
---@field toggleBtn UnityEngine.GameObject
---@field radomBg UnityEngine.GameObject
---@field trueBg UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field decoratItem UnityEngine.GameObject
---@field designItem UnityEngine.GameObject
---@field prebtn UnityEngine.GameObject
---@field saveAndUsebtn UnityEngine.GameObject
---@field onlySavebtn UnityEngine.GameObject
---@field radomSelectBtn UnityEngine.GameObject
---@field selected UnityEngine.GameObject
---@field gridView UnityEngine.UI.GridView
---@field gridViewRect UnityEngine.RectTransform
---@field curDesignListContent UnityEngine.RectTransform
---@field decoratNameText UnityEngine.UI.Text
---@field planNameText UnityEngine.UI.Text


---@class DesignItemBinder
---@field icon UnityEngine.UI.Image
---@field frame UnityEngine.UI.Image
---@field radomPoolNumText UnityEngine.UI.Text
---@field radomFlag UnityEngine.GameObject
---@field clickGo UnityEngine.GameObject
---@field selectFlag UnityEngine.GameObject

---@class DecoratItemBinder
---@field icon UnityEngine.UI.Image
---@field frame UnityEngine.UI.Image
---@field useText UnityEngine.UI.Text
---@field flagImg UnityEngine.UI.Image
---@field radomSelect UnityEngine.GameObject
---@field selected UnityEngine.GameObject
---@field selectFlag UnityEngine.GameObject
---@field numTxt UnityEngine.UI.Text
---@field clickGo UnityEngine.GameObject
---@field normal UnityEngine.GameObject
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type DecoratDesignDetailBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
local cache_vec3 = Vector3.New(0, 0, 0)
local space = 0.015
local TimerTable = require "Common/TimerTable"
function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    ---@type DecoratDesignModel
    self.decoratDesignModel = GameModules.ModelMgr:GetModel(EModelType.DecoratDesignModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type RoleSortModel
    self.roleSortModel = GameModules.ModelMgr:GetModel(EModelType.RoleSortModel)
    self.listView = UIListView.new(uiElemsBinder.listView , self.OnInitDecoratItem, self.OnUpdateDecoratItem, self)
    self.titleListView = UIListView.new(uiElemsBinder.titleListView , self.OnInitDecoratItem, self.OnUpdateDecoratItem, self)
    self.designList = SimpleListView.new(uiElemsBinder.curDesignListContent, uiElemsBinder.designItem, self.OnInitDesignItem, self.OnUpdateDesignItem, self)
    ---@type DecoratData
    self.curDecoratData = nil
    ---@type number
    self.curDesignId = nil
    ---@type number
    self.curDecoratIndex = nil
    ---@type boolean 是否全选
    self.curIsAllSelect = false
    ---@type DecoratDesignData
    self.curDecoratDesignData = nil
    ---@type DecoratData[]
    self.orignDecoratDesignItems = nil
    ---@type roleInfo|ItemInfo
    self.curShowItemDatas = {}
    ---@type boolean 是否播放动效
    self.isPlayAnimator = true
end

---@param decoratData DecoratData 这个界面传过来的DecoratData会多个designId字段
function M:OnShow(decoratData)
    self.curDesignId = decoratData.designId
    self.curDecoratData = decoratData
    self.curDecoratDesignData = TableUtil.DeepCopy(self.decoratDesignModel:GetDecoratDesignData(self.curDesignId))
    self.orignDecoratDesignItems = TableUtil.DeepCopy(self.curDecoratDesignData.items)
    self.curIsAllSelect = false
    self.timerTable = TimerTable.new()
    self.isPlayAnimator = true
    if self.curDecoratData.Category == EnumDefine.Category.Skin then
        self.curSelectDecoratId = self.curDecoratData.ItemType
        self.curSelectSkinId = self.curDecoratData.ItemID
        self.curSelectModel = self.curDecoratData.Model
    else
        self.curSelectDecoratId = self.curDecoratData.ItemID
    end
    for i,v in pairs(self.curDecoratDesignData.items) do
        if v.Category == decoratData.Category and v.ItemID == decoratData.ItemID then
            self.curDecoratIndex = i
            break
        end
    end
    if self.curDecoratIndex == nil then
        local a  = 1
    end
    --self:ForceReplaceSkinData()
    self:OnRefershView(true)
end

function M:OnRefershView(isRefershAnimator)
    self:UpdataSignData()
    self:RefershRightView()
    self:RefershLeftView(isRefershAnimator)
end

function M:RefershRightView()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.planNameText.text = self.curDecoratDesignData.name
    self.designList:UpdateListData(self.curDecoratDesignData.items)
end

function M:RefershLeftView(isRefershAnimator)
    --若是雀士，框拉大，指定按钮不显示，预览等都没有
    --若是非雀士，框缩小，随机状态下有全选框，有预览框
    local uiElemsBinder = self.uiElemsBinder
    local itemData
    if self.curDecoratData.Category == EnumDefine.Category.Skin then
        uiElemsBinder.gridViewRect.sizeDelta = Vector2.New(990.1,673.4)
        uiElemsBinder.gridViewRect.localPosition = Vector3(-21,-23.9,0)
        --[[uiElemsBinder.scrollbarRect.sizeDelta = Vector2.New(20,720.2)
        uiElemsBinder.scrollbarRect.localPosition = Vector3(480.1086,313.8,0)]]
        uiElemsBinder.prebtn:SetActive(false)
        uiElemsBinder.decoratNameText.text = self.curSelectRoleName
        uiElemsBinder.radomSelectBtn:SetActive(self.curDecoratData.IsRand)
        uiElemsBinder.radomBg:SetActive(self.curDecoratData.IsRand)
        uiElemsBinder.trueBg:SetActive(not self.curDecoratData.IsRand)
        local havedRoleList = {}
        local roleList = self.decoratDesignModel:GetCurHaveSkinDatas()
        --排序
        --table.sort(roleList, RoleSortFun)
        roleList = self.roleSortModel:GetNormalSortRoles(roleList)
        for i,roleInfo in pairs(roleList)do
            local data = {}
            data.roleId = roleInfo.roleId
            data.skinId = roleInfo.skinId
            data.model = roleInfo.model
            data.name = CommonHelper.GetRoleDefaultNickName(roleInfo.roleId, roleInfo.skinId, roleInfo.model)
            table.insert(havedRoleList,data)
        end
        itemData = havedRoleList
        if nil == self.curSelectRoleName then
            for i,v in pairs(itemData) do
                if self.curDecoratData.ItemType == v.roleId then
                    self.curSelectRoleName = v.name
                    break
                end
            end
            uiElemsBinder.decoratNameText.text = self.curSelectRoleName
        end
    else
        uiElemsBinder.gridViewRect.sizeDelta = Vector2.New(990.1086,560.7618)
        uiElemsBinder.gridViewRect.localPosition = Vector3(-21,32.4,0)
        local itemCfg = Configuration.item_config[self.curSelectDecoratId]
       --[[ uiElemsBinder.scrollbarRect.sizeDelta = Vector2.New(20,561.05)
        uiElemsBinder.scrollbarRect.localPosition = Vector3(480.1086,313.8,0)]]
        uiElemsBinder.prebtn:SetActive(true)
        local isRand = self:GetIsRandFlag(self.curDecoratData)
        uiElemsBinder.radomSelectBtn:SetActive(isRand)
        uiElemsBinder.radomBg:SetActive(self.curDecoratData.IsRand)
        uiElemsBinder.trueBg:SetActive(not self.curDecoratData.IsRand)

        if self.curDecoratData.Category == EnumDefine.Category.Title then
            if not self.titleHaveListData then
                local titleHaveListData = self.playerModel:GetTileHaveList()
                self.titleHaveListData = TableUtil.DeepCopy(titleHaveListData)
            end
            itemData = self.titleHaveListData
            --排序
            table.sort(itemData, TitleSortFun)
            uiElemsBinder.decoratNameText.text = self.playerModel:GetTileName(self.curSelectDecoratId)
        else
            itemData = self.bagpackModel:GetHaveItemByType(self.curDecoratData.ItemType)
            --排序
            table.sort(itemData, ItemSortFun)
            uiElemsBinder.decoratNameText.text = itemCfg.name
        end
    end

    --随机开关刷新
    if self.curDecoratData.IsRand or (self.curDecoratData.Category == EnumDefine.Category.Item and self.curDecoratData.Model)  then
        local itemCfg = Configuration.item_config[self.curSelectDecoratId]
        if itemCfg and itemCfg.type == EnumDefine.ItemType.RankBGM then
            uiElemsBinder.toggleBtn:SetActive(false)
            uiElemsBinder.bgmModelBtn.gameObject:SetActive(true)
            uiElemsBinder.bgmModelBtn.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignMain",self.hallDiyDesignModel:GetAudioPlayModelBtnImg(self.curDecoratData.Model))
        else
            uiElemsBinder.toggleBtn:SetActive(true)
            uiElemsBinder.bgmModelBtn.gameObject:SetActive(false)
        end
    else
        uiElemsBinder.toggleBtn:SetActive(true)
        uiElemsBinder.bgmModelBtn.gameObject:SetActive(false)
    end

    --全选按钮刷新
    local isRand = self:GetIsRandFlag(self.curDecoratData)
    if isRand then
        local curRandItemIDsNum = self:GetRandItemNum(self.curDecoratData)
        local allSelectFlag = curRandItemIDsNum >= #itemData
        self.curIsAllSelect = allSelectFlag
        uiElemsBinder.selected:SetActive(allSelectFlag)
    end
    self.curShowItemDatas = itemData
    if isRefershAnimator then
        --self:ClearAnimator()
        self:ActiveAnimator(#itemData)
    end
    local isTitleShow = self.curDecoratData.Category == EnumDefine.Category.Title
    uiElemsBinder.titleListRect.gameObject:SetActive(isTitleShow)
    uiElemsBinder.gridViewRect.gameObject:SetActive(not isTitleShow)
    if isTitleShow then
        self.titleListView:UpdateListData(itemData)
        if isRefershAnimator then
            self.titleListView:ScrollTo(1)
        end
    else
        self.listView:UpdateListData(itemData)
        if isRefershAnimator then
            self.listView:ScrollTo(1)
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.toggleBtn,self.OnClickToggleBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.prebtn,self.OnClickPrebtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.saveAndUsebtn,self.OnClickSaveAndUseBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.onlySavebtn,self.OnClickOnlySavebtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.radomSelectBtn,self.OnClickRadomSelectBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.bgmModelBtn.gameObject,self.OnClickBgmModelBtn)


    Event.AddSelfListener(self, NetEvt.useEquipSuit, self.OnSerVerAllClose)
    Event.AddSelfListener(self, NetEvt.editEquipSuit, self.OnSerVerClose)
    Event.AddSelfListener(self, NetEvt.userHomePage, self.OnSerVerAllClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnSerVerAllClose()
    --保存并且使用成功
    UIHelper.HideView(UIViewDef.DecoratDesign)
    self:Close()
end

function M:OnSerVerClose()
    --使用成功或
    self:Close()
end
--[[
function M:ForceReplaceSkinData()
    local roleList = self.playerModel:GetRoleInfo().roleList
    local needChangeIndex
    ---@type DecoratData
    local newDesignData
    local needChangeMap = {}
    for i,itemData in pairs(self.curDecoratDesignData.items) do
        if itemData.Category == EnumDefine.Category.Skin then
            newDesignData = itemData
            needChangeIndex = i
            for _,skinId in pairs(itemData.RandItemIDs) do
                local roleId = tonumber(string.sub(skinId,1,5))
                needChangeMap[roleId] = true
            end
            break
        end
    end

    for i,roleInfo in pairs(roleList)do
        if roleInfo.isOwn then
            if needChangeMap[roleInfo.roleID] then
                local roleId = newDesignData.ItemType
                if roleInfo.roleID == roleId then
                    newDesignData.ItemID = roleInfo.recentSkinId
                    newDesignData.Model = roleInfo.model
                end
                for n,itemID in pairs(newDesignData.RandItemIDs) do
                    local roleId = tonumber(string.sub(itemID,1,5))
                    if roleInfo.roleID == roleId then
                        local randItemID = roleInfo.recentSkinId
                        if roleInfo.recentSkinId == 0 then
                            randItemID = tonumber(roleInfo.roleID .. "00")
                        end
                        newDesignData.RandItemIDs[n] = randItemID
                    end
                end
                needChangeMap[roleInfo.roleID] = false
            end
        end
    end
    if self.curDecoratData.Category == EnumDefine.Category.Skin then
        self.curDecoratData = newDesignData
    end
    self.curDecoratDesignData.items[needChangeIndex] = newDesignData
end]]

function M:OnInitDesignItem(itemInfo)
    local item_info = itemInfo
    ---@type DesignItemBinder
    local elemsBinder = itemInfo.elemsBinder
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.clickGo, self.OnClickDesignItem, item_info)
    return item_info
end

---@param data DecoratData 装饰品数据
function M:OnUpdateDesignItem(item_info, data, data_idx)
    ---@type DesignItemBinder
    local uiElemsBinder = item_info.elemsBinder
    local itemId,roleId,skinId,model
    uiElemsBinder.audioFlag:SetActive(false)
    uiElemsBinder.icon.gameObject:SetActive(true)
    uiElemsBinder.avatarFrame.gameObject:SetActive(false)
    uiElemsBinder.titleRoot.gameObject:SetActive(false)
    if data.IsRand then
        uiElemsBinder.radomFlag:SetActive(true)
        uiElemsBinder.useText.text = i18NStr.DECORATION_PLAN_RANDOM_BTN
        uiElemsBinder.radomPoolNumText.text = self:GetRandItemNum(data)
        if data.Category == EnumDefine.Category.Skin then
            local randRoleInfo = data.RandSkinItems[1]
            roleId = randRoleInfo.roleId
            skinId = randRoleInfo.skinId
            model = randRoleInfo.model
        else
            itemId = data.RandItemIDs[1] or data.ItemID
        end
    else
        uiElemsBinder.radomFlag:SetActive(false)
        if data.Category == EnumDefine.Category.Skin then
            roleId = data.ItemType
            skinId = data.ItemID
            model = data.Model
        else
            itemId = data.ItemID
        end
    end
    if data.ItemType == EnumDefine.ItemType.RankBGM and data.Model > 0 then
        itemId = data.RandItemIDs[1] or data.ItemID
    end
    if data.Category == EnumDefine.Category.Skin then
        uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        uiElemsBinder.icon.sprite = UIHelper.LoadHeadSimple(roleId, skinId,model, self.uiResLoaderCmptCache)
    elseif data.Category == EnumDefine.Category.Title then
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
        end
    end
    uiElemsBinder.selectFlag:SetActive(data_idx == self.curDecoratIndex)
    uiElemsBinder.icon:SetNativeSize()
end

function M:OnInitDecoratItem(itemGo)
    local item_info = {}
    ---@type DecoratItemBinder
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.clickGo, self.OnClickDecoratItem, item_info)
    return item_info
end

---@param data roleInfo|ItemInfo 物品ID
function M:OnUpdateDecoratItem(item_info, data, data_idx)
    ---@type DecoratItemBinder
    local uiElemsBinder  = item_info.elemsBinder
    local isRand = self.curDecoratData.IsRand
    uiElemsBinder.flagImg.gameObject:SetActive(false)
    if uiElemsBinder.audioFlagGo then
        uiElemsBinder.audioFlagGo:SetActive(false)
    end
    uiElemsBinder.icon.gameObject:SetActive(true)
    if uiElemsBinder.avatarFrame then
        uiElemsBinder.avatarFrame.gameObject:SetActive(false)
    end
    if uiElemsBinder.titleRoot then
        uiElemsBinder.titleRoot.gameObject:SetActive(false)
    end
    if data.roleId ~= nil then
        if 10024 == data.roleId then
            local a = 1
        end
        --皮肤
        uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        uiElemsBinder.icon.sprite = UIHelper.LoadHeadSimple(data.roleId, data.skinId,data.model, self.uiResLoaderCmptCache)

        if isRand then
            uiElemsBinder.radomSelect:SetActive(true)
            uiElemsBinder.selected:SetActive(self:IsNeedSelect(self.curDecoratData,data.skinId,data.roleId,data.model))
        else
            uiElemsBinder.radomSelect:SetActive(false)
        end
        if 10024 == data.roleId then
            uiElemsBinder.selectFlag:SetActive(self.curSelectDecoratId == data.roleId and self.curSelectSkinId == data.skinId)
        else
            uiElemsBinder.selectFlag:SetActive(self.curSelectDecoratId == data.roleId and self.curSelectSkinId == data.skinId and self.curSelectModel == data.model)
        end
    elseif data.titleID ~= nil then
        if uiElemsBinder.titleRoot then
            uiElemsBinder.icon.gameObject:SetActive(false)
            uiElemsBinder.titleRoot.gameObject:SetActive(true)
            CommonHelper.LoadTitle(uiElemsBinder.titleRoot,data.itemID,self.uiResLoaderCmptCache)
        else
            uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(data.itemID)
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        end

        if isRand then
            uiElemsBinder.radomSelect:SetActive(true)
            uiElemsBinder.selected:SetActive(self:IsNeedSelect(self.curDecoratData,data.itemID))
        else
            uiElemsBinder.radomSelect:SetActive(false)
        end
        uiElemsBinder.selectFlag:SetActive(self.curSelectDecoratId == data.itemID)
    else
        local item_type = data.itemType
        if item_type == EnumDefine.ItemType.Tablecloth then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect or item_type == EnumDefine.ItemType.MingpaiEff then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.98, 0.98, 0.98)
        elseif item_type == EnumDefine.ItemType.TableEdge then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.75, 0.75, 0.75)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.98, 0.98, 0.98)
        else
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end
        if item_type == EnumDefine.ItemType.AvatarFrame then
            uiElemsBinder.icon.gameObject:SetActive(false)
            uiElemsBinder.avatarFrame.gameObject:SetActive(true)
            CommonHelper.SetAvatarFrame(data.itemID, uiElemsBinder.avatarFrame.transform)
        else
            --装饰品
            local item_cfg = Configuration.item_config[data.itemID]
            uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        end

        --装饰品中对局BGM特殊处理，还有个播放模式的区别，Model- 0.单曲循环 1.顺序播放 2.随机播放
        if item_type == EnumDefine.ItemType.RankBGM and self.curDecoratData.Model > 0 then
            isRand = true
            if self.curDecoratData.Model == 1 then
                local index
                for i=1,#self.curDecoratData.RandItemIDs do
                    local selectItemId = self.curDecoratData.RandItemIDs[i]
                    if selectItemId == data.itemID then
                        index = i
                        break
                    end
                end
                if index then
                    uiElemsBinder.audioFlagGo:SetActive(true)
                    uiElemsBinder.audioFlagIndexText.text = index
                else
                    uiElemsBinder.audioFlagGo:SetActive(false)
                end
            else
                uiElemsBinder.audioFlagGo:SetActive(false)
            end
        else
            if uiElemsBinder.audioFlagGo then
                uiElemsBinder.audioFlagGo:SetActive(false)
            end
        end
        if isRand then
            uiElemsBinder.radomSelect:SetActive(true)
            uiElemsBinder.selected:SetActive(self:IsNeedSelect(self.curDecoratData,data.itemID))
        else
            uiElemsBinder.radomSelect:SetActive(false)
        end
        uiElemsBinder.selectFlag:SetActive(self.curSelectDecoratId == data.itemID)
    end
    uiElemsBinder.icon:SetNativeSize()
    if self.isShowAnimator then
        uiElemsBinder.itemGo:SetActive(false)
        self.timerTable:Append(function()
            uiElemsBinder.itemGo:SetActive(true)
            uiElemsBinder.animator:Play("TitleItem",0,0)
        end,space * item_info.data_idx,1)
    else
        uiElemsBinder.itemGo:SetActive(true)
    end
end

function M:CheckDesignData()
    if self.curDecoratDesignData == nil then
        return
    end
    if #self.curDecoratDesignData.items < 13 then
        logError("Design quantity worng < 13 :")
        return
    end
    local cacheKeyMap = {}
    for i,itemData in pairs(self.curDecoratDesignData.items) do
        if itemData.ItemType and cacheKeyMap[itemData.ItemType] then
            logError("key is repeat!! :"..itemData.ItemType)
            return
        else
            cacheKeyMap[itemData.ItemType] = true
        end
    end
end

function M:OnClickDecoratItem(go,item_info)
    self.curSelectDecoratId = item_info.data.roleId or item_info.data.itemID
    self.curSelectSkinId = item_info.data.skinId
    self.curSelectModel = item_info.data.model
    self.curSelectRoleName = item_info.data.roleId and item_info.data.name
    local changeData = {}
    if item_info.data.roleId then
        changeData.changeSkinId = item_info.data.skinId
        changeData.changeRoleId = item_info.data.roleId
        changeData.changeModel = item_info.data.model
    else
        changeData.changeItemId = item_info.data.itemID
    end
    self.isShowAnimator = false
    self:ChangeCurRadomPool(changeData)
    self:OnRefershView()
    self:CheckDesignData()
end

function M:OnClickDesignItem(go,item_info)
    if self.curDecoratIndex == item_info.data_idx then
        return
    end
    self.curIsAllSelect = false
    self.curDecoratIndex = item_info.data_idx
    self.curDecoratData = item_info.data
    if item_info.data.Category == EnumDefine.Category.Skin then
        self.curSelectDecoratId = item_info.data.ItemType
        self.curSelectSkinId = item_info.data.ItemID
        self.curSelectModel = item_info.data.Model
    else
        self.curSelectDecoratId = item_info.data.ItemID
    end
    self:OnRefershView(true)
    self:CheckDesignData()
end

function M:OnClickToggleBtn()
    self.curDecoratData.IsRand = not self.curDecoratData.IsRand
    self:OnRefershView()
end

function M:GetCurRedayChangeData()
    return self.curDecoratDesignData.items[self.curDecoratIndex]
end

--改变了curDecoratData的值后更新一下当前界面缓存的方案数据
function M:UpdataSignData()
    self.curDecoratDesignData.items[self.curDecoratIndex] = self.curDecoratData
end

function M:OnClickPrebtn()
    local itemID = self.curSelectDecoratId
    local item_cfg = Configuration.item_config[itemID]
    --local title_cfg = Configuration.title_config[itemID]
    if self.curDecoratData.Category == EnumDefine.Category.Title then
        --CommonHelper.ShowEquiPreview(30000,nil,nil,itemID)
        self:ShowEquiPreAll(itemID,true)
        return
    end

    if CommonHelper.IsAnyBGM(item_cfg.type) then
        CommonHelper.ShowEquiPreview(self.curSelectDecoratId)
    else
        self:ShowEquiPreAll(itemID)
        --CommonHelper.ShowEquiPreview(itemID,nil,true)
    end
end


function M:ShowEquiPreAll(itemID,isTitle)
    local cardId
    local cardFaceId
    local lizhiId
    local lizhiEffId
    local tableId
    local tableEdgeId
    local specialEffectId
    local avatarFrameId
    local handId
    local titleId
    local roleId
    local mingpaiEffId
    local preShowType --预览种类
    local TYPE = EnumDefine.ItemType
    for i,itemData in pairs(self.curDecoratDesignData.items) do
        if itemData.Category == EnumDefine.Category.Item then
            local item_type = itemData.ItemType
            local designId = itemData.ItemID
            if itemData.IsRand and itemData.RandItemIDs and #itemData.RandItemIDs > 0 then
                designId = itemData.RandItemIDs[1]
            end
            if item_type == TYPE.CardFace then
                cardFaceId = designId
            elseif item_type == TYPE.CardBack then
                cardId = designId
            elseif item_type == TYPE.RiichiStick then
                lizhiId = designId
            elseif item_type == TYPE.LiZhiEffect then
                lizhiEffId = designId
            elseif item_type == TYPE.Tablecloth then
                tableId = designId
            elseif item_type == TYPE.TableEdge then
                tableEdgeId = designId
            elseif item_type == TYPE.SpecialEffect then
                specialEffectId = designId
            elseif item_type == TYPE.AvatarFrame then
                avatarFrameId = designId
            elseif item_type == TYPE.TableHand then
                handId = designId
            elseif item_type == TYPE.MingpaiEff then
                mingpaiEffId = designId
            end
        elseif itemData.Category == EnumDefine.Category.Title then
            titleId = itemData.ItemID
            if itemData.IsRand and  itemData.RandItemIDs and #itemData.RandItemIDs > 0 then
                titleId = itemData.RandItemIDs[1]
            end
        elseif itemData.Category == EnumDefine.Category.Skin then
            roleId = itemData.ItemType
            if itemData.IsRand and  itemData.RandSkinItems and #itemData.RandSkinItems > 0 then
                roleId = itemData.RandSkinItems[1].roleId
            end
        end
    end
    if isTitle then
        titleId = itemID
        preShowType = -1
    else
        local itemCfg = Configuration.item_config[itemID]
        preShowType = itemCfg.type
        local item_type = itemCfg.type
        if item_type == TYPE.CardFace then
            cardFaceId = itemID
        elseif item_type == TYPE.CardBack then
            cardId = itemID
        elseif item_type == TYPE.RiichiStick then
            lizhiId = itemID
        elseif item_type == TYPE.LiZhiEffect then
            lizhiEffId = itemID
        elseif item_type == TYPE.Tablecloth then
            tableId = itemID
        elseif item_type == TYPE.TableEdge then
            tableEdgeId = itemID
        elseif item_type == TYPE.SpecialEffect then
            specialEffectId = itemID
        elseif item_type == TYPE.AvatarFrame then
            avatarFrameId = itemID
        elseif item_type == TYPE.TableHand then
            handId = itemID
        elseif item_type == TYPE.MingpaiEff then
            mingpaiEffId = itemID
        end
    end
    if 39001 == handId then --手在预览的时候还要特殊处理
        handId = nil
    end

    ---@type EquipPreParam
    local param = {}
    param.cardId = cardId
    param.cardFaceId = cardFaceId
    param.lizhiId = lizhiId
    param.lizhiEffId = lizhiEffId
    param.tableId = tableId
    param.tableEdgeId = tableEdgeId
    param.specialEffectId = specialEffectId
    param.avatarFrameId = avatarFrameId
    param.mingpaiEffId = mingpaiEffId
    param.handId = handId
    param.titleId = titleId
    param.roleId = roleId
    param.preShowType = preShowType

    local resourceLoaderModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
    local edge_cfg = Configuration.item_config[tableEdgeId]
    local res_cfg_list = {}
    if edge_cfg then
        table.insert(res_cfg_list,edge_cfg)
    end
    local tc_cfg = Configuration.item_config[tableId]
    if tc_cfg then
        table.insert(res_cfg_list,tc_cfg)
    end

    if resourceLoaderModel:CheckResNeedLoadByItemList(res_cfg_list,function(success)
        if success then
            UIHelper.ShowView(UIViewDef.TableEquipPreviewAll,param,true)
        end
    end,true) then
        return
    end
    UIHelper.ShowView(UIViewDef.TableEquipPreviewAll,param,true)
end

function M:OnClickSaveAndUseBtn()
    CommonHelper.GameFlowLog("decoration_plan_edit_saveuse")
    self:ChangeDataStyle()
    self.decoratDesignModel:useEquipSuit(self.curDecoratDesignData.id,self.curDecoratDesignData.name,self.curDecoratDesignData.items)
end

function M:OnClickOnlySavebtn()
    CommonHelper.GameFlowLog("decoration_plan_edit_save")
    self:ChangeDataStyle()
    self.decoratDesignModel:editEquipSuit(self.curDecoratDesignData.id,self.curDecoratDesignData.name,self.curDecoratDesignData.items)
end

--统一规整数据格式
function M:ChangeDataStyle()
    ---@param data DecoratData
    for i,data in pairs(self.curDecoratDesignData.items) do
        local isRand = self:GetIsRandFlag(data)
        if isRand then
            --[[local isFind = false
            for i,v in pairs(data.RandItemIDs or {}) do
                if data.ItemID == v then
                    isFind = true
                    break
                end
            end]]
            if data.Category == EnumDefine.Category.Skin then
                --钰烛强制model为0
                for _,roleData in pairs(data.RandSkinItems) do
                    if roleData.roleId == 10024 then
                        roleData.model = 0
                    end
                end
                local randRoleInfo = data.RandSkinItems[1]
                data.ItemID = randRoleInfo.skinId
                data.ItemType = randRoleInfo.roleId
                data.Model = randRoleInfo.model
            else
                data.ItemID = data.RandItemIDs[1]
            end
        else
            if data.Category == EnumDefine.Category.Skin then
                local randRoleListInfo = {}
                ---@type SkinItem
                local randRoleInfo = {}
                randRoleInfo.skinId = data.ItemID
                randRoleInfo.roleId = data.ItemType
                --钰烛强制model为0
                if data.ItemType == 10024 then
                    randRoleInfo.model = 0
                else
                    randRoleInfo.model = data.Model
                end
                table.insert(randRoleListInfo,randRoleInfo)
                data.RandSkinItems = randRoleListInfo
            else
                local itemIDs = {}
                table.insert(itemIDs,data.ItemID)
                data.RandItemIDs = itemIDs
            end
        end
    end
end

function M:OnClickBgmModelBtn()
    local bgmModel = self.curDecoratData.Model
    bgmModel = bgmModel + 1
    if bgmModel > 2 then
        bgmModel = 0
    end
    self.curDecoratData.Model = bgmModel
    self.curDecoratData.RandItemIDs = {self.curDecoratData.ItemID}
    self.uiElemsBinder.bgmModelBtn.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DecoratDesignMain",self.hallDiyDesignModel:GetAudioPlayModelBtnImg(self.curDecoratData.Model))
    self:OnRefershView()
    CommonHelper.ShowTips(i18NStr["Lobby_Custom_Music_Mode"..(bgmModel+1)])
    CommonHelper.GameFlowLog("decoration_plan_edit_bgm_mode", bgmModel+1)
end

function M:OnClickRadomSelectBtn()
    local isRand = self:GetIsRandFlag(self.curDecoratData)
    if not isRand then
        logError("指定状态下不能点击全选按钮！")
        return
    end
    self.curIsAllSelect = not self.curIsAllSelect
    local ids = {}
    local newRandSkinItemDatas = {}
    if self.curDecoratData.Category == EnumDefine.Category.Skin then
        if self.curIsAllSelect then
            for i,v in pairs(self.curShowItemDatas) do
                ---@type SkinItem
                local skinItemInfo = {}
                skinItemInfo.roleId = v.roleId
                skinItemInfo.skinId = v.skinId
                skinItemInfo.model = v.model
                table.insert(newRandSkinItemDatas,skinItemInfo)
            end
        else
            local remainRoleItemInfo
            for i,v in pairs(self.curShowItemDatas) do
                if v.roleId == self.curDecoratData.ItemType and v.skinId == self.curDecoratData.ItemID then
                    remainRoleItemInfo = v
                    break
                end
            end
            if remainRoleItemInfo == nil then
                logError("remainRoleItemInfo is nil!!!!")
            end
            ---@type SkinItem
            local skinItemInfo = {}
            skinItemInfo.roleId = remainRoleItemInfo.roleId
            skinItemInfo.skinId = remainRoleItemInfo.skinId
            skinItemInfo.model = remainRoleItemInfo.model
            table.insert(newRandSkinItemDatas,skinItemInfo)
        end
        self.curDecoratData.RandSkinItems = newRandSkinItemDatas
    else
        if self.curIsAllSelect then
            for i,v in pairs(self.curShowItemDatas) do
                table.insert(ids,v.itemID)
            end
        else
            table.insert(ids,self.curSelectDecoratId)
        end
        self.curDecoratData.RandItemIDs = ids
    end

    self:OnRefershView()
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

function M:GetIsRandFlag(decoratData)
    local isRand = decoratData.IsRand
    if decoratData.ItemType == EnumDefine.ItemType.RankBGM and decoratData.Model > 0 then
        isRand = true
    end
    return isRand
end

function M:ChangeCurRadomPool(changeData)
    local isRand = self:GetIsRandFlag(self.curDecoratData)
    if isRand then
        local isFind = false
        local findIndex
        if changeData.changeRoleId then
            for i,v in pairs(self.curDecoratData.RandSkinItems) do
                if v.skinId == changeData.changeSkinId and v.roleId == changeData.changeRoleId and v.model == changeData.changeModel then
                    isFind = true
                    findIndex = i
                    break
                end
            end
            --如果这是随机池最后一个了，那就不反应
            if isFind and #self.curDecoratData.RandSkinItems <= 1 then
                return false
            end
            if isFind then
                table.remove(self.curDecoratData.RandSkinItems,findIndex)
            else
                ---@type SkinItem
                local skinItemData = {}
                skinItemData.roleId = changeData.changeRoleId
                skinItemData.skinId = changeData.changeSkinId
                skinItemData.model = changeData.changeModel
                table.insert(self.curDecoratData.RandSkinItems,skinItemData)
            end
            --[[table.sort(self.curDecoratData.RandItemIDs,function(a, b)
                return a < b
            end)]]
            self.curDecoratData.ItemID = changeData.changeSkinId
            self.curDecoratData.ItemType = changeData.changeRoleId
            self.curDecoratData.Model = changeData.changeModel
        else
            for i,id in pairs(self.curDecoratData.RandItemIDs) do
                if id == changeData.changeItemId then
                    isFind = true
                    findIndex = i
                    break
                end
            end
            --如果这是随机池最后一个了，那就不反应
            if isFind and #self.curDecoratData.RandItemIDs <= 1 then
                return false
            end
            if isFind then
                table.remove(self.curDecoratData.RandItemIDs,findIndex)
            else
                table.insert(self.curDecoratData.RandItemIDs,changeData.changeItemId)
            end
           --[[ table.sort(self.curDecoratData.RandItemIDs,function(a, b)
                return a < b
            end)]]
            self.curDecoratData.ItemID = changeData.changeItemId
        end
        return true
    else
        if changeData.changeRoleId then
            self.curDecoratData.ItemID = changeData.changeSkinId
            self.curDecoratData.ItemType = changeData.changeRoleId
            self.curDecoratData.Model = changeData.changeModel
        else
            self.curDecoratData.ItemID = changeData.changeItemId
        end
    end
end

---@param curDecoratData DecoratData
function M:IsNeedSelect(curDecoratData,itemId,roleId,model)
    if curDecoratData.Category == EnumDefine.Category.Skin then
        local itemIds = {}
        for i,v in pairs(curDecoratData.RandSkinItems) do
            if 10024 == roleId then
                if v.skinId == itemId and roleId == v.roleId then
                    return true
                end
            else
                if v.skinId == itemId and roleId == v.roleId and model == v.model then
                    return true
                end
            end
        end
    else
        local itemIds = curDecoratData.RandItemIDs
        for i,v in pairs(itemIds) do
            if v == itemId then
                return true
            end
        end
    end
    return false
end

function M:IsNeedShowTips()
    for i,itemData in pairs(self.curDecoratDesignData.items) do
        local orignData = self:GetOrignDataByType(itemData)
        if itemData.Category == EnumDefine.Category.Skin then
            if itemData.ItemID ~= orignData.ItemID or itemData.ItemType ~= orignData.ItemType or itemData.Model ~= orignData.Model or itemData.IsRand ~= orignData.IsRand then
                return true
            end
            if itemData.IsRand and #itemData.RandSkinItems ~= #orignData.RandSkinItems then
                return true
            end
        else
            if itemData.ItemID ~= orignData.ItemID or itemData.IsRand ~= orignData.IsRand or itemData.Model ~= orignData.Model then
                return true
            end
            if itemData.IsRand and #itemData.RandItemIDs ~= #orignData.RandItemIDs then
                return true
            end
        end
    end
    return false
end

function M:GetOrignDataByType(itemData)
    ---@param designData DecoratData
    for i,designData in pairs(self.orignDecoratDesignItems) do
        if itemData.Category == EnumDefine.Category.Skin then
            if designData.Category == EnumDefine.Category.Skin then
                return designData
            end
        else
            if designData.ItemType == itemData.ItemType then
                return designData
            end
        end
    end
end

function M:ActiveAnimator(num)
    if num > 36 then
        num = 36
    end
    self.isShowAnimator = true
    self.timerTable:Clear()
    self.timerTable:Append(function()
        self.isShowAnimator = false
    end,space * num,1)
end

function M:ClearAnimator()
    if self.timerTable then
        self.timerTable:Clear()
    end
    self.isShowAnimator = false
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("decoration_plan_edit_exit")
    if self:IsNeedShowTips() then
        UIHelper.ShowView(UIViewDef.CommonConfirm,i18NStr.DECORATION_PLAN_QUIT_TIPS,function()
            --确定
            self:Close()
        end,function()
            --取消
        end)
        return
    end
    self:Close()
end

function M:OnClose()
    self.curDecoratData = nil
    self.curDesignId = nil
    self.curDecoratIndex = nil
    self.curIsAllSelect = false
    self.curDecoratDesignData = nil
    self.curShowItemDatas = {}
    self.curSelectRoleName = nil
    self.titleHaveListData = nil
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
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
