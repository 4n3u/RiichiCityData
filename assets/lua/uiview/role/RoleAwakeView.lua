--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/29 11:21:22
    Comment: 角色觉醒界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.awake_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitChargingItem, self.OnUpdateChargingItem, self)
end

function M:OnShow(role_info)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.playerModel = playerModel
    self.role_info = role_info
    --self.timerTable = TimerTable.new()
    

    -- local charging_items = {}
    -- for _, item_cfg in pairs(Configuration.item_config) do
    --     table.insert(charging_items, item_cfg)
    -- end
    if role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        playerModel:getAwakenInfo(role_info.roleID)
    else
        playerModel:getCultivateInfo(role_info.roleID)
    end
    
end

function M:OnRefresh(role_info)
    self.role_info = role_info
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.RemoveSelfClickHandle(self, uiElemsBinder.okBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    Event.AddSelfListener(self, NetEvt.getAwakenInfo, self.OnGetAwakeInfo)

    Event.AddSelfListener(self, NetEvt.userAwaken, self.OnUserAwaken)
    Event.AddSelfListener(self, NetEvt.getRoleInfo, self.OnGetRoleInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
    --UITools.RemoveSelfClickHandle(self)
end

function M:OnClose()
    self.select_charing_idx = nil
    self.role_info = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickOk()
    if self.role_info == nil then
        return
    end
    self.playerModel:userAwaken(self.role_info.roleID,self.role_info.remark)
end

function M:OnClickAwakeItem(go, item_info)
    local pos = go.transform.position
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = item_info.data.itemID}, pos)
end

function M:OnInitChargingItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickAwakeItem, item_info)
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
    --elemsBinder.name.text = i18NStr["item_name_" .. data.itemID]
    if data.ownNum >= data.NeedNum then
        elemsBinder.name.text = string.format("<color=#3EFF6B>%s</color>/%s", data.ownNum, data.NeedNum)
    else
        elemsBinder.name.text = string.format("<color=#FF6E52>%s</color>/%s", data.ownNum, data.NeedNum)
    end
    
    elemsBinder.select:SetActive(false)
    elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
end

function M:OnGetAwakeInfo(data)
    local uiElemsBinder = self.uiElemsBinder
    local cultivateStatus = self.role_info.cultivateStatus
    --重新获取一遍
    local new_state = self.playerModel:GetRoleCultivateStatus(self.role_info.roleID)
    if new_state then
        cultivateStatus = new_state
    end
    if cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        --显示觉醒
        --uiElemsBinder.okTxt.text = i18NStr.ROLE_AWAKE
        uiElemsBinder.noGiftNode:SetActive(false)
        uiElemsBinder.normalRoot:SetActive(true)
        local is_item_enouth = true
        for _, item_data in ipairs(data) do
            if item_data.ownNum < item_data.NeedNum then
                is_item_enouth = false
                break
            end
        end
        --觉醒道具不足
        if not is_item_enouth then
            uiElemsBinder.okBtn:SetActive(false)
            uiElemsBinder.disableBtn:SetActive(true)
            uiElemsBinder.diableTxt.text = i18NStr.ROLE_AWAKE
        else
            uiElemsBinder.okBtn:SetActive(true)
            uiElemsBinder.disableBtn:SetActive(false)
            uiElemsBinder.okTxt.text = i18NStr.ROLE_AWAKE
        end
        self.awake_list_view:UpdateListData(data)
    elseif cultivateStatus == EnumDefine.CultivateStatus.FinishedAwaken then
        uiElemsBinder.noGiftNode:SetActive(false)
        uiElemsBinder.normalRoot:SetActive(true)
        uiElemsBinder.okBtn:SetActive(false)
        uiElemsBinder.disableBtn:SetActive(false)
        self.awake_list_view:UpdateListData(data)
    end
end

function M:OnUserAwaken(data, req_data)
    --使用角色觉醒的皮肤
    local skinID = 0
    for _, skin_cfg_item in pairs(Configuration.role_skin_config) do
        if skin_cfg_item.role_id == req_data.roleID and skin_cfg_item.source == EnumDefine.SkinSource.Awaken then
            skinID = skin_cfg_item.skin_id
            break
        end
    end

    local model = self.ParentView:GetSelectModel()
    if skinID == 1001202 or skinID == 1001203 then
        model = EnumDefine.RoleModel.Normal
    end

    if req_data.roleID == 10012 and model == EnumDefine.RoleModel.Black and  self.role_info.exp < self.role_info.maxExp then
        model = EnumDefine.RoleModel.Normal
    end

    self.playerModel:updateRoleInfo(req_data.roleID, skinID,model)
end

function M:OnGetRoleInfo(data, req_data)
    
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.empty_tips.text = i18NStr.ROLE_GIFT_EMPTY 
end

return M
