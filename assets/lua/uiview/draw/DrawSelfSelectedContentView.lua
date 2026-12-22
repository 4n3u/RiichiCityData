--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local DrawContentView = require "UIView/Draw/DrawContentView"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(DrawContentView)

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DrawSelfSelectedContentViewBinder
---@field closeBtn UnityEngine.GameObject
---@field roleItem UnityEngine.GameObject
---@field equipItem UnityEngine.GameObject
---@field propItem UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field roleLayout UnityEngine.RectTransform
---@field boyRoleLayout UnityEngine.RectTransform
---@field equipLayout UnityEngine.RectTransform
---@field propLayout UnityEngine.RectTransform
---@field animator UnityEngine.Animator
---@field contentRtf UnityEngine.RectTransform
---@field title UnityEngine.UI.Text
---@field prob1Obj UnityEngine.GameObject
---@field prob2Obj UnityEngine.GameObject
---@field desLayout1Obj UnityEngine.GameObject
---@field desLayout2Obj UnityEngine.GameObject
---@field girlEventDesc UnityEngine.GameObject
---@field boyEventDesc UnityEngine.GameObject
---@field boyRoleLayout UnityEngine.GameObject
---@field boyRoleItem UnityEngine.GameObject
function M:OnBindVariable()
    ---@type DrawSelfSelectedContentViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
---
---
function M:OnInit(viewGo)
    self.super.OnInit(self, viewGo)
    self.desLayout0UIElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.desLayout0Obj)

end
function M:OnInitEvent()
    self.super.OnInitEvent(self)
    Event.AddSelfListener(self, NetEvt.getDraw, self.OnGetDraw)
end


function M:OnGetDraw(data)
    if self.isShowContent then
         return
    end
    local config = self.shopModel:GetAimPool(EnumDefine.CardPoolType.optionPool)
    self:ShowContent(config)
end

function M:OnShow(pool)
    self.pool = pool
    self.isShowContent = false;
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local pool_list =  self.shopModel:GetPoolList()
    if #pool_list > 0 then
        ---@type PoolInfo
        self.pool_info = self.shopModel:GetAimPool(EnumDefine.CardPoolType.optionPool)
        if self.pool_info then
            self:ShowContent(self.pool_info)
        else
            self:Close();
        end
    else
        self.shopModel:getDraw()
    end
    CommonHelper.GameFlowLog("feature_targeted_gacha_display")
end

---@param config PoolInfo
function M:ShowContent(config)
    self.isShowContent = true;
    local girl_role_items = {}
    local boy_role_items = {}
    local limit_role_ids = {};
    local limit_prop_ids = {};
    local limit_equip_ids = {};
    local up_role_ids = {};
    local up_prop_ids = {};
    local show_prop_items = {}
    local show_equip_items = {}
    local up_equip_ids = {}
    local can_up_roles = {}

    for k,v in ipairs(config.limits or {}) do
        if v.type == 1 then
            limit_role_ids[v.itemId] = true
        elseif v.type == 2 then
            limit_prop_ids[v.itemId] = true
        elseif v.type == 3 then
            limit_equip_ids[v.itemId] = true
        end
    end

    for k,v in ipairs(config.availableUpList or {}) do
        can_up_roles[v.itemId] = true;
    end

    for k,v in ipairs(config.ups or {}) do
        if v.type == 1 then
            up_role_ids[v.itemId] = true
        elseif v.type == 2 then
            up_prop_ids[v.itemId] = true
        elseif v.type == 3 then
            up_equip_ids[v.itemId] = true
        end
    end
    for k,v in ipairs(config.drawProductList or {}) do
        if v.type == 1 then
            local item = {id = v.itemId,limit = limit_role_ids[v.itemId],up = up_role_ids[v.itemId],canUp = can_up_roles[v.itemId] }
            local role_cfg = Configuration.role_config[v.itemId]
            if role_cfg.gender == 1 then
                table.insert(girl_role_items,item)
            else
                table.insert(boy_role_items,item)
            end
        elseif v.type == 2 then
            local item = {id = v.itemId,limit = limit_prop_ids[v.itemId],up = up_prop_ids[v.itemId] }
            table.insert(show_prop_items,item)
        elseif v.type == 3 then
            local item = {id = v.itemId,limit = limit_equip_ids[v.itemId],up = up_equip_ids[v.itemId] }
            table.insert(show_equip_items,item)
        end
    end
    local curUpdateRole = config.ups[1];
    local poolType = nil;
    if curUpdateRole then
        local role_cfg = Configuration.role_config[curUpdateRole.itemId]
        poolType = role_cfg.gender;
    end
    self.uiElemsBinder.girlEventDesc.gameObject:SetActive(true)
    self.uiElemsBinder.roleLayout.gameObject:SetActive(true)
    self.uiElemsBinder.boyEventDesc.gameObject:SetActive(true)
    self.uiElemsBinder.boyRoleLayout.gameObject:SetActive(true)
    if poolType then
        if poolType == 1 then
            self.uiElemsBinder.boyEventDesc.gameObject:SetActive(false)
            self.uiElemsBinder.boyRoleLayout.gameObject:SetActive(false)
            self.super.OnShow(self, self.pool, girl_role_items, show_prop_items, show_equip_items, nil)

        else
            self.uiElemsBinder.girlEventDesc.gameObject:SetActive(false)
            self.uiElemsBinder.roleLayout.gameObject:SetActive(false)
            self.super.OnShow(self, self.pool, {}, show_prop_items, show_equip_items, nil)
            self:ShowBoyLayout(boy_role_items);
        end
    else
        self.super.OnShow(self, self.pool, girl_role_items, show_prop_items, show_equip_items, nil)
        self:ShowBoyLayout(boy_role_items);
    end
    self.uiElemsBinder.girlEmptyRoleItem:SetActive(poolType==nil);
    self.uiElemsBinder.boyEmptyRoleItem:SetActive(poolType==nil);
end

function M:ShowBoyLayout(boy_role_items)
    for _, item in ipairs(boy_role_items) do
        local go = self.uiElemsBinder.boyRoleItem
        if _ > 1 then
            go = FunctionUtil.newObject(go, self.uiElemsBinder.boyRoleLayout)
        end

        local elemsBinder = CommonHelper.GetUIElemBinder(go)
        elemsBinder.roleHead.sprite = UIHelper.LoadHeadSimple(item.id, 0, 0, self.uiResLoaderCmptCache)
        local is_up = item.up == true
        local is_limit = item.limit == true
        elemsBinder.canUp:SetActive(item.canUp==true and is_up == false);
        local proportion = self:GetRoleRate(item.id)
        if proportion then
            elemsBinder.proportion.text = i18NStr[proportion]
            if is_limit then
                local rtf = elemsBinder.proportion.gameObject:GetComponent("RectTransform")
                rtf.anchoredPosition = cache_vec3:Set(0, 100, 0)
            end
        else
            elemsBinder.proportion.text = ""
        end
        elemsBinder.limitTag:SetActive(is_limit)
        elemsBinder.limitText.text = i18NStr.DRAW_LIMIT_TAG
        elemsBinder.upTag:SetActive(is_up)
        UITools.AddSelfClickHandle(self, go, self.OnClickRoleItem, item.id)
    end
end

function M:GetRoleRate(role_id)
    if self.pool_info and #self.pool_info.ups > 0 then
        if self.pool_info.ups[1].itemId == role_id then
            return "DRAW_NEW_CONTENT_ROLE_UP2"
        end
    end
end

function M:GetGoodsRate(goods_id)


end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    LocalizationUtil.UpdateUILanguage(self.desLayout0UIElemsBinder)
    self.super.UpdateLanguage(self)
end


return M
