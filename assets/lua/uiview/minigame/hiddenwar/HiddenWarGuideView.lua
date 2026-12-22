--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/6/26 14:47:37
    Comment     : 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local UIListView = require "UIView/Common/UIListView"

local MaxPage = 2

local cfgs = {
    [1] = {
        spr = "center_image1",
        lan = false,
        des = "Tiles_12_guide_content_1",
        des2 = "Tiles_12_guide_content_1_1",
    },
    [2] = {
        spr = "center_image2",
        lan = false,
        des = "Tiles_12_guide_content_2",
        des2 = "Tiles_12_guide_content_2_1",
    },
}

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.dots = {}
    self.cur_idx = 1
end

function M:OnShow()
    self.guide_list_view:UpdateListData(cfgs)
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

    if data.lan then
        elemsBinder.poster.sprite = LocalizationUtil.GetLanSprite(data.spr,"ActHiddenWarGameEnter", self.uiResLoaderCmptCache)
    else
        elemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActHiddenWarGameEnter",data.spr)
    end
    elemsBinder.content.text = i18NStr[data.des] or data.des
end

function M:OnClickLeft()
    if self.cur_idx > 1  then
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
    local cfg = cfgs[idx]
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.des.text = i18NStr[cfg.des2] or cfg.des2
    uiElemsBinder.title.text = string.format(i18NStr.activity_2_5anniv_guidelines_013,idx,MaxPage)
    if self.cur_idx >= MaxPage then
        uiElemsBinder.rightBtn:SetActive(false)
        uiElemsBinder.leftBtn:SetActive(true)
    end
    if self.cur_idx <= 1 then
        uiElemsBinder.rightBtn:SetActive(true)
        uiElemsBinder.leftBtn:SetActive(false)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
