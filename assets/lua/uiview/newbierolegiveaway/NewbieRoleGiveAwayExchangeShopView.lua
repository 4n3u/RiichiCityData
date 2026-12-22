--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class NewbieRoleGiveAwayExchangeShopViewBinder
---@field content UnityEngine.RectTransform
---@field item1 UnityEngine.GameObject
---@field jjCount UnityEngine.UI.Text
---@field logo UnityEngine.UI.Image
---@field closebutton UnityEngine.GameObject
function M:OnBindVariable()
    ---@type NewbieRoleGiveAwayExchangeShopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type NewbieRoleGiveAwayModel
    self.newbieRoleModel = GameModules.ModelMgr:GetModel(EModelType.NewbieRoleGiveAwayModel);
    ---@type BagpackModel
    self.bagPackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack);
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player);
    self.shop_list = SimpleListView.new(self.uiElemsBinder.content, self.uiElemsBinder.item1, self.OnInitShopItem, self.OnUpdateShopItem, self)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.newbieRoleModel:giftRoleStore();
    self:RefreshInfo();
    CommonHelper.GameFlowLog("kongchan_main_shop_popup")
end

function M:RefreshInfo()
    self.curJJCount = self.bagPackModel:GetItemNum(EnumDefine.ItemID.RoleGiveAwayJJ);
    self.uiElemsBinder.jjCount.text = self.curJJCount;
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closebutton,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.dbButton,self.OnClickCurrency)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose)
    Event.AddSelfListener(self,NetEvt.giftRoleStore,self.OnGiftRoleStore)
    Event.AddSelfListener(self,NetEvt.cmd_refresh_currency,self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self,NetEvt.giftRoleExchange,self.OnGiftRoleExchange)
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.15;
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.RoleGiveAwayJJ], pos)
end

function M:OnCMDRefreshCurrency()
    self:RefreshInfo();
end

function M:OnReview(go,itemInfo)
    local data = itemInfo.data
    if data.product.category == EnumDefine.Category.Role then
        UIHelper.ShowView(UIViewDef.RoleDes,nil,nil,data.product.itemId);
    else
        CommonHelper.ShowEquiPreview(data.product.itemId);
    end
end

function M:OnClickBuy(go,itemInfo)
    ---@type ActivityStoreExchange
    local data = itemInfo.data
    if data.leftNum <= 0 then
        return;
    end
    if data.product.category == EnumDefine.Category.Role then
        UIHelper.ShowView(UIViewDef.ActivityRoleExchange, itemInfo.data,function()
            if data.payment.count > self.curJJCount then
                return;
            end
            self.newbieRoleModel:giftRoleExchange(data.id,1,data.product);
        end,self.curJJCount)
    else
        data.originItemId = data.payment.itemId;
        data.originItemNum = data.payment.count;
        data.exchangeItemId = data.product.itemId;
        data.exchangeItemNum = data.product.count;
        local exhcange_data ={maxDailyTimes=data.limit,dailyTimes=data.limit-data.times}
        UIHelper.ShowView(UIViewDef.ActivityExchange,data,exhcange_data,nil,function(count)
            self.newbieRoleModel:giftRoleExchange(data.id,count,data.product);
        end)
    end
end

function M:OnInitShopItem(item_info,param,index)
    UITools.AddSelfClickHandleSafe(self,item_info.elemsBinder.reviewbutton,self.OnReview,item_info);
    UITools.AddSelfClickHandleSafe(self,item_info.elemsBinder.go,self.OnClickBuy,item_info);
end
---@param data ActivityStoreExchange
function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.count.text = data.payment.count;
    elemsBinder.remain.text = i18NStr.act_xmas2023_game_day_less..": "..data.leftNum;
    elemsBinder.reviewbutton:SetActive(false)
    if data.product.category == EnumDefine.Category.Role then
        elemsBinder.icon.gameObject:SetActive(false)
        elemsBinder.icon_Role:SetActive(true)
        elemsBinder.itemName.text = i18NStr["role_name_"..data.product.itemId]
        elemsBinder.reviewbutton:SetActive(true)
    else
        elemsBinder.icon_Role:SetActive(false)
        elemsBinder.icon.gameObject:SetActive(true)
    end
    if data.product.category == EnumDefine.Category.Item then
        local config = Configuration.item_config[data.product.itemId]
        if config then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(config.icon)
        end
        if config.is_can_equip == 1 then
            elemsBinder.reviewbutton:SetActive(true)
        end
        elemsBinder.itemName.text = CommonHelper.GetShortItemName(config.name);
    elseif data.product.category == EnumDefine.Category.Title then
        local titleConfig = Configuration.title_config[data.product.itemId]
        if titleConfig then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(data.product.itemId)
        end
        elemsBinder.itemName.text = titleConfig.name;
    end
    elemsBinder.icon:SetNativeSize();
    if data.leftNum <= 0 then
        elemsBinder.done:SetActive(true)
    else
        elemsBinder.done:SetActive(false)
    end
end

function M:OnGiftRoleStore(data)
    self.shop_list:UpdateListData(data)
end

function M:OnGiftRoleExchange(data,req_data)
   self.newbieRoleModel:giftRoleStore();
    ---@type Award
    local award = req_data.award
    award.count = req_data.count
    if award.category == EnumDefine.Category.Role then
        if self.playerModel:CheckRoleIsOwn(award.itemId) then--存在，自动显示造型卡
            CommonHelper.ShowReward({itemId=10003,count=1,category=EnumDefine.Category.Item})
        else
            local args = {{role_id = award.itemId,skin_id = 0,model = 0,is_wake = false,exist = false}}
            UIHelper.ShowView(UIViewDef.DrawCard,args)
            --同步一下角色信息
            self.playerModel:getRoleInfo(award.itemId)
        end
    else
        CommonHelper.ShowReward({award})
    end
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
end

return M
