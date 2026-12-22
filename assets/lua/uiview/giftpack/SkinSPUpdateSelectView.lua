--[[
    %@des
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class SkinSPUpdateSelectViewBinder
---@field closeBtn UnityEngine.GameObject
---@field titleTxt UnityEngine.UI.Text
---@field okTxt UnityEngine.UI.Text
---@field okbtn UnityEngine.GameObject
---@field shopDesc UnityEngine.UI.Text
---@field priceName UnityEngine.UI.Text
---@field costIcon UnityEngine.UI.Image
---@field costIcon2 UnityEngine.UI.Image
---@field priceTxt UnityEngine.UI.Text
---@field priceTxt2 UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field line UnityEngine.GameObject
---@field originNode UnityEngine.GameObject
---@field shopItem UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field animator UnityEngine.Animator
---@field useCardToggle UnityEngine.GameObject
---@field useText UnityEngine.UI.Text
---@field ownTxt2 UnityEngine.UI.Text
---@field ownTxt UnityEngine.UI.Text
---@field ownIconImg UnityEngine.UI.Image
---@field ownBgObj UnityEngine.GameObject
function M:OnBindVariable()
    ---@type SkinSPUpdateSelectViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.shop_list_view = SimpleListView.new(uiElemsBinder.content,uiElemsBinder.skinItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
end

function M:OnShow()
    self.curSelectUpgradeSkinId = nil
    self.curSelectSkinId = nil
    self.curSelectRoleId = nil

    self.uiElemsBinder.okbtnAnimation:SetState(EnumDefine.ButtonState.Gray)
    self.playerModel:upgradeSkinList()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okbtn,self.OnClickOk)

    Event.AddSelfListener(self, NetEvt.upgradeSkinList, self.OnUpgradeSkinList)
    Event.AddSelfListener(self, NetEvt.skinUpgrade, self.OnSkinUpgrade)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnUpgradeSkinList(data)
    local datas = data or {}
    self.shop_list_view:UpdateListData(datas)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.skin.gameObject,self.OnClickSkinItem,item_info)
end

function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local skinID = data.upgradeSkinID
    elemsBinder.skin.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopSkins, "shop_skin_" ..skinID)
    local skin_name = CommonHelper.GetRealSkinName(skinID)
    elemsBinder.shopName.text = skin_name

    local canUpgrade = (not data.upgradeSkinExist) and data.skinExist
    elemsBinder.ownBg:SetActive(not canUpgrade)
    elemsBinder.normalBg:SetActive(canUpgrade)
    elemsBinder.selectFlag:SetActive(self.curSelectSkinId == data.skinID)
    elemsBinder.mask:SetActive(not canUpgrade)

    if canUpgrade then
        elemsBinder.notHave.text = i18NStr.SP_Upgrade_Skin_State_1
    else
        if data.upgradeSkinExist then
            elemsBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
        else
            elemsBinder.ownTxt.text = i18NStr.SPECIAL_PACK_ITEM_OWNED_NOT
        end
    end
end

function M:OnClickSkinItem(go,item_info)
    local data = item_info.data
    if data then
        if data.upgradeSkinExist or not data.skinExist then
            return
        end
        self.uiElemsBinder.okbtnAnimation:SetState(EnumDefine.ButtonState.Normal)
        self.curSelectSkinId = data.skinID
        self.curSelectUpgradeSkinId = data.upgradeSkinID
        self.shop_list_view:ReloadDatas()
    end
end

function M:OnClickOk()
    if self.curSelectSkinId then
        local skinName = i18NStr["skin_name_"..self.curSelectSkinId]
        local conentStr = string.format(i18NStr.SP_Upgrade_Use_Tips_2,skinName,skinName)
        CommonHelper.ShowConfirm(conentStr, function()
            --CommonHelper.GameFlowLog("shop2_outfit_notown_popup_yes_click",self.curSelectSkinId)
            self.playerModel:skinUpgrade(self.curSelectSkinId)
        end)
    else

    end
end

function M:OnSkinUpgrade()
    CommonHelper.ShowReward({ [1] = { category = EnumDefine.Category.Skin, itemID = self.curSelectUpgradeSkinId, num = 1 } })
    --[[
    local skin_cfg_item = Configuration.role_skin_config[self.curSelectSkinId]
    UIHelper.ShowView(UIViewDef.SkinUnLock,skin_cfg_item.role_id,skin_cfg_item.skin_id,0)]]
    self.playerModel:getRoleInfo(0)
    self.bagpackModel:userItemList()
    self:Close()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.shopDesc.text = i18NStr.SP_Upgrade_Use_Tips_1
    self.uiElemsBinder.titleTxt.text = i18NStr.SP_Upgrade_Use_Title_1
end

return M
