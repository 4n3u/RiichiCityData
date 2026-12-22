--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/15 16:57:26
    Comment: 天神商店
]]

local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase     = require "Modules/UIView/UIViewBase"
local M              = class(UIViewBase)
local cache_vec3     = Vector3.New(0, 0, 0)

local item_type_2_name = {

    [EnumDefine.ItemType.SpecialEffect]    = "BAG_Animation_TYPE_1",
    [EnumDefine.ItemType.LiZhiEffect]      = "BAG_Animation_TYPE_2",
    [EnumDefine.ItemType.AvatarFrame]      = "BAG_MENU_4",
    [EnumDefine.ItemType.CardBack]         = "BAG_TILES_TYPE_2",
    [EnumDefine.ItemType.CardFace]         = "BAG_TILES_TYPE_1",
    [EnumDefine.ItemType.RiichiStick]      = "BAG_MENU_5",
    [EnumDefine.ItemType.TableButtonStyle] = "BAG_TAB_NAME_13",
}

---物品名字去掉前缀
local get_goods_short_name = function(origin_name, split_char,id)
    if origin_name == nil then
        return
    end
    if id == 10042 then
        return origin_name    
    end
    local names = string.split(origin_name, split_char)
    if #names > 1 then
        local res = names[2]
        for i = 3, #names do
            res = res .. split_char .. names[i]
        end
        return FormatUtil.Trim(res)
    end
    return names[1]
end


function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shopModel            = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.redTreeModel         = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    self.shop_list_view       = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.contentLayoutItem, self.OnInitContentItem, self.OnUpdateContentItem, self)
    local cur_lan = LocalizationUtil.GetLanguage()
    if cur_lan == LanguageType.English then
        uiElemsBinder.tipBtnRtf.anchoredPosition = cache_vec3:Set(-150,376,0)
    else
        uiElemsBinder.tipBtnRtf.anchoredPosition = cache_vec3:Set(-250,376,0)
    end

end

function M:OnShow()
    local shop_list = self.shopModel:GetWelfareShopList()
    if shop_list == nil then
        self.shopModel:welfareShopList()
    else
        self:OnWelfareShopList()
    end 
    self:OnCMDRefreshCurrency()
    CommonHelper.GameFlowLog("shop_bouns_shop_display")

    self.redTreeModel:TryClearRedByName(RedEnumDefine.RedName.HallShopBankTianShenTab)
    CommonHelper.SetLocalNewTagState(PrefsKey.tianshen_shop_view_check,1)
end

function M:OnRefresh()
    CommonHelper.GameFlowLog("shop_bouns_shop_display")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAdd)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tianShenBg, self.OnClickTianShenBg) 
    Event.AddSelfListener(self, NetEvt.welfareShopList, self.OnWelfareShopList)
    Event.AddSelfListener(self, NetEvt.welfareShopExchange, self.OnWelfareShopExchange)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCMDRefreshCurrency)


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

function M:OnInitContentItem(item_info)
    local elemsBinder = item_info.elemsBinder
end

function M:OnUpdateContentItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local msg = i18NStr.shop_tab_vault_redeem or "福利点>=%s可兑换"
    elemsBinder.headerTxt.text = string.format(msg,data.point)

    local roots = elemsBinder.contianer
    local childCount = roots.childCount
    for i = 0,childCount - 1 do
        if i >= 1 then
            local go = roots:GetChild(i)
            go.gameObject:SetActive(false)
        end
    end

    for k,v in ipairs(data.list or {}) do
        local go = self:GetOrCreateChild(elemsBinder,k)
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.iconBg:SetActive(false)
        --商品展示
        if v.itemCategory == EnumDefine.Category.Title then
            --称号
            ele.frame.gameObject:SetActive(false)
            ele.icon.gameObject:SetActive(false)
            ele.avatar:SetActive(true)
            CommonHelper.LoadTitle(ele.avatar,v.itemID,self.uiResLoaderCmptCache)
            ele.itemTxt.text = i18NStr.title_title_name
            local short_name = i18NStr["title_name_"..v.itemID]
            short_name = get_goods_short_name(short_name, "-",0)
            short_name = get_goods_short_name(short_name, "·",0)
            short_name = get_goods_short_name(short_name, "・",0)
            ele.nameTxt.text = short_name
        
        elseif v.itemCategory == EnumDefine.Category.Item then
            --道具
            local item_cfg = Configuration.item_config[v.itemID]
            if item_cfg then
                if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                    --头像
                    ele.icon.gameObject:SetActive(false)
                    ele.avatar:SetActive(true)
                    CommonHelper.SetAvatarFrame(v.itemID,ele.avatar.transform)
                    local short_name = item_cfg.name
                    short_name = get_goods_short_name(short_name, "-",item_cfg.id)
                    short_name = get_goods_short_name(short_name, "・",item_cfg.id)
                    ele.nameTxt.text = short_name
                else
                    --其他
                    ele.icon.gameObject:SetActive(true)
                    ele.avatar:SetActive(false)
                    ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                    ele.icon:SetNativeSize()
                    --道具名称
                    local short_name = item_cfg.name
                    short_name = get_goods_short_name(short_name, "-",item_cfg.id)
                    short_name = get_goods_short_name(short_name, "・",item_cfg.id)
                    ele.nameTxt.text = short_name
                end
                local name = item_type_2_name[item_cfg.type]
                ele.itemTxt.text = i18NStr[name] or "..."

                if item_cfg.type == EnumDefine.ItemType.SpecialEffect or item_cfg.type == EnumDefine.ItemType.LiZhiEffect then--测试代码
                    ele.iconBg:SetActive(true)
                end
            end
            CommonHelper.SetQualitySprite(ele.frame,item_cfg,self.uiResLoaderCmptCache)
        elseif v.itemCategory == EnumDefine.Category.Skin then
            --皮肤
            local skin_cfg_item = Configuration.role_skin_config[v.itemID]
            if skin_cfg_item then
                ele.skinName.text = i18NStr["skin_name_" .. v.itemID]
                ele.itemTxt.text = ""
            end
        end

        --是否兑换
        if v.boughtTimes > 0 then
            ele.buyBtn:SetActive(false)
            ele.ownBtn:SetActive(true)
        else
            ele.buyBtn:SetActive(true)
            ele.ownBtn:SetActive(false)
        end

        ele.cost.text = v.tokenNum
        ele.ownTxt.text = i18NStr.SHOP_ALD_HAVE
        --添加事件
        UITools.AddSelfClickHandleSafe(self, ele.reviewBtn, self.OnClickShopReview,k,data)
        UITools.AddSelfClickHandleSafe(self, ele.ownBtn, self.OnClickShopOwn,k,data)
        UITools.AddSelfClickHandleSafe(self, ele.buyBtn, self.OnClickShopBuy,k,data)
    end
end

function M:GetOrCreateChild(elemsBinder,idx)

    local roots = elemsBinder.contianer
    local childCount = roots.childCount
    local go = nil
    if childCount - 1 < idx then    
        go = FunctionUtil.newObject(elemsBinder.item, elemsBinder.contianer)
    else
        go = roots:GetChild(idx)
    end
    return go.gameObject
end

function M:OnClickShopReview(go,idx,data)
    local item = data.list[idx]
    -- log("the item is %s",TableUtil.ToString(item))
    local id = item.itemID
    if item.itemCategory == EnumDefine.Category.Title then
        CommonHelper.ShowEquiPreview(30000,nil,nil,id)
    else
        CommonHelper.ShowEquiPreview(id, item)
    end
end

function M:OnClickShopBuy(go,idx,data)
    local shop_data = data.list[idx]
    log("the shop data is %s",TableUtil.ToString(shop_data))
    UIHelper.ShowView(UIViewDef.TianShenExchange,shop_data)
end

function M:OnClickShopOwn(go,idx,data)

end

function M:OnClickAdd()
    self.ParentView:ClickWelfare()
end

function M:OnClickTip()
    CommonHelper.GameFlowLog("shop_bonus_shop_rules") 
    UIHelper.ShowView(UIViewDef.TianShenShopTip)
end

function M:OnClickTianShenBg(go)
    CommonHelper.GameFlowLog("shop_bonus_shop_key")
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.TianShenCoin], pos)
end

function M:OnCmdWelfareChange(data)
  
end

function M:OnCMDRefreshCurrency()
    local uiElemsBinder = self.uiElemsBinder
    local count = self.bagpackModel:GetItemNum(EnumDefine.ItemID.TianShenCoin)
    uiElemsBinder.tianShenText.text = count
    CommonHelper.GameFlowLog("shop_bonus_shop_display")
    self.shopModel:welfareShopList()
end

function M:OnWelfareShopExchange()
    self.shopModel:welfareShopList()
end

function M:OnWelfareShopList(_,req_data)
    local data = self.shopModel:GetWelfareShopList()
    if data == nil then
        return
    end
    
    local class_datas = {}
    for k,v in pairs(data.products or {}) do
        if class_datas[v.requiredPoints] == nil then
            class_datas[v.requiredPoints] = { point = v.requiredPoints,list = {} }
        end
        table.insert(class_datas[v.requiredPoints].list,v)
    end

    local show_list = {}
    for k,v in pairs(class_datas or {}) do
        table.insert(show_list,v)
    end


    table.sort(show_list,function (a,b)
        return a.point < b.point
    end)

    for k,v in ipairs(show_list or {}) do
        table.sort(v.list,function (a,b)
            local o_a = (a.boughtTimes or 0) > 0
            local o_b = (b.boughtTimes or 0) > 0
            if o_a ~= o_b then
                return not o_a
            end
        
            local p_a = a.tokenNum or 0
            local p_b = b.tokenNum or 0
            if p_a ~= p_b then
                return p_a > p_b
            end
            return (a.id or 0) < (b.id or 0)
        end)
    end

    log("the  show_list is %s",TableUtil.ToString(show_list))
    self.shop_list_view:UpdateListData(show_list)
end


function M:SetActive(flag)
    self.ViewGo:SetActive(flag)
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
