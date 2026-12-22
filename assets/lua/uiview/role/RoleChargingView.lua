--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/26 13:08:00
    Comment: 角色养成
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.charging_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitChargingItem, self.OnUpdateChargingItem, self)
    self.role_love_items = {}
    self.role_unlove_items = {}
end

function M:OnShow(role_info)

    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.playerModel = playerModel
    self.role_info = role_info
    self:RefreshLoveInfo()
    if role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        playerModel:getAwakenInfo(role_info.roleID)
    else
        playerModel:getCultivateInfo()
    end
end

function M:OnRefresh(role_info)
    self.role_info = role_info
    self.select_charing_id = nil
    self.select_charging_data = nil
    self:RefreshLoveInfo()
end

function M:RefreshLoveInfo()
    local  role_id  = self.role_info.roleID
    local role_cfg = Configuration.role_config[role_id]
    if role_cfg then
        self.role_love_items = {}
        self.role_unlove_items = {}
        for k,v in pairs(role_cfg.like_gifts) do
            self.role_love_items[v] = true
        end
        for k, v in ipairs(role_cfg.unlike_gift) do
            self.role_unlove_items[v] = true
        end
    end
end



--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.RemoveSelfClickHandle(self, uiElemsBinder.okBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    Event.AddSelfListener(self, NetEvt.getCultivateInfo, self.OnGetCultivateInfo)

    Event.AddSelfListener(self, NetEvt.giveCultivateGift, self.OnGiveCultivateGift)
    Event.AddSelfListener(self, NetEvt.getRoleInfo, self.OnGetRoleInfo)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, NetEvt.getWelfareInfo, self.OnGetWelfareInfo)

    ---引导
    Event.AddSelfListener(self, InternalEvt.on_guide_click_event, self.OnGuideClickEvent)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
    UITools.RemoveSelfClickHandle(self)
end

function M:OnClose()
    self.select_charing_id = nil
    self.select_charging_data = nil
    self.role_info = nil
    if self.charging_list_view ~= nil then
        self.charging_list_view:Clear()
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickOk()
    if self.role_info == nil or self.cultivate_info == nil then
        return
    end
    if #self.cultivate_info.itemList <= 0 then
        --道具为空去过去界面
        UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.owlCoinExchange)
        return
    end
    if self.select_charing_id == nil then
        CommonHelper.ShowTips(i18NStr.ROLE_CHARGING_SELECT_EMPTY_TIPS)
        return
    end
    local item_data = self.select_charging_data
    if item_data == nil then
        return
    end
    self.playerModel:giveCultivateGift(item_data.itemID, self.role_info.roleID)
end

function M:OnClickChargingItem(go, item_info)
    if self.role_info.cultivateStatus ~= EnumDefine.CultivateStatus.AbleCultivate then
        return
    end

    self.select_charing_id = item_info.data.itemID
    self.select_charging_data = item_info.data
    self.charging_list_view:ReloadDatas()
end

function M:OnPressChargingItemPoint(go, item_info)
    local pos = go.transform.position
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = item_info.data.itemID}, pos)
end

function M:OnInitChargingItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickChargingItem, item_info)
    UITools.AddSelfLongPressHandleDir(self, item_info.itemGo, self.OnPressChargingItemPoint, item_info)
end
--[[
       struct ItemInfo {
        0 require int itemType;         // 物品类型  参考common模块ItemType定义
        1 require int itemID;           // 物品ID
        2 require string name;          // 物品名称
        3 require int num;              // 物品数量
    };
]]
function M:OnUpdateChargingItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local item_cfg = Configuration.item_config[data.itemID]
    elemsBinder.name.text = item_cfg.name
    if self.select_charing_id ~= nil and self.select_charing_id == data.itemID then
        elemsBinder.select:SetActive(true)
    else
        elemsBinder.select:SetActive(false)
    end
    elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
    elemsBinder.lockRoot:SetActive(item_cfg.is_lock == 1)
    elemsBinder.numTxt.text = data.num

    local is_love = self.role_love_items[data.itemID]
    local is_unlove = self.role_unlove_items[data.itemID]
    elemsBinder.love:SetActive(is_love == true)
    elemsBinder.unLove:SetActive(is_unlove == true)
end

function M:SetAwakenAbleFun(fun)
    self.on_awaken_able_fun = fun
end

function M:OnGetCultivateInfo(data)
    --leftGive
    self.cultivate_info = data
    local uiElemsBinder = self.uiElemsBinder
    --显示送礼
    local strTemp = "%s <color=#3EFF6B>%s</color>"
    --<= 0显示红色
    if data.leftGive and data.leftGive <= 0 then
        strTemp = "%s <color=#f8353a>%s</color>"
    end
    uiElemsBinder.leftTimeName.text =string.format(strTemp,i18NStr.ROLE_GIFT_LEFT_NUM,data.leftGive)  
    -- uiElemsBinder.leftNum.text = data.leftGive
    uiElemsBinder.normalRoot:SetActive(true)
    --1.没有剩余次数
    if data.leftGive <= 0 then
        uiElemsBinder.okBtn:SetActive(false)
        uiElemsBinder.noGiftNode:SetActive(false)
        uiElemsBinder.disableBtn:SetActive(true)
        uiElemsBinder.diableTxt.text = i18NStr.ROLE_GIVE_GIFT
    else
        uiElemsBinder.okBtn:SetActive(true)
        uiElemsBinder.disableBtn:SetActive(false)
        --2.没有礼物
        if #data.itemList <= 0 then
            uiElemsBinder.noGiftNode:SetActive(true)
            uiElemsBinder.okTxt.text = i18NStr.ROLE_GET_GIFT
        else
            uiElemsBinder.noGiftNode:SetActive(false)
            uiElemsBinder.okTxt.text = i18NStr.ROLE_GIVE_GIFT
        end
    end
    if self.select_charging_data ~= nil and self.select_charing_id ~= nil then
        local is_null = true
        for k,v in pairs(data.itemList or {}) do
            if v.itemID == self.select_charing_id then
                is_null = false
                break
            end
        end
        --查看道具是不是已经使用完了
        if is_null then
            self.select_charing_id = nil
            self.select_charging_data = nil
        end
    end
    --重新排序
    local item_list = data.itemList
    local loves = {}
    local unloves = {}
    local normal = {}
    for k,v in pairs(item_list) do

        local is_love = self.role_love_items[v.itemID]
        local is_unlove = self.role_unlove_items[v.itemID]
        if is_love then
            table.insert(loves,v)
        elseif is_unlove then
            table.insert(unloves,v)
        else
            table.insert(normal,v)
        end
    end

    self:SortFunc(loves)
    self:SortFunc(unloves)
    self:SortFunc(normal)

    for k,v in pairs(normal) do
        table.insert(loves,v)
    end
    for k,v in pairs(unloves) do
        table.insert(loves,v)
    end
    self.charging_list_view:UpdateListData(loves)
end

function M:SortFunc(items)
    table.sort(items,function(a,b)
    
        local a_f = a.feelValue
        local b_f = b.feelValue
        if a_f > b_f then
            return true
        elseif a_f < b_f then
            return false
        else
            return a.itemID > b.itemID
        end
    end)
end

function M:OnGiveCultivateGift(data, req_data, pre_feel_value)
    self.charging_list_view:ReloadDatas()
    --如果是当前选中的角色，并且显示的是ChargingView,在判断下是否已经可以进入觉醒界面
    if req_data.roleID == self.role_info.roleID and data.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        if self.on_awaken_able_fun ~= nil then
            self.on_awaken_able_fun(self.role_info.roleID)
        end
    end
end

function M:OnGetRoleInfo(data, req_data)
end

function M:OnBuyProduct(data, req_data)
    local role_info = self.role_info
    if role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        self.playerModel:getAwakenInfo(role_info.roleID)
    else
        self.playerModel:getCultivateInfo()
    end
end

function M:OnGetWelfareInfo(data, req_data)
    local role_info = self.role_info
    if role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        self.playerModel:getAwakenInfo(role_info.roleID)
    else
        self.playerModel:getCultivateInfo()
    end
end


function M:OnGuideClickEvent(event_type)
    if event_type == EnumDefine.GuideEvent.SelectGoods then
        self.select_charing_id = 11017
        self.select_charging_data = self.cultivate_info.itemList[1]
        self.charging_list_view:ReloadDatas()
    elseif event_type == EnumDefine.GuideEvent.SendGift then
        self:OnClickOk()
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.empty_tips.text = i18NStr.ROLE_GIFT_EMPTY 
end

return M
