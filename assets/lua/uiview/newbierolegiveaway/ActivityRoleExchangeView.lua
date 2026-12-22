local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DrawExchangeBinder
---@field closeBtn UnityEngine.GameObject
---@field reducebtn UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field addTenBtn UnityEngine.GameObject
---@field addNum UnityEngine.UI.Text
---@field titleTxt UnityEngine.UI.Text
---@field icon UnityEngine.UI.Image
---@field frame UnityEngine.UI.Image
---@field nameTxt UnityEngine.UI.Text
---@field productNum UnityEngine.UI.Text
---@field itemDes UnityEngine.UI.Text
---@field priceName UnityEngine.UI.Text
---@field costIcon UnityEngine.UI.Image
---@field priceTxt UnityEngine.UI.Text
---@field buyNumName UnityEngine.UI.Text
---@field totalName UnityEngine.UI.Text
---@field costIcon2 UnityEngine.UI.Image
---@field totalCostNum UnityEngine.UI.Text
---@field hasName2 UnityEngine.UI.Text
---@field costIcon3 UnityEngine.UI.Image
---@field totalHasNum UnityEngine.UI.Text
---@field okTxt UnityEngine.UI.Text
---@field okbtn ButtonAnimation
---@field propNode UnityEngine.GameObject
---@field roleNode UnityEngine.GameObject
---@field buyNode UnityEngine.GameObject
---@field totalNode UnityEngine.GameObject
---@field hasNode UnityEngine.GameObject
---@field avatarFrame UnityEngine.GameObject
---@field hasName UnityEngine.UI.Text
---@field hasNum UnityEngine.UI.Text
---@field quality UnityEngine.UI.Image
---@field dailyGiftLeft UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type DrawExchangeBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.roleElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.roleNode)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player);
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(data,callback,ownExchangeCount)
    ---@type ActivityStoreExchange
    self.exchange_data = data
    self.callBack =  callback
    self.ownExchangeCount = ownExchangeCount
    self.uiElemsBinder.propNode:SetActive(false)
    self.uiElemsBinder.roleNode:SetActive(true)
    local roleElemsBinder = self.roleElemsBinder
    roleElemsBinder.priceTxt.text = self.exchange_data.payment.count
    roleElemsBinder.roleImg.sprite = UIHelper.LoadHeadSimple(self.exchange_data.product.itemId, 0,0, self.uiResLoaderCmptCache)
    roleElemsBinder.nameTxt.text = i18NStr["role_name_" .. self.exchange_data.product.itemId]
    roleElemsBinder.itemDes.text = i18NStr["role_intro_" .. self.exchange_data.product.itemId]
    local cfg = Configuration.item_config[self.exchange_data.payment.itemId]
    roleElemsBinder.costIcon.sprite = UIHelper.LoadItemIcon(cfg,1,self.uiResLoaderCmptCache);
    roleElemsBinder.costIcon:SetNativeSize();
    local tran = roleElemsBinder.costIcon.transform;
    tran.localScale = Vector3(0.45,0.45,0.45);
    if self.playerModel:CheckRoleIsOwn(self.exchange_data.product.itemId) then--存在，自动显示造型卡
        if roleElemsBinder.hasNum then
            roleElemsBinder.hasNum.text = 1
        end
    else
        roleElemsBinder.hasNum.text = 0
    end
    if self.exchange_data.payment.count > self.ownExchangeCount then
        roleElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Gray)
    else
        roleElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Normal)
    end
    self.uiElemsBinder.titleTxt.text = i18NStr.EX_WIN_TITLE
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfButtonClick(self,self.roleElemsBinder.okbtn,self.OnClickOk)
end

function M:OnClickOk()
    if self.exchange_data.payment.count > self.ownExchangeCount then
        return;
    end
    self:Close()
    self.callBack()
end

function M:OnClickClose()
    self:Close()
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
    LocalizationUtil.UpdateUILanguage(self.roleElemsBinder)
    local roleElemsBinder = self.roleElemsBinder
    roleElemsBinder.okTxt.text = i18NStr.EX_BTN_TIT
    roleElemsBinder.priceName.text = i18NStr.EXCHANGE_PRICE

    if roleElemsBinder.hasName ~= nil then
        roleElemsBinder.hasName.text = i18NStr.EXCHANGE_HAS_NAME
    end
end

return M