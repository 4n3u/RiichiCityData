local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase);
local SimpleListView = require "UIView.Common.SimpleListView"
local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0, 0)
local TimerTable = require "Common/TimerTable"
local DOTween = csharp.DOTween
--[[
--皮肤主题
    skinTheme = {
        WhiteSweet=1,--白色甜心
        HotSpring=2,--和风温泉
        BlueMind=3,--蓝色回忆
        Halloween=4,--万圣夜
        SnowWish=5,--雪之祝福
        MoonVisit=6,--月至巡礼
        GrandCeremony=7--盛典之邀
    },
]]
local menus_configs = {
    {
        tab_type = EnumDefine.skinTheme.FourthYearSkin,
        name = "SKIN_THEME_TAG_31",
        currency = { "outfitBg"},
        redpoint = false,
        local_key = "FourthYearSkin_red",
        local_val = 30,
    },
    {
        tab_type = EnumDefine.skinTheme.JiaoZhiDeJiXia,
        name = "SKIN_THEME_TAG_19",
        currency = { "outfitBg"},
        redpoint = false,
        local_key = "JiaoZhiDeJiXia_red",
        local_val = 19,
    },
    {
        tab_type = EnumDefine.skinTheme.Halloween,
        name = "SKIN_THEME_TAG_4",
        currency = { "outfitBg"},
        redpoint = false,
        local_key = "Halloween_red",
        local_val = 4,
    },
    {
        tab_type = EnumDefine.skinTheme.FanHuaChunRiJi,
        name = "SKIN_THEME_TAG_22",
        currency = { "outfitBg"},
        redpoint = false,
        local_key = "FanHuaChunRiJi_red",
        local_val = 22,
    },
    {
        tab_type = EnumDefine.skinTheme.YingJiDefeng,
        name = "SKIN_THEME_TAG_13",
        currency = { "outfitBg"},
        redpoint = false,
        local_key = "YingJiDefeng_red",
        local_val = 13,
    },
    {
        tab_type = EnumDefine.skinTheme.AThousandMeet,
        name = "SKIN_THEME_TAG_28",
        currency = { "outfitBg"},
        redpoint = false,
        local_key = "AThousandMeet_red",
        local_val = 28,
    },
    {
        tab_type = EnumDefine.skinTheme.ZhiChangXieXou,
        name = "SKIN_THEME_TAG_25",
        currency = { "outfitBg"},
        redpoint = false,
        local_key = "ZhiChangXieXou_red",
        local_val = 25,
    },
    {
        tab_type = EnumDefine.skinTheme.MoonVisit,
        name = "SKIN_THEME_TAG_6",
        currency = { "outfitBg"},
        redpoint = false,
        local_key = "MoonVisit_red",
        local_val = 6,
    },
    {
        tab_type = EnumDefine.skinTheme.NewYear,
        name = "SKIN_THEME_TAG_8",
        currency = { "outfitBg"},
        redpoint = false,
        local_key = "NewYear26_red",
        local_val = 8,
    },
    {
        tab_type = EnumDefine.skinTheme.SnowWish,
        name = "SKIN_THEME_TAG_5",
        currency = { "outfitBg"},
        redpoint = false,
        local_key = "SnowWish_red",
        local_val = 5,
    },
}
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

local OutLineColorEnum = {
    LimitSkin = Color.New(248 / 255,66 / 255,79 / 255,1),
    GiftBag = Color.New(231 / 255,109 / 255,0,1),
    NewPoolGift = Color.New(0,125 / 255,231 / 255,1),
}


function M:ctor( ... )
	
end

function M:OnInit(viewGo)
	self.skinBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.skinNode);
	self.currencyBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.currencyNode)
	self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.menu_list_view = SimpleListView.new(self.uiElemsBinder.menuContent, self.uiElemsBinder.menuItem, self.OnInitMenuItem, self.OnUpdateMenuItem, self);
    self.skin_list_view = SimpleListView.new(self.skinBinder.content, self.skinBinder.skinItem, self.OnInitSkinItem, self.OnUpdateSkinItem, self);
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop);
    self.skinThemeDic = {};
end

function M:OnInitChildView()
    local tmpUIElemsBinder = self.uiElemsBinder
    self.topcurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, tmpUIElemsBinder.currencyNode)
end

--根据主题过滤皮肤
function M:FilterSkinByTheme( skinList )
	self.skinThemeDic = {};
	for k,v in pairs(skinList) do
		local config = Configuration.role_skin_config[v.itemID];
		if config ~= nil and config.skin_theme ~= 0 then
			if self.skinThemeDic[config.skin_theme] == nil then
				self.skinThemeDic[config.skin_theme] = {};
			end
			table.insert(self.skinThemeDic[config.skin_theme],v);
		end
	end
end

function M:GetTabTypeBySkinId(skinId)
	for k,skinList in pairs(self.skinThemeDic) do
		for index,v in pairs(skinList) do
			if v.itemID == skinId then
				return k;
			end
		end
	end
	return nil;
end


function M:OnShow(tab_type,skinId)
	self.defaultShowTabType = tab_type;
	self.jump_skin_id = skinId;
	if self.defaultShowTabType == nil then
		self.defaultShowTabType = EnumDefine.skinTheme.GrandCeremony;
	end
	if self.jump_skin_id ~= nil then
		UIHelper.HideView(UIViewDef.Shop);
	end
    --self.uiElemsBinder.roleTag:SetActive(false);
	self.topcurrencyView:Show();
	self.shopModel:getProductList(EnumDefine.storeFirst.skin,0,true);
	self.menu_list_view:UpdateListData(menus_configs);
	self.buyingSkinId = 0;
	self:RollText();
    if self.defaultShowTabType == EnumDefine.skinTheme.OneSkin then
        self.menu_list_view:ScrollTo(EnumDefine.skinTheme.OneSkin )
    end
end

function M:RefreshSkinShow( ... )
	local skinList = self.skinThemeDic[self.defaultShowTabType];
	--造型
        local normal = {}
        local out = {}
        for k,v in pairs(skinList or {}) do
            if v and v.isExchangeLimit then
                table.insert(out,v)
            else
                table.insert(normal,v)
            end
        end

        for k,v in pairs(out or {}) do
            table.insert(normal,v)
        end
        
        self.skin_product_list = normal
        local scroll_to = false
        if self.jump_skin_id == nil then
            self.select_skin_idx = 1
        else
            for k,v in pairs(self.skin_product_list or {}) do
                if v and v.itemID == self.jump_skin_id then
                    self.select_skin_idx = k
                    break
                end
            end
            --self.jump_skin_id = nil
            scroll_to = true
        end
        self.skin_list_view:UpdateListData(normal)
        self:RefreshSelectSkin(self.skin_product_list[self.select_skin_idx])
end
function M:OnGetProductList(data, req_data)
	if data.firstLabel == EnumDefine.storeFirst.skin then
		self.uiElemsBinder.skinNode:SetActive(true);
		self.product_list_data = data;
		self:FilterSkinByTheme(data.productList);
		if self.jump_skin_id  ~= nil then
			self.defaultShowTabType = self:GetTabTypeBySkinId(self.jump_skin_id);
		end
		if self.defaultShowTabType == nil then
			self.defaultShowTabType = EnumDefine.skinTheme.GrandCeremony;
		end
		self:SetSelectMenu(self.defaultShowTabType);
	end
end

function M:OnInitMenuItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.header)
    UITools.AddSelfClickHandle(self, elemsBinder.header, self.OnClickMenuHeaderItem, item_info)
    for k,go in pairs(elemsBinder.body_list or {}) do
        UITools.RemoveSelfClickHandle(self, go)
        UITools.AddSelfClickHandle(self, go, self.OnClickMenuBodyItem, item_info,k)
    end
end

function M:OnClickMenuHeaderItem(go,item_info)
    local idx = item_info.data_idx
    local data = item_info.data
    local elemsBinder = item_info.elemsBinder
    if data.children ~= nil then
        self.select_root_idx = idx
        elemsBinder.nameAin.enabled = true
        elemsBinder.name_txt.gameObject:SetActive(false)
        elemsBinder.name_txt.gameObject:SetActive(true)
        if not elemsBinder.body.activeSelf then
             --展开
             self.select_child_idx = 1
             elemsBinder.body:SetActive(true)
             local child_type = data.children[self.select_child_idx].tab_type
             self:SelectMenu(data.tab_type,child_type)
             self.delayTable:Append(function()
                self.uiElemsBinder.menuList.verticalNormalizedPosition = 0
             end,0.1,1)
        else
             --收起
             elemsBinder.body:SetActive(false)
             self.uiElemsBinder.menuList.verticalNormalizedPosition = 1
        end
    else
        if idx ~= self.select_root_idx then
            self.select_root_idx = idx
            elemsBinder.nameAin.enabled = true
            elemsBinder.name_txt.gameObject:SetActive(false)
            elemsBinder.name_txt.gameObject:SetActive(true)
            self.select_child_idx = nil
            self:SelectMenu(data.tab_type,nil)
        end
    end
    self.menu_list_view:ReloadDatas()
end

function M:OnClickMenuBodyItem(go,item_info,idx)

    if idx ~= self.select_child_idx  then
        self.select_root_idx = item_info.data_idx
        self.select_child_idx = idx
       
        local elemsBinder = item_info.elemsBinder
        local ele = CommonHelper.GetUIElemBinder(elemsBinder.body_list[idx])
        ele.nameAin.enabled = true
        ele.name_txt.gameObject:SetActive(false)
        ele.name_txt.gameObject:SetActive(true)
        self.menu_list_view:ReloadDatas()
        local data = item_info.data
        local child_type = data.children[idx].tab_type
        self:SelectMenu(data.tab_type,child_type)
    end
end

function M:SelectMenu(tab1,tab2)
    local uiElemsBinder = self.uiElemsBinder
    self.defaultShowTabType = tab1;
    self:RefreshSkinShow();
end

function M:Get_menu_idx_by_type(tab_type)
    for k,v in pairs(menus_configs or {}) do
        if v.children  then
            for _,child in pairs(v.children or {}) do
                if child.tab_type == tab_type then
                    return k,_
                end
            end
        else
            if v.tab_type == tab_type then
                return k,nil
            end
        end
    end
end

function M:SetSelectMenu(tab_type)
    self.is_select = true
    local tab_idx1,tab_idx2 = self:Get_menu_idx_by_type(tab_type)
    self.select_root_idx = tab_idx1
    self.select_child_idx = tab_idx2
    self:SelectMenu(tab_type)
    self.menu_list_view:ReloadDatas()
end




function M:OnUpdateMenuItem(item_info, data)

    local cur_idx = item_info.data_idx
    local elemsBinder = item_info.elemsBinder
    local color_format = "<color=#ffffff>%s</color>"
    local select = false
    if cur_idx == self.select_root_idx  then
        elemsBinder.select:SetActive(true)
        color_format = "<color=#274c75>%s</color>"
        elemsBinder.arrow.color = Color.New(14/255,84/255,134/255,1)
        select = true
        CommonHelper.SetLocalNewTagState(data.local_key,data.local_val)
    else
        elemsBinder.arrow.color = Color.New(1,1,1,1)
        elemsBinder.select:SetActive(false)
        elemsBinder.body:SetActive(false)
    end

    --是否进行了偏移
    if self.is_cut_out then
        elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_1")
    else
        elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_0")
    end
    elemsBinder.select_img:SetNativeSize()
    local body_open = elemsBinder.body.activeSelf 
    elemsBinder.arrow.gameObject:SetActive(data.children ~= nil )

    if body_open then
        elemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0,0,0)
    else
        elemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0,0,-90)
    end

    local has_red_point = self:GetHasRedPoint(data)
    elemsBinder.redPoint:SetActive(false)
    elemsBinder.newTag:SetActive(has_red_point)
    elemsBinder.discount:SetActive(false);
    
    elemsBinder.name_txt.text = string.format(color_format,i18NStr[data.name]) 

    for k,child_data in pairs( data.children or {}) do
        local item = elemsBinder.body_list[k]
        item:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(item)
        local red_point = self:GetHasRedPoint(child_data)
        ele.newTag:SetActive(red_point)
        ele.redPoint:SetActive(false)
        color_format = "<color=#eaf8fd>%s</color>"
        if self.select_child_idx == k then
            ele.select:SetActive(true)
            ele.newTag:SetActive(false)
            CommonHelper.SetLocalNewTagState(child_data.local_key,child_data.local_val)
            has_red_point = self:GetHasRedPoint(data)
            elemsBinder.newTag:SetActive(has_red_point)
        else
            ele.nameAin.enabled = false
            ele.select:SetActive(false)
        end
        ele.name_txt.text = string.format(color_format,i18NStr[child_data.name]) 
    end

    if self.is_select and select and data.children ~= nil  then
        self.is_select = false
        elemsBinder.body:SetActive(true)
        self.delayTable:Append(function()
            self.uiElemsBinder.menuList.verticalNormalizedPosition = 0
        end,0.1,0)
    end
end

function M:GetHasRedPoint(data)
    if data.children == nil then
        if data.redpoint then
            local val = CommonHelper.GetLocalNewTagShow(data.local_key,data.local_val)
            return val
        end
    else
        for k,v in pairs(data.children) do
            if v.redpoint then
                local val = CommonHelper.GetLocalNewTagShow(v.local_key,v.local_val)
                if val then
                    return true
                end
            end
        end
    end
    return false
end


function M:OnInitSkinItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.item, self.OnClickSkinItem, item_info)
end

function M:OnUpdateSkinItem(item_info,data,data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopSkins, "shop_skin_" .. data.itemID)
    elemsBinder.icon:SetNativeSize();
    local skin_name = i18NStr["skin_name_" .. data.itemID]
    local is_select = self.select_skin_idx == data_idx
    local color_format1 = "<color=#fffff>%s</color>"
    if not is_select then
        color_format1 = "<color=#2a4d71>%s</color>"
    end

    if data.skinType ~= EnumDefine.storeFirst.skin then
        elemsBinder.priceIcon.gameObject:SetActive(true)
        elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
        elemsBinder.price.text = string.format(color_format1,data.currencyNum)
        elemsBinder.price.fontSize = 36
    else
        --时尚精选，不需要显示价格
        local bagType = 0
        if data.discountBag and data.discountBag[1] and data.discountBag[1].bagType then
            bagType = data.discountBag[1].bagType
        end
        local pack_name = i18NStr["SPECIAL_PACK_NAME_"..bagType] or ""
        local get_str = ""
        if bagType == EnumDefine.SpecialPackType.NewPoolGift then
            get_str = i18NStr.SHOP_SKIN_RECOMMENDED_GACHA_BTN
        else
            get_str = string.format(i18NStr.SHOP_SKIN_BUY_TEMP_TAP,pack_name)
        end
        elemsBinder.priceIcon.gameObject:SetActive(false)
        elemsBinder.price.text = string.format(color_format1, get_str)
        elemsBinder.price.fontSize = 30
    end

    elemsBinder.skinName.text = string.format(color_format1,skin_name)
    elemsBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
    elemsBinder.ownMask:SetActive(data.isExchangeLimit and not is_select)
    elemsBinder.ownTxt.gameObject:SetActive(data.isExchangeLimit)
    elemsBinder.selectMask:SetActive(is_select)
    elemsBinder.normalMask:SetActive(not is_select and not data.isExchangeLimit )
    elemsBinder.layout:SetActive(not data.isExchangeLimit)
    local skinCfg = Configuration.role_skin_config[data.itemID]
    if skinCfg and skinCfg.skin_level and skinCfg.skin_level > 0 then
        elemsBinder.skinLevelFlag.gameObject:SetActive(true)
        elemsBinder.skinLevelFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Shop, "shop_skin_level_" .. skinCfg.skin_level)
        elemsBinder.skinLevelFlag:SetNativeSize()
    else
        elemsBinder.skinLevelFlag.gameObject:SetActive(false)
    end
    item_info.data = data
    self:UpdateSkinTime(item_info)
end

function M:UpdateSkinTime(item_info)
    local elemsBinder = item_info.elemsBinder
    local data = item_info.data
    if data.leftTime > 0 then
        elemsBinder.timeNode:SetActive(true)
        local time_str
        local d,h,m = get_time_step(data.leftTime)
        if d > 0 then
            --显示天数
            time_str = string.format(i18NStr.SHOP_SKIN_LESS_1,d,h)
        else
            --显示小时
            time_str = string.format(i18NStr.SHOP_SKIN_LESS_2,h,m)
        end
        elemsBinder.timeTxt.text = time_str
    else
        elemsBinder.timeNode:SetActive(false)
    end

    if elemsBinder.hot then
        if data.labelType == EnumDefine.productLabel.hot then
            elemsBinder.hot:SetActive(true)
        else
            elemsBinder.hot:SetActive(true)
        end
    end
end

function M:OnClickSkinItem(go,item_info)
    local idx = item_info.data_idx
    self.select_skin_idx = idx
    self.jump_skin_id =nil
    self.skin_list_view:ReloadDatas()
    self:RefreshSelectSkin(item_info.data)
end

function M:RefreshSelectSkin(data)

    if data == nil then
        return
    end
    CommonHelper.GameFlowLog("shop2_goods_outfit_item_display",data.itemID)
    local skinBinder = self.skinBinder
    local skin_cfg_item = Configuration.role_skin_config[data.itemID]
    skinBinder.skinName.text = i18NStr["skin_name_" .. data.itemID]
    skinBinder.roleName.text = i18NStr["role_name_" .. skin_cfg_item.role_id]
    skinBinder.price.text = data.currencyNum
    skinBinder.onlyBuySkinPrice.text = data.currencyNum
    skinBinder.icon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
    skinBinder.rolePoster.gameObject:SetActive(true)
    UIHelper.LoadRoleImg(skin_cfg_item.role_id, data.itemID,0, self.uiResLoaderCmptCache, skinBinder.rolePoster,EnumDefine.ShowRolePanel.Shop)
    skinBinder.limitSell.gameObject:SetActive(data.leftTime > 0)
    skinBinder.limitSell.text = i18NStr.SHOP_LIMIT_TIME
    FunctionUtil.SetOutLineColor(skinBinder.limitSellOutLine,OutLineColorEnum.LimitSkin)
    skinBinder.ownBtn:SetActive(data.isExchangeLimit)
    skinBinder.buySkinBtn:SetActive(not data.isExchangeLimit)
    if skin_cfg_item and skin_cfg_item.skin_level and skin_cfg_item.skin_level > 0 then
        skinBinder.skinLevelFlag.gameObject:SetActive(true)
        skinBinder.skinLevelFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Shop, "shop_skin_level_" .. skin_cfg_item.skin_level)
        skinBinder.skinLevelFlag:SetNativeSize()
    else
        skinBinder.skinLevelFlag.gameObject:SetActive(false)
    end
    -----
    if data.discountBag and data.discountBag[1] and data.discountBag[1].discountGiftBagInfo and data.discountBag[1].discountGiftBagInfo[1] then
        local discountGiftBagInfo = data.discountBag[1].discountGiftBagInfo[1]
        --这里区分 当期限定 or 时尚精选
        if data.skinType == EnumDefine.storeFirst.skinFeatured then
            -- 时尚精选
            skinBinder.buySkinGiftBtn:SetActive(false)
            skinBinder.onlyBuySkinBtn:SetActive(false)
            skinBinder.buySkinBtn:SetActive(false)
            --有全套了
            if data.isExchangeLimit then
                skinBinder.jumpToBuyBtn:SetActive(false)
                skinBinder.ownBtn:SetActive(true)
            else
                skinBinder.limitSell.gameObject:SetActive(true)
                local bagType = data.discountBag[1].bagType or 0
                skinBinder.jumpToBuyBtn:SetActive(true)
                skinBinder.ownBtn:SetActive(false)
                local pack_name = i18NStr["SPECIAL_PACK_NAME_"..bagType] or ""
                local btn_str = ""
                local sell_str = ""
                if bagType == EnumDefine.SpecialPackType.NewPoolGift then
                    sell_str = i18NStr.SHOP_SKIN_RECOMMENDED_GACHA_GETWAY
                    btn_str = i18NStr.SHOP_SKIN_RECOMMENDED_GACHA_BTN
                    FunctionUtil.SetOutLineColor(skinBinder.limitSellOutLine,OutLineColorEnum.NewPoolGift)
                else
                    btn_str = string.format(i18NStr.SHOP_SKIN_BUY_TEMP_BTN,pack_name)
                    sell_str = string.format(i18NStr.SHOP_SKIN_BUY_TEMP_TAP,pack_name)
                    FunctionUtil.SetOutLineColor(skinBinder.limitSellOutLine,OutLineColorEnum.GiftBag)
                end
                skinBinder.jumpWayTxt.text = btn_str
                skinBinder.limitSell.text = sell_str
            end
        else
            --当前限定
            skinBinder.buySkinGiftPrice1.text = discountGiftBagInfo.realCurrencyNum
            skinBinder.buySkinGiftPrice2.text = discountGiftBagInfo.fullCurrencyNum
            skinBinder.onlyBuySkinDes.text = i18NStr.SHOP_OUTFIT_BTN_OUTFIT_ONLY
            skinBinder.buySkinBtn:SetActive(false)
            skinBinder.jumpToBuyBtn:SetActive(false)
            --确定有礼包存在了
            --判断是否有皮肤了，如果有皮肤：显示购买相关产品礼包
            if data.isExchangeLimit then
                skinBinder.buySkinGiftPriceDes.text = i18NStr.SHOP_OUTFIT_BTN_PACK2
                skinBinder.discountGo:SetActive(false)
                skinBinder.onlyBuySkinBtn:SetActive(false)
                if discountGiftBagInfo.realCurrencyNum > 0 then
                    skinBinder.buySkinGiftBtn:SetActive(true)
                else
                    skinBinder.buySkinGiftBtn:SetActive(false)
                end
                --如果没有皮肤：显示完整礼包折扣
            else
                local has_discount = #discountGiftBagInfo.hasItemList <= 0
                skinBinder.buySkinGiftPriceDes.text = i18NStr.SHOP_OUTFIT_BTN_PACK1
                skinBinder.discountGo:SetActive(has_discount)
                skinBinder.onlyBuySkinBtn:SetActive(true)
                skinBinder.buySkinGiftBtn:SetActive(true)
            end
        end
    else
        skinBinder.jumpToBuyBtn:SetActive(false)
        skinBinder.buySkinGiftBtn:SetActive(false)
        skinBinder.onlyBuySkinBtn:SetActive(false)
    end

    if data.leftTime > 0 and (not data.isExchangeLimit) then
        skinBinder.limitNode:SetActive(true)
        local time_str
        local d,h,m = get_time_step(data.leftTime)
        if d > 0 then
            --显示天数
            time_str = string.format(i18NStr.SHOP_SKIN_LESS_1, d,h)
        else
            --显示小时
            time_str = string.format(i18NStr.SHOP_SKIN_LESS_2,h,m)
        end
        skinBinder.timeTxt.text = time_str
    else
        skinBinder.limitNode:SetActive(false)
    end
end

function M:RollText()
    -- -跑马灯
    if CommonHelper.Is95Discount() then
        self.uiElemsBinder.trumpetTxt.text = i18NStr.SHOP_AD_ROLL_2
    else
        self.uiElemsBinder.trumpetTxt.text = i18NStr.SHOP_AD_ROLL_1
    end
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.trumpetRtf)
    local text_len = self.uiElemsBinder.trumpetRtf.rect.width
    local ac1 = self.uiElemsBinder.trumpetRtf.transform:DOLocalMoveX(-text_len - (292 / 2),10)
    ac1:SetEase(csharp.Ease.Linear)
    local ac2 = self.uiElemsBinder.trumpetRtf.transform:DOLocalMoveX(292,0)
    local seq = DOTween.Sequence()
    seq:SetId("roll_shop_text")
    seq:SetAutoKill(true)
    seq:Append(ac1)
    seq:Append(ac2)
    seq:SetLoops(-1)
end


--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.getProductList, self.OnGetProductList)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)

    local skinBinder = self.skinBinder
    UITools.AddSelfClickHandle(self, skinBinder.buySkinBtn, self.OnClickBuySkin)
    UITools.AddSelfClickHandle(self, skinBinder.onlyBuySkinBtn, self.OnClickBuySkin)
    UITools.AddSelfClickHandle(self, skinBinder.buySkinGiftBtn, self.OnClickBuySkinGiftBtn)
    UITools.AddSelfClickHandle(self, skinBinder.jumpToBuyBtn, self.OnClickJumpToBuy)
    UITools.AddSelfClickHandle(self, skinBinder.roleInfoBtn, self.OnClickRoleInfo)
    UITools.AddSelfClickHandle(self, skinBinder.previewSkillBtn, self.OnClickPreviewSkill)
end

function M:OnBuyProduct(data, req_data)
    --是否购买皮肤
    if self.buyingSkinId ~= req_data.productID then
    	return;
    end
    local skin_product = nil
    if self.skin_product_list ~= nil then
        for _, product in ipairs(self.skin_product_list) do
            if product.productID == req_data.productID then
                skin_product = product
                break
            end
        end
    end

    if skin_product ~= nil then
        CommonHelper.ShowReward({[1] = {category = EnumDefine.Category.Skin, itemID = skin_product.itemID, num = 1}})
    else
        if data ~= nil and #data > 0 then
            CommonHelper.ShowReward(data)
        end
    end
    self.shopModel:getProductList(EnumDefine.storeFirst.skin,0,true);

    --装扮类之间装扮上
    if self.product_list_data ~= nil  then
        for _, product in ipairs(self.product_list_data.productList) do
           if  product.productID == req_data.productID then
                local item_cfg_item = Configuration.item_config[product.itemID]
                if item_cfg_item ~= nil then
                    if CommonHelper.IsEquip(item_cfg_item.type) then
                        local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
                        bagpackModel:equipItem(product.itemID)
                    end
                    break
                end
           end
        end
    end
end


function M:OnClickBuySkin()
    local data = self.skin_product_list[self.select_skin_idx]
    if data == nil  then
        return 
    end

    if data.isExchangeLimit then
        return
    end

    local currencyID = data.currencyID
    local currencyNum = data.currencyNum
    if currencyID == EnumDefine.VirtualItemID.Coin or currencyID == EnumDefine.VirtualItemID.Ticket or currencyID == EnumDefine.VirtualItemID.OutfitTokens then
        self.buyingSkinId = data.productID;
        UIHelper.ShowView(UIViewDef.ActivityBuySkin,data)
    end
end


function M:OnClickBuySkinGiftBtn()
    local data = self.skin_product_list[self.select_skin_idx]
    if data == nil  then
        return
    end
    if data.discountBag and data.discountBag[1] and data.discountBag[1].bagType then
        if data.isExchangeLimit then
            CommonHelper.GameFlowLog("shop2_goods_outfit_item_btn_pack_have_outfit_click", data.itemID)
        else
            CommonHelper.GameFlowLog("shop2_goods_outfit_item_btn_outfit_only_click", data.itemID)
        end

        if data.discountBag[1].bagType == EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate or data.discountBag[1].bagType == EnumDefine.SpecialPackType.SpeedFastIntegrate then
            UIHelper.ShowView(UIViewDef.SpecialPack,true,data.discountBag[1].bagType,data.itemID)
        elseif data.discountBag[1].bagType == EnumDefine.SpecialPackType.NewPoolGift then
            UIHelper.ShowView(UIViewDef.SpecialPack,true,data.discountBag[1].bagType,data.itemID)
        else
            UIHelper.ShowView(UIViewDef.SpecialPack,true,data.discountBag[1].bagType)
        end
    else

    end
end

--时尚精选--跳转到礼包
function M:OnClickJumpToBuy()
    self:OnClickBuySkinGiftBtn()
end


function M:OnClickRoleInfo()
    local data = self.skin_product_list[self.select_skin_idx]
    if data == nil  then
        return
    end
    local skin_id = data.itemID
    local role_id = tonumber(string.sub(tostring(skin_id), 1, 5))
    if UIHelper.IsViewShow(UIViewDef.RoleDes) then
        UIHelper.HideView(UIViewDef.RoleDes)
    end
    UIHelper.ShowView(UIViewDef.RoleDes, nil,skin_id,role_id,nil,nil,0)
    CommonHelper.GameFlowLog("shop2_goods_outfit_detail",skin_id)
end

function M:OnClickPreviewSkill()
    local data = self.skin_product_list[self.select_skin_idx]
    if data == nil  then
        return
    end
    local skin_id = data.itemID
    local role_id = tonumber(string.sub(tostring(skin_id), 1, 5))
    local model = 0
    CommonHelper.ShowSkillPreview(role_id,skin_id,model)
    CommonHelper.GameFlowLog("shop2_goods_outfit_animation",skin_id)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end


function M:OnClose()
	self.defaultShowTabType = nil;
	self.defaultShowSubType = nil;
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.skinBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
    self.skinBinder.previewSkillTxt.text = i18NStr.CHARACTER_ANIMATION
    self.skinBinder.roleInfoTxt.text = i18NStr.CHARACTER_DETAIL
end

--界面销毁
function M:OnDestroy()

end

return M;