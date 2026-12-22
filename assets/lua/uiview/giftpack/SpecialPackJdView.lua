--[[
    %@des
]]

local SpecialPackBase = require "UIView/GiftPack/SpecialPackBase"
local M = class(SpecialPackBase)

local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1)
local lightColor = Color.New(1, 1, 1, 1)


local get_time_desc = function(timestamp)
    return os.date("%m.%d %H:%M", timestamp)
end

local get_time_desc2 = function(timestamp)
    return os.date("%m.%d", timestamp)
end

function M:ctor()

end

function M:OnInit(viewGo)
    self.super.OnInit(self)
    self.sample_skin     = 0
    self.sample_role     = 0
    self.prefs_key       = "special_giftbag_jd"
    self.specialPackType = 114
    self.bagpackModel    = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.playerModel     = GameModules.ModelMgr:GetModel(EModelType.Player)
end

--订阅事件
function M:OnInitEvent()
    self.super.OnInitEvent(self)
end

--取消订阅时间
function M:OnUnInitEvent()
    self.super.OnUnInitEvent(self)
end

function M:RefreshBaseInfo()
    if self.bagpack_type == nil or self.data == nil then
        return
    end
    local data = self.data
    local uiElemsBinder = self.uiElemsBinder
    local skin_id = nil
    local goods = {}
    for k,v in pairs( data.itemList or {}) do
        if v.itemModule ~= 1 then
            table.insert(goods,v)
        else
            skin_id = v.itemID
        end
    end
    local sort_tb = {
        [15173]   = 1,
        [13071]   = 2,
        [14284]   = 3,
        [37004] = 4,
        [30436]   = 5,
        [17016]   = 6,
        [16027]   = 7
    }

    table.sort(goods,function (a,b)
        local a_idx = sort_tb[a.itemID] or 10
        local b_idx = sort_tb[b.itemID] or 10
        return a_idx < b_idx
    end)


    self.items = goods
    local product_info = data.discountGiftBagInfo[1]

    local get_has_that_item = function(id)
        for _,v in pairs(product_info.hasItemList or {}) do
            if v.itemID == id then
                return true
            end
        end
        return false
    end

    local names = {
       
        i18NStr.BAG_MENU_6,
        i18NStr.BAG_MENU_5,
        i18NStr.BAG_TAB_NAME_6,
        i18NStr.avatar_tab_0,
        i18NStr.BAG_MENU_4,
        i18NStr.BAG_Animation_TYPE_2,
        i18NStr.BAG_Animation_TYPE_1,
    }
    --物品信息
    for k,v in pairs(uiElemsBinder.items or {}) do
        local id = goods[k].itemID
        local ele = CommonHelper.GetUIElemBinder(v)
        local item_cfg = Configuration.item_config[id]
        if item_cfg then
            local has = get_has_that_item(id)
            ele.goods.color = has and greyColor or lightColor
            ele.itemName.text = names[k]
        end
    end
    uiElemsBinder.time.text = string.format("%s ~ %s",get_time_desc2(product_info.startTime),get_time_desc(product_info.endTime))
    uiElemsBinder.buyCost.text = product_info.realCurrencyNum
    uiElemsBinder.buyCutCost.text = product_info.fullCurrencyNum
    uiElemsBinder.buyCut:SetActive(#product_info.hasItemList <= 0)
    if #product_info.hasItemList >= 7 then
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvasGroup,0.5)
        uiElemsBinder.ownTag.gameObject:SetActive(true)
    else
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvasGroup,1)
        uiElemsBinder.ownTag.gameObject:SetActive(false)
    end
    uiElemsBinder.buyAld:SetActive(#product_info.hasItemList >= 7)
    uiElemsBinder.buyNor:SetActive(#product_info.hasItemList < 7)
    uiElemsBinder.cutTag:SetActive(#product_info.hasItemList <= 0)
end

function M:OnClickSkillPreviewBtn()
    local user_data = self.playerModel:GetHomeUserBaseData(4)
    local pack_data = {
        hand_id         = self.bagpackModel:GetEquipHandID(),
        effect_id       = 16027,
        lizhi_effect_id = 17016,
        card_face_id    = self.bagpackModel:GetEquipID(EnumDefine.ItemType.CardFace),
        card_bg_id      = 14284,
        table_cloth_id  = 15173,
        lizhi_id_1      = 13071, --我的立直棒
        lizhi_id_2      = 13001, --别家的立直棒
        title_id        = user_data.titleID,
        avatar_frame_id = 30436,
        table_edge_id   = self.bagpackModel:GetEquipID(EnumDefine.ItemType.TableEdge),
    }
    UIHelper.ShowView(UIViewDef.TableEquipPreview,16027,true,0,0,pack_data)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
