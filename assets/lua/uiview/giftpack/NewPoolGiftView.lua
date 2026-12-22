--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/3/2 14:22:52
    Comment:
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

local ITEM_SKU = "com.riichicity.happywoods_31021";
local role_config = {
    {
        role_id = 10005,
        awake_id = 1000501,
        skin_id = 1000502,
        like_id = 11035,
        awake_img = "center_image_shazi",
        awake_emoji = "center_image_biaoqing_shazi",
        meet_img = "center_role_shazi",
        limit_icon = "center_image_xianshi_di_shazi",
        limit_name = "center_image_xianshi_shazi",
        skin_name = "center_image_name_shazi",
        title = "center_image_biaoti_shazi",
        awake_img2 = "center_role_shazi",
        color_format = "<color=#000000>%s</color>",
        soul_img = "center_role_3",
        pos_x = -160,
        awake_pos = {x = 295.5,y = 0 ,z = 0 },
        awake_size = { x = 829,y = 935,z = 0},
        
    },
    {
        role_id = 10003,
        awake_id = 1000301,
        skin_id = 1000302,
        like_id = 11040,
        awake_img = "center_image_dongfang",
        awake_emoji = "center_image_biaoqing_dongfang",
        meet_img = "center_role_dongfang",
        limit_icon = "center_image_xianshi_di_dongfang",
        limit_name = "center_image_xianshi_dongfang",
        skin_name = "center_image_name_dongfang",
        title = "center_image_biaoti_dongfang",
        awake_img2 = "center_role_dongfang",
        soul_img = "center_role_2",
        color_format = "<color=#433756>%s</color>",
        pos_x = -10,
        awake_pos = {x = 310.5,y = -3.5 ,z = 0 },
        awake_size = { x = 799,y = 860,z = 0},
    },
    {
        role_id = 10006,
        awake_id = 1000601,
        skin_id = 1000602,
        like_id = 11037,
        awake_img = "center_image_tianhai",
        awake_emoji = "center_image_biaoqing_tianhai",
        meet_img = "center_role_tianhai",
        limit_icon = "center_image_xianshi_di_tianhai",
        limit_name = "center_image_xianshi_tianhai",
        skin_name = "center_image_name_tianhai",
        title = "center_image_biaoti_tianhai",
        awake_img2 = "center_role_tianhai",
        soul_img = "center_role_1",
        color_format = "<color=#5A3C40>%s</color>",
        pos_x = 0,
        awake_pos = {x = 297,y = -30.5 ,z = 0 },
        awake_size = { x = 826,y = 854,z = 0},
    },
    {
        role_id = 10004,
        awake_id = 1000401,
        skin_id = 1000402,
        like_id = 11033,
        awake_img = "center_image_jiugui",
        awake_emoji = "center_image_biaoqing_lianxin",
        meet_img = "center_role_lianxin",
        limit_icon = "center_image_xianshi_di_lianxin",
        limit_name = "center_image_xianshi_lianxin",
        skin_name = "center_image_name_lianxin",
        title = "center_image_biaoti_lianxin",
        awake_img2 = "center_role_jiugui",
        soul_img = "center_role_4",
        color_format = "<color=#4C363F>%s</color>",
        pos_x = -25,
        awake_pos = {x = 309,y = -22 ,z = 0 },
        awake_size = { x = 802,y = 833,z = 0},
    }
}

local main_roles = { 10006,10003,10005,10004}

local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(56/255, 141/255, 200/255, 1),
}

local TabType = {
    Soul = 1,--觉醒之魂
    Normal  = 2,--专项引荐
    Meet  =  3,--初见
}

local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1) 
local lightColor = Color.New(1, 1, 1, 1)   

local get_time_step = function(nTime)
    local d, h, m, s
    d = math.floor(nTime / 3600 / 24)
    nTime = nTime - 3600 * 24 * d
    h = math.floor(nTime / 3600)
    nTime = nTime - 3600 * h
    m = math.floor(nTime / 60)
    s = nTime - 60 * m
    return d,h,m,s
end


function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay);
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.mainBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.mainNode)
    self.meetBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.meetNode)
    self.awakeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.awakeNode)
    self.soulBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.soulNode)
    self.ctrlBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.ctrlNode)
    self.ctrlBinder.priceTxt.text = "--"
    self.meetBinder.outBtn:GetComponent("Button").enabled = true
    self.main_roles_binders = {}
    for k,go in pairs(self.mainBinder.roleInfos or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.main_roles_binders,ele)
    end

    self.soul_role_binders = {}
    for k,go in pairs(self.soulBinder.roles or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.soul_role_binders,ele)
    end

    self.meet_goods_binders = {}
    for k, go in pairs(self.meetBinder.goods or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.meet_goods_binders,ele)
    end

    self.tabs = MultiToggleComp.new(self.ctrlBinder.tabs, 1, tab_clolors, self.OnTabChange, self)

    self.select_awake_cfg = nil
    self.meet_idx = 1
    self.awake_idx = 1
    self.bagpack_type = nil
    self.data = nil
    self.cur_select_type = TabType.Normal
    self.limitPoolTime = nil
    self.meet_goods = {}
    self.like_goods = {}
    self.focus_jump = false

end

function M:OnRefresh( ... )
    self.data = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.NewPoolGift)
    self:OnTabChange(self.cur_select_type)
end

function M:SetPackData(data)
    self.data = data
    self.bagpack_type = data.bagType
end

function M:SetDefaultIndex(skin_id)
    self.cur_select_type = TabType.Meet
    self.focus_jump = true
    for idx,v in pairs(role_config or {}) do
       if v.skin_id == skin_id then
         self.meet_idx = idx
         break
       end 
    end
end


function M:OnShow()

    self.timerTable = TimerTable.new()
    --首次打开界面
    if self.shopModel:GetJumpToPack() ==nil and self.shopModel.newerPoolDrawRoleId and self.shopModel.newerPoolDrawRoleId>0 then
        local playerModel=GameModules.ModelMgr:GetModel(EModelType.Player);

        csharp.PlayerPrefs.SetInt(tostring(playerModel:GetUserID()).."_"..PrefsKey.special_newPoolGift_first_show_panel,1)
        csharp.PlayerPrefs.DeleteKey(tostring(playerModel:GetUserID()).."_"..PrefsKey.special_newPoolGift_first_show_red_point)
        local newerPoolDrawRoleId=self.shopModel.newerPoolDrawRoleId
        if  newerPoolDrawRoleId == 10005 then
            self.shopModel:SetJumpToPack(3,1)
        elseif newerPoolDrawRoleId == 10003 then
            self.shopModel:SetJumpToPack(3,2)
        elseif newerPoolDrawRoleId == 10006 then
            self.shopModel:SetJumpToPack(3,3)
        elseif newerPoolDrawRoleId == 10004 then
            self.shopModel:SetJumpToPack(3,4)
        end
        Event.Brocast(InternalEvt.refresh_local_special_redpoint)
    end


    local bags = self.data.newerPoolGifts
    local last_idx = nil 

    if not self.focus_jump then
        for idx, cfg in pairs(role_config or {}) do
            for k,data in pairs(bags or {} ) do
                if data.roleId == cfg.role_id then
                    local product_info = data.discountGiftBagInfo[1]
                    if #product_info.hasItemList < 3 then
                        last_idx = idx
                        self.meet_idx = idx
                        break
                    end
                end
            end
            if last_idx then
                break
            end
        end
    end
    local jump_to_pack = self.shopModel:GetJumpToPack()
    if jump_to_pack and jump_to_pack.tab == TabType.Meet then
        self.shopModel:SetJumpToPack(nil)
        self.cur_select_type = TabType.Meet
        if jump_to_pack.meet_idx then
            self.meet_idx = jump_to_pack.meet_idx 
        end
    end
    self.focus_jump = false
    self.tabs:SetSelect(self.cur_select_type)
    self:OnTabChange(self.cur_select_type)
    self:TryGetCountDown()
    self.uiElemsBinder.koreanRuleNode:SetActive(false)
    if CommonHelper.IsShowKoreanBuyRule() then
        self.uiElemsBinder.koreanRuleNode:SetActive(true)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.RemoveSelfClickHandle(self, uiElemsBinder.title)
    UITools.AddSelfClickHandle(self, uiElemsBinder.title, self.OnTitleClick)

    local meetBinder = self.meetBinder
    UITools.RemoveSelfClickHandle(self, meetBinder.rightBtn)
    UITools.RemoveSelfClickHandle(self, meetBinder.leftBtn)
    UITools.RemoveSelfClickHandle(self, meetBinder.tipBtn)
    UITools.RemoveSelfClickHandle(self, meetBinder.buyBtn)
    UITools.RemoveSelfClickHandle(self, meetBinder.outBtn)

    UITools.AddSelfClickHandle(self, meetBinder.rightBtn, self.OnClickMeetRight)
    UITools.AddSelfClickHandle(self, meetBinder.leftBtn, self.OnClickMeetLeft)
    UITools.AddSelfClickHandle(self, meetBinder.tipBtn, self.OnClickMeetTip)
    UITools.AddSelfClickHandle(self, meetBinder.buyBtn, self.OnClickMeetBuy)
    UITools.AddSelfClickHandle(self, meetBinder.outBtn, self.OnClickMeetOut)

    for idx,ele in pairs(self.meet_goods_binders or {}) do
        UITools.RemoveSelfClickHandle(self,ele.goods.gameObject)
        UITools.AddSelfClickHandle(self,ele.goods.gameObject,self.OnClickMeetGoods,idx)
    end

    local ctrlBinder = self.ctrlBinder
    UITools.RemoveSelfClickHandle(self, ctrlBinder.buyBtn)
    UITools.RemoveSelfClickHandle(self, ctrlBinder.drawBtn)
    UITools.AddSelfClickHandle(self, ctrlBinder.buyBtn, self.OnClickCtrlBuy)
    UITools.AddSelfClickHandle(self, ctrlBinder.drawBtn, self.OnClickCtrlDraw)

    for idx,ele in pairs(self.main_roles_binders or {}) do
        UITools.RemoveSelfClickHandle(self, ele.watchBtn)
        UITools.AddSelfClickHandle(self,ele.watchBtn,self.OnClickWatch,idx)
    end

    for idx,ele in pairs(self.soul_role_binders or {}) do
        UITools.RemoveSelfClickHandle(self, ele.watchBtn)
        UITools.RemoveSelfClickHandle(self, ele.wakeBtn)
        UITools.RemoveSelfClickHandle(self, ele.roleItem)
        UITools.AddSelfClickHandle(self,ele.watchBtn,self.OnClickSoulWatch,idx)
        UITools.AddSelfClickHandle(self,ele.wakeBtn,self.OnClickFasterWake,idx)
        UITools.AddSelfClickHandle(self,ele.roleItem,self.OnClickSoulItem,idx)
        local cfg = role_config[idx]
        ele.rolePoster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SpecialRecSoul",cfg.soul_img)
    end
    local awakeBinder = self.awakeBinder
    UITools.RemoveSelfClickHandle(self, awakeBinder.closeBtn)
    UITools.RemoveSelfClickHandle(self, awakeBinder.wayGift.gameObject)
    UITools.RemoveSelfClickHandle(self, awakeBinder.leftBtn)
    UITools.RemoveSelfClickHandle(self, awakeBinder.rightBtn)
    UITools.AddSelfClickHandle(self,awakeBinder.closeBtn,self.OnClickSoulClose)
    UITools.AddSelfClickHandle(self,awakeBinder.wayGift.gameObject,self.OnClickAwakeGoods)
    UITools.AddSelfClickHandle(self,awakeBinder.leftBtn,self.OnClickAwakeLeft)
    UITools.AddSelfClickHandle(self,awakeBinder.rightBtn,self.OnClickAakeRight)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    self.uiElemsBinder.koreanRuleText.fnOnHrefClick = function(funName,paramStr)
        CommonHelper.ShowStoveRuleAlert();
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.timer then
        self.timer:Stop()
        self.timer = nil
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickCtrlBuy()

    CommonHelper.GameFlowLog("tendrawtoken_7point99_click")
    if self.bagpack_type == nil then
        return
    end   
    if self.data.state == 2 then
       --可购买
       local data = {}
       data.currencyID = 0
       data.currencyNum = 0
       data.discount = 0
       data.exchangeLeft = 1
       data.isExchangeLimit = false
       data.isLimit = false
       data.itemID = 31021
       data.labelType = 4
       data.leftTime = 0
       data.num = 1
       data.productID = 463
       data.productPrice = self.price
       data.productSKU = ITEM_SKU
       data.secondLabel = 0
       UIHelper.ShowView(UIViewDef.GiftExchange,data,3)
    end
end

function M:OnClickCtrlDraw()
    CommonHelper.GameFlowLog("tendrawtoken_7point99_click")
     if self.data.state == 3 then
        --前往招募
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.NewbePool)       
     end
end

function M:OnClickMeetGoods(go,idx)
    local goods =self.meet_goods[self.meet_idx]
    local id = goods[idx].itemID
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = 1}, go.transform.position)
end

function M:OnClickWatch(go,idx)
    local role_id = main_roles[idx]
    if UIHelper.IsViewShow(UIViewDef.RoleDes) then
        UIHelper.HideView(UIViewDef.RoleDes)
    end
    UIHelper.ShowView(UIViewDef.RoleDes, nil,0,role_id,nil,nil,0)
end

function M:OnClickSoulWatch(go,idx)
    local cfg = role_config[idx]
    if UIHelper.IsViewShow(UIViewDef.RoleDes) then
        UIHelper.HideView(UIViewDef.RoleDes)
    end
    UIHelper.ShowView(UIViewDef.RoleDes, nil,0,cfg.role_id,nil,nil,0)
end

function M:OnClickSoulItem(go,idx)

    local cfg = role_config[idx]
    self.select_awake_cfg = cfg
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.awakeNode:SetActive(true)
    self.awake_idx = idx
    self:RefreshAwakeInfo(cfg)
end

function M:OnClickAwakeLeft()
    self.awake_idx = self.awake_idx - 1
    if self.awake_idx <= 0 then
        self.awake_idx = #role_config
    end
    local cfg = role_config[self.awake_idx]
    self.select_awake_cfg = cfg
    self:RefreshAwakeInfo(cfg)
end

function M:OnClickAakeRight()
    self.awake_idx = self.awake_idx + 1
    if self.awake_idx > #role_config then
        self.awake_idx = 1
    end
    local cfg = role_config[self.awake_idx]
    self.select_awake_cfg = cfg
    self:RefreshAwakeInfo(cfg)
end

function M:OnClickFasterWake(go,idx)
    local cfg = role_config[idx]
    local role_id = cfg.role_id
    local skin_id = cfg.awake_id
    UIHelper.ShowView(UIViewDef.RoleCharging,role_id,skin_id,0)
end

function M:OnClickSoulClose()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.awakeNode:SetActive(false)
end

function M:OnClickAwakeGoods(go)

    if self.select_awake_cfg == nil then
        return
    end
    local id = self.like_goods[self.select_awake_cfg.role_id]
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = 1}, go.transform.position)
end

function M:OnTabChange(idx,pre_idx)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.mainNode:SetActive(idx == TabType.Normal)
    uiElemsBinder.meetNode:SetActive(idx == TabType.Meet)
    uiElemsBinder.soulNode:SetActive(idx == TabType.Soul)
    uiElemsBinder.awakeNode:SetActive(false)

    self.cur_select_type = idx
    local ctrlBinder = self.ctrlBinder
    ctrlBinder.limitFlag.gameObject:SetActive(false)
    ctrlBinder.tabs[2]:SetActive(idx ~= TabType.Normal)

    if idx == TabType.Normal then
        self:RefreshBaseInfo()
    else
        ctrlBinder.buyBtn:SetActive(false)
        ctrlBinder.drawBtn:SetActive(false)
        ctrlBinder.outBtn:SetActive(false)
    end

    if idx == TabType.Meet then
        --选中哪一个皮肤礼包
        self:RefreshMeetInfo()
    end

    if idx == TabType.Soul then
        self:RefreshSoulInfo()
    end 
end

function M:RefreshBaseInfo()

    local ctrlBinder = self.ctrlBinder
    if self.bagpack_type == nil or self.data == nil then
        return
    end
    if self.cur_select_type == TabType.Normal then
        local state = self.data.state
        ctrlBinder.buyBtn:SetActive(state == 2)
        ctrlBinder.drawBtn:SetActive(state == 3)
        ctrlBinder.outBtn:SetActive(state == 1)
    else
        ctrlBinder.buyBtn:SetActive(false)
        ctrlBinder.drawBtn:SetActive(false)
        ctrlBinder.outBtn:SetActive(false)
    end

    local product_info = self.data.discountGiftBagInfo[1]
    ctrlBinder.priceTxt.text = product_info.realCurrencyNum

    if self.data.state == 2 then
        local product = self.payModel:GetProductWithID(ITEM_SKU)
        if product ~= nil and CommonHelper.IsOtherPay() == false then
            self.price = product.metadata.localizedPrice
            ctrlBinder.priceTxt.text = tostring(product.metadata.isoCurrencyCode).." "..LuaUtil.NumToStr(product.metadata.localizedPrice)
        else
            local currency, price,orinPrice = self.payModel:GetCurCurrency(ITEM_SKU)
            self.price = price
            if currency == EnumDefine.PayCurrency.USD then
                ctrlBinder.priceTxt.text = currency.." "..string.format("%.2f", price)
            else
                ctrlBinder.priceTxt.text =currency.." "..math.floor(price)
            end
        end
    end
end

function M:GetHasDrawRole(role_id)

    local newerPoolGifts = self.data.newerPoolGifts
    for _,v in pairs(newerPoolGifts or {}) do
        if v.roleId == role_id then
            return v.roleExist
        end
    end
    return false
end

function M:RefreshSoulInfo()
    --激活哪一个
    for idx,ele in pairs(self.soul_role_binders or {}) do
        local cfg  = role_config[idx]
        local has_role = self:GetHasDrawRole(cfg.role_id)
        ele.select:SetActive(has_role)
        ele.wakeBtn:SetActive(has_role)
    end
end

function M:RefreshAwakeInfo(cfg)

    local awakeBinder = self.awakeBinder
    awakeBinder.roleName.text = i18NStr["role_name_"..cfg.role_id]
    awakeBinder.normalPoster.sprite = LocalizationUtil.GetLanSprite(cfg.awake_img,"SpecialRecAwake",self.uiResLoaderCmptCache)
    awakeBinder.wayEmoji.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SpecialRecAwake",cfg.awake_emoji)
    awakeBinder.rolePoster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SpecialRecAwake",cfg.awake_img2)
    awakeBinder.rolePosterRtf.anchoredPosition = cache_vec3:Set(cfg.awake_pos.x,cfg.awake_pos.y,cfg.awake_pos.z)
    awakeBinder.rolePosterRtf.sizeDelta = cache_vec3:Set(cfg.awake_size.x,cfg.awake_size.y,cfg.awake_size.z)

    --找到喜欢的特殊礼物
    local like_id = cfg.like_id
    local role_config = Configuration.role_config[cfg.role_id]
    if role_config then
        for k ,v in ipairs(role_config.like_gifts) do
            local item_cfg = Configuration.item_config[v]
            local is_speical = EnumDefine.ItemQualitySample[item_cfg.frame] == 5
            if is_speical then
                like_id = v
                break
            end
        end
    end
    self.like_goods[cfg.role_id] = like_id
    local item_cfg = Configuration.item_config[like_id]
    if item_cfg then
        awakeBinder.goods.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
    end
    
    for idx,go in pairs(awakeBinder.dots or {}) do
        go:SetActive(idx == self.awake_idx)
    end
end

function M:RefreshDots()
    local meetBinder = self.meetBinder
    for idx,go in pairs(meetBinder.dots or {}) do
        go:SetActive(idx == self.meet_idx)
    end
end

function M:RefreshMeetInfo()

    local cfg = role_config[self.meet_idx]
    local meetBinder = self.meetBinder
    meetBinder.rolePoster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SpecialRecMeet",cfg.meet_img)
    meetBinder.rolePoster:SetNativeSize()
    meetBinder.limitIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SpecialRecMeet",cfg.limit_icon)
    meetBinder.limitName.sprite = LocalizationUtil.GetLanSprite(cfg.limit_name,"SpecialRecMeet",self.uiResLoaderCmptCache)
    meetBinder.skinName.sprite = LocalizationUtil.GetLanSprite(cfg.skin_name,"SpecialRecMeet",self.uiResLoaderCmptCache)
    meetBinder.skinName:SetNativeSize()
    meetBinder.rolePosterRtf.anchoredPosition = cache_vec3:Set(cfg.pos_x,1,0)
    meetBinder.title.sprite = LocalizationUtil.GetLanSprite(cfg.title,"SpecialRecMeet",self.uiResLoaderCmptCache)
    meetBinder.title:SetNativeSize()
    meetBinder.roleName.text = string.format(cfg.color_format,i18NStr["role_name_"..cfg.role_id]) 
    local bags = self.data.newerPoolGifts
    local data = nil
    for k,v in pairs(bags or {} ) do
        if v.roleId == cfg.role_id then
            data = v
            break
        end
    end

    if data == nil then
        return 
    end

    local skin_id = nil
    local goods = {}
    for k,v in pairs(data.itemList or {}) do
        if v.itemModule ~= 1 then
            table.insert(goods,v)
        else
            skin_id = v.itemID
        end
    end
    self.meet_goods[self.meet_idx] = goods
    local product_info = data.discountGiftBagInfo[1]
    local get_has_that_item = function(id)
        for _,v in pairs(product_info.hasItemList or {}) do
            if v.itemID == id then
                return true
            end
        end
        return false
    end

    for idx,ele in pairs(self.meet_goods_binders or {}) do
        local id = goods[idx].itemID
        local item_cfg = Configuration.item_config[id]
        if item_cfg then

            if item_cfg.type == EnumDefine.ItemType.CardBack then
                ele.itemName.text = i18NStr.WHITELOVER_SPECIALPACK_TILES_TIPS
            elseif item_cfg.type == EnumDefine.ItemType.Tablecloth then
                ele.itemName.text = i18NStr.WHITELOVER_SPECIALPACK_TABLETOPS_TIPS
            end
            ele.goods.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            ele.goods:SetNativeSize()
            ele.bg:SetActive(item_cfg.type == EnumDefine.ItemType.Tablecloth)
            local has = get_has_that_item(id)
            ele.goods.color = has and greyColor or lightColor
        end
    end

    meetBinder.buyCost.text = product_info.realCurrencyNum
    meetBinder.buyCutCost.text = product_info.fullCurrencyNum
    meetBinder.newPrice.text = product_info.realCurrencyNum
    meetBinder.originPrice.text = product_info.fullCurrencyNum

    local has_skin = get_has_that_item(skin_id)
    meetBinder.ownTag.gameObject:SetActive(has_skin)
    local can_buy = self.data.state == 1
    local isShowBuy = can_buy and #product_info.hasItemList < 3
    meetBinder.outBtn:SetActive(not can_buy and #product_info.hasItemList < 3 )
    meetBinder.hasBtn:SetActive(#product_info.hasItemList >= 3)
    meetBinder.buyBtn:SetActive(isShowBuy)
    meetBinder.limitFlag.gameObject:SetActive(isShowBuy)
    --是否有折扣
    meetBinder.buyCut:SetActive(#product_info.hasItemList <= 0)
    meetBinder.buyAld:SetActive(#product_info.hasItemList >= 3)
    meetBinder.buyNor:SetActive(#product_info.hasItemList < 3)
    meetBinder.cutTag:SetActive(#product_info.hasItemList <= 0)
    meetBinder.originPrice.gameObject:SetActive(#product_info.hasItemList <= 0)
    meetBinder.outCutTag:SetActive(#product_info.hasItemList <= 0)

    self:RefreshDots()
end

function M:OnTitleClick()
    UIHelper.ShowView(UIViewDef.Draw)
    UIHelper.HideView(UIViewDef.SpecialPack)
end

function M:OnClickMeetRight()
    self.meet_idx = self.meet_idx + 1
    if self.meet_idx > #role_config then
        self.meet_idx = 1
    end
   
    self:RefreshMeetInfo()
    CommonHelper.GameFlowLog("tendrawtoken_banner_char_switch")
end

function M:OnClickMeetLeft()
    self.meet_idx = self.meet_idx - 1
    if self.meet_idx <= 0 then
        self.meet_idx = #role_config
    end
    self:RefreshMeetInfo()
    CommonHelper.GameFlowLog("tendrawtoken_banner_char_switch")
end

function M:OnClickMeetTip(go)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.DRAW_RECOMMENDED_SHOP_RULE_2, go.transform.position)
    CommonHelper.GameFlowLog("tendrawtoken_outfitstore_info_click")
end

function M:OnClickMeetBuy()
    local cfg = role_config[self.meet_idx]
    local bags = self.data.newerPoolGifts
    local data = nil
    for k,v in pairs(bags or {} ) do
        if v.roleId == cfg.role_id then
            data = v
            break
        end
    end
    if data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.SpecialBagBuy,data,cfg.skin_id)
end

function M:OnClickMeetOut()
    CommonHelper.ShowTips(i18NStr.DRAW_RECOMMENDED_SHOP_TIPS_1)
end

function M:OnBuyProduct(data,req_data)
    self.activityModel:specialBag()
end


function M:TryGetCountDown()
    self.limitPoolTime = nil
  
    local pool_list = self.shopModel:GetPoolList()
    for k,v in pairs(pool_list or {}) do
        if v and v.pool == EnumDefine.CardPoolType.NewbePool then
            self.limitPoolTime = v.leftTime - (Time.realtimeSinceStartup - v.recv_time) + 2 
            break
        end
    end

    if self.limitPoolTime and self.limitPoolTime > 0 then
        self:RefreshTimeStr()
        --[[if not self.meetBinder.timeBg.activeSelf then
            self.meetBinder.timeBg:SetActive(true)
        end]]
        self.timer = self.timerTable:Append(function()
            self.limitPoolTime = self.limitPoolTime - 1
            if  self.limitPoolTime <= 0 then
                if self.timer then
                    self.timer:Stop()
                    self.timer = nil
                end
                UIHelper.HideView(UIViewDef.SpecialPack)
                UIHelper.HideView(UIViewDef.SpecialBagBuy)
                CommonHelper.ShowTips(i18NStr.DRAW_ANN_END)
            else
                --更新界面显示
               self:RefreshTimeStr()
            end
        end,1,-1)
    elseif self.limitPoolTime == nil then
        if self.timer then
            self.timer:Stop()
            self.timer = nil
        end
        UIHelper.HideView(UIViewDef.SpecialPack)
        UIHelper.HideView(UIViewDef.SpecialBagBuy)
        CommonHelper.ShowTips(i18NStr.DRAW_ANN_END)
    end
end

function M:RefreshTimeStr()
    local d,h,m,s = get_time_step(self.limitPoolTime)
   --[[ local time_str = ""
    if d > 0  then
        --显示天数 
        time_str = string.format(i18NStr.SHOP_LESS_TIME_1,d,h,m)
    else
        --显示小时
        if m > 0 then
            time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,m)
        else
            --不足一分钟
            time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,1)
        end
    end
    local show_str = string.format("<color=#ffffff>%s</color>",time_str)
    self.meetBinder.timeTxt.text = string.format(i18NStr.ACTIVITY_OUTFIT_TIME_LEFT,show_str)]]
    local limitTimeStr = string.format("%s:%s:%s",self:AddZeroNum(h),self:AddZeroNum(m),self:AddZeroNum(s))
    self.meetBinder.limitTimeText.text = limitTimeStr
end

function M:AddZeroNum(num)
    num = tonumber(num)
    num = math.floor(num)
    local resultStr
    if num and num >= 0 and num < 10 then
        resultStr = "0"..num
    else
        resultStr = tostring(num)
    end
    return resultStr
end

function M:UpdateLanguage()

    for idx,ele in pairs(self.main_roles_binders or {}) do
        local role_id = main_roles[idx]
        ele.roleName.text = i18NStr["role_name_"..role_id]
        ele.cvName.text = string.format("CV: %s",i18NStr["role_cv_name_"..role_id])
    end
    local mainBinder = self.mainBinder
    LocalizationUtil.UpdateUILanguage(mainBinder)
  
    local soulBinder = self.soulBinder
    soulBinder.tipTxt.text = i18NStr.DRAW_RECOMMENED_TEN_DRAW_TIPS2
    for idx,ele in pairs(self.soul_role_binders or {}) do
        local cfg = role_config[idx]
        ele.roleName.text = i18NStr["role_name_"..cfg.role_id]
        ele.cvName.text = string.format("CV: %s",i18NStr["role_cv_name_"..cfg.role_id])
        ele.wakeTxt.text = i18NStr.DRAW_RECOMMENED_TEN_DRAW_AWAKE_BTN1
    end

    local meetBinder = self.meetBinder
    meetBinder.hasTxt.text = i18NStr.SHOP_ALD_HAVE
    meetBinder.outTip.text = ""--i18NStr.DRAW_RECOMMENED_TEN_DRAW_TIPS4
    meetBinder.cutTxt.text = "20%\nOFF"
    LocalizationUtil.UpdateUILanguage(meetBinder)

    local awakeBinder = self.awakeBinder
    awakeBinder.roleWake.text = i18NStr.AWAKEN
    awakeBinder.normalTitle.text = i18NStr.DRAW_RECOMMENED_TEN_DRAW_POPUP_TITLE1
    awakeBinder.normalTip.text = i18NStr.DRAW_RECOMMENED_TEN_DRAW_POPUP_TIPS1
    awakeBinder.wayTitle.text = i18NStr.DRAW_RECOMMENED_TEN_DRAW_POPUP_TITLE2
    awakeBinder.wayTip.text = i18NStr.DRAW_RECOMMENED_TEN_DRAW_POPUP_TIPS2

    local ctrlBinder = self.ctrlBinder
    ctrlBinder.drawTxt.text = i18NStr.DRAW_RECOMMENED_TEN_DRAW_BTN3
    ctrlBinder.outTxt.text =  i18NStr.CHARACTER_LIST_TAB_OWNED
    self.tabs:UpdateName({i18NStr.DRAW_RECOMMENED_TEN_DRAW_BTN1,i18NStr.SPECIAL_PACK_NAME_12,i18NStr.DRAW_RECOMMENED_TEN_DRAW_BTN2})

end

return M
