--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/9/6 18:17:15
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.call_back = nil
    self.shop_data = nil
    self.cur_num = 1
    self.pay_info = nil
    self.product_info = nil
    self.has_pay_num = 0
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow(shop_data, call_back, is_not_disable_btn,isFLHS)
    self.shop_data = shop_data
    self.call_back = call_back
    self.is_not_disable_btn = is_not_disable_btn
    self.product_info = shop_data.product
    self.pay_info = shop_data.payment
    self.leftNum = self.shop_data.leftNum or self.shop_data.times
    self:RefreshShopShow()
    self.uiElemsBinder.okbtn.gameObject:SetActive(false)
    if isFLHS then
        self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMeeting", "tanchuang_di")
        self.uiElemsBinder.closeBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarActivityMeeting", "tanchuang_guanbi")
    else
        self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonPopup, "common_pop_frame_medium")
        self.uiElemsBinder.closeBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ComeBackMain", "common_popup_btn_close_0")
    end
    self:OnUserItemList()
end

--订阅事件
function M:OnInitEvent()
   
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.reducebtn,self.OnClickReduce)
    UITools.AddSelfClickHandle(self,uiElemsBinder.addBtn,self.OnClickAdd)
    UITools.AddSelfClickHandle(self,uiElemsBinder.addTenBtn,self.OnClickAddMax)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okbtn, self.OnClickOk)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickReduce()

    if self.cur_num > 1 then
        self.cur_num = self.cur_num  - 1
    end
    self:RefreshCostShow()
end

function M:GetItemNumMax()
    ---@type BagpackModel
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local ownHaveNum = bagpackModel:GetItemNum(self.pay_info.itemId)
    local itemPrice = self.pay_info.count
    local maxGetNum = 1
    if itemPrice == nil or itemPrice == 0 then
        maxGetNum = 1
    else
        maxGetNum = ownHaveNum // itemPrice
    end
    local leftNum = self.leftNum or 1
    if maxGetNum > leftNum then
        maxGetNum = leftNum
    end
    return maxGetNum
end

function M:OnClickAddMax()
    self.cur_num = self:GetItemNumMax()
      --[[  if self.cur_num + 10 <= self.shop_data.leftNum or self.shop_data.leftNum < 0 then
            self.cur_num = self.cur_num  + 10
        end]]
    self:RefreshCostShow()
end

function M:OnClickOk()
    if self.call_back then
        self.call_back(self.cur_num)
    end
end

function M:OnClickAdd()
        if self.cur_num + 1 <= self.leftNum or self.leftNum < 0 then
            self.cur_num = self.cur_num  + 1
        end
        self:RefreshCostShow()
end

function M:RefreshCostShow()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.addNum.text = self.cur_num

    local format_color = self.has_pay_num >= self.cur_num * self.pay_info.count  and  "%s" or "<color=#F56D96>%s</color>"
    uiElemsBinder.totalCostNum.text = string.format(format_color,self.cur_num * self.pay_info.count) 
    local state = self.has_pay_num >= self.cur_num * self.pay_info.count and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray
    if not self.is_not_disable_btn then
        uiElemsBinder.okbtn:SetState(state)
    end
end

function M:RefreshShopShow()

    local product_info = self.product_info
    local pay_info = self.pay_info
    local uiElemsBinder = self.uiElemsBinder
    local item_id = self.shop_data.product.itemId
    local item_cfg
    local title_cfg

    if product_info.category == EnumDefine.Category.Title then
        title_cfg=Configuration.title_config[item_id]
    else
        item_cfg = Configuration.item_config[item_id]
    end

    if item_cfg == nil and title_cfg == nil then
        return 
    end

    local pay_cfg = Configuration.item_config[pay_info.itemId]
    if pay_cfg then
        local sprite = self.uiResLoaderCmptCache:LoadItem(pay_cfg.icon)
        uiElemsBinder.costIcon.sprite = sprite
        uiElemsBinder.costIcon2.sprite = sprite
        uiElemsBinder.costIcon3.sprite = sprite      
    end
    if title_cfg then
        uiElemsBinder.nameTxt.text = string.format("%s x %s", i18NStr["title_name_"..item_id], product_info.count)
        uiElemsBinder.itemDes.text = i18NStr["title_source_"..item_id]
        uiElemsBinder.quality.gameObject:SetActive(false)
    elseif item_cfg then
        uiElemsBinder.nameTxt.text = string.format("%s x %s", item_cfg.name, product_info.count)
        uiElemsBinder.itemDes.text = item_cfg.des
    end
    uiElemsBinder.priceTxt.text = pay_info.count
    uiElemsBinder.totalHasNum.text = ""

    local format_color = self.has_pay_num >= self.cur_num * self.pay_info.count and  "%s" or "<color=#F56D96>%s</color>"
    uiElemsBinder.totalCostNum.text = string.format(format_color, pay_info.count * self.cur_num) 
    uiElemsBinder.addNum.text = 1
    --至少要能买得起一个才显示
    uiElemsBinder.addTenBtn.gameObject:SetActive((self.leftNum >= 1 or self.leftNum < 0) and self.has_pay_num >= self.pay_info.count )

    --是否显示quality
    CommonHelper.SetQualitySprite(uiElemsBinder.quality,item_cfg,self.uiResLoaderCmptCache)

    if self.leftNum == 1 then
        uiElemsBinder.buyNode:SetActive(false)
        uiElemsBinder.totalNode:SetActive(false)
        uiElemsBinder.hasNode:SetActive(false)
    else
        uiElemsBinder.totalNode:SetActive(true)
        uiElemsBinder.hasNode:SetActive(true)
        uiElemsBinder.buyNode:SetActive(true)
    end

    if self.shop_data.monthRefresh then
        uiElemsBinder.leftRoot:SetActive(true)
        uiElemsBinder.leftNumName.text = i18NStr.EXCHANGE_LEFT_MONTH_NUM
        uiElemsBinder.leftNum.text = self.shop_data.maxNum - self.shop_data.exchangeNum
    else
        uiElemsBinder.leftRoot:SetActive(false)
    end

    if item_id == EnumDefine.VirtualItemID.Ticket then
        uiElemsBinder.icon.sprite =  self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        uiElemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
        uiElemsBinder.icon:SetNativeSize()
    elseif item_id == EnumDefine.VirtualItemID.Coin then
        uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        uiElemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
        uiElemsBinder.icon:SetNativeSize()
    else
        if item_cfg and item_cfg.type == EnumDefine.ItemType.AvatarFrame then
            uiElemsBinder.icon.gameObject:SetActive(false)
            if uiElemsBinder.avatarFrame ~= nil then
                local frame_id = item_id
                CommonHelper.SetAvatarFrame(frame_id,uiElemsBinder.avatarFrame.transform,nil, nil)
            end
        elseif item_cfg and item_cfg.type == EnumDefine.ItemType.PersonalHead then
            uiElemsBinder.icon.sprite = UIHelper.LoadCustomHead(item_id,nil,nil,nil,self.uiResLoaderCmptCache)
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
            uiElemsBinder.icon:SetNativeSize()
        else
            if title_cfg then
                uiElemsBinder.icon.gameObject:SetActive(false)
                CommonHelper.LoadTitle(uiElemsBinder.avatarFrame.transform, item_id, self.uiResLoaderCmptCache)
            else
                uiElemsBinder.icon.gameObject:SetActive(true)
                uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                uiElemsBinder.icon:SetNativeSize()
            end
        end

        if item_cfg and (item_cfg.type == EnumDefine.ItemType.Tablecloth or item_cfg.type == EnumDefine.ItemType.SpecialEffect or item_cfg.type == EnumDefine.ItemType.LiZhiEffect) then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
        else
            if title_cfg then
                uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.83, 0.83, 0.83)
            else
                uiElemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
            end
        end
    end

    if item_cfg and item_cfg.frame ~= nil and item_cfg.frame ~= "" then
        if item_cfg.type == EnumDefine.ItemType.SceneEffect or item_cfg.type == EnumDefine.ItemType.Tablecloth or item_cfg.type == EnumDefine.ItemType.SpecialEffect or item_cfg.type == EnumDefine.ItemType.LiZhiEffect then
            --桌布特效加底框
            uiElemsBinder.frame.gameObject:SetActive(true)
            uiElemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_skill")
            uiElemsBinder.frame:SetNativeSize()
        else
            uiElemsBinder.frame.gameObject:SetActive(false)
        end
    else
        uiElemsBinder.frame.gameObject:SetActive(false)
    end
end

function M:OnUserItemList(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.okbtn.gameObject:SetActive(true)
    local pro_num = self.bagpackModel:GetItemNum(self.product_info.itemId)
    if self.product_info.category == 4 then
        ---@type PlayerModel
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local isHaveTitle = playerModel:IsTileHave(self.product_info.itemId)
        pro_num = isHaveTitle and 1 or 0
    end
    uiElemsBinder.hasNum.text = FormatUtil.FormatAmout7(pro_num)
    local pay_num = self.bagpackModel:GetItemNum(self.pay_info.itemId)
    uiElemsBinder.totalHasNum.text = FormatUtil.FormatAmout7(pay_num)
    self.has_pay_num = pay_num
    local format_color = self.has_pay_num >= self.cur_num * self.pay_info.count  and  "%s" or "<color=#F56D96>%s</color>"
    uiElemsBinder.totalCostNum.text = string.format(format_color,self.cur_num * self.pay_info.count) 

    local state = self.has_pay_num >= self.pay_info.count and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray
    if not self.is_not_disable_btn then
        uiElemsBinder.okbtn:SetState(state)
    end

    --至少要能买得起一个才显示
    uiElemsBinder.addTenBtn.gameObject:SetActive((self.leftNum >= 1 or self.leftNum < 0) and self.has_pay_num >= self.pay_info.count )

end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.okTxt.text = i18NStr.EXCHANGE_BTN_OK
    uiElemsBinder.buyNumName.text = i18NStr.EX_NUM_TIT
    uiElemsBinder.totalName.text = i18NStr.EXCHANGE_TOTAL
    uiElemsBinder.hasName2.text = i18NStr.EXCHANGE_HAS_CONSUME
    uiElemsBinder.priceName.text = i18NStr.EXCHANGE_PRICE
    uiElemsBinder.hasName.text = i18NStr.EXCHANGE_HAS_NAME
    uiElemsBinder.titleTxt.text = i18NStr.EXCHANGE_TITLE
end

return M
