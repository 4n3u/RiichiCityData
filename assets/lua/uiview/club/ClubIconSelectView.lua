--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local UIViewBase       = require "Modules/UIView/UIViewBase"
local DropDownListComp = require "UIView/Common/DropDownListComp"
local SimpleListView   = require "UIView.Common.SimpleListView"
local UIToggleComp     = require "UIView.Common.UIToggleComp"
local TimerTable       = require "Common/TimerTable"
local M                = class(UIViewBase)

local ClubBadgeState = {
    Not      = 0, -- 未获得
    Acquired = 1, -- 已经获取
    using    = 2, -- 正在使用
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.classFlyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.classFlyNode)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.classfly_nav = DropDownListComp.new(self.classFlyBinder.navItem, 1, nil, self.OnClassFlySelect, self)
    self.selectToggle = UIToggleComp.new(uiElemsBinder.showOwnToggle,false,nil,function (is_select)
        self:OnToggleSelect(is_select)
    end)
    self.frame_list = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.frameItem, self.OnInitFrameItem, self.OnUpdateFrameItem, self)
    self.callback = nil
    self.select_data = nil
    self.use_id = nil
    self.list_data = {}
    self.timerTable = nil
end

function M:OnShow(use_id,callback)
    self.use_id = use_id or 1
    self.classfly_nav:UpdateNames({i18NStr.AVATAR_TAB_0,i18NStr.AVATAR_TAB_2})
    self.callback = callback
    self.clubModel:clubBadgeList()
    self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okbtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.getBtn, self.OnClickGet)
    UITools.AddSelfClickHandle(self, uiElemsBinder.doneBtn, self.OnClickDone) 
    Event.AddSelfListener(self, NetEvt.clubBadgeList, self.OnClubBadgeList)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnClubBadgeList(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    self.list_data = data

    log("the list_data is %s",TableUtil.ToString(data))
    for k,v in pairs(self.list_data or {}) do
        if v.id == self.use_id then
            self.select_data = v
            break
        end
    end
    if self.select_data == nil then
        self.select_data = self.list_data[1]
    end
    self.frame_list:UpdateListData(data)
    self.timerTable:Append(function ()
        self.frame_list:ScrollTo(self.use_id)
    end,0.1,1)
    self:RefreshIconInfo()
end

function M:OnToggleSelect(is_select)

    if is_select then
        local include = false
        local f_list = {}
        for k,v in pairs(self.list_data or {}) do
            if v.badgeState ~= ClubBadgeState.Not then
                table.insert(f_list,v)
                if self.select_data and self.select_data.id == v.id then
                    include = true
                end
            end
        end
        if not include then
            --选中使用中的
            for k,v in pairs(f_list or {}) do
                if v.id == self.use_id then
                    self.select_data = v
                    break
                end
            end

            if self.select_data == nil then
                self.select_data = f_list[1]
            end
        end
        self.frame_list:UpdateListData(f_list)
    else
        self.frame_list:UpdateListData(self.list_data)
    end
    self:RefreshIconInfo()
end

function M:OnInitFrameItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickFrameItem, item_info)
end

function M:OnUpdateFrameItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(data.id)
    local is_select = self.select_data.id == data.id
    elemsBinder.select:SetActive(is_select)
    elemsBinder.use:SetActive(data.id == self.use_id)
    elemsBinder.useText.text = i18NStr.BAG_EQUIPED_BTN
    if data.badgeState == ClubBadgeState.Not then
        elemsBinder.lockMask:SetActive(true)
    else
        elemsBinder.lockMask:SetActive(false)
    end
end

function M:OnClickFrameItem(go,item_info)
    local data = item_info.data
    self.select_data = data
    self.frame_list:ReloadDatas()
    self:RefreshIconInfo()
end

function M:RefreshIconInfo()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.showIcon.gameObject:SetActive(true)
    uiElemsBinder.okbtn:SetActive(self.select_data.id ~= self.use_id and self.select_data.badgeState ~= ClubBadgeState.Not )
    uiElemsBinder.doneBtn:SetActive(self.select_data.id == self.use_id)
    uiElemsBinder.getBtn:SetActive(false)
    uiElemsBinder.getWay.text = ""
    uiElemsBinder.showIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(self.select_data.id)
    uiElemsBinder.desc.text = i18NStr["Club_Badge_Des_"..self.select_data.id]
    uiElemsBinder.name.text = i18NStr["Club_Badge_Name_"..self.select_data.id]
end

function M:OnClassFlySelect()

end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    if self.callback then
        self.callback(self.select_data.id)
    end
    self:OnClickClose()
end

function M:OnClickGet()
    
end

function M:OnClickDone()
    
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = i18NStr.Club_Badge
    uiElemsBinder.showOwnTxt.text = i18NStr.BAG_ONLY_SHOW_HAVE
    uiElemsBinder.okTxt.text = i18NStr.BAG_EQUIP_BTN
    uiElemsBinder.doneTxt.text = i18NStr.BAG_EQUIPED_BTN
    uiElemsBinder.getTxt.text = i18NStr.BAG_GO_TO_GET
end

return M

