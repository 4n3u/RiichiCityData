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
local MultiToggleComp = require "UIView.Common.MultiToggleComp"

local M = class(UIViewBase)
--当期固定皮肤
-- local curFixedSkinId=1005003
-- local curRole=10050
local curFixedSkinId=1003606
local curRole=10036
local tabConfigs = {
    {giftId=EnumDefine.SpecialPackType.HyzSpS5,skin_id=1003606,roleID=10036},
    {giftId=EnumDefine.SpecialPackType.LengQuanGift,skin_id=1003603,roleID=10036},
    {giftId=EnumDefine.SpecialPackType.HyzSpGift,skin_id=1003604,roleID=10036},
    {giftId=EnumDefine.SpecialPackType.YaZiGift,skin_id=1003602,roleID=10036},
}

function M:ctor()

end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ResplendentLadderBlessingBinder
---@field roleImg UnityEngine.UI.Image
---@field obtainNowButtonObj UnityEngine.GameObject
---@field topPickTitleImg UnityEngine.UI.Image
---@field roleNameImg UnityEngine.UI.Image
---@field campionDescTxt UnityEngine.UI.Text
---@field roleTagImg UnityEngine.UI.Image
---@field jumpButtonObj UnityEngine.GameObject
---@field state2Obj UnityEngine.GameObject
---@field luckValTxt UnityEngine.UI.Text
---@field dateTxt UnityEngine.UI.Text
---@field todayLuckTxt UnityEngine.UI.Text
---@field state1Obj UnityEngine.GameObject
---@field acceptButtonObj UnityEngine.GameObject
---@field acceptTextTxt UnityEngine.UI.Text
---@field todayBlessingDecTxt UnityEngine.UI.Text
---@field logoImg UnityEngine.UI.Image
---@field tipsDescTxt UnityEngine.UI.Text
---@field closeButtonObj UnityEngine.GameObject
---@field obtainTextTxt UnityEngine.UI.Text
---@field campionBgObj UnityEngine.GameObject
---@field rcAnimator UnityEngine.Component
---@field roleNameText UnityEngine.UI.Text
---@field cvNameText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type ResplendentLadderBlessingBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.menu_tabs = MultiToggleComp.new(self.uiElemsBinder.tags, 1, nil, self.OnTabChange, self)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.cur_select_tab = 1;
    self.ownState = {};
    self:RefreshViewInfo();
    ---@type ResplendentLadderModel
    self.resplendentLadderModel = GameModules.ModelMgr:GetModel(EModelType.ResplendentLadderModel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.playerModel:getSkinInfo(curRole)
    self.resplendentLadderModel:dazzlingShowChampionWish()

end

function M:OnTabChange(idx, pre_select_idx)
    self.cur_select_tab = idx;
    self:RefreshViewInfo();
end

function M:RefreshViewInfo()
    local role_res = "center_role"..self.cur_select_tab;

    self.uiElemsBinder.roleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ResplendentLadderBlessing", role_res);
    self.uiElemsBinder.roleImg:SetNativeSize();
    self:RefreshOwnState();
    self.uiElemsBinder.dateTxt.text = os.date("%Y-%m-%d", os.time())
    if self.cur_select_tab == 1 then
        self.uiElemsBinder.campionBgObj:SetActive(true)
        self.uiElemsBinder.topPickTitleImg.gameObject:SetActive(true)
    else
        self.uiElemsBinder.campionBgObj:SetActive(false)
        self.uiElemsBinder.topPickTitleImg.gameObject:SetActive(false)
    end
    if self.uiElemsBinder.speRoleNameList then
        for i=1, #self.uiElemsBinder.speRoleNameList do
            self.uiElemsBinder.speRoleNameList[i].gameObject:SetActive( self.cur_select_tab == i)
        end
    end
end

function M:PlayBubble(val)
    self.effect_id = GameModules.EffectMgr:PlayEffect(EResType.UI, "RoleFeedShinningXinJIng", EffectType.TOP,Vector3(0,0,0),2);
    local effect = GameModules.EffectMgr:GetEffectTrans(self.effect_id)
    if effect ~= nil then
        local binder = CommonHelper.GetUIElemBinder(effect.gameObject)
        binder.value.text = i18NStr.SHINING_LADDER_HEART.." +"..val
    end
end

function M:RefreshOwnState()
    local config = tabConfigs[self.cur_select_tab]
    if config then
        if not self.ownState[config.giftId] then
            self.uiElemsBinder.obtainTextTxt.text = i18NStr.SHINING_LADDER_BLESSING_OBTAIN
        else
            self.uiElemsBinder.obtainTextTxt.text = i18NStr.SHOP_ALD_HAVE
        end
        self.uiElemsBinder.roleNameText.text=i18NStr["role_name_" .. config.roleID]
        self.uiElemsBinder.cvNameText.text="CV: "..i18NStr["role_cv_name_" .. config.roleID]
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeButtonObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.jumpButtonObj, self.OnClickJump)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.obtainNowButtonObj, self.OnClickObtainNow)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.acceptButtonObj, self.OnClickAcceptButton)
    Event.AddSelfListener(self, NetEvt.dazzlingShowChampionWish, self.OnDazzlingShowChampionWish)
    Event.AddSelfListener(self, NetEvt.dazzlingChampionWish, self.OnDazzlingChampionWish)
    Event.AddSelfListener(self, NetEvt.specialBag, self.OnSpecialBag)
    Event.AddSelfListener(self, NetEvt.getSkinInfo,self.OnSkinInfo)
    if self.uiElemsBinder.speJumpBtnList then
        for i=1, #self.uiElemsBinder.speJumpBtnList do
            UITools.AddSelfClickHandle(self, self.uiElemsBinder.speJumpBtnList[i].gameObject, self.OnClickJump)
        end
    end
end

---@param data dazzlingShowChampionWishData
function M:OnDazzlingShowChampionWish(data,req_data)
    if data.status == 1 then
        self.uiElemsBinder.state1Obj:SetActive(true)
        self.uiElemsBinder.state2Obj:SetActive(false)
    else
        self.uiElemsBinder.state1Obj:SetActive(false)
        self.uiElemsBinder.state2Obj:SetActive(true)
        self.uiElemsBinder.luckValTxt.text = data.awardValue;
    end

    local skinIds=data.addShowSkinIDs
    local addFixedSkin=true
    for k, v in pairs(skinIds) do
        if v == curFixedSkinId then
            addFixedSkin=false
            break
        end
    end
    if addFixedSkin then
        table.insert(skinIds,1,curFixedSkinId)
    end
    local tags=self.uiElemsBinder.tags

    for i = 1, #tags do
        tags[i]:SetActive(false)
    end

    local showingCount = 0
    for i = 1, #tags do
        if #skinIds > 1 and #skinIds>=i then
            local skinId=skinIds[i]
            for k,v in pairs(tabConfigs) do
                if v.skin_id == skinId then
                    tags[k]:SetActive(true)
                    showingCount = showingCount + 1
                end
            end
        end
    end
    self.uiElemsBinder.scroll_View:SetActive(showingCount > 1)
end

---@param data dazzlingChampionWishInfo
function M:OnDazzlingChampionWish(data,req_data)
    self.uiElemsBinder.state1Obj:SetActive(false)
    self.uiElemsBinder.state2Obj:SetActive(true)
    self.uiElemsBinder.luckValTxt.text = data.awardValue;
    self:PlayBubble(data.awardValue);
end
function M:OnSkinInfo()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    for i, v in pairs(tabConfigs) do
        local isExit = false;
        if playerModel:IsOwnSkin(v.roleID, v.skin_id) then
            isExit = true
        end
        self.ownState[v.giftId] = isExit;
    end

    self:RefreshOwnState();
end
function M:OnSpecialBag()
    --[[
    local datas = self.activityModel:GetSpecialPacks()
    for i, v in pairs(tabConfigs) do
        local isExit = false;
        for j, pack in pairs(datas) do
            if pack.bagType == v.giftId then
                isExit = true;
                local product_info = pack.discountGiftBagInfo[1]
                for _,_v in pairs(product_info.hasItemList or {}) do
                    if _v.itemID == v.skin_id then
                        isExit = false;
                    end
                end
            end
        end
        self.ownState[v.giftId] = isExit;
    end
    --]]
    self.playerModel:getSkinInfo(curRole)
end

function M:OnClickJump()
    local config = tabConfigs[self.cur_select_tab]
    if config then
        UIHelper.ShowView(UIViewDef.RoleDes, nil,0,config.roleID,nil,nil,0)
    end
end

function M:OnClickObtainNow()
    local config = tabConfigs[self.cur_select_tab]
    if not self.ownState[config.giftId] then
        UIHelper.ShowView(UIViewDef.SpecialPack, false, config.giftId);
    end
end

function M:OnClickAcceptButton()
    self.resplendentLadderModel:dazzlingChampionWish()
end

function M:OnClickClose()
    self:Close();
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.tipsDescTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.SHINING_LADDER_BLESSING_INFO_S5_TOP1)
end

return M
