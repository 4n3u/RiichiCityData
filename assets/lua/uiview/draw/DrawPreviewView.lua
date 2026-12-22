--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/2/20 17:37:59
    Comment: 抽卡系统奖励总览过场界面
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    --self.itemListView = SimpleListView.new(self.uiElemsBinder.contentRTran, self.uiElemsBinder.smallItemObj, nil, self.OnUpdatePreviewItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.isSkip = false
    local draw_data, draw_req_data = GameModules.ModelMgr:GetModel(EModelType.Shop):GetUserDrawResult()
    local isOneDraw = draw_req_data.type == EnumDefine.DrawType.oneDraw
    self.isOneDraw = isOneDraw
    local uiElemsBinder = self.uiElemsBinder
    --uiElemsBinder.oneObj:SetActive(isOneDraw)
    --uiElemsBinder.tenListViewObj:SetActive(not isOneDraw)
    if isOneDraw then
        local item_info = {elemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.oneObj), isOneDraw = isOneDraw}
        self:OnUpdatePreviewItem(item_info, draw_data[1], 0)
        SoundManager.Play('draw_preview_1', SoundType.UIBg)
    else
        --self.itemListView:UpdateListData(draw_data)
        for i, item in ipairs(uiElemsBinder.smallItemList) do
            local item_info = {elemsBinder = CommonHelper.GetUIElemBinder(item), isOneDraw = isOneDraw}
            self:OnUpdatePreviewItem(item_info, draw_data[i], i)
        end
        SoundManager.Play('draw_preview_10', SoundType.UIBg)
    end
    uiElemsBinder.animator.enabled = true
    uiElemsBinder.animator:Play(isOneDraw and "DrawPreviewPanel_Single" or "DrawPreviewPanel_Ten", 0, 0)
    --uiElemsBinder.animator.keepAnimatorControllerStateOnDisable = true
    self.timer = Timer.New(self.OnCloseSelf, isOneDraw and 2 or 2.3, 1, false, self)
    self.timer:Start()
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.skipBtn, self.OnClickSkip)
    --UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.Close)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnCloseSelf()
    Event.Brocast(InternalEvt.closeDrawPreviewView, self.isSkip)
    self:Close()
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if (self.timer) then
        self.timer:Stop()
        self.timer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnUpdatePreviewItem(item_info, data, idx)
    local elemsBinder = item_info.elemsBinder
    if data.type == EnumDefine.DrawItemType.prop then
        --elemsBinder.bg.gameObject:SetActive(false)
    else
        --elemsBinder.bg.gameObject:SetActive(true)
        --local bgName = (item_info.isOneDraw and 'draw_item_bg_' or 'draw_item_bg_s_')..data.type
        --elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawPreview", bgName)
        --elemsBinder.bg:SetNativeSize()
        self.timerTable:Append(function()
            local list = elemsBinder[data.type==EnumDefine.DrawItemType.role and 'goldenList' or 'purpleList']
            for _, go in ipairs(list) do
                go:SetActive(true)
            end            
        end, self.isOneDraw and 0.8 or 1, 1)
        --print('----------', data.type==EnumDefine.DrawItemType.role and 'DPP_GoldenFX' or 'DPP_PurpleFX')
        --elemsBinder.anim:Play(data.type==EnumDefine.DrawItemType.role and 'DPP_GoldenFX' or 'DPP_PurpleFX', 0, 0)
       -- elemsBinder.anim:Update(-0.5)
       -- self.timerTable:Append(function()
       --     item_info.elemsBinder.anim.enabled = true
       --     item_info.elemsBinder.anim.keepAnimatorControllerStateOnDisable = true
       --     item_info.elemsBinder.anim:Play(data.type==EnumDefine.DrawItemType.role and 'DPP_GoldenFX' or 'DPP_PurpleFX', 0, 0)
        --end, 1, 1)
    end
end

function M:OnClickSkip()
    self.isSkip = true
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    shopModel:SetSkipThisRound(self.isSkip)
    self:OnCloseSelf()
end

return M
