--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/4/22 11:55:05
    Comment: 
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local color_red = Color.New(52 / 255, 115 / 255, 159 / 255, 1)
local color_black = Color.New(52 / 255, 115 / 255, 159 / 255, 1)
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(data,progress_data,show_type,ok_call)
    --self.timerTable = TimerTable.new()
    self.show_type = show_type
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.ok_call = ok_call
    log("the data is data %s",TableUtil.ToString(data))

    self.progress_data = progress_data
    self.item_data = data
    self.buy_count = 1
    self.max_buy_count = 1
    self:RefreshBtnState()
    self:RefreshShopItemInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfButtonClick(self,uiElemsBinder.okbtn,self.OnClickOK)
    UITools.AddSelfClickHandle(self,uiElemsBinder.reducebtn,self.OnClickReduce)
    UITools.AddSelfClickHandle(self,uiElemsBinder.addBtn,self.OnClickAdd)
    UITools.AddSelfClickHandle(self,uiElemsBinder.addTenBtn,self.OnClickAddTen)
end


function M:RefreshShopItemInfo()

    local uiElemsBinder = self.uiElemsBinder
    local exchangeId = self.item_data.exchangeItemId
    local isTitle
    local originId = self.item_data.originItemId
    local origin_cfg = Configuration.item_config[originId]
    local hasNumOrigin = self.bagpackModel:GetItemNum(originId)
    if self.item_data.category == EnumDefine.Category.Title then
        isTitle = true
        uiElemsBinder.frame.gameObject:SetActive(false)
        CommonHelper.LoadTitle(uiElemsBinder.icon, exchangeId, self.uiResLoaderCmptCache)
        local isHaveTitle = self.playerModel:IsTileHave(exchangeId)
        local hasNumEx = isHaveTitle and 1 or 0
        uiElemsBinder.hasNum.text = hasNumEx
        uiElemsBinder.nameTxt.text = i18NStr["title_name_"..exchangeId]
    else
        local item_cfg = Configuration.item_config[exchangeId]
        uiElemsBinder.frame.gameObject:SetActive(true)
        uiElemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
        uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        uiElemsBinder.icon:SetNativeSize()
        local hasNumEx = self.bagpackModel:GetItemNum(exchangeId)
        uiElemsBinder.hasNum.text = hasNumEx
        uiElemsBinder.nameTxt.text = i18NStr["item_name_"..exchangeId]
    end

    uiElemsBinder.productNum.text = self.item_data.exchangeItemNum
    uiElemsBinder.priceTxt.text = self.item_data.originItemNum
    uiElemsBinder.totalHasNum.text = hasNumOrigin

    log("the item data is %s",TableUtil.ToString(self.item_data))
    local desc = isTitle and i18NStr["title_source_"..exchangeId] or i18NStr["item_des_"..exchangeId]
    if self.item_data.exchangeItemExpiredAt and self.item_data.exchangeItemExpiredAt > 0 then
        uiElemsBinder.itemDes.text = string.format(desc,os.date("%Y/%m/%d", self.item_data.exchangeItemExpiredAt))
    else
        uiElemsBinder.itemDes.text = desc
    end


    --打折
    if self.show_type == 2 then
        uiElemsBinder.killBg:SetActive(true)
        uiElemsBinder.killTxt.text = math.floor(self.item_data.originItemNum * self.progress_data.discount / 100)
        self.max_buy_count = self.item_data.maxDailyTimes - self.item_data.dailyTimes

        if  self.max_buy_count <= 1 then
            uiElemsBinder.buyNode:SetActive(false)
            uiElemsBinder.totalNode_:SetActive(false)
        else
            uiElemsBinder.buyNode:SetActive(true)
            uiElemsBinder.totalNode_:SetActive(true)
        end
        uiElemsBinder.disLine:SetActive(true)
        uiElemsBinder.priceTxt.color = Color.New(157/255,178/255,221/255,1)
        uiElemsBinder.addTenBtn:SetActive(false)
    else
        self.max_buy_count = self.progress_data.maxDailyTimes - self.progress_data.dailyTimes
        if  self.max_buy_count <= 1 then
            uiElemsBinder.buyNode:SetActive(false)
        else
            uiElemsBinder.buyNode:SetActive(true)
        end
        uiElemsBinder.killBg:SetActive(false)
        uiElemsBinder.disLine:SetActive(false)
        uiElemsBinder.priceTxt.color = Color.New(0,0,0,1)
    end
    local sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Common, "common_icon_quan_small")
    if self.item_data.originItemId == 10070 then
        sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityHedge, "event_secrettrip_icon_secretcion")
    elseif self.item_data.originItemId == EnumDefine.ItemID.RoleGiveAwayJJ then
        sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonPopup", "common_icon_jj")
    end

    uiElemsBinder.costIcon.sprite = sprite
    uiElemsBinder.costIcon2.sprite = sprite
    uiElemsBinder.costIcon3.sprite = sprite
    uiElemsBinder.killIcon.sprite = sprite

end


--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickOK()
    local total_num =  self.buy_count * self.item_data.originItemNum
    if self.show_type ==  2 then
        total_num = math.floor(self.item_data.originItemNum * self.progress_data.discount / 100 ) * self.buy_count
    end

    local originId = self.item_data.originItemId
    local hasNumOrigin = self.bagpackModel:GetItemNum(originId)
    if hasNumOrigin < total_num then
        if originId == EnumDefine.ItemID.FangCoupon then
            CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10001, function()
                UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
            end)
            return;
        end
        if originId == 10070 then
            CommonHelper.ShowTips(i18NStr.EX_NOT_ENOUGH)
        end
        return;
    end
    if self.ok_call then
        self.ok_call(self.buy_count)
        self:Close()
    end
end

function M:OnClickReduce()

    self.buy_count = math.max(self.buy_count - 1,1)
    self:RefreshBtnState()
end

function M:OnClickAdd()
   self.buy_count = math.min(self.buy_count + 1, self.max_buy_count)
   self:RefreshBtnState()
end

function M:OnClickAddTen()
    local temp = self.buy_count + 10
    self.buy_count = math.min(temp, self.max_buy_count)
    self:RefreshBtnState()
end

function M:RefreshBtnState()

    local total_num =  self.buy_count * self.item_data.originItemNum
    if self.show_type ==  2 then
        total_num = math.floor(self.item_data.originItemNum * self.progress_data.discount / 100 ) * self.buy_count
    end

    local originId = self.item_data.originItemId
    local hasNumOrigin = self.bagpackModel:GetItemNum(originId)
    if hasNumOrigin >= total_num then
        self.uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Normal)
        self.uiElemsBinder.totalCostNum.color = color_black
    else
        self.uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Gray)
        self.uiElemsBinder.totalCostNum.color = color_red
    end

    self.uiElemsBinder.totalCostNum.text = total_num
    self.uiElemsBinder.addNum.text = self.buy_count
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = i18NStr.EXCHANGE_TITLE
    uiElemsBinder.hasName.text = i18NStr.EXCHANGE_HAS_NAME
    uiElemsBinder.priceName.text = i18NStr.EXCHANGE_PRICE
    uiElemsBinder.buyNumName.text = i18NStr.EXCHANGE_BUY_NUM
    uiElemsBinder.totalName.text = i18NStr.EXCHANGE_TOTAL
    uiElemsBinder.hasName2.text = i18NStr.EXCHANGE_HAS_CONSUME
    uiElemsBinder.okTxt.text = i18NStr.EXCHANGE_BTN_OK

end

return M
