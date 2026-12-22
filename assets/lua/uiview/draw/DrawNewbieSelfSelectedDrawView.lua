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
local CardPoolBase = require "UIView/Draw/CardPoolBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local M = class(CardPoolBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DrawNewbieSelfSelectedDrawViewBinder
---@field unSelected UnityEngine.GameObject
---@field selected UnityEngine.GameObject
function M:OnBindVariable()
    ---@type DrawNewbieSelfSelectedDrawViewBinder
    self.elemsBinder = self.elemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:Init(viewGo)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type PoolInfo
    self.poolData = nil;
    self.unselectedBinder = CommonHelper.GetUIElemBinder(self.elemsBinder.unSelected)
    self.selectedBinder = CommonHelper.GetUIElemBinder(self.elemsBinder.selected)
    self.prefabLoader = PrefabLoader.new()
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
end

function M:UnInitEvent()
    self.super.UnInitEvent(self)
    self:OnUnInitEvent();
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    Event.RemoveSelfListener(self)
    UITools.AddSelfClickHandleSafe(self, self.unselectedBinder.xz_Button, self.OnShowSelectView)
    UITools.AddSelfClickHandleSafe(self, self.selectedBinder.ghButton, self.OnChangeUpRole)
    UITools.AddSelfClickHandleSafe(self, self.selectedBinder.modelingButton, self.OnGoSpecial)
    Event.AddSelfListener(self,NetEvt.optionalPoolChooseUp,self.OnOptionalPoolChooseUp)
    Event.AddSelfListener(self,NetEvt.optionalPoolStart,self.OnOptionalPoolStart)
    Event.AddSelfListener(self, NetEvt.specialBag, self.OnSpecialBag)
end

function M:OnOptionalPoolChooseUp(data)
    self.poolData = data;
    self:ShowPool();
    self:ShowRole();
end

function M:OnOptionalPoolStart(data)
    self.poolData = data.poolInfo;
    self:ShowPool();
    self:ShowRole();
end

function M:OnChangeUpRole()
    CommonHelper.GameFlowLog("gacha_targeted_change")
    local roleId = self.poolData.ups[1].itemId
    local role_cfg = Configuration.role_config[roleId]
    local parentPool = role_cfg.gender == 1 and 5 or 4
    if self.shopModel:CheckOptionRoleAllOwn(roleId) then
        CommonHelper.ShowTips(i18NStr.selfpick_gacha_change_toast);
        return;
    end
    UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedRole,parentPool,1,roleId);
end

function M:OnGoSpecial()
    CommonHelper.GameFlowLog("gacha_targeted_outfit")
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.OptionalSkin)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnShowSelectView()
    CommonHelper.GameFlowLog("gacha_targeted_choose")
    if self.poolData.canCompensate then
        UIHelper.ShowView(UIViewDef.DrawNewbieCompensate,1,self.poolData)
        return;
    end
    UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedCardPool);
end

function M:SetActive(flag)
    self.super.SetActive(self,flag)
    if flag then
        self:OnInitEvent();
        self.poolData = self.shopModel:GetAimPool(self.config.pool_type);
        self.shopModel:optionalPoolGetUpList(EnumDefine.CardPoolType.optionPool)
        self:ShowPool();
        CommonHelper.GameFlowLog("gacha_targeted_tab")
        CommonHelper.GameFlowLog("gacha_targeted_display")
    else
        self:UnInitEvent();
        Event.Brocast(InternalEvt.draw_show_drawbtns)
    end
end

function M:ShowPool()
    if self.poolData.isStart == false then
        self.elemsBinder.unSelected:SetActive(true)
        self.elemsBinder.selected:SetActive(false)
        Event.Brocast(InternalEvt.draw_hide_drawbtns)
    else
        self.elemsBinder.selected:SetActive(true)
        self.elemsBinder.unSelected:SetActive(false)
        self:RefreshSkinActivityState()
        self:ShowRole()
        Event.Brocast(InternalEvt.draw_show_drawbtns)
    end
end

function M:RefreshSkinActivityState()
    if self.selectedBinder and self.selectedBinder.modelingButton and self.activityModel:GetSpecialPacksIsPassed(EnumDefine.SpecialPackType.OptionalSkin) then
        self.selectedBinder.modelingButton:SetActive(false)
    else
        self.selectedBinder.modelingButton:SetActive(true)
    end
end

function M:OnSpecialBag()
    self:RefreshSkinActivityState()
end

function M:ShowRole()
    if #self.poolData.ups > 0 then
        if self.roleGo ~= nil then
            FunctionUtil.destroy(self.roleGo)
            self.roleGo = nil
        end
        local roleId = self.poolData.ups[1].itemId
        local resName = CommonHelper.GetSpineResName(roleId,roleId,0)
        local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
        self.roleGo = FunctionUtil.newObject(role_prfab, self.selectedBinder.role)
        self:ShowRoleInfo()
    end
    self.selectedBinder.time_text.text = CommonHelper.GetLeftTime(self.poolData.leftTime-1);
end

function M:ShowRoleInfo()
    if self.poolData and #self.poolData.ups > 0 and self.selectedBinder then
        local roleId = self.poolData.ups[1].itemId
        local role_cfg = Configuration.role_config[roleId]
        if role_cfg ~= nil then
            self.selectedBinder.name.text = CommonHelper.GetRoleDefaultNickName(roleId, 0)
            self.selectedBinder.cv.text = string.format("CV: %s", i18NStr["role_cv_name_" .. roleId])
        end
        self.selectedBinder.time_text.text = CommonHelper.GetLeftTime(self.poolData.leftTime-1);
    end
end

function M:OnClose()
    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
end

--界面销毁
function M:OnDestroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.selectedBinder,self.uiResLoaderCmptCache)
    LocalizationUtil.UpdateUILanguage(self.unselectedBinder,self.uiResLoaderCmptCache)
    self:ShowRoleInfo()
end

return M
