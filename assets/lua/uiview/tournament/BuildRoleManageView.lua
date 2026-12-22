--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/6/13 18:27:50
    Comment: 自建賽角色管理
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    local role_binders = {}
    self.role_binders = role_binders
    self.role_list_view = {}
    for idx, roleGo in ipairs(uiElemsBinder.role_list) do
        local binder = CommonHelper.GetUIElemBinder(roleGo)
        role_binders[idx] = binder
        self.role_list_view[idx] = SimpleListView.new(binder.content, binder.userItem, self.OnInitUserItem, self.OnUpdateUserItem, self, idx)
    end
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    local cur_enter_build_data = matchModel:GetCurBuildData()
    matchModel:selfIdentityInfo(cur_enter_build_data.matchID)

    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    local is_owner = my_user_id == cur_enter_build_data.ownerID
    self.role_binders[3].editBtn.gameObject:SetActive(is_owner)
end

function M:OnRefresh()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchModel:selfIdentityInfo(cur_enter_build_data.matchID)
    self:UpdateRoleList()
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    for _, binder in ipairs(self.role_binders) do
        UITools.AddSelfButtonClick(self, binder.editBtn, self.OnClickEditBtn, _)
    end

    Event.AddSelfListener(self, NetEvt.selfIdentityInfo, self.OnSelfIdentityInfo)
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

function M:OnClickEditBtn(go, idx)
    UIHelper.ShowView(UIViewDef.BuildRoleEdit, idx)
end

function M:OnInitUserItem(item_info, idx)
end

function M:OnUpdateUserItem(item_info, data, data_idx, idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.roleName.text = data.nickname
    elemsBinder.state.gameObject:SetActive(false)
    local icon_name = data.identity == EnumDefine.SelfIdentity.Invite and "role_invite" or "icon_people"
    elemsBinder.roleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRoleMgrNew",icon_name)
    elemsBinder.roleIcon:SetNativeSize()
end

function M:UpdateRoleList()
    local identity_list = self.matchModel:GetBuildIdentityDataList()
    if identity_list ~= nil then
        for _, list in ipairs(identity_list) do
            self.role_list_view[_]:UpdateListData(list)
            self.role_binders[_].roleNum.text = #list
        end
    end
end

function M:OnSelfIdentityInfo(data, req_data)
    self:UpdateRoleList()
end

function M:UpdateLanguage()
    for _, binder in ipairs(self.role_binders) do
        LocalizationUtil.UpdateUILanguage(binder)
    end
end

return M
