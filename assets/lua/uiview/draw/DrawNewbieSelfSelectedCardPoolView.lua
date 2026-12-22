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
---@class DrawNewbieSelfSelectedCardPoolViewBinder
---@field nanButton UnityEngine.GameObject
---@field nvButton UnityEngine.GameObject
---@field xybButton UnityEngine.GameObject
---@field nextDesc UnityEngine.UI.Text
---@field tips UnityEngine.UI.Text
---@field title UnityEngine.UI.Text
---@field closeBtn UnityEngine.GameObject
---@field tips_obj UnityEngine.GameObject
function M:OnBindVariable()
    ---@type DrawNewbieSelfSelectedCardPoolViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.curSelectPool = 0;
    self.nanPoolBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.nanButton)
    self.nvPoolBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.nvButton)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.optionPoolListInfo = nil;
    self.roleNumPoolMap = {}
end

function M:OnShow(poolId)
    --self.timerTable = TimerTable.new()
    self.poolId = poolId or EnumDefine.CardPoolType.optionPool
    self.uiElemsBinder.disable:SetActive(true)
    if self.poolId == EnumDefine.CardPoolType.FourFivethDoubleUP then
        self.shopModel:dualUpPoolGetUpList(self.poolId)
        CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_type_select_show")
    else
        self.shopModel:optionalPoolGetUpList(EnumDefine.CardPoolType.optionPool)
        CommonHelper.GameFlowLog("gacha_targeted_choose_type")
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.nanButton,self.OnSelectPool,4)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.nvButton,self.OnSelectPool,5)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.xybButton,self.OnNext)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.tips_obj,self.OnGiveUpPool)
    Event.AddSelfListener(self, NetEvt.optionalPoolGetUpList, self.OnGetUpList)
    Event.AddSelfListener(self, NetEvt.dualUpPoolGetUpList, self.OnGetUpList)
    Event.AddSelfListener(self, NetEvt.optionalPoolStart, self.OnPoolStart)
    Event.AddSelfListener(self,NetEvt.optionalPoolChooseUp,self.OnOptionalPoolChooseUp)
    Event.AddSelfListener(self, NetEvt.dualUpPoolStart, self.OnDualUpPoolStart)
    Event.AddSelfListener(self, NetEvt.dualUpPoolChooseUp, self.OnDualUpPoolChooseUp)
end

function M:OnClickClose()
    self:Close()
end

---@param data optionalPoolUpInfo[]
function M:OnGetUpList(data)
    if self.poolId == EnumDefine.CardPoolType.FourFivethDoubleUP then
        self.optionPoolListInfo = self.shopModel:GetDualUpPoolListInfo();
    else
        self.optionPoolListInfo = self.shopModel:GetOptionPoolListInfo();
    end
    self:RefreshPoolInfo();
end

function M:OnSelectPool(go,poolId)
    if self.roleNumPoolMap[poolId] then
        return
    end
    self.curSelectPool = poolId
    local isFull = false
    if self.poolId ~= EnumDefine.CardPoolType.FourFivethDoubleUP and self.optionPoolListInfo and self.optionPoolListInfo[self.curSelectPool] then
        isFull = self.optionPoolListInfo[self.curSelectPool].owned >= self.optionPoolListInfo[self.curSelectPool].total
    end
    self.uiElemsBinder.disable:SetActive(isFull==true)
    self:RefreshPoolInfo();
    if self.poolId == EnumDefine.CardPoolType.FourFivethDoubleUP then
        CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_type_select_click",self.curSelectPool)
    else
        CommonHelper.GameFlowLog("gacha_targeted_choose_type_btn",self.curSelectPool)
    end
end

function M:RefreshPoolInfo()
    self.nanPoolBinder.selected:SetActive(false)
    self.nvPoolBinder.selected:SetActive(false)
    if self.curSelectPool == 5 then
        self.nanPoolBinder.selected:SetActive(false)
        self.nvPoolBinder.selected:SetActive(true)
    elseif self.curSelectPool == 4 then
        self.nanPoolBinder.selected:SetActive(true)
        self.nvPoolBinder.selected:SetActive(false)
    end
    if self.optionPoolListInfo then
        local maleInfo = self.optionPoolListInfo[4]
        local femaleInfo = self.optionPoolListInfo[5]
        if maleInfo then
            self.nanPoolBinder.own.text = maleInfo.owned .. "/" .. maleInfo.total
            self.nanPoolBinder.zz:SetActive(maleInfo.total > 0 and maleInfo.owned >= maleInfo.total)
            self.roleNumPoolMap[4] = maleInfo.owned >= maleInfo.total
        end
        if femaleInfo then
            self.nvPoolBinder.own.text = femaleInfo.owned .. "/" .. femaleInfo.total
            self.nvPoolBinder.zz:SetActive(femaleInfo.total > 0 and femaleInfo.owned >= femaleInfo.total)
            self.roleNumPoolMap[5] = femaleInfo.owned >= femaleInfo.total
        end
    end
end

function M:OnNext()
    if self.curSelectPool == 0 then
        return
    end
    if self.poolId == EnumDefine.CardPoolType.FourFivethDoubleUP then
        CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_type_next_click")
        --UIHelper.ShowView(UIViewDef.DrawFourFiveUpRole, self.curSelectPool, self.poolId)
        UIHelper.ShowView(UIViewDef.DrawFourFiveChooseSkinOrRole,self.curSelectPool,1)
        return
    end
    local isFull = self.optionPoolListInfo[self.curSelectPool].owned >= self.optionPoolListInfo[self.curSelectPool].total
    if isFull then
        return;
    end
    UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedRole,self.curSelectPool,1)
end

function M:OnGiveUpPool()
    if self.poolId == EnumDefine.CardPoolType.FourFivethDoubleUP then
        UIHelper.ShowView(UIViewDef.DrawFourFiveSelectedContent)
        return
    end
    self.shopModel:optionalPoolStart(EnumDefine.CardPoolType.optionPool,1);
end

function M:OnPoolStart(data)
    self:Close()
end

function M:OnOptionalPoolChooseUp()
    self:Close()
end

function M:OnDualUpPoolStart(data)
    self:Close()
end

function M:OnDualUpPoolChooseUp(data)
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    LocalizationUtil.UpdateUILanguage(self.nanPoolBinder)
    LocalizationUtil.UpdateUILanguage(self.nvPoolBinder)
end

return M
