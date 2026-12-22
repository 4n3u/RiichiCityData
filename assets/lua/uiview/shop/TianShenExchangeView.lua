--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/7/26 17:27:18
    Comment: 通用的规则描述框(多用于活动说明)
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.shop_data = nil
    self.select_count = 1
end

function M:OnShow(shop_data)
    local uiElemsBinder = self.uiElemsBinder
    self.shop_data = shop_data
    if shop_data == nil then
        self:Close()
        return
    end
    local itemId = shop_data.itemID
    uiElemsBinder.buyNode:SetActive(false)
    uiElemsBinder.totalNode:SetActive(false)
    uiElemsBinder.hasNode:SetActive(false)
    if shop_data.itemCategory == EnumDefine.Category.Title then
        uiElemsBinder.frame.gameObject:SetActive(false)
        uiElemsBinder.quality.gameObject:SetActive(false)
        uiElemsBinder.icon.gameObject:SetActive(false)
        uiElemsBinder.titleRoot.gameObject:SetActive(true)
        local title_cfg = Configuration.title_config[itemId]
        if title_cfg then
            CommonHelper.LoadTitle(uiElemsBinder.titleRoot,itemId,self.uiResLoaderCmptCache)
        end
        uiElemsBinder.nameTxt.text = i18NStr["title_name_"..itemId]
        uiElemsBinder.itemDes.text = i18NStr["title_source_"..itemId]
    else
        uiElemsBinder.titleRoot.gameObject:SetActive(false)
        local item_cfg = Configuration.item_config[itemId]
        if item_cfg then
            if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                uiElemsBinder.icon.gameObject:SetActive(false)
                if uiElemsBinder.avatarFrame ~= nil then
                    CommonHelper.SetAvatarFrame(itemId,uiElemsBinder.avatarFrame.transform,nil, nil)
                end

            else   
                uiElemsBinder.icon.gameObject:SetActive(true)
                if item_cfg.type == EnumDefine.ItemType.PersonalHead then
                    uiElemsBinder.icon.sprite = UIHelper.LoadCustomHead(itemId,nil,nil,nil,self.uiResLoaderCmptCache)
                else
                    uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                end
                uiElemsBinder.icon:SetNativeSize()
            end
            if item_cfg.type == EnumDefine.ItemType.Tablecloth or item_cfg.type == EnumDefine.ItemType.SpecialEffect or item_cfg.type == EnumDefine.ItemType.LiZhiEffect then
                uiElemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
                uiElemsBinder.frame.gameObject:SetActive(true)
            else
                uiElemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
                uiElemsBinder.frame.gameObject:SetActive(false)
            end

            CommonHelper.SetQualitySprite(uiElemsBinder.quality,item_cfg,self.uiResLoaderCmptCache)
            uiElemsBinder.quality:SetNativeSize()
            uiElemsBinder.nameTxt.text = item_cfg.name
            uiElemsBinder.itemDes.text =item_cfg.des
        end
    end
    uiElemsBinder.priceTxt.text = shop_data.tokenNum
    local own_count = self.bagpackModel:GetItemNum(EnumDefine.ItemID.TianShenCoin)
    if own_count >= shop_data.tokenNum then
        uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Normal)
    else
        uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Gray)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okbtn, self.OnClickOk)
    Event.AddSelfListener(self, NetEvt.welfareShopExchange, self.OnWelfareShopExchange)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self) 
end

function M:OnClose()

end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
   
    local data = self.shopModel:GetWelfareShopList()
    if data == nil then
        return
    end
    local own_count = self.bagpackModel:GetItemNum(EnumDefine.ItemID.TianShenCoin)
    if own_count < self.shop_data.tokenNum then
        CommonHelper.ShowTips(i18NStr.shop_tab_vault_nokey_toast)
        return
    end

    local own_welfare_point = data.welfarePoints
    local need_welfare_point = self.shop_data.requiredPoints
    if need_welfare_point > own_welfare_point then
        CommonHelper.ShowTips( i18NStr.error_code_512 or i18NStr.bouns_toast)
        return
    end

    local id = self.shop_data.id
    local count = self.select_count 
    self.shopModel:welfareShopExchange(id,count)
end

function M:OnWelfareShopExchange(data,req_data)
    if req_data.id == self.shop_data.id then 
        if self.shop_data.itemCategory == EnumDefine.Category.Item then
            CommonHelper.ShowReward({[1] = {itemID = self.shop_data.itemID, num = req_data.num}})   
        end     
    end
    self:OnClickClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.okTxt.text = i18NStr.SHOP_TAB_NAME_2
    uiElemsBinder.titleTxt.text = i18NStr.EX_WIN_TITLE
    uiElemsBinder.hasName.text = i18NStr.EXCHANGE_HAS_CONSUME
    uiElemsBinder.priceName.text = i18NStr.EXCHANGE_PRICE
end

return M
