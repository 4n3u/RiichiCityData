--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/6/13 18:25:53
    Comment: 自建賽角色編輯界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local txt_normal_color = Color.New(20 / 255, 22 / 255, 88 / 255, 1)
local txt_green_color = Color.New(14/ 255, 190 / 255, 118 / 255, 0.7)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.role_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.userItem, self.OnInitUserItem, self.OnUpdateUserItem, self)
end

function M:OnShow(idx)
    self.idx = idx
    self.timerTable = TimerTable.new()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    self:UpdateRoleList()
    self.uiElemsBinder.lans[2].text = i18NStr["BUILD_ROLE_EDIT_TITLE_".. self.idx]
    self.uiElemsBinder.addFriendBtn.gameObject:SetActive(idx ~= 2)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfButtonClick(self, uiElemsBinder.addUserBtn, self.OnClickAddUser)
    UITools.AddSelfButtonClick(self, uiElemsBinder.resetBtn, self.OnClickReset)
    UITools.AddSelfButtonClick(self, uiElemsBinder.addFriendBtn, self.OnClickAddFriend)
    UITools.AddSelfButtonClick(self, uiElemsBinder.search_btn, self.OnClickSearchBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cleanBtn, self.OnClickClean)

    UITools.AddInputValueChange(uiElemsBinder.searchInputField.gameObject,function(value)
        self:OnInputChange(uiElemsBinder.searchInputField, uiElemsBinder.cleanBtn)
    end)
    csharp.AnimEventTrigger.GetOrAdd(uiElemsBinder.inputField.gameObject).luaFunc = function()
        if self.disable_input_check then
            return
        end
        local input_str = self.uiElemsBinder.inputField.text

        if input_str == nil or input_str == "" then
            return
        end
        input_str = string.gsub(input_str, "<color=#FF3D3D>", "")
        input_str = string.gsub(input_str, "</color>", "")
        input_str = string.gsub(input_str, "</color", "")
        self.disable_input_check = true
        self.uiElemsBinder.inputField.text = input_str
        self.disable_input_check = false
    end

    Event.AddSelfListener(self, NetEvt.manageSelfUser, self.OnManageSelfUser)
    Event.AddSelfListener(self, NetEvt.selfIdentityInfo, self.OnSelfIdentityInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.disable_input_check = nil
    self.select_userid = nil
end

--界面销毁
function M:OnDestroy()

end


function M:OnInputChange(input, cleanBtn)
    local text = input.text
    cleanBtn:SetActive(text ~= "")
    if self.search_delay_timer ~= nil then
        self.search_delay_timer:Stop()
        self.search_delay_timer = nil
    end

    self.search_delay_timer = self.timerTable:Append(function()
        self.search_delay_timer = nil
        self:OnClickSearchBtn()
    end,0.8,1)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickAddUser()
    local input_str = self.uiElemsBinder.inputField.text
    if input_str == nil or input_str == "" then
        return
    end
    input_str = string.gsub(input_str, "<color=#FF3D3D>", "")
    input_str = string.gsub(input_str, "</color>", "")
    --self.uiElemsBinder.inputField.text = input_str
    local user_id_list = string.split(input_str, "\n")
    local id_list = {}
    local invalid_ids = {}
    for _, id in ipairs(user_id_list) do
        if id ~= "" then
            local userID = tonumber(id)
            table.insert(id_list, userID)
            --user_id_list[_] = userID
            if userID == nil then
                table.insert(invalid_ids, id)
            end
        end
        
    end
    if #invalid_ids > 0 then
        self:ShowErrorIDs(invalid_ids)
        return
    end
    self:ShowErrorIDs()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchModel:manageSelfUser(self.idx, cur_enter_build_data.matchID, false, id_list, true)
end

function M:OnClickReset()
    UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.BUILD_ROLE_EDIT_RESET_TIPS, function()
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:manageSelfUser(self.idx, cur_enter_build_data.matchID, true)
    end)
end

function M:OnClickAddFriend()
    UIHelper.ShowView(UIViewDef.BuildAddFriend, self.idx)
end


function M:OnClickClean()
    self.uiElemsBinder.searchInputField.text = ""
    self.selfClickClean = true
end

function M:OnClickSearchBtn()
    local seatch_str = self.uiElemsBinder.searchInputField.text
    if seatch_str == nil or seatch_str == "" then
        if self.selfClickClean then
            self.selfClickClean = false
            return
        end
        --CommonHelper.ShowTips(i18NStr.SEARCH_INPUT_TIPS_ERR)
        return
    end

    local ok = self:SearchPlayer(seatch_str)
    if ok then
        --BUILD_EDIT_SUCESS_TIPS
    else
        --CommonHelper.ShowTips(i18NStr.TOURNAMENT_ROLE_SEARCH_TIPS)
    end
end

function M:SearchPlayer(search_str)
    local is_find = false
    local identity_list = self.matchModel:GetBuildIdentityDataList()
    if identity_list ~= nil then
        local list = identity_list[self.idx]
        for k, v in ipairs(list) do
            if tostring(v.userID) == search_str or v.nickname == search_str then
                self.select_userid = v.userID
                self.role_list_view:ReloadDatas()
                self.role_list_view:ScrollTo(k)
                is_find = true
                break
            end
        end
    end
    return is_find
end

function M:OnClickDeleteBtn(go, item_info)
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    if self.select_userid == item_info.data.userID then
        self.select_userid = nil
    end
    self.matchModel:manageSelfUser(self.idx, cur_enter_build_data.matchID, false, {item_info.data.userID}, false)
end

function M:OnInitUserItem(item_info)
    UITools.AddSelfButtonClick(self, item_info.elemsBinder.deleteBtn, self.OnClickDeleteBtn, item_info)
end

function M:OnUpdateUserItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.roleName.text = data.nickname
    if data.userID == self.select_userid then
        elemsBinder.selectBg:SetActive(true)
        elemsBinder.roleName.color = txt_green_color
    else
        elemsBinder.selectBg:SetActive(false)
        elemsBinder.roleName.color = txt_normal_color
    end
    local iconPath
    if data.isInvited then
        iconPath = "center_item1_playerspanel_item_1"
    else
        iconPath = "center_item1_playerspanel_item_2"
    end
    elemsBinder.roleIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentBuildCommon", iconPath)
    elemsBinder.roleIcon:SetNativeSize()
end

function M:ShowErrorIDs(invalid_ids)
    if invalid_ids == nil or #invalid_ids <= 0 then
        self.uiElemsBinder.errorTips.gameObject:SetActive(false)
        return
    end
    self.uiElemsBinder.errorTips.gameObject:SetActive(true)
    local invalide_str = ""
    for _, id in ipairs(invalid_ids) do
        invalide_str = invalide_str .. id
        if _ ~= #invalid_ids then
            invalide_str = invalide_str .. ";"
        end
    end
    self.uiElemsBinder.errorTips.text = string.format("%s %s", i18NStr.BUILD_EDIT_ROLE_UID_ERR, invalide_str)
    
    local input_str = self.uiElemsBinder.inputField.text
    if input_str == nil or input_str == "" then
        return
    end
    local user_id_list = string.split(input_str, "\n")
    local input_tips_str = ""
    for _, id in ipairs(user_id_list) do
        local is_error = false
        for __, err_id in ipairs(invalid_ids) do
            if id == err_id then
                is_error = true
                break
            end
        end
        if is_error then
            input_tips_str = string.format("%s<color=#FF3D3D>%s</color>", input_tips_str, id)
        else
            input_tips_str = input_tips_str .. id
        end
        if _ ~= #user_id_list then
            input_tips_str = input_tips_str .. "\n"
        end
    end
    self.disable_input_check = true
    self.uiElemsBinder.inputField.text = input_tips_str
    self.disable_input_check = false
end

function M:UpdateRoleList()
    local identity_list = self.matchModel:GetBuildIdentityDataList()
    if identity_list ~= nil then
        local list = identity_list[self.idx]
        self.role_list_view:UpdateListData(list)
        --滑动到TOP
        self.role_list_view:ScrollTo(1)
    end
end

function M:OnManageSelfUser(data, req_data, code)
    if code ~= 0 then
        self:ShowErrorIDs({tostring(data)})
    end
    
    if code == 0 then
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        --刷新
        self.matchModel:selfIdentityInfo(cur_enter_build_data.matchID)
    end
end

function M:OnSelfIdentityInfo(data, req_data)
    self:UpdateRoleList()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.searchTxt.text = i18NStr.COMMON_NAME_SEARCH
end

return M
