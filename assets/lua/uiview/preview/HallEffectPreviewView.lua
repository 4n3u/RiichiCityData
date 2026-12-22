--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/9/25 17:27:18
    Comment:     背景特效预览
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local offset_x = 0.2
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.uiPlayEffectCmpt = self:GetComponent(EUIComponentType.PlayEffect)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.bg_id = nil
    self.res_name = nil
    self.show_day = true
    --判断，显示是白天还是晚上
    local curDateTime = csharp.DateTime.Now
    local Hour = curDateTime.Hour
    if Hour <= 7 or Hour >= 19 then
        self.show_day = false
    end
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
end

function M:OnInitChildView()
    local tmpUIElemsBinder = self.uiElemsBinder

end


function M:OnShow(bgEffectId)
    self.bg_effect_item_id = bgEffectId
    self.bg_id = self.hallDiyDesignModel:GetUseHallBgId() or 25001
    self.curLive2dBgState = 0

    local uiElemsBinder = self.uiElemsBinder
    local item_cfg = Configuration.item_config[self.bg_id]
    if item_cfg then
        self:RefrshHallBg()
        uiElemsBinder.scrollView.horizontalNormalizedPosition = 0.5
    end

    local isSpecial = GameHelper.IsLive2dBg(self.bg_id)
    self.uiElemsBinder.switchBtn:SetActive(not isSpecial)
    self.uiElemsBinder.specialSwitchBtn:SetActive(isSpecial)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftBtn, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightBtn, self.OnClickRight)
    UITools.AddSelfClickHandle(self, uiElemsBinder.switchBtn, self.OnClickSwitch)
    UITools.AddSelfClickHandle(self, uiElemsBinder.specialSwitchBtn, self.OnClickSpecialSwitchBtn)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnClickClose()
    self:Close()
end

function M:OnClickLeft()
    local uiElemsBinder = self.uiElemsBinder
    local hor_val = uiElemsBinder.scrollView.horizontalNormalizedPosition
    local cur_val = math.max(hor_val - offset_x,0)
    uiElemsBinder.scrollView.horizontalNormalizedPosition = cur_val
end

function M:OnClickRight()
    local uiElemsBinder = self.uiElemsBinder
    local hor_val = uiElemsBinder.scrollView.horizontalNormalizedPosition
    local cur_val = math.min(hor_val + offset_x,1)
    uiElemsBinder.scrollView.horizontalNormalizedPosition = cur_val
end

function M:OnClickSwitch()
    self.show_day = not self.show_day
    self:RefrshHallBg()
end

function M:OnClickSpecialSwitchBtn()
    if self.live2dHallBg == nil then
        return
    end
    if self.curLive2dBgState == 0 then
        self.curLive2dBgState = 1
    elseif self.curLive2dBgState == 1 then
        self.curLive2dBgState = 0
    end
    local ele =  CommonHelper.GetUIElemBinder(self.live2dHallBg)
    local isShowXianShi = self.curLive2dBgState == 0
    ele.mingtanBg:SetActive(not isShowXianShi)
    ele.xianshiBg:SetActive(isShowXianShi)

    self:RefrshSpecialHallBtn()
end

function M:RefrshSpecialHallBtn()
    self.curLive2dBgState = self.curLive2dBgState or 0
    self.uiElemsBinder.specialSwitchIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShopNewBackGround",self.curLive2dBgState == 0 and "bg_sale_change2" or "bg_sale_change")
end

function M:RefrshHallBg()
    --特效
    local scene_eff_id = self.bg_effect_item_id
    if scene_eff_id ~= nil then
        local item_cfg = Configuration.item_config[scene_eff_id]
        if item_cfg.res_name ~= nil and item_cfg.res_name ~= "" then
            local res_name = item_cfg.res_name
            if self.bg_effect_id ~= nil then
                self.uiPlayEffectCmpt:DestroyEffect(self.bg_effect_id)
            end
            local tmpEffectID = self.uiPlayEffectCmpt:PlayEffectWithParent(EResType.Effect, res_name, self.uiElemsBinder.effectNode, 0)
            self.bg_effect_id = tmpEffectID
        else
            if self.bg_effect_id ~= nil then
                self.uiPlayEffectCmpt:DestroyEffect(self.bg_effect_id)
                self.bg_effect_id = nil
            end
        end
    else
        if self.bg_effect_id ~= nil then
            self.uiPlayEffectCmpt:DestroyEffect(self.bg_effect_id)
            self.bg_effect_id = nil
        end
    end

    if GameHelper.IsLive2dBg(self.bg_id) then
        if self.live2dHallBg then
            FunctionUtil.destroy(self.live2dHallBg)
            self.live2dHallBg = nil
        end
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.HallBgPrefabs,"MintanSpecialHallBg")
        local go = FunctionUtil.newObject(prefab,self.uiElemsBinder.content.transform)
        self.live2dHallBg = go
        local ele =  CommonHelper.GetUIElemBinder(self.live2dHallBg)
        local isShowXianShi = self.curLive2dBgState == 0
        ele.mingtanBg:SetActive(not isShowXianShi)
        ele.xianshiBg:SetActive(isShowXianShi)
        self:RefrshSpecialHallBtn()
        return
    else
        if self.live2dHallBg then
            FunctionUtil.destroy(self.live2dHallBg)
            self.live2dHallBg = nil
        end
    end

    if self.res_name == nil and self.bg_id ~= nil then
        local item_cfg = Configuration.item_config[self.bg_id]
        if item_cfg and item_cfg.res_name ~= "" then
            self.res_name = item_cfg.res_name
        end
    end
    local res_name = self.res_name or "homepage_img_bg"
    if not self.show_day then
        res_name = res_name.."_night"
    end
    self.uiElemsBinder.content.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EnumDefine.AtlasName.HallBg, res_name)
    --刷新按钮显示
    local spr_name = self.show_day and "chess_day_switch_btn" or "chess_night_switch_btn"
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewSkin",spr_name)
    self.uiElemsBinder.switchIcon.sprite = spr
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder

end


return M
