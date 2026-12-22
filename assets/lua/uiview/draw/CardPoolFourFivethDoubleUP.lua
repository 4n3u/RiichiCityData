local CardPoolBase = require "UIView/Draw/CardPoolBase"
local M = class(CardPoolBase)

function M:Init()
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.poolData = nil
    self.unselectedBinder = CommonHelper.GetUIElemBinder(self.elemsBinder.unSelected or self.elemsBinder.UnSelected)
    self.selectedBinder = CommonHelper.GetUIElemBinder(self.elemsBinder.selected or self.elemsBinder.Selected)
end

function M:SetActive(flag)
    self.super.SetActive(self, flag)
    if flag then
        CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_tab_click")
        CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_show")
        self:OnInitEvent()
        self.poolData = self.shopModel:GetAimPool(self.config.pool_type)
        self:ShowPool()
    else
        self:UnInitEvent()
        Event.Brocast(InternalEvt.draw_show_drawbtns)
    end
end

function M:AddClickHandle(go, handler)
    if go then
        UITools.AddSelfClickHandleSafe(self, go, handler)
    end
end

function M:OnInitEvent()
    Event.RemoveSelfListener(self)
    if self.unselectedBinder then
        self:AddClickHandle(self.unselectedBinder.xz_Button, self.OnShowSelectView)
    end
    if self.selectedBinder then
        self:AddClickHandle(self.selectedBinder.ghButton, self.OnChangeUpRole)
        self:AddClickHandle(self.selectedBinder.modelingButton, self.OnJumpSpecialPack)
    end
    Event.AddSelfListener(self, NetEvt.dualUpPoolStart, self.OnDualUpPoolChooseUp)
    Event.AddSelfListener(self, NetEvt.dualUpPoolChooseUp, self.OnDualUpPoolChooseUp)
    Event.AddSelfListener(self, NetEvt.specialBag, self.OnSpecialBag)
end

function M:UnInitEvent()
    self:OnUnInitEvent()
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:ShowPool()
    -- 4.5双UP池未开启时展示选择入口，开启后才展示已选UP和抽卡按钮。
    local isSelected = self.poolData and self.poolData.isStart == true and self.poolData.ups and #self.poolData.ups > 0
    self.elemsBinder.unSelected:SetActive(not isSelected)
    self.elemsBinder.selected:SetActive(isSelected)

    if isSelected then
        self:RefreshSelectedRoles()
        Event.Brocast(InternalEvt.draw_show_drawbtns)
    else
        Event.Brocast(InternalEvt.draw_hide_drawbtns)
    end
end

function M:GetRoleName(roleId)
    return i18NStr["role_name_" .. roleId] or ""
end

function M:RefreshRoleItem(itemGo, upData)
    if not itemGo then
        return
    end
    itemGo:SetActive(upData ~= nil)
    if not upData then
        return
    end

    local itemBinder = CommonHelper.GetUIElemBinder(itemGo)
    local roleId = upData.itemId or upData.roleId
    local skinId = upData.skinId or 0
    if itemBinder.avatar and roleId then
        itemBinder.avatar.sprite = UIHelper.LoadBigHead(roleId, skinId, 0, self.uiResLoaderCmptCache)
    end
    if itemBinder.nickName and roleId then
        itemBinder.nickName.text = self:GetRoleName(roleId)
    end
end

function M:OnSpecialBag()
    self:RefreshSkinActivityState()
end

function M:RefreshModelingButtonText()
    if not self.selectedBinder then
        return
    end
    if self.selectedBinder.skinName then
        self.selectedBinder.skinName.text = i18NStr.activity_45rd_selfpick_outfit_title or self.selectedBinder.skinName.text
    end
    if self.selectedBinder.tips_text then
        self.selectedBinder.tips_text.text = i18NStr.activity_45rd_selfpick_gacha_outfit_banner or self.selectedBinder.tips_text.text
    end
end
function M:RefreshSelectedRoles()
    if not self.selectedBinder then
        return
    end
    local ups = self.poolData and self.poolData.ups or {}
    self:RefreshRoleItem(self.selectedBinder.oneRoleItem, ups[1])
    self:RefreshRoleItem(self.selectedBinder.TworoleItem, ups[2])
    self:RefreshSkinActivityState()
end

function M:RefreshSkinActivityState()
    if self.selectedBinder and self.selectedBinder.modelingButton and self.activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.FourFiveSelectedSkin) then
        self.selectedBinder.modelingButton:SetActive(false)
    else
        self.selectedBinder.modelingButton:SetActive(true)
        self:RefreshModelingButtonText()
    end
end

function M:OnDualUpPoolChooseUp(data)
    -- 首次确认或更换UP成功后，用后端返回的poolInfo刷新卡池主体。
    self.poolData = data or self.shopModel:GetAimPool(self.config.pool_type)
    self:ShowPool()
end

function M:OnChangeUpRole()
    -- 招募类型首次确认后固定，只允许在原parentPool内更换UP雀士。
    CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_switch_char_click")
    local roleIds = {}
    for i,v in pairs(self.poolData.ups) do
        table.insert(roleIds,v.itemId)
    end
    local roleId = self.poolData.ups[1].itemId
    local role_cfg = Configuration.role_config[roleId]
    local parentPool = role_cfg.gender == 1 and 5 or 4
    if not self.poolData.canChangeUPs then-- self.shopModel:CheckDualRoleAllOwn(roleIds) then
        CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_gacha_change_toast);
        return
    end
    UIHelper.ShowView(UIViewDef.DrawFourFiveChooseSkinOrRole,parentPool,1)
end

function M:OnShowSelectView()
    CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_select_char_click")
    if self.poolData and self.poolData.canCompensate then
        UIHelper.ShowView(UIViewDef.DrawNewbieCompensate, 3, self.poolData)
    else
        UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedCardPool, self.config.pool_type)
    end
end

function M:OnJumpSpecialPack()
    CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_banner_self_outfit_click")
    UIHelper.ShowView(UIViewDef.SpecialPack, true, EnumDefine.SpecialPackType.FourFiveSelectedSkin)
end

function M:UpdateLanguage()
    if self.unselectedBinder then
        LocalizationUtil.UpdateUILanguage(self.unselectedBinder, self.uiResLoaderCmptCache)
    end
    if self.selectedBinder then
        LocalizationUtil.UpdateUILanguage(self.selectedBinder, self.uiResLoaderCmptCache)
    end
end

return M