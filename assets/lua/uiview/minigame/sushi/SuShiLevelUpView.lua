--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/08/4 14:31:59
    Comment: 
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local ItemId2Icon = {

    --品类升级
    [101] = {

        icon = "center_piyolist_item1_icon_jspl",
        name = "",
        folder = "SuShiMiniGameLevelUp",
        frame = false,
        suffix = "",
        cds = {
            [1] = "act_gh_cook_up_01",
            [2] = "act_gh_cook_up_02",
        },
    },
    [201] = {
        icon = "center_piyolist_item2_icon_pz",
        name = "",
        folder = "SuShiMiniGameLevelUp",
        frame = false,
        suffix = "act_gh_cook_up_03",
        levels = {
            [0] = 3,
            [1] = 4,
            [2] = 5,
        }
    },
    [301] = {
        icon = "center_piyolist_item4_icon_qx",
        name = "",
        folder = "SuShiMiniGameLevelUp",
        frame = false,
        suffix = "act_gh_cook_up_05",
        levels = {
            
            [0] = 5,
            [1] = 4,
            [2] = 3,
        },
        tag = true,
    },
    [1] = {
        icon = "icon_sc_swy",
        name = "",
        folder = "SuShiMiniGameIcon",
        frame = true,
        suffix = "act_gh_cook_up_04",
        levels = {
            [0] = 5,
            [1] = 6,
            [2] = 7,
        },
      
    },
    [2] = {
        icon = "icon_sc_jqy",
        name = "",
        folder = "SuShiMiniGameIcon",
        frame = true,
        suffix = "act_gh_cook_up_04",
        levels = {
            [0] = 6,
            [1] = 7,
            [2] = 8,
        }
    },
    [3] = {
        icon = "icon_sc_hn",
        name = "",
        folder = "SuShiMiniGameIcon",
        frame = true,
        suffix = "act_gh_cook_up_04",
        levels = {
            [0] = 7,
            [1] = 8,
            [2] = 9,
        }
    },
    [4] = {
        icon = "icon_sc_tx",
        name = "",
        folder = "SuShiMiniGameIcon",
        frame = true,
        suffix = "act_gh_cook_up_04",
        levels = {
            [0] = 8,
            [1] = 9,
            [2] = 10,
        }
    },
    [5] = {
        icon = "icon_drink_c",
        name = "",
        folder = "SuShiMiniGameIcon",
        frame = false,
        suffix = "act_gh_cook_up_04",
        levels = {
            [0] = 5,
            [1] = 6,
            [2] = 7,
        }
    },
    [6] = {
        icon = "icon_drink_kl",
        name = "",
        folder = "SuShiMiniGameIcon",
        frame = false,
        suffix = "act_gh_cook_up_04",
        levels = {
            [0] = 6,
            [1] = 7,
            [2] = 8,
        }
    },
    [7] = {
        icon = "icon_drink_cz",
        name = "",
        folder = "SuShiMiniGameIcon",
        frame = false,
        suffix = "act_gh_cook_up_04",
        levels = {
            [0] = 7,
            [1] = 8,
            [2] = 9,
        }
    }
}


function M:ctor()

end


function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.sushiGameModel = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    self.shop_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.shopItem, self.OnInitShopItem,self.OnUpdateShopItem, self)
    self.activityId = nil
    self.total_count = 0
end

function M:OnShow(activityId)
    self.activityId = activityId 
    self.sushiGameModel:gameCanteenUserItemInfo(activityId)
    self:OnGameCanteenInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg, self.OnClickCurrencyBg)
    Event.AddSelfListener(self, NetEvt.gameCanteenUserItemInfo, self.OnGameCanteenUserItemInfo)
    Event.AddSelfListener(self, NetEvt.gameCanteenUpgradeItem, self.OnGameCanteenUpgradeItem)    
    Event.AddSelfListener(self, NetEvt.gameCanteenInfo, self.OnGameCanteenInfo)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickCurrencyBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    -- UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..10001], pos)
end

function M:OnInitShopItem(itemInfo)    
    UITools.AddSelfClickHandle(self, itemInfo.elemsBinder.go, self.OnClickShopItem, itemInfo)
end

function M:OnUpdateShopItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    local cfg = ItemId2Icon[data.itemId]
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(cfg.folder,cfg.icon)
    elemsBinder.icon:SetNativeSize()
    elemsBinder.frame:SetActive(cfg.frame)
    if data.maxLevel == 2 then
        elemsBinder.stars[1]:SetActive(true)
        elemsBinder.stars[2]:SetActive(true)
        elemsBinder.stars[3]:SetActive(false)
    end
    if data.maxLevel == 2 then
        elemsBinder.stars[1]:SetActive(true)
        elemsBinder.stars[2]:SetActive(true)
        elemsBinder.stars[3]:SetActive(false)
    end

    if data.maxLevel == 3 then
        elemsBinder.stars[3]:SetActive(true)
        elemsBinder.stars[2]:SetActive(true)
        elemsBinder.stars[1]:SetActive(true)
    end

    for i = 1,3 do
        local ele = CommonHelper.GetUIElemBinder(elemsBinder.stars[i])
        if i > data.level then
            ele.inner:SetActive(false)
        else
            ele.inner:SetActive(true)
        end
    end

    if data.unlock == false then
        elemsBinder.bgNormal:SetActive(false)
        elemsBinder.bgLock:SetActive(true)
        elemsBinder.mask:SetActive(true)
        elemsBinder.upNode:SetActive(false)
        elemsBinder.cost.text = ""
        elemsBinder.name.text = i18NStr.act_gh_cook_up_06
        elemsBinder.layout:SetActive(false)
    else
        elemsBinder.bgNormal:SetActive(true)
        elemsBinder.bgLock:SetActive(false)
        elemsBinder.mask:SetActive(false)
        if data.itemId == 101 then
            elemsBinder.cost.text = string.format("<color=#E63939>%s</color>/%s",self.total_count,data.nextUpgradeNeed) 
        else
            elemsBinder.cost.text = data.nextUpgradeNeed
        end

        
        if data.level >= data.maxLevel then
            --满级
            elemsBinder.layout:SetActive(false)
            elemsBinder.name.text = ""
            elemsBinder.maxLevel.text = i18NStr.act_gh_cook_up_08
            elemsBinder.before.text = ""
            elemsBinder.upInfo1:SetActive(false)
            local price_1 = ""
            if data.itemId ~= 101 then
                price_1 =self.sushiGameModel:GetItemPrice(data.itemId,data.level)
                elemsBinder.upNode:SetActive(true)

            else
                elemsBinder.upNode:SetActive(false)
            end
           
            elemsBinder.upName.text = i18NStr[cfg.suffix]
            if cfg.tag then
                elemsBinder.tag3:SetActive(true)
                elemsBinder.lastVal.text = "   "..price_1
            else
                elemsBinder.lastVal.text = price_1
                elemsBinder.tag3:SetActive(false)
            end
        else
            elemsBinder.upInfo1:SetActive(true)
            elemsBinder.lastVal.text = ""
            elemsBinder.layout:SetActive(true)
            if data.itemId == 101 then
                elemsBinder.upNode:SetActive(false)
                elemsBinder.name.text = i18NStr[cfg.cds[data.level + 1]]
            else

                local price_1 = self.sushiGameModel:GetItemPrice(data.itemId,data.level)
                local price_2 = self.sushiGameModel:GetItemPrice(data.itemId,data.level + 1)
                elemsBinder.before.text = price_1
                elemsBinder.after.text = price_2
                elemsBinder.upNode:SetActive(true)
                elemsBinder.upName.text = i18NStr[cfg.suffix]
                elemsBinder.name.text = ""
            end

            if cfg.tag then
                elemsBinder.tag1:SetActive(true)
                elemsBinder.tag2:SetActive(true)
                elemsBinder.space:SetActive(true)
                elemsBinder.tag3:SetActive(false)
            else
                elemsBinder.tag1:SetActive(false)
                elemsBinder.tag2:SetActive(false)
                elemsBinder.space:SetActive(false)
                elemsBinder.tag3:SetActive(false)
            end

            elemsBinder.maxLevel.text = ""
        end
    end
end

function M:OnClickShopItem(go,item_info)
    local game_data = self.sushiGameModel:GetGameInfoData()
    if game_data == nil then
        return
    end
    local data = item_info.data
    if data == nil then
        return
    end
    
    if data.itemId == 101 then
        return
    end

    if not data.unlock then
        return
    end

    if data.level >= data.maxLevel then
        CommonHelper.ShowTips(i18NStr.act_gh_cook_up_08)
        return
    end

    local is_enought = game_data.coins >= data.nextUpgradeNeed
    if is_enought then 
        self.sushiGameModel:gameCanteenUpgradeItem(self.activityId,data.itemId)
    else
        CommonHelper.ShowTips(i18NStr.act_gh_cook_txt_tips) 
    end
end

function M:OnClose()

end

function M:OnGameCanteenUserItemInfo(data,req_data)
  
    local shop_data = self.sushiGameModel:GetShopData()
    if shop_data == nil then
        return
    end
    self.total_count = shop_data.totalCoins
    self.shop_list_view:UpdateListData(shop_data.itemList)
end

function M:OnGameCanteenInfo(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    local game_data = self.sushiGameModel:GetGameInfoData()
    if game_data == nil then
        return
    end
    uiElemsBinder.currecnyNum.text = game_data.coins
end

function M:OnGameCanteenUpgradeItem(data,req_data)
    self.sushiGameModel:gameCanteenUserItemInfo(self.activityId)
    self.sushiGameModel:gameCanteenInfo(self.activityId)
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M