--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/4/22 14:47:37
    Comment     : 不间断讨论引导
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local UIListView = require "UIView/Common/UIListView"

local MaxPage = 4

local idx_2_sprite = {
    [1] = {
        spr = "dr_center_guide_1",
        lan = true,
        des = "DR_ACTIVITY_NONSTOPDEBATE_GUIDE1"
    },
    [2] = {
        spr = "dr_center_guide_2",
        lan = true,
        des = "DR_ACTIVITY_NONSTOPDEBATE_GUIDE2"
    },
    [3] = {
        spr = "dr_center_guide_3",
        lan = true,
        des = "DR_ACTIVITY_NONSTOPDEBATE_GUIDE3"
    },
    [4] = {
        spr = "dr_center_guide_4",
        lan = true,
        des = "DR_ACTIVITY_NONSTOPDEBATE_GUIDE4"
    },
}

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.dots = {}
    self.cur_idx = 1
end

function M:OnShow()
    self.guide_list_view:UpdateListData({1,2,3,4})
    self:RefreshInfo()
end
--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickMask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftBtn, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightBtn, self.OnClickRight)

    self.guide_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitGuide, self.OnUpdateGuide, self)
    self.guide_list_view:SetCenterOnFun(uiElemsBinder.swip, self.OnCenterOn)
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

function M:OnClickMask()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    Event.Brocast(InternalEvt.discuss_game_guide_close)
end

function M:OnCenterOn(item_info, idx)
    self.cur_idx = idx
    self:RefreshInfo()
end


function M:OnInitGuide(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    return item_info
end

function M:OnUpdateGuide(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local cfg = idx_2_sprite[data_idx]
    if cfg == nil then
        return
    end
    if cfg.lan then
        elemsBinder.poster.sprite = LocalizationUtil.GetLanSprite(cfg.spr,"DRGuideBg", self.uiResLoaderCmptCache)
    else
        elemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DRGuideBg",cfg.spr)
    end
end

function M:OnClickLeft()
    if self.cur_idx >= 1  then
        self.cur_idx = self.cur_idx - 1
    end
    self.guide_list_view:SmoothScrollTo(self.cur_idx)
    self:RefreshInfo()
end

function M:OnClickRight()

    if self.cur_idx < MaxPage then
        self.cur_idx = self.cur_idx + 1
    end
    self.guide_list_view:SmoothScrollTo(self.cur_idx)
    self:RefreshInfo()
end

function M:RefreshInfo()
    local idx = self.cur_idx
    local cfg = idx_2_sprite[idx]
    if cfg == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.des.text = i18NStr[cfg.des] or ""
    --刷新点
    if #self.dots <= 0 then
        for _, go in ipairs(uiElemsBinder.dots or {}) do
            local ele = CommonHelper.GetUIElemBinder(go)
            table.insert(self.dots,ele)
        end
    end
    for _, ele in pairs(self.dots or {}) do
        ele.select:SetActive(_ == self.cur_idx)
        ele.normal:SetActive(_ ~= self.cur_idx)
    end

    if self.cur_idx >= MaxPage then
        uiElemsBinder.rightBtn:SetActive(false)
    else
        uiElemsBinder.rightBtn:SetActive(true)
    end

    if self.cur_idx <= 1 then
        uiElemsBinder.leftBtn:SetActive(false)
    else
        uiElemsBinder.leftBtn:SetActive(true)
    end

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
