--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/8/16 12:40:24
    Comment: 禮包內容選擇界面
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local num_color_normal = Color.New(57 / 255, 121 / 255, 165 / 255)
local num_color_gray = Color.New(162 / 255, 172 / 255, 202 / 255)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnShow(item_data)
    self:CheckFavorateGiftId()
    local uiElemsBinder = self.uiElemsBinder
    self.item_data = item_data
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.bagpackModel = bagpackModel
    self.list_view:UpdateListData(item_data.giftContent)
    self.total_select_num = 0
    uiElemsBinder.selectNum.text = string.format("%s / %s", self.total_select_num, self.item_data.num)
    uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Gray)
    local item_cfg = Configuration.item_config[item_data.itemID]
    uiElemsBinder.titleTxt.text = string.format(i18NStr.GIFT_PACK_SELECT_TITLE, item_cfg.name)
end

function M:CheckFavorateGiftId()
    local isOpen = UIHelper.IsViewShow(UIViewDef.RoleCharging)
    if isOpen then
        local RoleNewChargingGiftView = UIHelper.FindView(UIViewDef.RoleCharging)
        self.giftId = RoleNewChargingGiftView:GetFavorateGiftId()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okbtn, self.OnClickOk)
    Event.AddSelfListener(self, NetEvt.openGiftBag, self.OnOpenGiftBag)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.giftId = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    if self.total_select_num <= 0 then
        self:OnClickClose()
        return
    end
    local selectIds = {}
    for idx = 1, #self.item_data.giftContent do
        local item_info = self.list_view:GetItemInfoByIdx(idx)
        if item_info.select_num > 0 then
            for i = 1, item_info.select_num do
                table.insert(selectIds, item_info.data.itemID)
            end
        end
    end
    self.bagpackModel:openGiftBag(selectIds, self.total_select_num, self.item_data.itemID)
end

function M:OnClickItem(go, item_info)
    local data = item_info.data
    local category = data.category
    if category == nil or category == EnumDefine.Category.Item then
        UIHelper.ShowView(UIViewDef.ItemTips, data, go.transform.position)
    end
end

function M:OnClickReduce(go, item_info)
    if item_info.select_num > 0 then
        item_info.select_num = item_info.select_num - 1
        self.total_select_num = self.total_select_num - 1
    end
    self:UpdateSelectNum()
end

function M:OnClickAdd(go, item_info)
    if self.total_select_num < self.item_data.num then
        item_info.select_num = item_info.select_num + 1
        self.total_select_num = self.total_select_num + 1
    end
    self:UpdateSelectNum()
end

function M:UpdateSelectNum()
    local uiElemsBinder = self.uiElemsBinder
    self.list_view:ReloadDatas()
    uiElemsBinder.selectNum.text = string.format("%s / %s", self.total_select_num, self.item_data.num)
    if self.total_select_num <= 0 then
        uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Gray)
    else
        uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Normal)
    end
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.icon.gameObject, self.OnClickItem, item_info)
    UITools.AddSelfButtonClick(self, elemsBinder.reducebtn, self.OnClickReduce, item_info)
    UITools.AddSelfButtonClick(self, elemsBinder.addBtn, self.OnClickAdd, item_info)
    item_info.select_num = 0
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.addNum.text = item_info.select_num
    if item_info.select_num > 0 then
        elemsBinder.addNum.color = num_color_normal
    else
        elemsBinder.addNum.color = num_color_gray
    end
    ItemHelper.UpdateItemData(elemsBinder, data, self.uiResLoaderCmptCache)
    elemsBinder.love:SetActive(self.giftId and data.itemID == self.giftId)
end

function M:OnOpenGiftBag(data, req_data)
    local selectIDs = req_data.selectIDs
    local item_id_2_num = {}
    for _, id in ipairs(selectIDs) do
        local num = item_id_2_num[id]
        if num == nil then
            num = 0
            item_id_2_num[id] = num
        end
        num = num + 1
        item_id_2_num[id] = num
    end
    local awards = {}
    for id, num in pairs(item_id_2_num) do
        table.insert(awards, {itemID = id, num = num})
    end
    CommonHelper.ShowReward(awards)
    self:OnClickClose()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    if self.IsShow and self.item_data ~= nil then
        local item_cfg = Configuration.item_config[self.item_data.itemID]
        uiElemsBinder.titleTxt.text = string.format(i18NStr.GIFT_PACK_SELECT_TITLE, item_cfg.name)
    end
    uiElemsBinder.selectName.text = i18NStr.GIFT_PACK_SELECT_NAME
    uiElemsBinder.okTxt.text = i18NStr.GIFT_PACK_SELECT_OK
end

return M
