--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView/Common/SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"

local M = class(UIViewBase)
local MAX_SELECT_SKIN_COUNT = 2
local SELECT_FULL_TIP = "您已选定两款造型(缺少多语言)"

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DrawFourFiveChooseRoleViewBinder
---@field roleNameTitle UnityEngine.UI.Text
---@field tipDesc UnityEngine.UI.Text
---@field certainRoleDesc UnityEngine.UI.Text
---@field certainRoleButton UnityEngine.GameObject
---@field roleDesc UnityEngine.UI.Text
---@field roleRate UnityEngine.UI.Text
---@field decorName UnityEngine.UI.Text
---@field decorRate UnityEngine.UI.Text
---@field toolName UnityEngine.UI.Text
---@field toolRate UnityEngine.UI.Text
---@field empty UnityEngine.GameObject
---@field selecttips UnityEngine.UI.Text
---@field outfitButton UnityEngine.GameObject
---@field infoDesc UnityEngine.UI.Image
---@field checkRoleButton UnityEngine.GameObject
---@field checkRoleDesc UnityEngine.UI.Text
---@field animationButton UnityEngine.GameObject
---@field animationDesc UnityEngine.UI.Image
---@field live2dButton UnityEngine.GameObject
---@field on UnityEngine.GameObject
---@field off UnityEngine.GameObject
---@field roleName UnityEngine.UI.Text
---@field roleCV UnityEngine.UI.Text
---@field normalSkinName UnityEngine.UI.Text
---@field skinName UnityEngine.UI.Text
---@field ylButton UnityEngine.GameObject
---@field ylTips UnityEngine.UI.Text
---@field role UnityEngine.UI.Image
---@field closeBtn UnityEngine.GameObject
---@field title UnityEngine.UI.Text
---@field lBNode UnityEngine.GameObject
---@field leftNode UnityEngine.GameObject
---@field certainSkinButton UnityEngine.GameObject
---@field certainSkinDesc UnityEngine.UI.Text
---@field roleTitle UnityEngine.UI.Text
---@field roleView UnityEngine.GameObject
---@field skinView UnityEngine.GameObject
---@field roleViewcontent UnityEngine.RectTransform
---@field roleItem UnityEngine.GameObject
---@field skinViewcontent UnityEngine.RectTransform
---@field skinItem UnityEngine.GameObject
---@field skinAvatarcontent UnityEngine.RectTransform
---@field skinAvatarItem UnityEngine.GameObject
---@field defaultAvatar UnityEngine.UI.Image
---@field defaultRole UnityEngine.GameObject
---@field defaultSkinSelect UnityEngine.GameObject
---@field roleNode UnityEngine.RectTransform
---@field roleObj UnityEngine.GameObject
---@field tipsButton UnityEngine.GameObject
---@field roleDisable UnityEngine.GameObject
---@field skinDisable UnityEngine.GameObject
---@field sp UnityEngine.GameObject
---@field priceDesc UnityEngine.UI.Text
---@field priceTxt UnityEngine.UI.Text
---@field priceBg UnityEngine.GameObject
---@field ownedSkinDesc UnityEngine.UI.Text
---@field ownedDesc UnityEngine.UI.Text
---@field skinNameLay UnityEngine.GameObject
---@field sellingDesc UnityEngine.UI.Text
---@field selling UnityEngine.GameObject
---@field skinSellTime UnityEngine.UI.Text
---@field unOwned UnityEngine.UI.Text
---@field skinTop UnityEngine.GameObject
---@field roleTop UnityEngine.GameObject
---@field skinTitle UnityEngine.UI.Text
---@field skinHelp UnityEngine.GameObject
---@field camUpDesc UnityEngine.UI.Text
---@field skinUpDesc UnityEngine.UI.Text
---@field closeSkinTips UnityEngine.GameObject
---@field skinTipContent UnityEngine.UI.Text
---@field fullTips UnityEngine.GameObject
---@field twoCertainButton UnityEngine.GameObject
---@field roleDisable UnityEngine.GameObject
---@field certainDesc UnityEngine.UI.Text
---@field xz_Text UnityEngine.UI.Text
---@field specificSelect UnityEngine.GameObject
---@field cancelCertainButton UnityEngine.GameObject
---@field roleDisablecc UnityEngine.GameObject
---@field connectedjs UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type DrawFourFiveChooseRoleViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.prefabLoader = PrefabLoader.new()
    self.role_list_view = SimpleListView.new(self.uiElemsBinder.roleViewcontent, self.uiElemsBinder.roleItem, self.OnInitRoleHead, self.OnUpdateRoleHead, self)
    self.skin_list_view = SimpleListView.new(self.uiElemsBinder.skinAvatarcontent, self.uiElemsBinder.skinAvatarItem, self.OnInitSkinHead, self.OnUpdateSkinHead, self)
end

function M:OnShow(activityId)
    self.activityId = activityId or self:GetActivityId()
    self.roleListInfo = {}
    self.skinListByRole = {}
    self.skinDataMap = {}
    self.selectedSkinIds = {}
    self.selectedSkinMap = {}
    self.curSelectRoleId = nil
    self.curSelectSKinId = nil
    self.curSelectSkinData = nil
    self.curShowSpine = nil
    self.roleGo = nil
    self.hasManualSelectSkin = false
    self.isShowLive2D = csharp.CryptoPrefs.GetInt("new_option_skin_show_live2d", 0)
    --self:RefreshSelectState()
    self.shopModel:dualSkinGetChooseList(self.activityId)
end

function M:GetActivityId()
    local pack = self.activityModel and self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.FourFiveSelectedSkin)
    return pack and pack.optionalSkin and pack.optionalSkin.activityId
end

function M:InitSelectedSkinsFromPack()
    local pack = self.activityModel and self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.FourFiveSelectedSkin)
    local optionalSkin = pack and pack.optionalSkin
    local skins = optionalSkin and (optionalSkin.chooseSkins or optionalSkin.chooseSkinList or optionalSkin.skinIds)
    if skins == nil and optionalSkin and optionalSkin.chooseSkin then
        skins = { optionalSkin.chooseSkin }
    end
    for _, skinId in ipairs(skins or {}) do
        self:AddSelectedSkin(skinId, true)
    end
end

function M:AddSelectedSkin(skinId, silent)
    if skinId == nil or self.selectedSkinMap[skinId] == true then
        return true
    end
    if #self.selectedSkinIds >= MAX_SELECT_SKIN_COUNT then
        if not silent then
            CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_outfit_select_full or SELECT_FULL_TIP)
        end
        return false
    end
    self.selectedSkinMap[skinId] = true
    table.insert(self.selectedSkinIds, skinId)
    return true
end

function M:RemoveSelectedSkin(skinId)
    if skinId == nil or self.selectedSkinMap[skinId] ~= true then
        return false
    end
    self.selectedSkinMap[skinId] = nil
    for i = #self.selectedSkinIds, 1, -1 do
        if self.selectedSkinIds[i] == skinId then
            table.remove(self.selectedSkinIds, i)
            break
        end
    end
    return true
end

function M:IsSkinAvailable(data)
    return data ~= nil and data.isOwn ~= true and data.isSelling ~= true
end

function M:SetBinderActive(binder, active)
    if binder == nil then
        return
    end
    local hasGo, go = pcall(function()
        return binder.gameObject
    end)
    if hasGo and go ~= nil then
        go:SetActive(active)
        return
    end
    pcall(function()
        binder:SetActive(active)
    end)
end

function M:GetRoleAvailableSkinCount(roleId)
    local count = 0
    for _, skinData in ipairs(self.skinListByRole[roleId] or {}) do
        if self:IsSkinAvailable(skinData) then
            count = count + 1
        end
    end
    return count
end

function M:OnInitEvent()
    local ui = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, ui.closeBtn, self.OnClickClose)
    if ui.twoCertainButton then
        UITools.AddSelfClickHandle(self, ui.twoCertainButton, self.OnClickCertain)
    end
    if ui.certainRoleButton then
        UITools.AddSelfClickHandle(self, ui.certainRoleButton, self.OnClickSelectSkin)
    end
    if ui.cancelCertainButton then
        UITools.AddSelfClickHandle(self, ui.cancelCertainButton, self.OnClickCancelSelectSkin)
    end
    if ui.tipsButton then
        UITools.AddSelfClickHandle(self, ui.tipsButton, self.OnClickTipsButton)
    end
    if ui.skinHelp then
        UITools.AddSelfClickHandle(self, ui.skinHelp, self.OnClickSkinHelp)
    end
    if ui.ylButton then
        UITools.AddSelfClickHandle(self, ui.ylButton, self.OnClickSkinHelp)
    end
    if ui.checkRoleButton then
        UITools.AddSelfClickHandle(self, ui.checkRoleButton, self.OnClickCheckRole)
    end
    if ui.outfitButton then
        UITools.AddSelfClickHandle(self, ui.outfitButton, self.OnClickOutfit)
    end
    if ui.animationButton then
        UITools.AddSelfClickHandle(self, ui.animationButton, self.OnClickAnimation)
    end
    if ui.live2dButton then
        UITools.AddSelfClickHandle(self, ui.live2dButton, self.OnClickLive2D)
    end
    if ui.defaultRole then
        UITools.AddSelfClickHandle(self, ui.defaultRole, self.OnSelectDefaultSkin)
    end
    Event.AddSelfListener(self, NetEvt.dualSkinGetChooseList, self.OnGetSkinList)
    Event.AddSelfListener(self, NetEvt.dualSkinStart, self.OnDualSkinChanged)
    Event.AddSelfListener(self, NetEvt.dualSkinChoose, self.OnDualSkinChanged)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnGetSkinList(data, req_data)
    self:BuildRoleAndSkinList(self.shopModel:GetDualListSkins() or {})
    self:RefreshListInfo()
    self:RefreshRoleInfo()
    self:RefreshSelectState()
end

function M:BuildRoleAndSkinList(skinList)
    self.roleListInfo = {}
    self.skinListByRole = {}
    self.skinDataMap = {}
    local roleMap = {}
    for _, data in ipairs(skinList or {}) do
        local skinId = data.skinId or data.skinID
        local skinCfg = skinId and Configuration.role_skin_config[skinId]
        local roleId = data.roleId or (skinCfg and skinCfg.role_id)
        if roleId and skinId then
            data.roleId = roleId
            data.skinId = skinId
            self.skinDataMap[skinId] = data
            if self.skinListByRole[roleId] == nil then
                self.skinListByRole[roleId] = {}
            end
            table.insert(self.skinListByRole[roleId], data)
            if roleMap[roleId] == nil then
                roleMap[roleId] = {
                    roleId = roleId,
                    roleOwned = self.playerModel and self.playerModel:CheckRoleIsOwn(roleId) or data.roleOwned,
                }
                table.insert(self.roleListInfo, roleMap[roleId])
            end
        end
    end
    table.sort(self.roleListInfo, function(a, b)
        if a.roleOwned ~= b.roleOwned then
            return a.roleOwned == true
        end
        local skinCountA = self:GetRoleAvailableSkinCount(a.roleId)
        local skinCountB = self:GetRoleAvailableSkinCount(b.roleId)
        if skinCountA ~= skinCountB then
            return skinCountA > skinCountB
        end
        return a.roleId < b.roleId
    end)
    for _, list in pairs(self.skinListByRole) do
        table.sort(list, function(a, b)
            return (a.skinId or 0) < (b.skinId or 0)
        end)
    end
end

function M:OnInitRoleHead(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickRoleHead, item_info)
end

function M:OnUpdateRoleHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local roleId = data and data.roleId
    if elemsBinder.head and roleId then
        elemsBinder.head.sprite = UIHelper.LoadHeadSimple(roleId, 0, 0, self.uiResLoaderCmptCache)
    end
    self:SetBinderActive(elemsBinder.gray, false)
    self:SetBinderActive(elemsBinder.ownState, false)
    self:SetBinderActive(elemsBinder.unOwnState, data and data.roleOwned ~= true)
    self:SetBinderActive(elemsBinder.select, self.curSelectRoleId == roleId)
    self:SetBinderActive(elemsBinder.ups, false)
    self:SetBinderActive(elemsBinder.skinUp, false)
    self:SetBinderActive(elemsBinder.camUpDesc, false)
end

function M:RoleHasSelectedSkin(roleId)
    for _, skinData in ipairs(self.skinListByRole[roleId] or {}) do
        if self.selectedSkinMap[skinData.skinId] == true then
            return true
        end
    end
    return false
end

function M:OnClickRoleHead(go, item_info)
    local data = item_info.data
    if data == nil or data.roleId == nil then
        return
    end
    self.curSelectRoleId = data.roleId
    self.curSelectSKinId = nil
    self.curSelectSkinData = nil
    self.curShowSpine = nil
    self.hasManualSelectSkin = false
    self:RefreshListInfo()
    self:RefreshRoleInfo()
    self:ShowRole()
    self:RefreshSelectState()
end

function M:OnInitSkinHead(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickSkinHead, item_info)
end

function M:OnUpdateSkinHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local skinId = data and (data.skinId or data.skinID)
    local skinCfg = skinId and Configuration.role_skin_config[skinId]
    local roleId = data and data.roleId or (skinCfg and skinCfg.role_id)
    local isSelected = self.selectedSkinMap[skinId] == true
    local isFocus = skinId == self.curSelectSKinId
    local isOwn = data and data.isOwn == true
    local isUnavailable = self:IsSkinAvailable(data) ~= true
    if elemsBinder.avatar and roleId and skinId then
        elemsBinder.avatar.sprite = UIHelper.LoadHeadSimple(roleId, skinId, 0, self.uiResLoaderCmptCache)
    end
    self:SetBinderActive(elemsBinder.select, isFocus)
    self:SetBinderActive(elemsBinder.sp, skinCfg ~= nil and skinCfg.skin_level == 1)
    self:SetBinderActive(elemsBinder.gray, isUnavailable == true and isSelected ~= true)
    self:SetBinderActive(elemsBinder.ownState, isOwn == true and isSelected ~= true)
    self:SetBinderActive(elemsBinder.owned, isOwn == true and isSelected ~= true)
    self:SetBinderActive(elemsBinder.skinUp, isSelected == true)
end

function M:OnClickSkinHead(go, item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    self.curSelectSKinId = data.skinId or data.skinID
    self.curSelectSkinData = data
    self.curShowSpine = nil
    self.hasManualSelectSkin = true
    self:RefreshSkinListInfo()
    self:RefreshRoleDetail()
    self:ShowRole()
    self:RefreshSelectState()
    SoundManager.Play("btn_click", SoundType.UI)
end

function M:OnSelectDefaultSkin()
    -- 4.5周年自选造型只允许选择活动下发的造型，不提供默认皮肤选择。
end

function M:RefreshListInfo()
    if self.role_list_view then
        self.role_list_view:UpdateListData(self.roleListInfo or {})
    end
end

function M:RefreshRoleInfo()
    local hasRole = self.curSelectRoleId ~= nil
    local ui = self.uiElemsBinder
    ui.leftNode:SetActive(hasRole)
    ui.lBNode:SetActive(hasRole)
    ui.live2dButton:SetActive(hasRole)
    ui.empty:SetActive(not hasRole)
    --ui.skinTop:SetActive(false)

    if hasRole then
        self:RefreshRoleDetail()
        self:RefreshSkinListInfo()
        self:RefreshLive2DState()
    end
end

function M:RefreshRoleDetail()
    if self.curSelectRoleId == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.roleName.text = CommonHelper.GetRoleDefaultNickName(self.curSelectRoleId, 0)
    uiElemsBinder.roleCV.text = string.format("CV: %s", i18NStr["role_cv_name_" .. self.curSelectRoleId] or "")
    uiElemsBinder.defaultAvatar.sprite = UIHelper.LoadHeadSimple(self.curSelectRoleId, 0, 0, self.uiResLoaderCmptCache)
end

function M:RefreshSkinListInfo()
    if self.curSelectRoleId == nil then
        return
    end
    local skinId = self.curSelectSKinId
    local skinCfg = skinId and Configuration.role_skin_config[skinId]
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.skinNameLay:SetActive(skinId ~= nil)
    uiElemsBinder.sp:SetActive(skinCfg ~= nil and skinCfg.skin_level == 1)
    uiElemsBinder.skinName.text = skinId and i18NStr["skin_name_" .. skinId] or ""
    local showPrice = skinId ~= nil and self.curSelectSkinData ~= nil and self.curSelectSkinData.currencyNum ~= nil
    uiElemsBinder.priceBg:SetActive(showPrice)
    uiElemsBinder.priceTxt.text = showPrice and self.curSelectSkinData.currencyNum  or ""
    if self.skin_list_view then
        self.skin_list_view:UpdateListData(self.skinListByRole[self.curSelectRoleId] or {})
    end
end

function M:RefreshLive2DState()
    if self.uiElemsBinder.on then self.uiElemsBinder.on:SetActive(self.isShowLive2D == 1) end
    if self.uiElemsBinder.off then self.uiElemsBinder.off:SetActive(self.isShowLive2D == 0) end
    self:ShowRole()
end

function M:ShowRole()
    if self.curSelectRoleId == nil then
        return
    end
    if self.curSelectSKinId == nil then
        if self.roleGo ~= nil then
            FunctionUtil.destroy(self.roleGo)
            self.roleGo = nil
        end
        self.curShowSpine = nil
        if self.uiElemsBinder.roleNode then self.uiElemsBinder.roleNode.gameObject:SetActive(false) end
        if self.uiElemsBinder.roleObj then self.uiElemsBinder.roleObj:SetActive(true) end
        UIHelper.LoadRoleImg(self.curSelectRoleId, 0, 0, self.uiResLoaderCmptCache, self.uiElemsBinder.role, EnumDefine.ShowRolePanel.Role)
        return
    end
    local resName = CommonHelper.GetSpineResName(self.curSelectRoleId, self.curSelectSKinId, 0)
    if self.isShowLive2D == 1 and CommonHelper.CheckRoleSpineExist(resName) then
        if self.uiElemsBinder.roleNode then self.uiElemsBinder.roleNode.gameObject:SetActive(true) end
        if self.uiElemsBinder.roleObj then self.uiElemsBinder.roleObj:SetActive(false) end
        if self.curShowSpine == resName then
            return
        end
        if self.roleGo ~= nil then FunctionUtil.destroy(self.roleGo) end
        local prefab = self.prefabLoader:Load(EResType.Spine, resName)
        self.roleGo = FunctionUtil.newObject(prefab, self.uiElemsBinder.roleNode)
        self.curShowSpine = resName
    else
        if self.roleGo ~= nil then
            FunctionUtil.destroy(self.roleGo)
            self.roleGo = nil
        end
        self.curShowSpine = nil
        if self.uiElemsBinder.roleNode then self.uiElemsBinder.roleNode.gameObject:SetActive(false) end
        if self.uiElemsBinder.roleObj then self.uiElemsBinder.roleObj:SetActive(true) end
        UIHelper.LoadRoleImg(self.curSelectRoleId, self.curSelectSKinId, 0, self.uiResLoaderCmptCache, self.uiElemsBinder.role, EnumDefine.ShowRolePanel.Role)
    end
end

function M:OnClickSelectSkin()
    if self.curSelectRoleId == nil then
        CommonHelper.ShowTips(i18NStr.selfpick_oufit_step1_toast1 or i18NStr.selfpick_gacha_step2_toast1)
        return
    end
    if self.curSelectSKinId == nil or self.curSelectSkinData == nil then
        CommonHelper.ShowTips(i18NStr.selfpick_oufit_step1_toast2 or i18NStr.selfpick_gacha_step2_toast1)
        return
    end
    if self.selectedSkinMap[self.curSelectSKinId] == true then
        self:OnClickCancelSelectSkin()
        return
    end
    if self.curSelectSkinData.isOwn == true then
        CommonHelper.ShowTips(i18NStr.selfpick_oufit_step1_toast3 or i18NStr.selfpick_outfit_change_toast)
        return
    end
    if self.curSelectSkinData.isSelling == true then
        CommonHelper.ShowTips(i18NStr.selfpick_oufit_step1_toast4 or i18NStr.selfpick_outfit_change_toast)
        return
    end
    if #self.selectedSkinIds >= MAX_SELECT_SKIN_COUNT then
        CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_outfit_select_full or SELECT_FULL_TIP)
        return
    end
    if self:AddSelectedSkin(self.curSelectSKinId) then
        self:RefreshListInfo()
        self:RefreshSkinListInfo()
        self:RefreshSelectState()
    end
end

function M:OnClickCancelSelectSkin()
    if self:RemoveSelectedSkin(self.curSelectSKinId) then
        self.curSelectSKinId = nil
        self.curSelectSkinData = nil
        self.curShowSpine = nil
        self:RefreshListInfo()
        self:RefreshSkinListInfo()
        self:ShowRole()
        self:RefreshSelectState()
    end
end

function M:SetButtonInteractable(go, interactable)
    if go == nil then
        return
    end
    local gameObject = go.gameObject or go
    local button = gameObject:GetComponent("UnityEngine.UI.Button")
    if button == nil then
        button = gameObject:GetComponent("Button")
    end
    if button ~= nil then
        button.interactable = interactable
    end
end

function M:GetChildGameObject(parentGo, childName)
    if parentGo == nil then
        return nil
    end
    local gameObject = parentGo.gameObject or parentGo
    local child = gameObject.transform:Find(childName)
    return child and child.gameObject or nil
end

function M:RefreshSelectState()
    local count = #self.selectedSkinIds
    local desc = string.format("%s/%s", count, MAX_SELECT_SKIN_COUNT)
    local selectCountText = i18NStr.activity_45rd_selfpick_gacha_tip_select_count
    if selectCountText ~= nil then
        selectCountText = string.gsub(selectCountText, "s%%", "%%s")
        desc = string.format(selectCountText, count)
    end
    if self.uiElemsBinder.xz_Text then self.uiElemsBinder.xz_Text.text = desc end

    local hasRole = self.curSelectRoleId ~= nil
    local hasSkin = self.curSelectSKinId ~= nil and self.curSelectSkinData ~= nil
    local curSelected = hasSkin and self.selectedSkinMap[self.curSelectSKinId] == true
    local canSelect = hasRole and hasSkin and (not curSelected) and self:IsSkinAvailable(self.curSelectSkinData) and count < MAX_SELECT_SKIN_COUNT
    local canConfirm = count >= MAX_SELECT_SKIN_COUNT

    if self.uiElemsBinder.specificSelect then
        self.uiElemsBinder.specificSelect:SetActive(true)
    end
    if self.uiElemsBinder.certainRoleButton then
        self.uiElemsBinder.certainRoleButton:SetActive(curSelected ~= true)
    end
    if self.uiElemsBinder.cancelCertainButton then
        self.uiElemsBinder.cancelCertainButton:SetActive(curSelected == true)
    end

    local selectDisable = self:GetChildGameObject(self.uiElemsBinder.certainRoleButton, "roleDisable")
    if selectDisable then
        selectDisable:SetActive(not canSelect)
    end
    local confirmDisable = self:GetChildGameObject(self.uiElemsBinder.twoCertainButton, "roleDisable")
    if confirmDisable then
        confirmDisable:SetActive(not canConfirm)
    end
    if self.uiElemsBinder.roleDisablecc then
        self.uiElemsBinder.roleDisablecc:SetActive(false)
    end

    self:SetButtonInteractable(self.uiElemsBinder.certainRoleButton, true)
    self:SetButtonInteractable(self.uiElemsBinder.cancelCertainButton, true)
    self:SetButtonInteractable(self.uiElemsBinder.twoCertainButton, canConfirm)
end

function M:GetSelectedSkinDatas()
    local datas = {}
    for _, skinId in ipairs(self.selectedSkinIds or {}) do
        local data = self.skinDataMap and self.skinDataMap[skinId]
        if data ~= nil then
            table.insert(datas, data)
        end
    end
    return datas
end

function M:OnClickCertain()
    if #self.selectedSkinIds < MAX_SELECT_SKIN_COUNT then
        CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_outfit_toast1 or i18NStr.activity_45rd_selfpick_gacha_select_tip2)
        return
    end
    local selectedSkinIds = {}
    for _, skinId in ipairs(self.selectedSkinIds) do
        table.insert(selectedSkinIds, skinId)
    end
    --local activityId = self.activityId
    --local pack = self.activityModel and self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.FourFiveSelectedSkin)
    UIHelper.ShowView(UIViewDef.DrawFourFiveSelectSkin, self:GetSelectedSkinDatas())--[[, function()
        if pack and pack.optionalSkin and pack.optionalSkin.isStart == true then
            self.shopModel:dualSkinChoose(activityId, selectedSkinIds)
        else
            self.shopModel:dualSkinStart(activityId, 0, selectedSkinIds)
        end
    end, nil, "skin")]]
end

function M:OnDualSkinChanged(data, req_data)
    if self.activityId and req_data and req_data.id and req_data.id ~= self.activityId then
        return
    end
    self:Close()
    if self.activityModel then
        self.activityModel:specialBag()
    end
    local firstSkinId = req_data and (req_data.skinId or (req_data.skinIds and req_data.skinIds[1]))
    if firstSkinId then
        UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.skinFeatured, nil, nil, firstSkinId)
    end
end

function M:OnClickTipsButton()
    UIHelper.ShowView(UIViewDef.DrawFourFiveSelectedRuler, self.activityId)
end

function M:OnClickSkinHelp()
    UIHelper.ShowView(UIViewDef.DrawFourFiveSelectedRuler, self.activityId)
end

function M:OnClickCheckRole()
    if self.curSelectRoleId == nil or self.curSelectSKinId == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ShowRole, self.curSelectRoleId, self.curSelectSKinId)
end

function M:OnClickOutfit()
    if self.curSelectRoleId == nil or self.curSelectSKinId == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.RoleDes, nil, self.curSelectSKinId, self.curSelectRoleId, nil, nil, 0)
end

function M:OnClickAnimation()
    if self.curSelectRoleId == nil or self.curSelectSKinId == nil then
        return
    end
    CommonHelper.ShowSkillPreview(self.curSelectRoleId, self.curSelectSKinId, 0)
end

function M:OnClickLive2D()
    if self.curSelectRoleId == nil or self.curSelectSKinId == nil then
        return
    end
    self.isShowLive2D = self.isShowLive2D == 1 and 0 or 1
    csharp.CryptoPrefs.SetInt("new_option_skin_show_live2d", self.isShowLive2D)
    self:RefreshLive2DState()
    local resName = CommonHelper.GetSpineResName(self.curSelectRoleId, self.curSelectSKinId, 0)
    if self.isShowLive2D == 1 and CommonHelper.CheckRoleSpineExist(resName) == false then
        Event.Brocast(InternalEvt.load_preload_spine, {resName})
        CommonHelper.ShowTips(i18NStr.Resource_download_state_3)
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    SoundManager.StopAudioByType(SoundType.Voice)
    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
end

function M:OnDestroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    if self.uiElemsBinder.roleNameTitle then
        self.uiElemsBinder.roleNameTitle.text = i18NStr.selfpick_outfit_char_list or self.uiElemsBinder.roleNameTitle.text
    end
    if self.uiElemsBinder.title then
        self.uiElemsBinder.title.text = i18NStr.activity_45rd_selfpick_outfit_title or self.uiElemsBinder.title.text
    end
    if self.uiElemsBinder.tipDesc then
        self.uiElemsBinder.tipDesc.text = i18NStr.activity_45rd_selfpick_outfit_tip1 or self.uiElemsBinder.tipDesc.text
    end
    if self.uiElemsBinder.ylTips then
        self.uiElemsBinder.ylTips.text = i18NStr.activity_45rd_selfpick_outfit_subtitle or self.uiElemsBinder.ylTips.text
    end
    if self.uiElemsBinder.certainRoleDesc then
        self.uiElemsBinder.certainRoleDesc.text = i18NStr.selfpick_oufit_step2_btn or self.uiElemsBinder.certainRoleDesc.text
    end
    if self.uiElemsBinder.certainSkinDesc then
        self.uiElemsBinder.certainSkinDesc.text = i18NStr.selfpick_oufit_step2_btn or self.uiElemsBinder.certainSkinDesc.text
    end
end

return M