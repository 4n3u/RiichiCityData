--[[
    %@des
]]
local DrawContentView = require "UIView/Draw/DrawContentView"

local M = class(DrawContentView)
local MAX_UP_ROLE_COUNT = 2
local MALE_PARENT_POOL = EnumDefine.CardPoolType.CommonMale

function M:ctor()
end

--------------------------------------------------------------------
-- 浠ヤ笅鏄嚜鍔ㄧ敓鎴愮殑浠ｇ爜锛岃涓嶈鎵嬪姩鏇存敼----------------------------------
---@class DrawFourFiveSelectedContentViewBinder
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
---@field girlEventDesc UnityEngine.UI.Text
---@field boyEventDesc UnityEngine.UI.Text
---@field boyRoleItem UnityEngine.GameObject
---@field desLayout0Obj UnityEngine.GameObject
---@field girlEmpty UnityEngine.UI.Text
---@field girlProportion UnityEngine.UI.Text
---@field boyEmpty UnityEngine.UI.Text
---@field boyProportion UnityEngine.UI.Text
---@field girlcamUpDesc UnityEngine.UI.Text
---@field boycamUpDesc UnityEngine.UI.Text
---@field girlEmptyRoleItem UnityEngine.GameObject
---@field boyEmptyRoleItem UnityEngine.GameObject
function M:OnBindVariable()
    ---@type DrawFourFiveSelectedContentViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.super.OnInit(self, viewGo)
    self.poolId = EnumDefine.CardPoolType.FourFivethDoubleUP
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    if self.uiElemsBinder.desLayout0Obj then
        self.desLayout0UIElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.desLayout0Obj)
    end
end

function M:OnShow()
    self.isShowContent = false
    self.pool_info = self.shopModel and self.shopModel:GetAimPool(self.poolId)
    if self.pool_info then
        self:ShowContent(self.pool_info)
    elseif self.shopModel then
        self.shopModel:getDraw()
    end
    if self.shopModel then
        self.shopModel:dualUpPoolGetUpList(self.poolId)
    end
    CommonHelper.GameFlowLog("feature_45rd_targeted_gacha_display")
end

function M:OnInitEvent()
    self.super.OnInitEvent(self)
    Event.AddSelfListener(self, NetEvt.getDraw, self.OnGetDraw)
    Event.AddSelfListener(self, NetEvt.dualUpPoolStart, self.OnPoolChanged)
    Event.AddSelfListener(self, NetEvt.dualUpPoolChooseUp, self.OnPoolChanged)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

function M:OnDestroy()
end

function M:OnGetDraw()
    if self.isShowContent then
        return
    end
    self.pool_info = self.shopModel and self.shopModel:GetAimPool(self.poolId)
    if self.pool_info then
        self:ShowContent(self.pool_info)
    end
end
function M:OnPoolChanged(data)
    if self.isShowContent then
        return
    end
    self.pool_info = data or (self.shopModel and self.shopModel:GetAimPool(self.poolId))
    if self.pool_info then
        self:ShowContent(self.pool_info)
    end
end

function M:GetRoleId(upData)
    return upData and (upData.itemId or upData.roleId)
end

function M:GetParentPool(poolData)
    if poolData and poolData.parentPool then
        return poolData.parentPool
    end
    local ups = poolData and poolData.ups
    if ups then
        for _, upData in ipairs(ups) do
            local roleId = upData.itemId
            if roleId then
                local parentPool
                local roleCfg = Configuration.role_config[roleId]
                if roleCfg and roleCfg.gender == 1 then
                    parentPool = 5
                else
                    parentPool = 4
                end
                return parentPool
            end
        end
    end
    return nil
end

function M:IsPoolSelected(poolData)
    return poolData and poolData.isStart == true and poolData.ups and #poolData.ups >= MAX_UP_ROLE_COUNT
end

function M:CollectCanUpRoles()
    local canUpRoles = {}
    local isSelected = self:IsPoolSelected(self.pool_info)
    if isSelected then
        return canUpRoles
    end
    local roleList = self.shopModel and self.shopModel:GetDualUpList()
    for _, list in pairs(roleList or {}) do
        for _, roleInfo in ipairs(list) do
            local roleId = self:GetRoleId(roleInfo)
            if roleId then
                canUpRoles[roleId] = true
            end
        end
    end
    return canUpRoles
end

function M:CollectUpRoles(poolData)
    local upRoles = {}
    for _, upData in ipairs(poolData and poolData.ups or {}) do
        local roleId = self:GetRoleId(upData)
        if roleId then
            upRoles[roleId] = true
        end
    end
    return upRoles
end

function M:BuildShowItems(poolData)
    local girlRoleItems = {}
    local boyRoleItems = {}
    local propItems = {}
    local equipItems = {}
    local canUpRoles = self:CollectCanUpRoles()
    local upRoles = self:CollectUpRoles(poolData)

    for _, product in ipairs(poolData and poolData.drawProductList or {}) do
        local item = {
            id = product.itemId,
            limit = false,
            up = upRoles[product.itemId] == true,
            canUp = false, --canUpRoles[product.itemId] == true,
        }
        if product.type == 1 then
            local roleCfg = Configuration.role_config[product.itemId]
            if roleCfg and roleCfg.gender == 1 then
                table.insert(girlRoleItems, item)
            elseif roleCfg then
                table.insert(boyRoleItems, item)
            end
        elseif product.type == 2 then
            table.insert(propItems, item)
        elseif product.type == 3 then
            table.insert(equipItems, item)
        end
    end

    local function sortRoleList(a, b)
        if a.up ~= b.up then
            return a.up == true
        end
        return a.id < b.id
    end
    table.sort(girlRoleItems, sortRoleList)
    table.sort(boyRoleItems, sortRoleList)
    return girlRoleItems, boyRoleItems, propItems, equipItems
end

function M:ShowContent(poolData)
    self.isShowContent = true
    self.pool_info = poolData
    local girlRoleItems, boyRoleItems, propItems, equipItems = self:BuildShowItems(poolData)
    local parentPool = self:GetParentPool(poolData)
    local isSelected = self:IsPoolSelected(poolData)

    self:SetRoleGroupActive(true, true)
    -- 未选UP时展示男女两组；已选后只展示当前parentPool，并将UP角色排在最前。
    if isSelected then
        if parentPool == MALE_PARENT_POOL then
            self:SetRoleGroupActive(false, true)
            self.super.OnShow(self, self.poolId, {}, propItems, equipItems, nil)
            self:ShowBoyLayout(boyRoleItems)
        else
            self:SetRoleGroupActive(true, false)
            self.super.OnShow(self, self.poolId, girlRoleItems, propItems, equipItems, nil)
        end
    else
        self.super.OnShow(self, self.poolId, girlRoleItems, propItems, equipItems, nil)
        self:ShowBoyLayout(boyRoleItems)
    end
    self:RefreshEmptyState(isSelected)
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.contentRtf)
end

function M:SetRoleGroupActive(showGirl, showBoy)
    self.uiElemsBinder.girlEventDesc.gameObject:SetActive(showGirl)
    self.uiElemsBinder.roleLayout.gameObject:SetActive(showGirl)
    self.uiElemsBinder.girlEmptyRoleItem:SetActive(showGirl)
    self.uiElemsBinder.girlEmptyRoleItem2:SetActive(showGirl)
    self.uiElemsBinder.boyEventDesc.gameObject:SetActive(showBoy)
    self.uiElemsBinder.boyRoleLayout.gameObject:SetActive(showBoy)
    self.uiElemsBinder.boyEmptyRoleItem:SetActive(showBoy)
    self.uiElemsBinder.boyEmptyRoleItem2:SetActive(showBoy)
end

function M:RefreshEmptyState(isSelected)
    self.uiElemsBinder.girlEmptyRoleItem:SetActive(not isSelected and self.uiElemsBinder.girlEventDesc.gameObject.activeSelf)
    self.uiElemsBinder.boyEmptyRoleItem:SetActive(not isSelected and self.uiElemsBinder.boyEventDesc.gameObject.activeSelf)
    self.uiElemsBinder.girlEmptyRoleItem2:SetActive(not isSelected and self.uiElemsBinder.girlEventDesc.gameObject.activeSelf)
    self.uiElemsBinder.boyEmptyRoleItem2:SetActive(not isSelected and self.uiElemsBinder.boyEventDesc.gameObject.activeSelf)
end

function M:ShowBoyLayout(boyRoleItems)
    local template = self.uiElemsBinder.boyRoleItem
    if not template then
        return
    end
    for idx, item in ipairs(boyRoleItems) do
        local go = template
        if idx > 1 then
            go = FunctionUtil.newObject(template, self.uiElemsBinder.boyRoleLayout)
        end
        self:RefreshRoleItem(go, item)
    end
end

function M:RefreshRoleItem(go, item)
    local elemsBinder = CommonHelper.GetUIElemBinder(go)
    elemsBinder.roleHead.sprite = UIHelper.LoadHeadSimple(item.id, 0, 0, self.uiResLoaderCmptCache)
    local isUp = item.up == true
    if elemsBinder.canUp then
        elemsBinder.canUp:SetActive(false)--(item.canUp == true and isUp == false)
    end
    local proportion = self:GetRoleRate(item.id)
    elemsBinder.proportion.text = proportion and i18NStr[proportion] or ""
    elemsBinder.limitTag:SetActive(false)
    elemsBinder.limitText.text = i18NStr.DRAW_LIMIT_TAG
    elemsBinder.upTag:SetActive(isUp)
    UITools.AddSelfClickHandle(self, go, self.OnClickRoleItem, item.id)
end

function M:GetRoleRate(roleId)
    for _, upData in ipairs(self.pool_info and self.pool_info.ups or {}) do
        if self:GetRoleId(upData) == roleId then
            return "DRAW_NEW_CONTENT_ROLE_UP3"
        end
    end
end

function M:GetGoodsRate(goodsId)
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    if self.desLayout0UIElemsBinder then
        LocalizationUtil.UpdateUILanguage(self.desLayout0UIElemsBinder)
        if self.desLayout0UIElemsBinder.tagTxt then
            self.desLayout0UIElemsBinder.tagTxt.text = i18NStr.selfpick_gacha_content_rule or self.desLayout0UIElemsBinder.tagTxt.text
        end
        if self.desLayout0UIElemsBinder.eventDecv then
            self.desLayout0UIElemsBinder.eventDecv.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_45rd_selfpick_gacha_rule)
        end
    end
    if self.uiElemsBinder.title then
        self.uiElemsBinder.title.text = i18NStr.DRAW_CONTENT_TITLE or self.uiElemsBinder.title.text
    end
    if self.uiElemsBinder.girlEventDesc then
        self.uiElemsBinder.girlEventDesc.text = i18NStr.activity_45rd_selfpick_gacha_content_rule_female or i18NStr.selfpick_gacha_content_rule_female or self.uiElemsBinder.girlEventDesc.text
    end
    if self.uiElemsBinder.boyEventDesc then
        self.uiElemsBinder.boyEventDesc.text = i18NStr.activity_45rd_selfpick_gacha_content_rule_male or i18NStr.selfpick_gacha_content_rule_male or self.uiElemsBinder.boyEventDesc.text
    end
    if self.uiElemsBinder.girlEmpty then
        self.uiElemsBinder.girlEmpty.text = i18NStr.activity_45rd_selfpick_gacha_content_rule_unselected or i18NStr.selfpick_gacha_content_rule_unselected or self.uiElemsBinder.girlEmpty.text
    end
    if self.uiElemsBinder.boyEmpty then
        self.uiElemsBinder.boyEmpty.text = i18NStr.activity_45rd_selfpick_gacha_content_rule_unselected or i18NStr.selfpick_gacha_content_rule_unselected or self.uiElemsBinder.boyEmpty.text
    end
    if self.uiElemsBinder.girlcamUpDesc then
        self.uiElemsBinder.girlcamUpDesc.text = i18NStr.activity_45rd_selfpick_gacha_content_rule_up or i18NStr.selfpick_gacha_content_rule_up or self.uiElemsBinder.girlcamUpDesc.text
    end
    if self.uiElemsBinder.boycamUpDesc then
        self.uiElemsBinder.boycamUpDesc.text = i18NStr.activity_45rd_selfpick_gacha_content_rule_up or i18NStr.selfpick_gacha_content_rule_up or self.uiElemsBinder.boycamUpDesc.text
    end
end

return M
