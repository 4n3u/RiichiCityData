local CardPoolBase = require "UIView/Draw/CardPoolBase"
local M = class(CardPoolBase)

local roleIndexMap = {
    [1] = 10052,
    [2] = 10053,
    [3] = 10054,
    [4] = 10055,
    [5] = 10056,
}

function M:Init()
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    ---@type PoolInfo
    self.poolData = nil

    self.curPoolType = 1
end

function M:SetActive(flag)
    self.super.SetActive(self,flag)
    if flag then
        self:OnInitEvent();
        self.poolData = self.shopModel:GetAimPool(self.config.pool_type)
        self:ShowPool();
        self.elemsBinder.rootAnim:Play("GHFemale_Default",0,0)
    else
        self.curPoolType = 1
        self:UnInitEvent();
        Event.Brocast(InternalEvt.draw_show_drawbtns)
    end
end

function M:ShowPool()
    local elemsBinder = self.elemsBinder
    if self.poolData.ups and #self.poolData.ups == 0 then
        elemsBinder.notOpenRoot:SetActive(true)
        elemsBinder.defaultRoot:SetActive(false)
        elemsBinder.awakenRoot:SetActive(false)
        elemsBinder.defaultSwitchBtn:SetActive(false)
        elemsBinder.awakeSwitchBtn:SetActive(false)
        elemsBinder.changeBtn2:SetActive(false)
        Event.Brocast(InternalEvt.draw_hide_drawbtns)
    else
        elemsBinder.notOpenRoot:SetActive(false)
        self:ShowRole()
        Event.Brocast(InternalEvt.draw_show_drawbtns)
        --self:CheckRoleChange()
    end
end
--[[
function M:CheckRoleChange()
    local lastDrawRoleId = self.shopModel.curDrawedRole
    if lastDrawRoleId then
        local drawedRoleMap = {}
        for i,v in pairs(self.poolData.ups) do
            if v.type == 1 then
                drawedRoleMap[v.itemId] = true
            end
        end
        if drawedRoleMap[lastDrawRoleId] then
            for i,roleId in pairs(roleIndexMap) do
                if drawedRoleMap[roleId] == nil then
                    UIHelper.ShowView(UIViewDef.GHPoolPop,self.poolData.pool,lastDrawRoleId,roleId)
                    self.shopModel:getDraw()
                    break
                end
            end
        end
    end
end]]

function M:ShowRole()
    local elemsBinder = self.elemsBinder
    elemsBinder.defaultRoot:SetActive(self.curPoolType == 1)
    elemsBinder.awakenRoot:SetActive(self.curPoolType == 2)
    elemsBinder.defaultSwitchBtn:SetActive(self.curPoolType == 1)
    elemsBinder.awakeSwitchBtn:SetActive(self.curPoolType == 2)
    elemsBinder.changeBtn1:SetActive(self.curPoolType == 1)
    elemsBinder.changeBtn2:SetActive(self.curPoolType == 2)
    if self.poolData.ups and #self.poolData.ups > 0 then
        local roleShowMap = {}
        for i,v in pairs(self.poolData.ups) do
            if v.type == 1 and v.itemId then
                roleShowMap[v.itemId] = true
            end
        end
        local roleImgs = self.curPoolType == 1 and elemsBinder.normalRoleImgs or elemsBinder.awakeRoleImgs
        for i,roleImg in ipairs(roleImgs) do
            local roleId = roleIndexMap[i]
            if self.curPoolType == 1 then
                local roleImgStr = "renwu_"..i
                if not roleShowMap[roleId] then
                    roleImgStr = string.format("renwu_male_%s_grey",i)
                end
                roleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GHLycorisPool", roleImgStr)
            else
                local isGray = not roleShowMap[roleId]
                roleImg:SetActive(isGray)
            end
        end
    end
end

function M:OnInitEvent()
    Event.RemoveSelfListener(self)
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.defaultSwitchBtn, self.OnClickDefaultSwitchBtn)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.awakeSwitchBtn, self.OnClickAwakeSwitchBtn)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.selectBtn, self.OnClickSelectBtn)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.changeBtn1, self.OnClickSelectBtn)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.changeBtn2, self.OnClickSelectBtn)

    Event.AddSelfListener(self, NetEvt.drawPoolChooseUp, self.OnDrawPoolChooseUp)
end

function M:UnInitEvent()
    --self.super.UnInitEvent(self)
    self:OnUnInitEvent();
end

function M:OnDrawPoolChooseUp(msgData)
    self.timerTable:Append(function()
        self.shopModel:getDraw()
    end,0.2,1)
    local aimPoolData = self.shopModel:GetAimPool(self.config.pool_type)
    aimPoolData.drawProductList = msgData.drawProductList
    aimPoolData.ups = msgData.ups
    self.poolData = aimPoolData
    self:ShowPool()
end

function M:OnClickSelectBtn()
    UIHelper.ShowView(UIViewDef.GHPoolSelect,self.poolData)
end

function M:OnClickAwakeSwitchBtn()
    self.curPoolType = 1
    self:ShowRole()
    self.elemsBinder.rootAnim:Play("GHFemale_Default",0,0)
end

function M:OnClickDefaultSwitchBtn()
    self.curPoolType = 2
    self:ShowRole()
    self.elemsBinder.rootAnim:Play("GHFemale_Awaken",0,0)
end

function M:AimationDone()
    local rootBinder = self.parent.uiElemsBinder
    if rootBinder and rootBinder.drawAnimRoot then
        rootBinder.drawAnimRoot:Play("")
        rootBinder.drawAnimRoot:Play("GHFemale_Special")
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    --LocalizationUtil.UpdateUILanguage(self.elemsBinder,self.uiResLoaderCmptCache)
    --self.super.UpdateLanguage(self)
    --local elemsBinder = self.elemsBinder
    --LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M