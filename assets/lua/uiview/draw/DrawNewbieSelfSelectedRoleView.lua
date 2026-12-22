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

function M:ctor()

end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DrawNewbieSelfSelectedRoleViewBinder
---@field roleNameTitle UnityEngine.UI.Text
---@field tipDesc UnityEngine.UI.Text
---@field certainDesc UnityEngine.UI.Text
---@field certainButton UnityEngine.GameObject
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
---@field cV UnityEngine.UI.Text
---@field normalSkinName UnityEngine.UI.Text
---@field skinName UnityEngine.UI.Text
---@field ylButton UnityEngine.GameObject
---@field ylTips UnityEngine.UI.Text
---@field role UnityEngine.UI.Image
---@field closeBtn UnityEngine.GameObject
---@field title UnityEngine.UI.Text
---@field lBNode UnityEngine.GameObject
---@field leftNode UnityEngine.GameObject
---@field certainButton UnityEngine.GameObject
---@field certainDesc UnityEngine.GameObject
---@field roleTitle UnityEngine.GameObject
---@field roleView UnityEngine.GameObject
---@field skinView UnityEngine.GameObject
function M:OnBindVariable()
    ---@type DrawNewbieSelfSelectedRoleViewBinder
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

    self.isShowLive2D = 0;
    self.prefabLoader = PrefabLoader.new()
    self.role_list_view = SimpleListView.new(self.uiElemsBinder.roleViewcontent, self.uiElemsBinder.roleItem, self.OnInitRoleHead, self.OnUpdateRoleHead, self)
    self.role_skin_list_view = SimpleListView.new(self.uiElemsBinder.skinViewcontent, self.uiElemsBinder.skinItem, self.OnInitSkinRoleHead, self.OnUpdateSkinRoleHead, self)
    self.skin_list_view = SimpleListView.new(self.uiElemsBinder.skinAvatarcontent, self.uiElemsBinder.skinAvatarItem, self.OnInitSkinHead, self.OnUpdateSkinHead, self)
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
    elemsBinder.gray:SetActive(data.isOwn);
    elemsBinder.ownState:SetActive(data.isOwn);
    elemsBinder.select:SetActive(data.itemId==self.curSelectRoleId);
    elemsBinder.ups:SetActive(data.itemId == self.curUpRoleId);
    elemsBinder.unOwnState:SetActive(false)
    if data.itemId == self.curSelectRoleId then
        self.curSelectRoleData = data;
    end
    elemsBinder.skinUp:SetActive(false)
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
        CommonHelper.GameFlowLog("gacha_targeted_choose_char")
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
    if self.curUpSkinId ~= 0 and self.curUpSkinId ~= nil then
        local skin_cfg_item = Configuration.role_skin_config[self.curUpSkinId]
        if data.roleId == skin_cfg_item.role_id then
            elemsBinder.skinUp:SetActive(true)
        else
            elemsBinder.skinUp:SetActive(false)
        end
    else
        elemsBinder.skinUp:SetActive(false)
    end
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
    if data.isOwn == false and self.showType == 2 and data.skinId == self.curUpSkinId then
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

---@param optionPoolType number 5:女 4:男
---@param showType number 1:角色 2:皮肤
---@param roleId number up角色ID
function M:OnShow(optionPoolType,showType,upRoleId,skinId)
    --self.timerTable = TimerTable.new()
    self.optionPoolType = optionPoolType
    self.showType = showType
    self.curUpRoleId  = upRoleId
    self.curSelectRoleId = upRoleId
    if upRoleId then
        self.curSelectSKinId = 0;
    end
    self.curUpSkinId = skinId
    if self.showType == 1 then
        --local data = self.shopModel:GetOptionUpList(self.optionPoolType)
        --if data then
        --    self.optionPoolListInfo = data[self.optionPoolType]
        --else
            self.shopModel:optionalPoolGetUpList(EnumDefine.CardPoolType.optionPool)
        --end
        self.shopModel:optionalSkinGetChooseList()
        --self.optionSkinListInfo = self.playerModel:GetRoleSkinListData()
        --if self.optionSkinListInfo == nil  or (self.curSelectRoleId ~= nil and self.optionSkinListInfo[self.curSelectRoleId] == nil) then
        --    self.playerModel:getSkinInfo(self.curSelectRoleId);
        --end
        self.uiElemsBinder.title.text = i18NStr.selfpick_gacha_step2_title
        self.uiElemsBinder.selecttips.text = i18NStr.selfpick_gacha_step2_text
        self.uiElemsBinder.skinTop:SetActive(false)
        self.uiElemsBinder.roleTop:SetActive(true)
    else
        --local data = self.shopModel:GetOptionSkins();
        --if data then
        --    self.optionPoolListInfo = self.shopModel:GetOptionSkinRoles();
        --    self.optionSkinListInfo = data;
        --else
            self.shopModel:optionalSkinGetChooseList()
        --end
        self.curSelectSKinId = self.curUpSkinId;
        self.uiElemsBinder.skinTitle.text = i18NStr.selfpick_oufit_step1_title
        self.uiElemsBinder.selecttips.text = i18NStr.selfpick_oufit_step1_toast1
        self.uiElemsBinder.skinTop:SetActive(true)
        self.uiElemsBinder.roleTop:SetActive(false)
        CommonHelper.GameFlowLog("outfit_targeted_choose1")
    end
    self.uiElemsBinder.ylButton:SetActive(self.showType == 1)
    self.uiElemsBinder.selling:SetActive(false);
    self.isShowLive2D = csharp.CryptoPrefs.GetInt("option_skin_show_live2d",0);
    self:RefreshInfo()
    self:RefreshLive2DState()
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
        self.uiElemsBinder.roleNameTitle.text = i18NStr.selfpick_gacha_step2_pool_male
    else
        self.uiElemsBinder.roleNameTitle.text = i18NStr.selfpick_gacha_step2_pool_female
    end
    self.uiElemsBinder.tipDesc.text = i18NStr.selfpick_gacha_step2_pool_text1.."\n"..i18NStr.selfpick_gacha_step2_pool_text2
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
            self:RefreshSkinListInfo();
        end
    end
    self:CheckRoleBtnState();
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
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.certainSkinButton, self.OnClickCertain)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.certainRoleButton, self.OnClickCertain)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ylButton, self.OnClickYL)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.checkRoleButton, self.OnClickCheckRole)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.outfitButton, self.OnClickOutfit)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.animationButton, self.OnClickAnimation)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.live2dButton, self.OnClickLive2D)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.defaultRole, self.OnSelectDefaultSkin)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.tipsButton, self.OnClickTips)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.skinHelp, self.OnHelp)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeSkinTips, self.OnCloseSkinTips)
    Event.AddSelfListener(self, NetEvt.optionalPoolGetUpList, self.OnGetUpList)
    Event.AddSelfListener(self, NetEvt.optionalSkinGetChooseList, self.OnGetSkinList)
    Event.AddSelfListener(self,NetEvt.optionalPoolChooseUp,self.OnOptionalPoolChooseUp)
    Event.AddSelfListener(self,NetEvt.optionalPoolStart,self.OnOptionalPoolChooseUp)
    Event.AddSelfListener(self,NetEvt.optionalSkinChoose,self.OnOptionalSkinChooseUp)
    Event.AddSelfListener(self,NetEvt.optionalSkinStart,self.OnOptionalSkinChooseUp)
    Event.AddSelfListener(self,NetEvt.buyProduct,self.OnBuyProduct)

    --Event.AddSelfListener(self,NetEvt.getSkinInfo,self.OnGetSkinInfo)
end

function M:CheckRoleBtnState()
    if self.showType == 1 then
        self.uiElemsBinder.roleDisable:SetActive(true)
        if self.curSelectRoleData and self.curSelectRoleData.isOwn == false and self.curSelectRoleData.itemId ~= self.curUpRoleId then
            self.uiElemsBinder.roleDisable:SetActive(false)
        end
    else
        self.uiElemsBinder.skinDisable:SetActive(true)

        if self.curSelectSkinData and self.curSelectSKinId ~= 0 and self.curSelectSkinData.isSelling == false and self.curUpSkinId ~= self.curSelectSKinId and self.curSelectSkinData.isOwn == false then
            self.uiElemsBinder.skinDisable:SetActive(false)
        end
    end
end

function M:OnClickTips()
    UIHelper.ShowView(UIViewDef.DrawSelfSelectedContent,EnumDefine.CardPoolType.optionPool);
end

function M:OnHelp()
    UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedRuler);
end

function M:OnCloseSkinTips()
    self.uiElemsBinder.fullTips:SetActive(false);
end

function M:CheckSkinALlOwn()
    if self.showType == 2 and self.shopModel:CheckOptionSkinCanChange() then
        self.uiElemsBinder.fullTips:SetActive(true);
    else
        self.uiElemsBinder.fullTips:SetActive(false);
    end
end

function M:OnGetUpList(data)
    local _data = self.shopModel:GetOptionUpList()
    if _data then
        self.optionPoolListInfo = _data[self.optionPoolType]
    end
    self:RefreshInfo();
end

function M:OnGetSkinInfo(data)
    self.optionSkinListInfo = self.playerModel:GetRoleSkinListData()
    self:RefreshSkinListInfo();
end

function M:OnOptionalPoolChooseUp(data,req_data)
    self.curUpRoleId = req_data.upRoleId;
    --self:RefreshListInfo();
    --self:CheckRoleBtnState();
    self.shopModel:optionalPoolGetUpList(EnumDefine.CardPoolType.optionPool)
    self:Close()
end

function M:OnOptionalSkinChooseUp(data,req_data)
    self.curUpSkinId = req_data.skinId;
    self.shopModel:optionalSkinGetChooseList()
    self:Close();
end

function M:OnBuyProduct(data,req_data)
    if self.showType == 2 and self.curSelectSkinData and self.curSelectSkinData.skinId == req_data.itemId then
        self:Close();
    end
end

function M:OnGetSkinList(data)
    self.optionSkinListInfo = self.shopModel:GetOptionSkins()
    if self.showType == 1 then
        self:RefreshSkinListInfo();
    else
        self.optionPoolListInfo = self.shopModel:GetOptionSkinRoles()
        self:RefreshInfo()
        self:RefreshSkinListInfo()
    end
    self:CheckSkinALlOwn()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickCertain()

    if self.showType == 1 then--角色

        if self.curSelectRoleId == nil or self.curSelectRoleData == nil then
            CommonHelper.GameFlowLog("gacha_targeted_choose_char_confirm",1)
            CommonHelper.ShowTips(i18NStr.selfpick_gacha_step2_toast1)
            return
        end
        if self.curSelectRoleData.isOwn then
            CommonHelper.GameFlowLog("gacha_targeted_choose_char_confirm",2)
            CommonHelper.ShowTips(i18NStr.selfpick_gacha_step2_toast2)
            return
        end
        if self.curSelectRoleData.itemId == self.curUpRoleId then
            return
        end
        CommonHelper.GameFlowLog("gacha_targeted_choose_char_confirm",0)
        UIHelper.ShowView(UIViewDef.DrawNewbieRoleSelect,self.curSelectRoleData)
    else

        if self.curSelectSKinId == nil or self.curSelectSkinData == nil or self.curSelectSKinId == 0 then
            if self.curSelectSKinId == 0 then
                CommonHelper.ShowTips(i18NStr.selfpick_oufit_step1_toast2)
                CommonHelper.GameFlowLog("outfit_targeted_choose2",2)
            else
                CommonHelper.ShowTips(i18NStr.selfpick_oufit_step1_toast1)
                CommonHelper.GameFlowLog("outfit_targeted_choose2",1)
            end
            return
        end
        if self.curUpSkinId ~= nil and self.curUpSkinId == self.curSelectSKinId then
             return
        end
        if self.curSelectSkinData.isOwn then
            CommonHelper.GameFlowLog("outfit_targeted_choose2",3)
            CommonHelper.ShowTips(i18NStr.selfpick_oufit_step1_toast3)
            return
        end
        if self.curSelectSkinData.isSelling then
            CommonHelper.GameFlowLog("outfit_targeted_choose2",4)
            CommonHelper.ShowTips(i18NStr.selfpick_oufit_step1_toast4)
            return;
        end
        CommonHelper.GameFlowLog("outfit_targeted_choose2",0)
        UIHelper.ShowView(UIViewDef.DrawNewbieSkinSelect,self.curSelectSkinData)
       -- self.shopModel:optionalSkinChoose(self.optionPoolType,self.curSelectSKinId)
    end
end

function M:OnClickYL()
    UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedRuler)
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
    csharp.CryptoPrefs.SetInt("option_skin_show_live2d",self.isShowLive2D);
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
