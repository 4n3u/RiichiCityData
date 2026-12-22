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
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityURDrawMainViewBinder
---@field activityClothDrawXh UnityEngine.GameObject
---@field activityYdxDrawMainPanel UnityEngine.GameObject
---@field xhBtn UnityEngine.GameObject
---@field ydxBtn UnityEngine.GameObject

function M:OnBindVariable()
    ---@type ActivityURDrawMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

local URDrawCfg = {
    [1] = {
        activityType = EnumDefine.ActivityType.BuPoDraw,
        UISubViewDefName = UISubViewDef.ActivityBuPoDrawMain,
        btnName = "skin_name_ur_draw_1002206",
        btnImg = "left_yeqian_04button_image",
    },
    [2] = {
        activityType = EnumDefine.ActivityType.ClothDraw,
        UISubViewDefName = UISubViewDef.ActivityURDrawXiaHai,
        btnName = "skin_name_ur_draw_1000905",
        btnImg = "left_yeqian_01button_image",
    },
    [3] = {
        activityType = EnumDefine.ActivityType.YdxClothDraw,
        UISubViewDefName = UISubViewDef.ActivityURDrawYdx,
        btnName = "skin_name_ur_draw_1001405",
        btnImg = "left_yeqian_02button_image",
    },
    [4] = {
        activityType = EnumDefine.ActivityType.XczDraw,
        UISubViewDefName = UISubViewDef.ActivityXczDrawMain,
        btnName = "skin_name_ur_draw_1002107",
        btnImg = "left_yeqian_03button_image",
    },
    [5] = {
        activityType = EnumDefine.ActivityType.ArxDraw,
        UISubViewDefName = UISubViewDef.ActivityArxDrawMain,
        btnName = "skin_name_ur_draw_1003406",
        btnImg = "left_yeqian_05button_image",
    },
    [6] = {
        activityType = EnumDefine.ActivityType.CxlUrDraw,
        UISubViewDefName = UISubViewDef.ActivityCxlUrDrawMain,
        btnName = "skin_name_ur_draw_1005005",
        btnImg = "left_yeqian_06button_image",
    },
}

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.panelBinders = {}
    self.panelGos = {}
    self.btnBinders = {}
    self.URDrawCfgToTypeMap = {}
    self.openActivityNum = 0
end

function M:OnInitChildView()
    local activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.ClothDrawNew)
    if not activity_data then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    self.panelBinders = {}
    self.panelGos = {}
    self.btnBinders = {}
    self.URDrawCfgToTypeMap = {}
    for i,v in pairs(URDrawCfg) do
        self.URDrawCfgToTypeMap[v.activityType] = v
    end
    local openActivityTypes = activity_data.relationActivityTypes or {}
    local openActivityMap = {}
    for i,v in pairs(openActivityTypes) do
        openActivityMap[v] = true
        self.openActivityNum = self.openActivityNum + 1
    end
    for index,cfg in ipairs(URDrawCfg) do
        if openActivityMap[cfg.activityType] then
            local btnGo = FunctionUtil.newObject(uiElemsBinder.changeBtn, uiElemsBinder.btnLayout)
            local binder = CommonHelper.GetUIElemBinder(btnGo)
            binder.btnName.text = i18NStr[cfg.btnName]
            binder.changeBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BuPoDraw",cfg.btnImg)
            UITools.AddSelfClickHandleSafe(self, binder.changeBtn, self.OnClickChangeBtn,index)
            self.btnBinders[cfg.activityType] = binder

            local prefab = UIViewHelper.LoadView(cfg.UISubViewDefName.prefabName)
            local panelGo = FunctionUtil.newObject(prefab, uiElemsBinder.centerTrans)
            self.panelGos[cfg.activityType] = panelGo
            self.panelBinders[cfg.activityType] = self:CreateChildView(uiElemsBinder.centerTrans.transform, cfg.UISubViewDefName, panelGo)
            panelGo:SetActive(false)
        end
    end
    if self.openActivityNum <= 1 then
        for i,v in pairs(self.btnBinders or {}) do
            v.changeBtn:SetActive(false)
        end
    end
end

function M:OnShow(activityType)
    if activityType == nil then
        local activityData = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.ClothDrawNew)
        activityType = activityData.relationActivityTypes[1]
    end
    local tabIndex
    for i,v in pairs(URDrawCfg) do
        if v.activityType == activityType then
            tabIndex = i
        end
    end
    self.tabIndex = tabIndex or 1
    self:OnTabChange(self.tabIndex)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.mask, self.OnClickClose)


    --[[Event.AddSelfListener(self, InternalEvt.Refersh_XH_TAB_RED, self.SetXhRed)
    Event.AddSelfListener(self, InternalEvt.Refersh_YDX_TAB_RED, self.SetYdxRed)]]
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickChangeBtn(go,index)
    if self.tabIndex == index then
        return
    end
    self:OnTabChange(index)
end

function M:OnTabChange(tabIndex)
    self.tabIndex = tabIndex
    local cfg = URDrawCfg[tabIndex]
    for activityType,btnBinder in pairs(self.btnBinders or {}) do
        if cfg.activityType == activityType then
            btnBinder.btnSelectBg:SetActive(true)
            self.panelGos[activityType]:SetActive(true)
            local activityData =  self.activityModel:GetActivityData(activityType)
            self.panelBinders[activityType]:Show(activityData)
        else
            btnBinder.btnSelectBg:SetActive(false)
            self.panelGos[activityType]:SetActive(false)
        end
    end
end

function M:OnClose()
    self.activityModel:activityList()
    local drawView = UIHelper.FindView(UIViewDef.Draw)
    if drawView and drawView.IsShow and drawView.cur_pool_type then
        GameHelper.PlayPoolDefaultBGM()
    else
        GameHelper.PlayDefaultBGM()
    end
end

function M:OnClickClose()
    self:Close()
end

--界面销毁
function M:OnDestroy()
    for i,v in pairs(self.panelBinders or {}) do
       v:OnDestroy()
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
