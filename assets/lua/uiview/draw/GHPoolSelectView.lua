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

local roleIndexMap = {
    [1] = 10052,
    [2] = 10053,
    [3] = 10054,
    [4] = 10055,
    [5] = 10056,
}

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class GHPoolSelectViewBinder
---@field closeBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field sureBtn UnityEngine.GameObject
---@field selectText UnityEngine.UI.Text
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type GHPoolSelectViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.poolData = nil
    self.curSelectMap = {}
    self.roleItemBinders = {}
    self.curSelectId = nil
    self.isCanSure = false
end

function M:OnShow(poolData)
    self.poolData = poolData or {}
    self.isCanSure = false
    for i,v in pairs(self.poolData.ups or {}) do
        if v.type == 1 then
            self.curSelectMap[v.itemId] = true
        end
    end
    self:RefershView()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.sureBtn, self.OnClickSureBtn)
    for i,roleGo in pairs(self.uiElemsBinder.roleList) do
        local roleItemBinder = CommonHelper.GetUIElemBinder(roleGo)
        self.roleItemBinders[i] = roleItemBinder
        UITools.AddSelfClickHandle(self, roleItemBinder.roleItemClick, self.OnClickRoleItem,i)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefershView()
    for i,roleGo in pairs(self.uiElemsBinder.roleList) do
        local binder = self.roleItemBinders[i]
        binder.roleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GHLycorisPool", "image_gh_popup_role_"..i)
        local roleId = roleIndexMap[i]
        binder.selectFlag:SetActive(self.curSelectMap[roleId])
        binder.roleDescText.text = i18NStr.DRAW_GH_POOL_PROBAILITY
    end
    local curSelectNum = 0
    for i,v in pairs(self.curSelectMap) do
        if v then
            curSelectNum = curSelectNum + 1
        end
    end
    self.uiElemsBinder.selectText.text = string.format(i18NStr.DRAW_GH_POOL_NUMBER,curSelectNum)
    self.isCanSure = curSelectNum >= 4
    self.uiElemsBinder.btnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2",self.isCanSure and "general_btn_yellow_0" or "general_btn_yellow_0_grey")
end

function M:OnClickRoleItem(go,index)
    local roleId = roleIndexMap[index]
    local selectIds = {}
    for i,v in pairs(self.curSelectMap) do
        if v then
            table.insert(selectIds,i)
        end
    end
    if #selectIds >= 4 and not self.curSelectMap[roleId] then
        return
    end

    if self.curSelectMap[roleId] then
        self.curSelectMap[roleId] = false
    else
        self.curSelectMap[roleId] = true
    end
    self:RefershView()
end

function M:OnClickSureBtn()
    if self.isCanSure then
        local selectIds = {}
        for i,v in pairs(self.curSelectMap) do
            if v then
                table.insert(selectIds,i)
            end
        end
        self.shopModel:drawPoolChooseUp(self.poolData.pool,selectIds)
        self:OnClickClose()
    else
        CommonHelper.ShowTips(i18NStr.DRAW_GH_POOL_TOAST_1)
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
