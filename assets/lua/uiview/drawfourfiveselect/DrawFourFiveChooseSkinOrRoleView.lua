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
local SimpleListView = require "UIView/Common/SimpleListView"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local randomAudios = {5002,5003}
local M = class(UIViewBase)


--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DrawFourFiveChooseSkinOrRoleViewBinder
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

function M:OnBindVariable()
    ---@type DrawFourFiveChooseSkinOrRoleViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---男池还是女池
    self.optionPoolType = nil;

    ---是显示角色还是皮肤
    self.showType = nil;
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type PlayerModel
    self.playerModel = playerModel
    self.optionPoolListInfo = nil;
    self.optionSkinListInfo = nil;
    self.curSelectRoleId = nil;
    ---@type optionalPoolUpInfo
    self.curSelectRoleData = nil;
    ---@type optionalSkinChooseInfo
    self.curSelectSkinData = nil;
    self.curSelectSKinId = nil;

    self.curShowSpine = nil;
    self.poolId = EnumDefine.CardPoolType.FourFivethDoubleUP
    self.upRoleMap = {} --仅用于记录外部up雀士，不会变化
    self.selectedIds = {}
    self.selectedMap = {}
    self.parentPoolId = nil

    self.isShowLive2D = 0;
    self.prefabLoader = PrefabLoader.new()
    self.role_list_view = SimpleListView.new(self.uiElemsBinder.roleViewcontent, self.uiElemsBinder.roleItem, self.OnInitRoleHead, self.OnUpdateRoleHead, self)
    self.role_skin_list_view = SimpleListView.new(self.uiElemsBinder.skinViewcontent, self.uiElemsBinder.skinItem, self.OnInitSkinRoleHead, self.OnUpdateSkinRoleHead, self)
    self.skin_list_view = SimpleListView.new(self.uiElemsBinder.skinAvatarcontent, self.uiElemsBinder.skinAvatarItem, self.OnInitSkinHead, self.OnUpdateSkinHead, self)
end


---@param optionPoolType number 5:女 4:男
---@param showType number 1:角色 2:皮肤
---@param roleId number up角色ID
function M:OnShow(optionPoolType,showType,curSelectRoleId,curSelectSkinId,chooseSkins,remainSkinState)
    --self.timerTable = TimerTable.new()
    self.optionPoolType = optionPoolType
    self.showType = showType
    self.maxSelectNum = remainSkinState == 1 and 1 or 2
    self.upRoleMap = {} --仅用于记录外部up雀士，不会变化
    self.selectedIds = {}
    self.selectedMap = {}
    self.parentPoolId = self.optionPoolType
    if curSelectRoleId and curSelectSkinId then
        self.curSelectRoleId = curSelectRoleId
        self.curSelectSKinId = curSelectSkinId
    elseif curSelectRoleId and not curSelectSkinId then
        self.curSelectRoleId = curSelectRoleId
        self.curSelectSKinId = 0
    else
        self.curSelectRoleId = nil
        self.curSelectSKinId = nil
    end
    if chooseSkins then
        for i,skinId in pairs(chooseSkins) do
            table.insert(self.selectedIds,skinId)
            self.selectedMap[skinId] = true
        end
    end

    if self.showType == 1 then
        self:InitSelectedRolesFromPool()
        --local data = self.shopModel:GetOptionUpList(self.optionPoolType)
        --if data then
        --    self.optionPoolListInfo = data[self.optionPoolType]
        --else
        self.shopModel:dualUpPoolGetUpList(EnumDefine.CardPoolType.FourFivethDoubleUP,self.parentPoolId)
        --end
        self.activityId = self:GetSpecialPackActivityIdByType(EnumDefine.SpecialPackType.FourFiveSelectedCardPool)
        self.shopModel:dualSkinGetChooseList(self.activityId)
        --self.optionSkinListInfo = self.playerModel:GetRoleSkinListData()
        --if self.optionSkinListInfo == nil  or (self.curSelectRoleId ~= nil and self.optionSkinListInfo[self.curSelectRoleId] == nil) then
        --    self.playerModel:getSkinInfo(self.curSelectRoleId);
        --end
        self.uiElemsBinder.title.text = i18NStr.activity_45rd_selfpick_gacha_select_tip1
        self.uiElemsBinder.selecttips.text = i18NStr.selfpick_gacha_step2_text
        self.uiElemsBinder.skinTop:SetActive(false)
        self.uiElemsBinder.roleTop:SetActive(true)
    else
        --皮肤只剩一款，打开的时候需要弹出气泡
        if remainSkinState ~= 0 then
            self.uiElemsBinder.fullTips.gameObject:SetActive(true)
            self.uiElemsBinder.skinTipContent.text = remainSkinState == 1 and i18NStr.activity_45rd_selfpick_outfit_tip2 or i18NStr.selfpick_outfit_tips
        end
        --local data = self.shopModel:GetOptionSkins();
        --if data then
        --    self.optionPoolListInfo = self.shopModel:GetOptionSkinRoles();
        --    self.optionSkinListInfo = data;
        --else
        self.activityId = self:GetSpecialPackActivityIdByType(EnumDefine.SpecialPackType.FourFiveSelectedSkin)
        self.shopModel:dualSkinGetChooseList(self.activityId)
        --end
        self.uiElemsBinder.skinTitle.text = i18NStr.activity_45rd_selfpick_outfit_tip1
        self.uiElemsBinder.selecttips.text = i18NStr.selfpick_oufit_step1_toast1
        self.uiElemsBinder.skinTop:SetActive(true)
        self.uiElemsBinder.roleTop:SetActive(false)
        CommonHelper.GameFlowLog("activity_45rd_self_outfit_page_show")
    end
    self.uiElemsBinder.ylButton:SetActive(self.showType == 1)
    self.uiElemsBinder.selling:SetActive(false);
    self.isShowLive2D = csharp.CryptoPrefs.GetInt("new_option_skin_show_live2d",0);
   --[[ self:RefreshInfo()
    self:RefreshLive2DState()]]
end


function M:InitSelectedRolesFromPool()
    local poolData = self.shopModel:GetAimPool(self.poolId)
    if poolData == nil or poolData.isStart ~= true or poolData.ups == nil then
        return
    end

    for _, upData in ipairs(poolData.ups) do
        local roleId = upData.itemId or upData.roleId
        if upData.type == 1 and roleId ~= nil and self.selectedMap[roleId] ~= true then
            table.insert(self.selectedIds, roleId)
            self.selectedMap[roleId] = true
            if self.curSelectRoleId == nil or self.curSelectRoleId == 0 then
                self.curSelectRoleId = roleId
            end
        end
        if self.parentPoolId == nil and upData.parentPool ~= nil then
            self.parentPoolId = upData.parentPool
        end
    end
    self.curSelectSKinId = 0
    self.upRoleMap = self.selectedMap
end


function M:OnInitRoleHead(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickRoleHead, item_info)
end

---@param item_info table
---@param data optionalPoolUpInfo
---@param data_idx number
function M:OnUpdateRoleHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.head.sprite = UIHelper.LoadHeadSimple(data.itemId, 0,0, self.uiResLoaderCmptCache)
    elemsBinder.gray:SetActive(data.isOwn)
    elemsBinder.ownState:SetActive(data.isOwn)
    elemsBinder.select:SetActive(data.itemId==self.curSelectRoleId)
    elemsBinder.ups:SetActive(false)
    elemsBinder.unOwnState:SetActive(false)
    if data.itemId == self.curSelectRoleId then
        self.curSelectRoleData = data
    end
    local isSelected = false
    for i,roleId in pairs(self.selectedIds or {}) do
        if not isSelected then
            isSelected = data.itemId == roleId
        end
    end
    elemsBinder.skinUp:SetActive(isSelected)
end

function M:OnClickRoleHead(go, item_info)
    ---@type optionalPoolUpInfo
    local data = item_info.data
    if self.curSelectRoleId ~= nil and (self.curSelectRoleId == data.itemId or self.curSelectRoleId == data.roleId) then
        return
    end
    self.curSelectRoleId = data.itemId == nil and data.roleId or data.itemId
    self.curSelectRoleData = data;
    self.curSelectSKinId = 0
    if self.showType == 1 then
        --if self.optionSkinListInfo == nil or self.optionSkinListInfo[self.curSelectRoleId] == nil then
        --    self.playerModel:getSkinInfo(self.curSelectRoleId);
        --end
        CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_up_select_click")
    else
        CommonHelper.GameFlowLog("gacha_targeted_choose_skin")
    end
    self:RefreshListInfo()
    self:RefreshRoleInfo()
    self:ShowRole();
    local soundId = randomAudios[math.random(1,#randomAudios)];
    SoundManager.StopAudioByType(SoundType.Voice)
    SoundManager.PlayWithRole(self.curSelectRoleId, 0, 0, soundId, SoundType.Voice)
    SoundManager.Play("btn_click",SoundType.UI)
end

function M:OnInitSkinRoleHead(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickRoleHead, item_info)
end

---@param item_info table
---@param data optionalSkinChooseInfo
---@param data_idx number
function M:OnUpdateSkinRoleHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.head.sprite = UIHelper.LoadHeadSimple(data.roleId, 0,0, self.uiResLoaderCmptCache)
    elemsBinder.select:SetActive(data.roleId==self.curSelectRoleId);

    elemsBinder.gray:SetActive(false);
    elemsBinder.ownState:SetActive(false);
    elemsBinder.ups:SetActive(false);
    elemsBinder.unOwnState:SetActive(data.roleOwned ~= true)

    local isSelected = false
    for i,skinId in pairs(self.selectedIds or {}) do
        if not isSelected then
            local skin_cfg_item = Configuration.role_skin_config[skinId]
            isSelected = data.roleId == skin_cfg_item.role_id
        end
    end
    elemsBinder.skinUp:SetActive(isSelected)
end

function M:OnClickSkinHead(go, item_info)
    ---@type optionalSkinChooseInfo
    local data = item_info.data
    if self.curSelectSKinId == data.skinId then
        return
    end
    self.curSelectSKinId = data.skinId
    self.curSelectSkinData = data
    self.uiElemsBinder.defaultSkinSelect:SetActive(false)
    self:RefreshSkinListInfo()
    self:ShowRole();
    SoundManager.Play("btn_click",SoundType.UI)
end

function M:OnSelectDefaultSkin()
    self.curSelectSKinId = 0
    self.uiElemsBinder.defaultSkinSelect:SetActive(true)
    self:RefreshSkinListInfo()
    self:ShowRole();
    SoundManager.Play("btn_click",SoundType.UI)
end

function M:OnInitSkinHead(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickSkinHead, item_info)
end

---@param item_info table
---@param data optionalSkinChooseInfo
---@param data_idx number
function M:OnUpdateSkinHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data.skinID then
        data.skinId = data.skinID
    end
    local skin_cfg_item = Configuration.role_skin_config[data.skinId]
    if data.roleId == nil then
        data.roleId = skin_cfg_item.role_id;
    end
    if skin_cfg_item and skin_cfg_item.skin_level == 1 then
        elemsBinder.sp:SetActive(true)
    else
        elemsBinder.sp:SetActive(false)
    end
    if self.showType == 1 or data.isOwn ==false then
        elemsBinder.ownState:SetActive(false)
        elemsBinder.gray:SetActive(false)
        elemsBinder.skinUp:SetActive(false)
    else
        if data.isOwn then
            elemsBinder.ownState:SetActive(true)
            elemsBinder.gray:SetActive(true)
        end
    end
    if self.showType == 2 and self.selectedMap[data.skinId] then
        elemsBinder.skinUp:SetActive(true)
    else
        elemsBinder.skinUp:SetActive(false)
    end
    elemsBinder.avatar.sprite = UIHelper.LoadHeadSimple(data.roleId, data.skinId,0, self.uiResLoaderCmptCache)
    elemsBinder.select:SetActive(data.skinId == self.curSelectSKinId)
    if data.skinId == self.curSelectSKinId then
        self.curSelectSkinData = data
    end

end

function M:GetSpecialPackActivityIdByType()
    local activityId = 0
    local data = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.FourFiveSelectedCardPool);
    if data ~= nil then
        if data.optionalSkin and data.optionalSkin.activityId  then
            activityId = data.optionalSkin.activityId
        end
    end
    return activityId
end

function M:RefreshLive2DState()
    self.uiElemsBinder.on:SetActive(self.isShowLive2D == 1)
    self.uiElemsBinder.off:SetActive(self.isShowLive2D == 0)
    self:ShowRole();
end

function M:RefreshInfo()
    self.uiElemsBinder.roleView:SetActive(self.showType == 1)
    self.uiElemsBinder.skinView:SetActive(self.showType == 2)
    if self.optionPoolType == 4 then
        self.uiElemsBinder.roleNameTitle.text = i18NStr.activity_45rd_selfpick_gacha_type2
    else
        self.uiElemsBinder.roleNameTitle.text = i18NStr.activity_45rd_selfpick_gacha_type1
    end
    self.uiElemsBinder.tipDesc.text = i18NStr.activity_45rd_selfpick_gacha_select_tip1.."\n"..i18NStr.activity_45rd_selfpick_gacha_select_tip3
    self:RefreshListInfo()
    self:RefreshRoleInfo()
end

function M:FilterSrcSkin(list)
    local data = {};
    for i, v in ipairs(list) do
        if v.is_src ~= true then
            table.insert(data, v)
        end
    end
    return data;
end

function M:RefreshSkinListInfo()
    if self.optionSkinListInfo and self.curSelectRoleId then
        local list = self.optionSkinListInfo[self.curSelectRoleId]
        if not list then
            list = {};
        end
        list = self:FilterSrcSkin(list)
        if self.curSelectSKinId == 0 then
            self.uiElemsBinder.defaultSkinSelect:SetActive(true)
            self.uiElemsBinder.normalSkinName.gameObject:SetActive(true)
            self.uiElemsBinder.skinNameLay:SetActive(false)
            self.uiElemsBinder.normalSkinName.text = i18NStr.skin_name_src
            self.uiElemsBinder.selling:SetActive(false);
            self.uiElemsBinder.priceBg:SetActive(false);
        else
            self.uiElemsBinder.defaultSkinSelect:SetActive(false)
            self.uiElemsBinder.normalSkinName.gameObject:SetActive(false)
            self.uiElemsBinder.skinNameLay:SetActive(true)
            local skin_name = i18NStr["skin_name_" .. self.curSelectSKinId]
            self.uiElemsBinder.skinName.text = skin_name
            local skin_cfg_item = Configuration.role_skin_config[self.curSelectSKinId]
            if skin_cfg_item and skin_cfg_item.skin_level == 1 then
                self.uiElemsBinder.sp:SetActive(true)
            else
                self.uiElemsBinder.sp:SetActive(false)
            end
            if self.showType == 2 and self.curSelectSkinData and self.curSelectSkinData.isSelling then
                self.uiElemsBinder.selling:SetActive(true);
                self.uiElemsBinder.priceBg:SetActive(true);
                local leftTime = CommonHelper.GetRemainTime(self.curSelectSkinData.sellEndAt)
                self.uiElemsBinder.skinSellTime.text = CommonHelper.GetLeftTime(leftTime);
                self.uiElemsBinder.priceTxt.text = self.curSelectSkinData.currencyNum;
            else
                self.uiElemsBinder.selling:SetActive(false);
                self.uiElemsBinder.priceBg:SetActive(false)
                if self.showType == 2 and self.curSelectSkinData then
                    self.uiElemsBinder.priceBg:SetActive(true)
                    self.uiElemsBinder.priceTxt.text = self.curSelectSkinData.currencyNum;
                end
            end
        end
        self.skin_list_view:UpdateListData(list)
    end
    self:CheckRoleBtnState();
end

function M:RefreshRoleInfo()
    self.uiElemsBinder.leftNode:SetActive(self.curSelectRoleId~=nil)
    self.uiElemsBinder.lBNode:SetActive(self.curSelectRoleId~=nil)
    self.uiElemsBinder.live2dButton:SetActive(self.curSelectRoleId~=nil)
    self.uiElemsBinder.empty:SetActive(self.curSelectRoleId==nil)
    if self.curSelectRoleId ~= nil then
        local role_cfg = Configuration.role_config[self.curSelectRoleId]
        if role_cfg ~= nil then
            self.uiElemsBinder.roleName.text = CommonHelper.GetRoleDefaultNickName(self.curSelectRoleId, 0)
            self.uiElemsBinder.roleCV.text = string.format("CV: %s", i18NStr["role_cv_name_" .. self.curSelectRoleId])
            self.uiElemsBinder.defaultAvatar.sprite = UIHelper.LoadHeadSimple(self.curSelectRoleId, 0,0, self.uiResLoaderCmptCache)
            self:RefreshSkinListInfo()
        end
    end
    self:CheckRoleBtnState()
    self:RefreshLive2DState()
end

function M:RefreshListInfo()
    if self.optionPoolListInfo then
        if self.showType == 1 then
            self.role_list_view:UpdateListData(self.optionPoolListInfo);
        else
            self.role_skin_list_view:UpdateListData(self.optionPoolListInfo);
        end
    end
end

function M:ShowRole()
    if self.curSelectRoleId == nil then
        return
    end
    local resName = CommonHelper.GetSpineResName(self.curSelectRoleId,self.curSelectSKinId,0)
    if self.isShowLive2D == 1 and CommonHelper.CheckRoleSpineExist(resName) then
        self.uiElemsBinder.roleNode.gameObject:SetActive(true)
        self.uiElemsBinder.roleObj:SetActive(false)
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
        self.uiElemsBinder.roleNode.gameObject:SetActive(false)
        self.uiElemsBinder.roleObj:SetActive(true)
        UIHelper.LoadRoleImg(self.curSelectRoleId, self.curSelectSKinId,0, self.uiResLoaderCmptCache, self.uiElemsBinder.role, EnumDefine.ShowRolePanel.Role)
    end

end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ylButton, self.OnClickYL)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.checkRoleButton, self.OnClickCheckRole)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.outfitButton, self.OnClickOutfit)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.animationButton, self.OnClickAnimation)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.live2dButton, self.OnClickLive2D)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.defaultRole, self.OnSelectDefaultSkin)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.tipsButton, self.OnClickTips)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.skinHelp, self.OnHelp)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeSkinTips, self.OnCloseSkinTips)

    UITools.AddSelfButtonClick(self, self.uiElemsBinder.certainButton, self.OnClickCertain)
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.cancelCertainButton, self.OnClickCancelCertain)
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.twoCertainButton, self.OnClickSureCertain)
    Event.AddSelfListener(self, NetEvt.dualUpPoolGetUpList, self.OnGetUpList)
    Event.AddSelfListener(self, NetEvt.dualSkinGetChooseList, self.OnGetSkinList)
    Event.AddSelfListener(self,NetEvt.dualUpPoolChooseUp,self.OnOptionalPoolChooseUp)
    Event.AddSelfListener(self,NetEvt.dualUpPoolStart,self.OnOptionalPoolChooseUp)
    Event.AddSelfListener(self,NetEvt.dualSkinChoose,self.OnOptionalSkinChooseUp)
    Event.AddSelfListener(self,NetEvt.dualSkinStart,self.OnOptionalSkinChooseUp)
    Event.AddSelfListener(self,NetEvt.buyProduct,self.OnBuyProduct)

    --Event.AddSelfListener(self,NetEvt.getSkinInfo,self.OnGetSkinInfo)
end

function M:CheckRoleBtnState()
    local selectNum = #self.selectedIds
    if self.maxSelectNum >= 2 then
        self.uiElemsBinder.bubbleBg.gameObject:SetActive(true)
        local desc = string.format(i18NStr.activity_45rd_selfpick_gacha_tip_select_count or "%s/2", selectNum)
        self.uiElemsBinder.bubbleText.text = desc
    else
        self.uiElemsBinder.bubbleBg.gameObject:SetActive(false)
    end
    self.uiElemsBinder.twoCertainButton.gameObject:SetActive(true)
    --local isSelected = #self.selectedIds <= 0

    if self.showType == 1 then
        --[[self.uiElemsBinder.roleDisable:SetActive(true)
        if self.curSelectRoleData and self.curSelectRoleData.isOwn == false and self.curSelectRoleData.itemId ~= self.curUpRoleId then
            self.uiElemsBinder.roleDisable:SetActive(false)
        end
        ]]
        if not self.curSelectRoleData then
            self.uiElemsBinder.cancelCertainButton.gameObject:SetActive(false)
            self.uiElemsBinder.certainButton.gameObject:SetActive(true)
            self.uiElemsBinder.certainButton:SetState(EnumDefine.ButtonState.Gray)
            self.uiElemsBinder.twoCertainButton:SetState(EnumDefine.ButtonState.Gray)
            return
        end
        --处理选定/未选定按钮
        --如果当前正选中已经选过的雀士，那么出现取消选择
        if self.curSelectRoleData and self.selectedMap[self.curSelectRoleData.itemId] then
            self.uiElemsBinder.cancelCertainButton.gameObject:SetActive(true)
            self.uiElemsBinder.certainButton.gameObject:SetActive(false)
            --若是该雀士已经购买了，那就不允许更改这个雀士了
            if not self.curSelectRoleData.dualAllowChange then
                self.uiElemsBinder.cancelCertainButton:SetState(EnumDefine.ButtonState.Gray)
            else
                self.uiElemsBinder.cancelCertainButton:SetState(EnumDefine.ButtonState.Normal)
            end
        else
            self.uiElemsBinder.cancelCertainButton.gameObject:SetActive(false)
            self.uiElemsBinder.certainButton.gameObject:SetActive(true)
            self.uiElemsBinder.certainButton:SetState(selectNum >= self.maxSelectNum and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal)
        end
        --处理确认选择按钮,没有选满，按钮置灰,选满正常
        self.uiElemsBinder.twoCertainButton:SetState(selectNum < self.maxSelectNum and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal)
    else
        if not self.curSelectSkinData then
            self.uiElemsBinder.cancelCertainButton.gameObject:SetActive(false)
            self.uiElemsBinder.certainButton.gameObject:SetActive(true)
            self.uiElemsBinder.certainButton:SetState(EnumDefine.ButtonState.Gray)
            self.uiElemsBinder.twoCertainButton:SetState(EnumDefine.ButtonState.Gray)
            return
        end
        --处理选定/未选定按钮
        --如果当前正选中已经选过的皮肤，那么出现取消选择
        if self.curSelectSkinData and self.selectedMap[self.curSelectSKinId] then
            self.uiElemsBinder.cancelCertainButton.gameObject:SetActive(true)
            self.uiElemsBinder.certainButton.gameObject:SetActive(false)
            --若是该皮肤已经购买了，那就不允许更改这个皮肤了
            if self.curSelectSkinData.isOwn then
                self.uiElemsBinder.cancelCertainButton:SetState(EnumDefine.ButtonState.Gray)
            else
                self.uiElemsBinder.cancelCertainButton:SetState(EnumDefine.ButtonState.Normal)
            end
        else
            self.uiElemsBinder.cancelCertainButton.gameObject:SetActive(false)
            self.uiElemsBinder.certainButton.gameObject:SetActive(true)
            --售卖中/已拥有/原皮状态/已经选满  都显示灰色
            if self.curSelectSkinData == nil or self.curSelectSkinData.isSelling or self.curSelectSkinData.isOwn or self.curSelectSKinId == 0 or selectNum >= self.maxSelectNum then
                self.uiElemsBinder.certainButton:SetState(EnumDefine.ButtonState.Gray)
            else
                self.uiElemsBinder.certainButton:SetState(EnumDefine.ButtonState.Normal)
            end
        end
        --处理确认选择按钮,没有选满，按钮置灰,选满正常
        self.uiElemsBinder.twoCertainButton:SetState(selectNum < self.maxSelectNum and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal)
    end
end


function M:OnClickCancelCertain()
    if self.showType == 1 then--角色
        CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_up_cancel_click")
        if self.curSelectRoleData == nil then
            logError("curSelectRoleData is nil!!")
            return
        end
        if not self.curSelectRoleData.dualAllowChange then
            CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_gacha_change_toast)
            return
        end
        local cancleRoleId = self.curSelectRoleData.itemId
        local removeIdx
        for i,roleId in pairs(self.selectedIds) do
            if cancleRoleId == roleId then
                removeIdx = i
            end
        end
        table.remove(self.selectedIds,removeIdx)
        self.selectedMap[cancleRoleId] = nil
        self:RefreshInfo()
    else
        if self.curSelectSkinData == nil then
            logError("curSelectSkinData is nil!!")
            return
        end
        if self.curSelectSkinData.isOwn then
            CommonHelper.GameFlowLog("activity_45rd_self_outfit_cancel_btn_click",1)
            CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_outfit_toast2)
            return
        end
        CommonHelper.GameFlowLog("activity_45rd_self_outfit_cancel_btn_click",0)
        local cancleSkinId = self.curSelectSkinData.skinId
        local removeIdx
        for i,skinId in pairs(self.selectedIds) do
            if cancleSkinId == skinId then
                removeIdx = i
            end
        end
        table.remove(self.selectedIds,removeIdx)
        self.selectedMap[cancleSkinId] = nil
        self:RefreshInfo()
    end
end


function M:OnClickTips()
    UIHelper.ShowView(UIViewDef.DrawFourFiveSelectedContent)
end

function M:OnHelp()
    UIHelper.ShowView(UIViewDef.DrawFourFiveSelectedRuler);
end

function M:OnCloseSkinTips()
    self.uiElemsBinder.fullTips:SetActive(false);
end

function M:CheckSkinALlOwn()
    if self.showType == 2 and self.shopModel:CheckDualSkinCanChange() then
        self.uiElemsBinder.fullTips:SetActive(true);
    else
        self.uiElemsBinder.fullTips:SetActive(false);
    end
end

function M:OnGetUpList(data)
    local _data = self.shopModel:GetDualUpList()
    if _data then
        self.optionPoolListInfo = _data[self.optionPoolType]
    end
    --[[if self.curSelectRoleId == 0 or self.curSelectRoleId == nil then
        local selectRoleData = self.optionPoolListInfo[1]
        self.curSelectRoleId = selectRoleData.itemId
    end]]
    self:RefreshInfo();
end

function M:OnGetSkinInfo(data)
    self.optionSkinListInfo = self.playerModel:GetRoleSkinListData()
    self:RefreshSkinListInfo();
end

function M:OnOptionalPoolChooseUp(data,req_data)
    self.selectedIds = req_data.upRoleIds
    --self:RefreshListInfo();
    --self:CheckRoleBtnState();
    self.activityModel:specialBag()
    self.shopModel:getDraw()
    self.shopModel:dualUpPoolGetUpList(EnumDefine.CardPoolType.FourFivethDoubleUP,self.parentPoolId)
    self:Close()
end

function M:OnOptionalSkinChooseUp(data,req_data)
    self.selectedIds = req_data.skinIds
    self.shopModel:dualSkinGetChooseList(self.activityId)
    self:Close();
end

function M:OnBuyProduct(data,req_data)
    if self.showType == 2 and self.curSelectSkinData and self.curSelectSkinData.skinId == req_data.itemId then
        self:Close();
    end
end

function M:OnGetSkinList(data)
    self.optionSkinListInfo = self.shopModel:GetDualSkins()
    if self.showType == 1 then
        self:RefreshSkinListInfo();
    else
        self.optionPoolListInfo = self.shopModel:GetDualSkinRoles()
        --[[if self.curSelectRoleId == 0 or self.curSelectRoleId == nil then
            if self.optionPoolListInfo and self.optionPoolListInfo[1] and self.optionPoolListInfo[1].roleId then
                self.curSelectRoleId = self.optionPoolListInfo[1].roleId
            end
        end]]
        self:RefreshInfo()
        self:RefreshSkinListInfo()
    end
    --self:CheckSkinALlOwn()
end

function M:OnClickClose()
    self:Close()
end


function M:OnClickCertain()
    if self.showType == 1 then--角色
        if self.curSelectRoleId == nil or self.curSelectRoleData == nil then
            CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_up_choose_click",1)
            CommonHelper.ShowTips(i18NStr.selfpick_gacha_step2_toast1)
            return
        end
       --[[ if self.curSelectRoleData.isOwn then
            CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_up_choose_click",2)
            CommonHelper.ShowTips(i18NStr.selfpick_gacha_step2_toast2)
            return
        end]]
        if self.selectedMap[self.curSelectRoleData.itemId] then
            return
        end
        CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_up_choose_click",0)

        if #self.selectedIds >= self.maxSelectNum then
            --数量满了
            CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_up_choose_click",2)
            CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_gacha_select_toast1)
            return
        end
        table.insert(self.selectedIds,self.curSelectRoleId)
        self.selectedMap[self.curSelectRoleId] = true
        self:RefreshInfo()
    else

        if self.curSelectSKinId == nil or self.curSelectSkinData == nil or self.curSelectSKinId == 0 then
            if self.curSelectSKinId == 0 then
                CommonHelper.ShowTips(i18NStr.selfpick_oufit_step1_toast2)
                CommonHelper.GameFlowLog("activity_45rd_self_outfit_choose_btn_click",2)
            else
                CommonHelper.ShowTips(i18NStr.selfpick_oufit_step1_toast1)
                CommonHelper.GameFlowLog("activity_45rd_self_outfit_choose_btn_click",1)
            end
            return
        end
        if #self.selectedIds >= 1 and self.selectedMap[self.curSelectSKinId] then
            return
        end
        if self.curSelectSkinData.isOwn then
            CommonHelper.GameFlowLog("activity_45rd_self_outfit_choose_btn_click",3)
            CommonHelper.ShowTips(i18NStr.selfpick_oufit_step1_toast3)
            return
        end
        if self.curSelectSkinData.isSelling then
            CommonHelper.GameFlowLog("activity_45rd_self_outfit_choose_btn_click",4)
            CommonHelper.ShowTips(i18NStr.selfpick_oufit_step1_toast4)
            return;
        end
        if #self.selectedIds >= 2 then
            CommonHelper.GameFlowLog("activity_45rd_self_outfit_choose_btn_click",5)
            CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_outfit_toast3)
            return;
        end
        CommonHelper.GameFlowLog("activity_45rd_self_outfit_choose_btn_click",0)

        table.insert(self.selectedIds,self.curSelectSKinId)
        self.selectedMap[self.curSelectSKinId] = true
        self:RefreshInfo()
    end
end

function M:OnClickSureCertain()
    if self.showType == 1 then--角色
        CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_up_confirm_click")
        if self.curSelectRoleId == nil or self.curSelectRoleData == nil or (self.selectedIds and #self.selectedIds < 2) then
            CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_gacha_select_tip2)
            return
        end

        local selectedRoleIds = self.selectedIds
        local poolId = self.poolId
        local poolData = self.shopModel:GetAimPool(poolId)
        local parentPoolId = self.parentPoolId
        local curSelectRoleDatas = {}
        for i,info in pairs(self.optionPoolListInfo or {}) do
            if self.selectedMap[info.itemId] then
                table.insert(curSelectRoleDatas,info)
            end
        end
        UIHelper.ShowView(UIViewDef.DrawFourFiveSelect, curSelectRoleDatas, function()
            -- 未开启走start开启卡池；已开启走chooseUp，仅更换当前招募类型下的UP。
            if poolData and poolData.isStart == true then
                self.shopModel:dualUpPoolChooseUp(poolId, selectedRoleIds)
            else
                self.shopModel:dualUpPoolStart(poolId, 0, parentPoolId, selectedRoleIds)
            end
        end, parentPoolId)
    else
        CommonHelper.GameFlowLog("activity_45rd_self_outfit_confirm_btn_click")
        if self.curSelectSKinId == nil or self.curSelectSkinData == nil or (self.selectedIds and #self.selectedIds < self.maxSelectNum) then
            CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_outfit_toast4)
            return
        end
        local curSelectSkinDatas = {}
        local addedMap = {}
        for i,skinId in pairs(self.selectedIds) do
            local roleId = skinId // 100
            local skinListInfos = self.optionSkinListInfo[roleId]
            for k,v in pairs(skinListInfos) do
                if self.selectedMap[v.skinId] and not addedMap[v.skinId] then
                    table.insert(curSelectSkinDatas,v)
                    addedMap[v.skinId] = true
                end
            end
        end
        UIHelper.ShowView(UIViewDef.DrawFourFiveSelectSkin,curSelectSkinDatas)
    end
end

function M:OnClickYL()
    UIHelper.ShowView(UIViewDef.DrawFourFiveSelectedRuler)
end

function M:OnClickCheckRole()
    UIHelper.ShowView(UIViewDef.ShowRole,self.curSelectRoleId,self.curSelectSKinId)
end

function M:OnClickOutfit()
    UIHelper.ShowView(UIViewDef.RoleDes, nil,self.curSelectSKinId,self.curSelectRoleId,nil,nil,0)
end

function M:OnClickAnimation()
    CommonHelper.ShowSkillPreview(self.curSelectRoleId,self.curSelectSKinId,0)
end

function M:OnClickLive2D()
    self.isShowLive2D = self.isShowLive2D == 1 and 0 or 1;
    csharp.CryptoPrefs.SetInt("new_option_skin_show_live2d",self.isShowLive2D);
    self:RefreshLive2DState();
    local resName = CommonHelper.GetSpineResName(self.curSelectRoleId,self.curSelectSKinId,0)
    if self.isShowLive2D == 1 and CommonHelper.CheckRoleSpineExist(resName) == false then
        Event.Brocast(InternalEvt.load_preload_spine, {resName})
        CommonHelper.ShowTips(i18NStr.Resource_download_state_3)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    self.curSelectRoleId = nil;
    self.curSelectSKinId = nil;
    SoundManager.StopAudioByType(SoundType.Voice)
    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
end

--界面销毁
function M:OnDestroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M

