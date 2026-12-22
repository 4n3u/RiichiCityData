--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DrawFourFiveUpRoleViewBinder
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
---@field fullTips UnityEngine.GameObject
---@field closeSkinTips UnityEngine.GameObject
---@field skinTipContent UnityEngine.UI.Text
---@field fullTips UnityEngine.GameObject
---@field twoCertainButton UnityEngine.GameObject
---@field roleDisable UnityEngine.GameObject
---@field certainDesc UnityEngine.GameObject
---@field xz_Text UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type DrawFourFiveUpRoleViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

local SimpleListView = require "UIView/Common/SimpleListView"
local MAX_UP_ROLE_COUNT = 2
local MALE_PARENT_POOL = EnumDefine.CardPoolType.CommonMale

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.parentPoolId = nil
    self.poolId = EnumDefine.CardPoolType.FourFivethDoubleUP
    self.roleListInfo = nil
    self.roleDataMap = {}
    self.skinListCache = {}
    self.selectedRoleIds = {}
    self.selectedRoleMap = {}
    self.curSelectRoleId = nil
    self.curSelectSKinId = 0
    self.curSelectSkinData = nil
    self.curShowSpine = nil
    self.roleGo = nil
    self.hasManualSelectRole = false
    self.isShowLive2D = csharp.CryptoPrefs.GetInt("option_skin_show_live2d", 0)
    self.prefabLoader = PrefabLoader.new()
    self.role_list_view = SimpleListView.new(self.uiElemsBinder.roleViewcontent, self.uiElemsBinder.roleItem, self.OnInitRoleHead, self.OnUpdateRoleHead, self)
    self.skin_list_view = SimpleListView.new(self.uiElemsBinder.skinAvatarcontent, self.uiElemsBinder.skinAvatarItem, self.OnInitSkinHead, self.OnUpdateSkinHead, self)
end

function M:OnShow(parentPoolId, poolId)
    self.parentPoolId = parentPoolId
    self.poolId = poolId or EnumDefine.CardPoolType.FourFivethDoubleUP
    self.selectedRoleIds = {}
    self.selectedRoleMap = {}
    self.curSelectRoleId = nil
    self.curSelectSKinId = 0
    self.curSelectSkinData = nil
    self.curShowSpine = nil
    self.hasManualSelectRole = false
    self.roleListInfo = nil
    self.roleDataMap = {}
    self.isShowLive2D = csharp.CryptoPrefs.GetInt("option_skin_show_live2d", 0)
    self:InitSelectedRolesFromPool()
    self:RefreshStaticState()
    self:RefreshSelectState()
    self.shopModel:dualUpPoolGetUpList(self.poolId, self.parentPoolId)
end

function M:InitSelectedRolesFromPool()
    local poolData = self.shopModel:GetAimPool(self.poolId)
    if poolData == nil or poolData.isStart ~= true or poolData.ups == nil then
        return
    end

    for _, upData in ipairs(poolData.ups) do
        local roleId = self:GetRoleId(upData)
        if roleId ~= nil and self.selectedRoleMap[roleId] ~= true then
            table.insert(self.selectedRoleIds, roleId)
            self.selectedRoleMap[roleId] = true
            if self.curSelectRoleId == nil then
                self.curSelectRoleId = roleId
            end
        end
        if self.parentPoolId == nil and upData.parentPool ~= nil then
            self.parentPoolId = upData.parentPool
        end
    end
end

function M:RefreshStaticState()
    self.uiElemsBinder.roleView:SetActive(true)
    if self.uiElemsBinder.skinView then
        self.uiElemsBinder.skinView:SetActive(false)
    end
    if self.uiElemsBinder.roleTop then
        self.uiElemsBinder.roleTop:SetActive(true)
    end
    if self.uiElemsBinder.skinTop then
        self.uiElemsBinder.skinTop:SetActive(false)
    end
    if self.uiElemsBinder.ylButton then
        self.uiElemsBinder.ylButton:SetActive(false)
    end
    self.uiElemsBinder.empty:SetActive(true)
    self.uiElemsBinder.leftNode:SetActive(false)
    self.uiElemsBinder.lBNode:SetActive(false)
    self.uiElemsBinder.live2dButton:SetActive(false)
    if self.uiElemsBinder.roleDisable then
        self.uiElemsBinder.roleDisable:SetActive(true)
    end
    if self.uiElemsBinder.selecttips then
        self.uiElemsBinder.selecttips.text = i18NStr.activity_45rd_selfpick_gacha_tip_select_recruit_type or i18NStr.selfpick_gacha_step2_toast1
    end
    if self.uiElemsBinder.roleNameTitle then
        if self.parentPoolId == MALE_PARENT_POOL then
            self.uiElemsBinder.roleNameTitle.text = i18NStr.activity_45rd_selfpick_gacha_type2 or i18NStr.selfpick_gacha_step2_pool_male
        else
            self.uiElemsBinder.roleNameTitle.text = i18NStr.activity_45rd_selfpick_gacha_type1 or i18NStr.selfpick_gacha_step2_pool_female
        end
    end
    if self.uiElemsBinder.title then
        self.uiElemsBinder.title.text = i18NStr.activity_45rd_selfpick_gacha_select_tip1 or i18NStr.selfpick_gacha_step2_title
    end
    if self.uiElemsBinder.tipDesc then
        local selectTip = i18NStr.activity_45rd_selfpick_gacha_select_tip2 or ""
        local rateTip = i18NStr.activity_45rd_selfpick_gacha_select_tip3 or ""
        self.uiElemsBinder.tipDesc.text = string.format("%s\n%s", selectTip, rateTip)
    end
end
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    if self.uiElemsBinder.twoCertainButton then
        UITools.AddSelfClickHandle(self, self.uiElemsBinder.twoCertainButton, self.OnClickCertain)
    end
    if self.uiElemsBinder.certainRoleButton then
        UITools.AddSelfClickHandle(self, self.uiElemsBinder.certainRoleButton, self.OnClickSelectRole)
    end
    if self.uiElemsBinder.cancelCertainButton then
        UITools.AddSelfClickHandle(self, self.uiElemsBinder.cancelCertainButton, self.OnClickCancelSelectRole)
    end
    if self.uiElemsBinder.tipsButton then
        UITools.AddSelfClickHandle(self, self.uiElemsBinder.tipsButton, self.OnClickTipsButton)
    end
    if self.uiElemsBinder.checkRoleButton then
        UITools.AddSelfClickHandle(self, self.uiElemsBinder.checkRoleButton, self.OnClickCheckRole)
    end
    if self.uiElemsBinder.outfitButton then
        UITools.AddSelfClickHandle(self, self.uiElemsBinder.outfitButton, self.OnClickOutfit)
    end
    if self.uiElemsBinder.animationButton then
        UITools.AddSelfClickHandle(self, self.uiElemsBinder.animationButton, self.OnClickAnimation)
    end
    if self.uiElemsBinder.live2dButton then
        UITools.AddSelfClickHandle(self, self.uiElemsBinder.live2dButton, self.OnClickLive2D)
    end
    if self.uiElemsBinder.defaultRole then
        UITools.AddSelfClickHandle(self, self.uiElemsBinder.defaultRole, self.OnSelectDefaultSkin)
    end
    if self.uiElemsBinder.skinHelp then
        UITools.AddSelfClickHandle(self, self.uiElemsBinder.skinHelp, self.OnClickSkinHelp)
    end
    if self.uiElemsBinder.ylButton then
        UITools.AddSelfClickHandle(self, self.uiElemsBinder.ylButton, self.OnClickSkinHelp)
    end
    Event.AddSelfListener(self, NetEvt.dualUpPoolGetUpList, self.OnDualUpPoolGetUpList)
    Event.AddSelfListener(self, NetEvt.dualUpPoolStart, self.OnDualUpPoolChooseUp)
    Event.AddSelfListener(self, NetEvt.dualUpPoolChooseUp, self.OnDualUpPoolChooseUp)
end
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:GetRoleListByParentPool(data)
    if data == nil then
        return {}
    end
    local list = data[self.parentPoolId]
    if list == nil and self.parentPoolId ~= nil then
        list = data[tostring(self.parentPoolId)]
    end
    if list == nil then
        for _, roleList in pairs(data) do
            if roleList ~= nil and #roleList > 0 then
                list = roleList
                break
            end
        end
    end
    return list or {}
end

function M:OnDualUpPoolGetUpList(data)
    --self.roleNotHaveNum = 0
    self.roleListInfo = self:GetRoleListByParentPool(data)
    self.roleDataMap = {}
    for _, roleData in ipairs(self.roleListInfo or {}) do
        local roleId = self:GetRoleId(roleData)
        if roleId ~= nil then
            self.roleDataMap[roleId] = roleData
            --if not roleData.isOwn then
            --    self.roleNotHaveNum = self.roleNotHaveNum + 1
            --end
        end
    end
    --[[if self.roleNotHaveNum == 1 then
        MAX_UP_ROLE_COUNT = 1
    elseif self.roleNotHaveNum >= 2 then
        MAX_UP_ROLE_COUNT = 2
    end]]
    self:RefreshListInfo()
    self:RefreshRoleInfo()
    if self.curSelectRoleId ~= nil then
        self:ShowRole()
    end
    self:RefreshSelectState()
end
function M:OnDualUpPoolChooseUp(data)
    self:Close()
end

function M:OnInitRoleHead(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickRoleHead, item_info)
end

function M:GetRoleId(data)
    return data and (data.itemId or data.roleId)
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
function M:OnUpdateRoleHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local roleId = self:GetRoleId(data)
    if elemsBinder.head then
        elemsBinder.head.sprite = UIHelper.LoadHeadSimple(roleId, 0, 0, self.uiResLoaderCmptCache)
    end
    if elemsBinder.gray then
        elemsBinder.gray:SetActive(false)
    end
    if elemsBinder.ownState then
        elemsBinder.ownState:SetActive(data.isOwn == true)
    end
    if elemsBinder.unOwnState then
        elemsBinder.unOwnState:SetActive(data.isOwn ~= true)
    end
    if elemsBinder.owned and elemsBinder.owned.text ~= nil then
        elemsBinder.owned.text = data.isOwn and (i18NStr.selfpick_gacha_step1_own or "") or ""
    end

    local isFocus = self.curSelectRoleId == roleId
    local isSelected = self.selectedRoleMap[roleId] == true
    if elemsBinder.select then
        elemsBinder.select:SetActive(isFocus)
    end
    if elemsBinder.ups then
        elemsBinder.ups:SetActive(false)
    end
    if elemsBinder.skinUp then
        elemsBinder.skinUp:SetActive(isSelected)
    end
    if elemsBinder.camUpDesc then
        elemsBinder.camUpDesc:SetActive(isSelected)
    end
end
function M:OnClickRoleHead(go, item_info)
    local data = item_info.data
    local roleId = self:GetRoleId(data)
    if roleId == nil then
        return
    end
    self.curSelectRoleId = roleId
    self.curSelectSKinId = 0
    self.curSelectSkinData = nil
    self.curShowSpine = nil
    self.hasManualSelectRole = true
    self:RefreshListInfo()
    self:RefreshRoleInfo()
    self:ShowRole()
    self:RefreshSelectState()
end

function M:OnClickSelectRole()
    local roleId = self.curSelectRoleId
    if roleId == nil then
        CommonHelper.ShowTips(i18NStr.selfpick_gacha_step2_toast1 or i18NStr.activity_45rd_selfpick_gacha_select_tip2)
        return
    end
    if self.selectedRoleMap[roleId] then
        return
    end
    if #self.selectedRoleIds >= MAX_UP_ROLE_COUNT then
        CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_gacha_select_tip2 or i18NStr.selfpick_gacha_step2_title)
        return
    end
    self.selectedRoleMap[roleId] = true
    table.insert(self.selectedRoleIds, roleId)
    self:RefreshListInfo()
    self:RefreshSelectState()
end

function M:OnClickCancelSelectRole()
    self.selectedRoleIds = {}
    self.selectedRoleMap = {}
    self:RefreshListInfo()
    self:RefreshSelectState()
end
function M:RefreshListInfo()
    if self.roleListInfo then
        self.role_list_view:UpdateListData(self.roleListInfo)
    end
end

function M:RefreshRoleInfo()
    self.uiElemsBinder.leftNode:SetActive(self.curSelectRoleId ~= nil)
    self.uiElemsBinder.lBNode:SetActive(self.curSelectRoleId ~= nil)
    self.uiElemsBinder.live2dButton:SetActive(self.curSelectRoleId ~= nil)
    self.uiElemsBinder.empty:SetActive(self.curSelectRoleId == nil)
    if self.uiElemsBinder.skinView then
        self.uiElemsBinder.skinView:SetActive(false)
    end
    if self.uiElemsBinder.skinTop then
        self.uiElemsBinder.skinTop:SetActive(false)
    end
    if self.uiElemsBinder.ylButton then
        self.uiElemsBinder.ylButton:SetActive(self.curSelectRoleId ~= nil)
    end
    if self.uiElemsBinder.ylTips then
        self.uiElemsBinder.ylTips.text = i18NStr.activity_45rd_selfpick_gacha_outfit_banner or i18NStr.selfpick_gacha_step2_outfit_text
    end
    if self.curSelectRoleId ~= nil then
        self.uiElemsBinder.roleName.text = CommonHelper.GetRoleDefaultNickName(self.curSelectRoleId, 0)
        self.uiElemsBinder.roleCV.text = string.format("CV: %s", i18NStr["role_cv_name_" .. self.curSelectRoleId])
        self.uiElemsBinder.defaultAvatar.sprite = UIHelper.LoadHeadSimple(self.curSelectRoleId, 0, 0, self.uiResLoaderCmptCache)
        self:RefreshSkinListInfo()
        self:RefreshLive2DState()
    end
end

function M:BuildSkinList(roleId)
    if roleId == nil then
        return {}
    end
    if self.skinListCache[roleId] ~= nil then
        return self.skinListCache[roleId]
    end
    local list = {}
    for skinId, cfg in pairs(Configuration.role_skin_config) do
        -- is_src 不是 role_skin_config 的字段(是运行时给"不穿皮肤"那一行打的标记), 此处恒为真, 保持原样。
        if cfg.role_id == roleId and cfg.is_src ~= true and not SkinReviewFilter.IsHidden(skinId) then
            table.insert(list, {
                roleId = roleId,
                skinId = skinId,
            })
        end
    end
    table.sort(list, function(a, b)
        return a.skinId < b.skinId
    end)
    self.skinListCache[roleId] = list
    return list
end
function M:OnInitSkinHead(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickSkinHead, item_info)
end

function M:OnUpdateSkinHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data.skinID then
        data.skinId = data.skinID
    end
    local skin_cfg_item = Configuration.role_skin_config[data.skinId]
    if data.roleId == nil and skin_cfg_item then
        data.roleId = skin_cfg_item.role_id
    end
    if elemsBinder.avatar then
        elemsBinder.avatar.sprite = UIHelper.LoadHeadSimple(data.roleId, data.skinId, 0, self.uiResLoaderCmptCache)
    end
    if elemsBinder.select then
        elemsBinder.select:SetActive(data.skinId == self.curSelectSKinId)
    end
    if elemsBinder.sp then
        elemsBinder.sp:SetActive(skin_cfg_item ~= nil and skin_cfg_item.skin_level == 1)
    end
    if elemsBinder.gray then
        elemsBinder.gray:SetActive(false)
    end
    if elemsBinder.ownState then
        elemsBinder.ownState:SetActive(false)
    end
    if elemsBinder.skinUp then
        elemsBinder.skinUp:SetActive(false)
    end
end

function M:OnClickSkinHead(go, item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    self.curSelectSKinId = data.skinId or data.skinID
    self.curSelectSkinData = data
    self.curShowSpine = nil
    self:RefreshSkinListInfo()
    self:ShowRole()
    SoundManager.Play("btn_click", SoundType.UI)
end

function M:OnSelectDefaultSkin()
    if self.curSelectRoleId == nil then
        return
    end
    self.curSelectSKinId = 0
    self.curSelectSkinData = nil
    self.curShowSpine = nil
    self:RefreshSkinListInfo()
    self:ShowRole()
    SoundManager.Play("btn_click", SoundType.UI)
end

function M:RefreshSkinListInfo()
    if self.curSelectRoleId == nil then
        return
    end
    if self.uiElemsBinder.defaultSkinSelect then
        self.uiElemsBinder.defaultSkinSelect:SetActive(self.curSelectSKinId == 0)
    end
    if self.curSelectSKinId == 0 then
        if self.uiElemsBinder.normalSkinName then
            self.uiElemsBinder.normalSkinName.gameObject:SetActive(true)
            self.uiElemsBinder.normalSkinName.text = i18NStr.skin_name_src
        end
        if self.uiElemsBinder.skinNameLay then
            self.uiElemsBinder.skinNameLay:SetActive(false)
        end
        if self.uiElemsBinder.sp then
            self.uiElemsBinder.sp:SetActive(false)
        end
    else
        if self.uiElemsBinder.normalSkinName then
            self.uiElemsBinder.normalSkinName.gameObject:SetActive(false)
        end
        if self.uiElemsBinder.skinNameLay then
            self.uiElemsBinder.skinNameLay:SetActive(true)
        end
        if self.uiElemsBinder.skinName then
            self.uiElemsBinder.skinName.text = i18NStr["skin_name_" .. self.curSelectSKinId] or ""
        end
        local skin_cfg_item = Configuration.role_skin_config[self.curSelectSKinId]
        if self.uiElemsBinder.sp then
            self.uiElemsBinder.sp:SetActive(skin_cfg_item ~= nil and skin_cfg_item.skin_level == 1)
        end
    end
    if self.skin_list_view then
        self.skin_list_view:UpdateListData(self:BuildSkinList(self.curSelectRoleId))
    end
end

function M:RefreshLive2DState()
    if self.uiElemsBinder.on then
        self.uiElemsBinder.on:SetActive(self.isShowLive2D == 1)
    end
    if self.uiElemsBinder.off then
        self.uiElemsBinder.off:SetActive(self.isShowLive2D == 0)
    end
    self:ShowRole()
end

function M:ShowRole()
    if self.curSelectRoleId == nil then
        return
    end
    local resName = CommonHelper.GetSpineResName(self.curSelectRoleId, self.curSelectSKinId, 0)
    if self.isShowLive2D == 1 and CommonHelper.CheckRoleSpineExist(resName) then
        if self.uiElemsBinder.roleNode then
            self.uiElemsBinder.roleNode.gameObject:SetActive(true)
        end
        if self.uiElemsBinder.roleObj then
            self.uiElemsBinder.roleObj:SetActive(false)
        end
        if self.curShowSpine == resName then
            return
        end
        if self.roleGo ~= nil then
            FunctionUtil.destroy(self.roleGo)
            self.roleGo = nil
        end
        local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
        self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode)
        self.curShowSpine = resName
    else
        if self.roleGo ~= nil then
            FunctionUtil.destroy(self.roleGo)
            self.roleGo = nil
        end
        self.curShowSpine = nil
        if self.uiElemsBinder.roleNode then
            self.uiElemsBinder.roleNode.gameObject:SetActive(false)
        end
        if self.uiElemsBinder.roleObj then
            self.uiElemsBinder.roleObj:SetActive(true)
        end
        UIHelper.LoadRoleImg(self.curSelectRoleId, self.curSelectSKinId, 0, self.uiResLoaderCmptCache, self.uiElemsBinder.role, EnumDefine.ShowRolePanel.Role)
    end
end
function M:RefreshSelectState()
    local count = #self.selectedRoleIds
    local selectCountText = i18NStr.activity_45rd_selfpick_gacha_tip_select_count
    if selectCountText ~= nil then
        selectCountText = string.gsub(selectCountText, "s%%", "%%s")
    end
    local desc = string.format(selectCountText or "%s/2", count)
    if self.uiElemsBinder.xz_Text then
        self.uiElemsBinder.xz_Text.text = desc
    end

    local hasFocusRole = self.curSelectRoleId ~= nil
    local canOperateRole = hasFocusRole and self.hasManualSelectRole == true
    local curSelected = hasFocusRole and self.selectedRoleMap[self.curSelectRoleId] == true
    local canSelect = canOperateRole and (not curSelected) and count < MAX_UP_ROLE_COUNT
    local canConfirm = count >= MAX_UP_ROLE_COUNT

    if self.uiElemsBinder.specificSelect then
        self.uiElemsBinder.specificSelect:SetActive(true)
    end
    if self.uiElemsBinder.certainRoleButton then
        self.uiElemsBinder.certainRoleButton:SetActive(not canConfirm)
    end
    if self.uiElemsBinder.cancelCertainButton then
        self.uiElemsBinder.cancelCertainButton:SetActive(canConfirm)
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
        self.uiElemsBinder.roleDisablecc:SetActive(not canConfirm)
    end

    self:SetButtonInteractable(self.uiElemsBinder.certainRoleButton, canSelect)
    self:SetButtonInteractable(self.uiElemsBinder.cancelCertainButton, canConfirm)
    self:SetButtonInteractable(self.uiElemsBinder.twoCertainButton, canConfirm)
end
function M:GetSelectedRoleDatas()
    local datas = {}
    for _, roleId in ipairs(self.selectedRoleIds or {}) do
        local data = self.roleDataMap and self.roleDataMap[roleId]
        if data ~= nil then
            table.insert(datas, data)
        end
    end
    return datas
end
function M:OnClickCertain()
    if #self.selectedRoleIds < MAX_UP_ROLE_COUNT then
        CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_gacha_select_tip2 or i18NStr.selfpick_gacha_step2_title)
        return
    end
    local selectedRoleIds = self.selectedRoleIds
    local poolId = self.poolId
    local poolData = self.shopModel:GetAimPool(poolId)
    local parentPoolId = self.parentPoolId
    UIHelper.ShowView(UIViewDef.DrawFourFiveSelect, self:GetSelectedRoleDatas(), function()
        -- 未开启走start开启卡池；已开启走chooseUp，仅更换当前招募类型下的UP。
        if poolData and poolData.isStart == true then
            self.shopModel:dualUpPoolChooseUp(poolId, selectedRoleIds)
        else
            self.shopModel:dualUpPoolStart(poolId, 0, parentPoolId, selectedRoleIds)
        end
    end, parentPoolId)
end
function M:OnClickTipsButton()
    UIHelper.ShowView(UIViewDef.DrawFourFiveSelectedContent)
end
function M:OnClickSkinHelp()
    UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedRuler)
end

function M:OnClickCheckRole()
    if self.curSelectRoleId == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ShowRole, self.curSelectRoleId, self.curSelectSKinId)
end

function M:OnClickOutfit()
    if self.curSelectRoleId == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.RoleDes, nil, self.curSelectSKinId, self.curSelectRoleId, nil, nil, 0)
end

function M:OnClickAnimation()
    if self.curSelectRoleId == nil then
        return
    end
    CommonHelper.ShowSkillPreview(self.curSelectRoleId, self.curSelectSKinId, 0)
end

function M:OnClickLive2D()
    if self.curSelectRoleId == nil then
        return
    end
    self.isShowLive2D = self.isShowLive2D == 1 and 0 or 1
    csharp.CryptoPrefs.SetInt("option_skin_show_live2d", self.isShowLive2D)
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
    self.curSelectRoleId = nil
    self.curSelectSKinId = nil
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
        if self.parentPoolId == MALE_PARENT_POOL then
            self.uiElemsBinder.roleNameTitle.text = i18NStr.activity_45rd_selfpick_gacha_type2 or i18NStr.selfpick_gacha_step2_pool_male
        else
            self.uiElemsBinder.roleNameTitle.text = i18NStr.activity_45rd_selfpick_gacha_type1 or i18NStr.selfpick_gacha_step2_pool_female
        end
    end
    if self.uiElemsBinder.title then
        self.uiElemsBinder.title.text = i18NStr.activity_45rd_selfpick_gacha_select_tip1 or i18NStr.selfpick_gacha_step2_title
    end
    if self.uiElemsBinder.tipDesc then
        local selectTip = i18NStr.activity_45rd_selfpick_gacha_select_tip2 or ""
        local rateTip = i18NStr.activity_45rd_selfpick_gacha_select_tip3 or ""
        self.uiElemsBinder.tipDesc.text = string.format("%s\n%s", selectTip, rateTip)
    end
end
return M