--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local gray_color = Color.New(145 / 255, 154 / 255, 166 / 255, 1)
local blue_color = Color.New(90 / 255, 132 / 255, 183 / 255, 1)

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class GameSetShowRoleViewBinder
---@field roleShowTipsBtn UnityEngine.GameObject
---@field rolesLayout UnityEngine.RectTransform
---@field roleHeadItem UnityEngine.GameObject
---@field scrollView UnityEngine.UI.ScrollRect

function M:OnBindVariable()
    ---@type GameSetShowRoleViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.role_list_view = SimpleListView.new(uiElemsBinder.rolesLayout, uiElemsBinder.roleHeadItem, self.OnInitRoleItem, self.OnUpdateRoleItem, self)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type RoleSortModel
    self.roleSortModel = GameModules.ModelMgr:GetModel(EModelType.RoleSortModel)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.roleDatas = self:GetRolesData()
    self.playerModel:getRoleHideInfo()
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.roleShowTipsBtn, self.OnClickRoleShowTipsBtn)
    Event.AddSelfListener(self, NetEvt.getRoleHideInfo, self.OnGetRoleHideInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:GetRolesData()
    local allRoleDatas = self.roleSortModel:GetSortRoleDatas()
    local haveRoleMap = {}
    local roleList = self.playerModel:GetRoleListData()
    for i,v in pairs(roleList or {}) do
        if v.isOwn then
            haveRoleMap[v.roleID] = true
        end
    end
    local resultDatas = {}
    for i,v in pairs(allRoleDatas) do
        if haveRoleMap[v.roleID] then
            table.insert(resultDatas,v)
        end
    end
    return resultDatas
end

---@class RoleSortHideInfo
---@param roleID number 角色ID
---@param isHide boolean 是否隐藏中
---@param using boolean 是否使用中

---@param hideInfos RoleSortHideInfo[]
function M:OnGetRoleHideInfo(hideInfos)
    ---@type RoleSortHideInfo[]
    local useMap = {}
    for i,v in pairs(hideInfos) do
        useMap[v.roleID] = v
    end
    for i,v in pairs(self.roleDatas) do
        if useMap[v.roleID] then
            v.isHide = useMap[v.roleID].isHide
            v.using = useMap[v.roleID].using
        end
    end
    self.role_list_view:UpdateListData(self.roleDatas)
end

function M:OnClickRoleShowTipsBtn(go)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.SETTINGS_CHARACTER_RULE, go.transform.position)
end


function M:OnClickRoleItem(go,item_info)
    local data = item_info.data
    if data.using then
        CommonHelper.ShowTips(i18NStr.SETTINGS_CHARACTER_ERROR)
        return
    end

    local isNeedTips = csharp.CryptoPrefs.GetInt("is_need_set_hide_role_tips",0) == 0
    if isNeedTips and not data.isHide then
        csharp.CryptoPrefs.SetInt("is_need_set_hide_role_tips_pre",0)
        local tipsStr = string.format(i18NStr.SETTINGS_CHARACTER_SECOND_CONFIRM,i18NStr["role_name_"..data.roleID])
        UIHelper.ShowView(UIViewDef.CommonConfirm,tipsStr,function()
            local needTipsValue = csharp.CryptoPrefs.GetInt("is_need_set_hide_role_tips_pre",0)
            csharp.CryptoPrefs.SetInt("is_need_set_hide_role_tips",needTipsValue)
            --确定
            self:SureToHideRole(item_info)
        end, nil, nil, nil, nil, nil, nil, nil, {
            name = i18NStr.SETTINGS_CHARACTER_DONTSHOW,
            default_val = false,
            call_back = function(isSelected)
                csharp.CryptoPrefs.SetInt("is_need_set_hide_role_tips_pre",isSelected and 1 or 0)
            end
        })
        return
    end

    self:SureToHideRole(item_info)
end

function M:SureToHideRole(item_info)
    local data = item_info.data
    data.isHide = not data.isHide
    if data.isHide then
        CommonHelper.GameFlowLog("setting_character_hidden_click",data.roleID)
    else
        CommonHelper.GameFlowLog("setting_character_display_click",data.roleID)
    end

    self:OnUpdateRoleItem(item_info,data)
    local info = self.playerModel:GetRoleInfoById(data.roleID)
    info.isHide = data.isHide
    self.playerModel:updateRoleHide(data.roleID,data.isHide)
end

function M:OnInitRoleItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.itemClick, self.OnClickRoleItem,item_info)
    return item_info
end

function M:OnUpdateRoleItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.headImg.sprite = UIHelper.LoadHeadSimple(data.roleID, 0,0, self.uiResLoaderCmptCache)
    elemsBinder.roleNameText.text = i18NStr["role_name_"..data.roleID]
    elemsBinder.roleNameText.color = data.isHide and gray_color or blue_color
    elemsBinder.hideFlag:SetActive(data.isHide)
    elemsBinder.useFlag:SetActive(data.using)
    elemsBinder.useText.text = i18NStr.CBARACTER_USE_BTN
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
