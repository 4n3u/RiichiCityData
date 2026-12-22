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

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ResplendentLadderPromptViewBinder
---@field closeBtnGo UnityEngine.GameObject
---@field lBtnGo UnityEngine.GameObject
---@field lBtnText UnityEngine.UI.Text
---@field rBtnGo UnityEngine.GameObject
---@field rBtnText UnityEngine.UI.Text
---@field contentText UnityEngine.UI.Text
---@field titleTxt UnityEngine.UI.Text
---@field animator UnityEngine.Animator
---@field mask UnityEngine.GameObject
---@field scrollViewRect UnityEngine.Component
---@field max UnityEngine.GameObject
---@field add UnityEngine.GameObject
---@field reduce UnityEngine.GameObject
---@field addVal UnityEngine.UI.Text
---@field goodsItem UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ResplendentLadderPromptViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ResplendentLadderModel
    self.resplendentLadderModel = GameModules.ModelMgr:GetModel(EModelType.ResplendentLadderModel)
    self.itemBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.goodsItem);
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(roleId,item_info)
    --self.timerTable = TimerTable.new()
    self.showCount = 1;
    self.curShowRoleID = roleId;
    self.itemInfo = item_info
    if item_info.data.ShiningVal ~= nil then
        self.uiElemsBinder.buyLayout:SetActive(true)
        self.uiElemsBinder.contentText.gameObject:SetActive(false)
        self.uiElemsBinder.goodsItem:SetActive(false)
        self.uiElemsBinder.gift.sprite = self.uiResLoaderCmptCache:LoadItem(item_info.data.icon)
        self.uiElemsBinder.gift:SetNativeSize();
        if item_info.data.buyType == 1 then
            self.uiElemsBinder.coin.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common","common_icon_coin_top")
        else
            self.uiElemsBinder.coin.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common","common_icon_quan_top")
        end
        self.uiElemsBinder.coin:SetNativeSize();
        self:RefreshGiftInfo();
    else
        self.uiElemsBinder.buyLayout:SetActive(false)
        self.uiElemsBinder.contentText.gameObject:SetActive(true)
        self.uiElemsBinder.goodsItem:SetActive(true)
        local item_cfg = Configuration.item_config[item_info.data.itemID]
        self.itemBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        self.itemBinder.icon:SetNativeSize();
        self.itemBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            self.uiElemsBinder.contentText.text = string.format(i18NStr.SHINING_LADDER_QUICKSUPPORT_TEXT,item_cfg.name,i18NStr["role_name_" .. self.curShowRoleID])
        else
            self.uiElemsBinder.contentText.text = string.format(i18NStr.SHINING_LADDER_QUICKSUPPORT_TEXT, i18NStr["role_name_" .. self.curShowRoleID],item_cfg.name)
        end
    end
    self.uiElemsBinder.inputField.text = self.showCount
end

function M:RefreshGiftInfo()
    if self.itemInfo.data.ShiningVal ~= nil then
        self.uiElemsBinder.buyInfo1.text = i18NStr.SHINING_LADDER_QUICKSUPPORT_TEXT_1;
        self.uiElemsBinder.buyInfo2.text = string.format(i18NStr.SHINING_LADDER_QUICKSUPPORT_TEXT_2,self.itemInfo.data.cost*self.showCount,i18NStr["role_name_" .. self.curShowRoleID]);
        self.uiElemsBinder.buyInfo3.text = string.format(i18NStr.SHINING_LADDER_QUICKSUPPORT_TEXT_3,self.showCount);
        csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.buyLayout.transform);
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.rBtnGo, self.OnClickCertain)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.lBtnGo, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeBtnGo, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.add, self.OnClickAdd)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.reduce, self.OnClickReduce)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.max, self.OnClickMax)
    UITools.AddInputValueChange(self.uiElemsBinder.inputField.gameObject, function()
        if self.uiElemsBinder.inputField.text == "" then
            self.showCount = 1;
        else
            self.showCount = tonumber(self.uiElemsBinder.inputField.text);
            if self.showCount == nil then
                self.showCount = 1;
            end
        end
        local max = self:GetCurMax();
        if self.showCount > max then
            self.showCount = max
        end
        self.showCount = self.showCount == 0 and 1 or self.showCount
        self.uiElemsBinder.inputField.text = self.showCount;
        self:RefreshGiftInfo();
    end)

end

function M:OnInputValueChange(go,text)
    local value = tonumber(text);
    local max = self:GetCurMax();
    if value > max then
        value = max
    end
    self.uiElemsBinder.inputField.text = value;
    self.showCount = value;
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickCertain()
    if self.itemInfo.data.ShiningVal ~= nil then
        local cost =  self.itemInfo.data.cost*self.showCount;
        if self.itemInfo.data.buyType == 1 then
            if GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.ItemID.OwlCoin) >= cost then
                self.resplendentLadderModel:dazzlingFansItemGive(self.curShowRoleID,self.itemInfo.data.itemID,self.showCount,false,self.itemInfo)
            else
                CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10002, function()
                    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin)
                end)
            end
        else
            if GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.ItemID.FangCoupon) >= cost then
                self.resplendentLadderModel:dazzlingFansItemGive(self.curShowRoleID,self.itemInfo.data.itemID,self.showCount,false,self.itemInfo)
            else
                CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10001, function()
                    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
                end)
            end
        end
    else
        if self.itemInfo.data.num >= self.showCount then
            self.resplendentLadderModel:dazzlingGiftGive(self.curShowRoleID,self.itemInfo.data.itemID,self.showCount,self.itemInfo)
        else
            UIHelper.ShowView(UIViewDef.GoodsGetWayInfo, self.itemInfo.data.itemID)
        end
    end

    self:OnClickClose();
end

function M:GetCurMax()
    local max = 1;
    if self.itemInfo.data.ShiningVal ~= nil then
        local has_num = 0;
        if self.itemInfo.data.buyType == 1 then
            has_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.ItemID.OwlCoin)
        else
            has_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.ItemID.FangCoupon)
        end
        max = math.max(1,math.floor(has_num/self.itemInfo.data.cost));
    else
        max = self.itemInfo.data.num
    end
    return max
end

function M:OnClickAdd()
    self.showCount = self.showCount + 1
    local max = self:GetCurMax()
    if self.showCount > max then
        self.showCount = max
    end
    self.uiElemsBinder.inputField.text = self.showCount
    self:RefreshGiftInfo();
end
function M:OnClickReduce()
    if self.showCount > 1 then
        self.showCount = self.showCount - 1
        self.uiElemsBinder.inputField.text = self.showCount
    end
    self:RefreshGiftInfo();
end

function M:OnClickMax()
    self.showCount = self:GetCurMax();
    self.uiElemsBinder.inputField.text = self.showCount
    self:RefreshGiftInfo();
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
end

return M
