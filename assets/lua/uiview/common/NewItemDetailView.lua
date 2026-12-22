--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/9/5 17:49:27
    Comment: 
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
---@class NewItemDetailView
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.getway_list = SimpleListView.new(self.uiElemsBinder.content, self.uiElemsBinder.getWayItem, self.OnInitGetWayItem, self.OnUpdateGetWayItem, self)
    self.item_id = nil
    self.fromId = EnumDefine.UserClickFromType.Other
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow(item_info,fromId)
    self.fromId = fromId or EnumDefine.UserClickFromType.Other
    local itemID = item_info.itemID or item_info.itemId
    local cfg_item = Configuration.item_config[itemID]
    if cfg_item == nil then
        logError("cfg_item not exist %s", itemID)
        return
    end
    self.item_id = itemID
    local elemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.itemShow)
    self.getway_list:UpdateListData(cfg_item.getways)
    if cfg_item.type == EnumDefine.ItemType.AvatarFrame then
        if elemsBinder.avatarFrame ~= nil then
            local scale = Vector3.New(0.7,0.7, 0.7)
            CommonHelper.SetAvatarFrame(itemID,elemsBinder.avatarFrame.transform,nil,scale)
        end
        elemsBinder.icon.gameObject:SetActive(false)
    elseif cfg_item.type == EnumDefine.ItemType.PersonalHead then
        elemsBinder.icon.sprite = UIHelper.LoadCustomHead(itemID,nil,nil,nil,self.uiResLoaderCmptCache)
        elemsBinder.icon:SetNativeSize()
    else
        elemsBinder.icon.sprite = UIHelper.LoadItemIcon(cfg_item, 0, self.uiResLoaderCmptCache)
        elemsBinder.icon:SetNativeSize()
    end

    elemsBinder.numTxt.text = i18NStr.THE_REMAINDER..(self.bagpackModel:GetItemNum(itemID) or 0)
    if cfg_item.frame == nil or cfg_item.frame == "" then
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_items")
    else
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg_item.frame)
    end
    self.uiElemsBinder.itemName.text = cfg_item.name

    --处理大小
    local item_type = cfg_item.type
    if item_type == EnumDefine.ItemType.Tablecloth then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg or item_type == EnumDefine.ItemType.ClickEff then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    elseif item_type == EnumDefine.ItemType.PersonalHead then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
    else
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
    end

    --特殊处理---
    if itemID == 9000 and item_info.expiredAt == nil then
        item_info.expiredAt = 1667228400
    end

    local desc = ""
    if item_info.expiredAt and item_info.expiredAt > 0 then
        desc = string.format(cfg_item.des,os.date("%Y/%m/%d", item_info.expiredAt))
    else
        desc = cfg_item.des
    end
    self.uiElemsBinder.itemDes.text = desc
    elemsBinder.lockRoot:SetActive(cfg_item.is_lock == 1)

    CommonHelper.GameFlowLog("common_item_popup_display", itemID,self.fromId)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeButton, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnInitGetWayItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfButtonClick(self, elemsBinder.goButton, self.OnClickGo, item_info)
end

function M:OnUpdateGetWayItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.getWayText.text = string.format("%s",i18NStr["item_get_ways_"..data])
    elemsBinder.btnText.text = i18NStr.BAG_GO_TO_GET
end

function M:OnClickGo(go,item_info)
    local data = item_info.data
    if data then
        local config = Configuration.item_config[self.item_id]
        ItemHelper.ItemGetWayJump(data,self.item_id,config.getwayParam)
        CommonHelper.GameFlowLog("common_item_popup_getway_click", self.item_id,data,self.fromId)
        self:OnClickClose()
    end
end


function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    self.uiElemsBinder.getWayTitleText.text = i18NStr.BAG_GET_WAY
end

return M
