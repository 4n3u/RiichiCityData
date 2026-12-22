--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/13 20:23:59
    Comment: 抽卡兌換界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.item_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.shopModel = shopModel
    shopModel:getProductList(EnumDefine.storeFirst.draw, 0)
    shopModel:getDraw()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.getProductList, self.OnGetProductList)

    Event.AddSelfListener(self, NetEvt.getDraw, self.OnGetDraw) 
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickItem(go, item_info)
    UIHelper.ShowView(UIViewDef.DrawExchange, item_info.data)
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickItem, item_info)
    UITools.AddSelfButtonClick(self, elemsBinder.exchangeBtn, self.OnClickItem, item_info)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data.secondLabel == EnumDefine.storeSecond.role then
        --是角色
        elemsBinder.icon.gameObject:SetActive(false)
        elemsBinder.roleIcon.gameObject:SetActive(true)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_light")
        elemsBinder.roleIcon.sprite = UIHelper.LoadHeadSimple(data.itemID, 0,0, self.uiResLoaderCmptCache)
        elemsBinder.itemName.text = i18NStr["role_name_" .. data.itemID]
    else
        --是道具
        local item_cfg = Configuration.item_config[data.itemID]
        elemsBinder.icon.gameObject:SetActive(true)
        elemsBinder.roleIcon.gameObject:SetActive(false)
        if item_cfg == nil then
            logError("item_cfg is nil %s", data.itemID)
            elemsBinder.itemName.text = string.format("Unknow item %s, secondLabel %s", data.itemID, data.secondLabel)
        else
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
         
            if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                elemsBinder.icon.gameObject:SetActive(false)
                elemsBinder.avatarFrame:SetActive(true)
                CommonHelper.SetAvatarFrame(data.itemID,elemsBinder.avatarFrame.transform)
            elseif item_cfg.type == EnumDefine.ItemType.PersonalHead then
                elemsBinder.avatarFrame:SetActive(false)
                elemsBinder.icon.gameObject:SetActive(true)
                elemsBinder.icon.sprite = UIHelper.LoadCustomHead(data.itemID,nil,nil,nil,self.uiResLoaderCmptCache)
            else
                elemsBinder.avatarFrame:SetActive(false)
                elemsBinder.icon.gameObject:SetActive(true)
                elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            end
            elemsBinder.itemName.text = item_cfg.name
            if item_cfg.type == EnumDefine.ItemType.SpecialEffect or item_cfg.type == EnumDefine.ItemType.Tablecloth or item_cfg.type == EnumDefine.ItemType.LiZhiEffect or item_cfg.type == EnumDefine.ItemType.PersonalHead then
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            else
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
            end
            elemsBinder.icon:SetNativeSize()
        end
    end
    if data.isExchangeLimit then
        elemsBinder.mask:SetActive(true)
        elemsBinder.exchangeBtn:SetState(EnumDefine.ButtonState.Gray)
        if data.secondLabel == EnumDefine.storeSecond.role then
            elemsBinder.exchangeLimit.gameObject:SetActive(false)
            elemsBinder.hasIcon.gameObject:SetActive(true)
        else
            elemsBinder.exchangeLimit.gameObject:SetActive(false)
            elemsBinder.hasIcon.gameObject:SetActive(true)
        end
        elemsBinder.costIcon.sprite =  self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_CostIcon, UIHelper.GetUnCostIcon(10006))
    else
        elemsBinder.exchangeBtn:SetState(EnumDefine.ButtonState.Normal)
        elemsBinder.mask:SetActive(false)
        elemsBinder.hasIcon.gameObject:SetActive(false)
        elemsBinder.exchangeLimit.gameObject:SetActive(false)
        elemsBinder.costIcon.sprite =  self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_CostIcon, UIHelper.GetCostIcon(10006))
    end

    if data.isLimit then
        elemsBinder.limitTag:SetActive(true)
        elemsBinder.limitText.text = i18NStr.DRAW_LIMIT_TAG
    else
        elemsBinder.limitTag:SetActive(false)
    end
    elemsBinder.costNum.text = data.currencyNum
end

function M:UpdateDrawCardNum()
    local draw_info = self.shopModel:GetDrawInfo()
    if draw_info == nil then
        return
    end
    self.uiElemsBinder.hasNum.text = draw_info.exchangeCurrency
end

function M:OnGetProductList(data, req_data)
    self.item_list_view:UpdateListData(data.productList)
end

function M:SortProductList(datas)

    if datas == nil then
        return 
    end
    table.sort(datas,function(a,b)
        local num_a = a.currencyNum
        local num_b = b.currencyNum
        if num_a > num_b then
            return true
        elseif num_a < num_b then
            return false
        elseif num_a == num_b then
            return a.itemID > b.itemID
        end
    end)

    return datas
end

function M:OnGetDraw(data, req_data)
    self:UpdateDrawCardNum()
end

function M:OnBuyProduct()
    self.shopModel:getProductList(EnumDefine.storeFirst.draw, 0)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.DRAW_EXCHANGE_TITLE
end

return M
