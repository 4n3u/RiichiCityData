--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/3/9 20:11:03
    Comment: 角色喜爱物品，觉醒材料展示
]]
--local TimerTable = require "Common/TimerTable"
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

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")

end

function M:OnShow(role_id)
    --self.timerTable = TimerTable.new()

    local uiElemsBinder = self.uiElemsBinder
    self.role_id = role_id
    uiElemsBinder.likeTipText.text = self:IsKDRole(self.role_id) and i18NStr.LIKE_SP_GIFT_TIP_1 or i18NStr.LIKE_SP_GIFT_TIP
    uiElemsBinder.unLikeTipText.text = (self:IsKDRole(self.role_id) and i18NStr.UNLIKE_GIFT_TIP_1 or i18NStr.UNLIKE_GIFT_TIP)

    local role_cfg = Configuration.role_config[role_id]

    for k ,v in ipairs(role_cfg.like_gifts) do
        local item_cfg = Configuration.item_config[v]
        local is_speical = EnumDefine.ItemQualitySample[item_cfg.frame] == 5
        if item_cfg and (item_cfg.is_lock ~= 1 or is_speical) then
            local go = uiElemsBinder.likeItem
            if k > 1 then
              go = FunctionUtil.newObject(go, uiElemsBinder.likeLayout)
            end
            go:SetActive(true)
            local elemsBinder = CommonHelper.GetUIElemBinder(go)
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.lockRoot.gameObject:SetActive(item_cfg.is_lock == 1)
            UITools.AddSelfClickHandle(self, go, self.OnClickItem, v)
        end
    end

    for k, v in ipairs(role_cfg.unlike_gift) do
        local item_cfg = Configuration.item_config[v]

        if item_cfg and item_cfg.is_lock ~= 1 then

            local go = uiElemsBinder.unlikeItem
            if k > 1 then
                go = FunctionUtil.newObject(go, uiElemsBinder.unlikeLayout)
            end
            go:SetActive(true)
            local elemsBinder = CommonHelper.GetUIElemBinder(go)
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.lockRoot.gameObject:SetActive(false)
            elemsBinder.icon:SetNativeSize()
            UITools.AddSelfClickHandle(self, go, self.OnClickItem, v)
        end
    end


    for k,v in ipairs(role_cfg.awakening_material) do

        local go = uiElemsBinder.wakeItem
        if k > 1 then
            go = FunctionUtil.newObject(go, uiElemsBinder.wakeLayout)
        end
        go:SetActive(true)
        local elemsBinder = CommonHelper.GetUIElemBinder(go)
        local item_cfg = Configuration.item_config[v.id]
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        elemsBinder.numTxt.text = tostring(v.quantity)
        elemsBinder.icon:SetNativeSize()
        UITools.AddSelfClickHandle(self, go, self.OnClickItem, v.id,v.quantity)
    end

    local role_name = i18NStr["role_name_"..role_id]
    uiElemsBinder.likeTitle.text = string.format(self:IsKDRole(role_id) and i18NStr.WHO_LIKE_GIFT_1 or i18NStr.WHO_LIKE_GIFT,role_name)
    uiElemsBinder.unlikeTitle.text = string.format(self:IsKDRole(role_id) and i18NStr.WHO_UNLIKE_GIFT_1 or i18NStr.WHO_UNLIKE_GIFT,role_name)
    uiElemsBinder.wakeTitle.text = string.format(i18NStr.ROLE_WAKE_UP,role_name)
    uiElemsBinder.infoText.text = i18NStr.ROLE_FAVORITE_TIP

    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.Guide then
        CommonHelper.GameFlowLog("guide_welcome_bonding_popup_display")
    end
end

function M:IsKDRole(roleId)
    if roleId == 10069 or roleId == 10070 or roleId == 10071 or roleId == 10072 then
        return true
    end
    return false
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end


function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.Guide then
        CommonHelper.GameFlowLog("guide_welcome_bonding_popup_close_click")
    end
    self:DelayClose(GameParam.NormalPopDelayTime)
end



function M:OnClose()
end

--界面销毁
function M:OnDestroy()

end


function M:OnClickItem(go,id,num)
    CommonHelper.ShowNewItemTips(id,go.transform.position,num,nil,EnumDefine.UserClickFromType.RoleSendGift)
end



function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.wakeTipText.text = i18NStr.WAKE_UP_TIP
    uiElemsBinder.title.text = i18NStr.CHARACTER_BOND_SENDGIFT_RULES
end


return M
