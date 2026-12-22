--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local M               = class(UIViewBase)

local ClubRole = {
    President     = 1, -- 社长
    VicePresident = 2, -- 副社长
    Admin         = 3, -- 管理
    Member        = 4, -- 普通社员
}

local Role2Key = {
    [ClubRole.President]     = "Club_Position_1",
    [ClubRole.VicePresident] = "Club_Position_2",
    [ClubRole.Admin]         = "Club_Position_3",
    [ClubRole.Member]        = "Club_Position_4"
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.pos_toggle_cmp =  MultiToggleComp.new(uiElemsBinder.toggles, 1, nil, self.OnSelectPos, self)
    self.select_pos_idx = 1
    self.info_data  = nil
    self.callback = nil
    self.my_club_info = self.clubModel:GetMyClubData()
end

function M:OnShow(info_data,callback)
    local uiElemsBinder = self.uiElemsBinder
    local role = info_data.role
    self.pos_toggle_cmp:SetSelect(role)
    self.info_data = info_data
    self.callback = callback
    self.select_pos_idx = role

    if self.my_club_info == nil then
        return
    end

    if self.my_club_info.myRole == ClubRole.VicePresident then
        uiElemsBinder.toggles[1]:SetActive(false)
        uiElemsBinder.toggles[2]:SetActive(false)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancelBtn, self.OnClickClose)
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

function M:OnClickOk()

    local change_ld = self.select_pos_idx == 1
    if change_ld then
        local msg = string.format(i18NStr.Club_Member_Confirm_3,self.info_data.nickname)
        CommonHelper.ShowConfirm(msg,function ()
            if self.callback then
                self.callback(self.select_pos_idx)
                self:OnClickClose()
            end
        end)
    else
        local role_key =  Role2Key[self.select_pos_idx]
        local jobNmae = i18NStr[role_key]
        local msg =  string.format(i18NStr.Club_Manage_Confirm_2,self.info_data.nickname,jobNmae)
        CommonHelper.ShowConfirm(msg,function ()
            if self.callback then
                self.callback(self.select_pos_idx)
                self:OnClickClose()
            end
        end)
    end
end

function M:OnSelectPos(idx)
    self.select_pos_idx = idx
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = i18NStr.Club_Manage_TAB_2
    uiElemsBinder.content.text = i18NStr.Club_Manage_Confirm_1
    uiElemsBinder.okTxt.text = i18NStr.CHANGENAME_BTN_OK
    uiElemsBinder.cancelTxt.text = i18NStr.COMMON_NAME_QUXIAO
    self.pos_toggle_cmp:UpdateName({i18NStr.Club_Position_1,i18NStr.Club_Position_2,i18NStr.Club_Position_3,i18NStr.Club_Position_4})
end

return M

