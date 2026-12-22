--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local InviteType = {
    inviteFriend = 1, --邀请别人
    beInvite = 2   --处理邀请
}

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityLanternInviteViewBinder
---@field closeBtn UnityEngine.GameObject
---@field inviiteFriendInputView UnityEngine.GameObject
---@field inviiteFriendView UnityEngine.GameObject
---@field inviiteFriendCheckView UnityEngine.GameObject
---@field newPlayerDefineText UnityEngine.UI.Text
---@field titleTxt UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type ActivityLanternInviteViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ActivityLanternModel
    self.activityLanternModel = GameModules.ModelMgr:GetModel(EModelType.ActivityLanternModel)
    self.inviiteFriendInputView = CommonHelper.GetUIElemBinder(self.uiElemsBinder.inviiteFriendInputView)
    self.inviiteFriendView = CommonHelper.GetUIElemBinder(self.uiElemsBinder.inviiteFriendView)
    self.inviiteFriendCheckView = CommonHelper.GetUIElemBinder(self.uiElemsBinder.inviiteFriendCheckView)

    self.inviteFriendList = SimpleListView.new(self.inviiteFriendView.content, self.inviiteFriendView.item, self.OnInitInvite, self.OnUpdateInvite, self)
    self.inviteFriendCheckList = SimpleListView.new(self.inviiteFriendCheckView.content, self.inviiteFriendCheckView.item, self.OnInitInviteCheck, self.OnUpdateInviteCheck, self)
end

function M:OnShow(type)
    self.timerTable = TimerTable.new()
    self.curInviteType = type or InviteType.inviteFriend
    if self.curInviteType == InviteType.inviteFriend then
        self.uiElemsBinder.titleTxt.text = i18NStr.LANTERN_TEAM_UP_DRAW_INVITE_FRIEND
        self.uiElemsBinder.inviiteFriendInputView:SetActive(true)
        self.uiElemsBinder.inviiteFriendView:SetActive(false)
        self.uiElemsBinder.inviiteFriendCheckView:SetActive(false)
        self:UpdateInviiteFriendInput()
    elseif self.curInviteType == InviteType.beInvite then
        self.uiElemsBinder.titleTxt.text = i18NStr.LANTERN_TEAM_UP_DRAW_VIEW_INVITES
        self.uiElemsBinder.inviiteFriendInputView:SetActive(false)
        self.uiElemsBinder.inviiteFriendView:SetActive(false)
        self.uiElemsBinder.inviiteFriendCheckView:SetActive(true)
        self.activityLanternModel:lanternGroupApplyList()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.lanternGroupApplyList, self.OnLanternGroupApplyList)
    Event.AddSelfListener(self, NetEvt.lanternGroupGetUser, self.OnLanternGroupGetUser)
    Event.AddSelfListener(self, NetEvt.lanternGroupInvite, self.OnLanternGroupInvite)
    Event.AddSelfListener(self, NetEvt.lanternGroupApply, self.OnLanternGroupApply)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:GetNthDigit(str, n)
    -- 参数类型校验
    if type(str) ~= "string" or not str:find("^%d+$") then
        return ""
    end
    -- 位置有效性校验
    local len = #str
    if n < 1 or n > len then
        return ""
    end
    -- 直接通过索引获取字符
    return str:sub(n, n)
end

function M:UpdateInviiteFriendInputShow()
    local curInputNumStr = self.inviiteFriendInputView.inputField.text
    for i,numberText in pairs(self.inviiteFriendInputView.numberTextList) do
        numberText.text = self:GetNthDigit(curInputNumStr,i)
    end
    self.preInputNumStr = curInputNumStr
end

function M:UpdateInviiteFriendInput()
    self.uiElemsBinder.inviteDescText.text = i18NStr.LANTERN_TEAM_UP_DRAW_INVITE_NEW_FRIEND
    self:UpdateInviiteFriendInputShow()
    self:StartInviiteFriendInputTimer()
end

function M:StartInviiteFriendInputTimer()
    self.timerTable:Append(function()
        --if not self.uiElemsBinder.inputField.isFocused then
        local curInputNumStr = self.inviiteFriendInputView.inputField.text
        if self.preInputNumStr ~= curInputNumStr then
            self:UpdateInviiteFriendInputShow()
        end
        if #curInputNumStr >= 9 then
            local invitePlayerId = tonumber(curInputNumStr)
            self.activityLanternModel:lanternGroupGetUser(invitePlayerId)
            self.inviiteFriendInputView.inputField.text = ""
            self.timerTable:Clear()
        end
    end,0.3,-1)
end

function M:OnInitInvite(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.inviteBtn, self.OnClickInviteBtn, item_info)
end

function M:OnClickInviteBtn(go,item_info)
    ---@type lanternGroupGetUserInfo
    local data = item_info.data
    self.activityLanternModel:lanternGroupInvite(data.id)
end

---@param data lanternGroupGetUserInfo
function M:OnUpdateInvite(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local arg = {
        userID = data.id,
        nickname = data.nickname,
        roleID = data.roleId
    }
    elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(data.headID, data.roleId, data.skinId,data.model, self.uiResLoaderCmptCache)
    elemsBinder.playerName.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,arg)
    elemsBinder.inviteText.text = i18NStr.LANTERN_TEAM_UP_DRAW_INVITE
    elemsBinder.invitedText.text = i18NStr.LANTERN_TEAM_UP_DRAW_INVITED
    elemsBinder.inviteBtn:SetActive(not data.hasInvite)
    elemsBinder.invitedBtn:SetActive(data.hasInvite)
end

function M:OnInitInviteCheck(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.sureBtn, self.OnClickSureBtn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.rejectBtn, self.OnClickRejectBtn, item_info)
end

function M:OnClickSureBtn(go,item_info)
    ---@type  lanternGroupApply
    local data = item_info.data
    self.activityLanternModel:lanternGroupApply(data.id,1)
end

function M:OnClickRejectBtn(go,item_info)
    ---@type  lanternGroupApply
    local data = item_info.data
    self.activityLanternModel:lanternGroupApply(data.id,0)
end

---@param data lanternGroupApply
function M:OnUpdateInviteCheck(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local arg = {
        userID = data.id,
        nickname = data.nickname,
        roleID = data.roleId
    }
    elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(data.headID,data.roleId, data.skinId,data.model, self.uiResLoaderCmptCache)
    elemsBinder.playerName.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,arg)
    elemsBinder.sureText.text = i18NStr.LANTERN_TEAM_UP_DRAW_ACCEPT
    elemsBinder.rejectText.text = i18NStr.LANTERN_TEAM_UP_DRAW_DECLINE
end

function M:OnLanternGroupApplyList()
    ---@type lanternGroupApply[]
    local lanternGroupApplyDatas = self.activityLanternModel:GetLanternGroupApplyDatas()
    if lanternGroupApplyDatas and #lanternGroupApplyDatas > 0 then
        self.inviiteFriendCheckView.scrollView:SetActive(true)
        self.inviiteFriendCheckView.noneFlag:SetActive(false)
        self.inviteFriendCheckList:UpdateListData(lanternGroupApplyDatas)
    else
        self.inviiteFriendCheckView.scrollView:SetActive(false)
        self.inviiteFriendCheckView.noneFlag:SetActive(true)
    end
end

function M:OnLanternGroupGetUser()
    ---@type lanternGroupGetUserInfo
    local data = self.activityLanternModel:GetLanternGroupGetUserData()
    if data.id <= 0 then
        if data.id == 0 then
            CommonHelper.ShowTips(i18NStr.LANTERN_TEAM_UP_DRAW_TOAST_1)
        elseif data.id == -1 then
            CommonHelper.ShowTips(i18NStr.LANTERN_TEAM_UP_DRAW_TOAST_4)
        elseif data.id == -2 then
            CommonHelper.ShowTips(i18NStr.LANTERN_TEAM_UP_DRAW_TOAST_2)
        end
        self.inviiteFriendInputView.inputField.text = ""
        self:StartInviiteFriendInputTimer()
        return
    end
    self.uiElemsBinder.inviiteFriendInputView:SetActive(false)
    self.uiElemsBinder.inviiteFriendView:SetActive(true)
    local datas = {}
    table.insert(datas,data)
    self.inviteFriendList:UpdateListData(datas)
end

function M:OnLanternGroupInvite(data,req_data)
    local stateCode = data.stateCode
    if stateCode == 0 then
        self.activityLanternModel:lanternGroupGetUser(req_data.inviteUser)
    else
        if stateCode == 1 then
            CommonHelper.ShowTips(i18NStr.LANTERN_TEAM_UP_DRAW_TOAST_2)
        elseif stateCode == 2 then
            CommonHelper.ShowTips(i18NStr.LANTERN_TEAM_UP_DRAW_TOAST_3)
        elseif stateCode == 3 then
            CommonHelper.ShowTips(i18NStr.LANTERN_TEAM_UP_DRAW_TOAST_5)
        elseif stateCode == 4 then
            CommonHelper.ShowTips(i18NStr.LANTERN_TEAM_UP_DRAW_TOAST_6)
        end
        self:OnClickClose()
    end
end

function M:OnLanternGroupApply(data,req_data)
    local stateCode = data.stateCode
    if stateCode == 0 then
        if req_data.applyState == 1 then
            ---同意之后给后端0.5秒的时间处理，然后再刷新外面的界面
            self.timerTable:Append(function()
                self.activityLanternModel:lanternGroupInfo()
                self:OnClickClose()
            end,0.5,1)
        elseif req_data.applyState == 0 then
            self.activityLanternModel:lanternGroupApplyList()
        end
    else
        if stateCode == 1 then
            CommonHelper.ShowTips(i18NStr.LANTERN_TEAM_UP_DRAW_TOAST_2)
            self.activityLanternModel:lanternGroupApplyList()
        elseif stateCode == 2 then
            CommonHelper.ShowTips(i18NStr.LANTERN_TEAM_UP_DRAW_TOAST_3)
            self.activityLanternModel:lanternGroupInfo()
            self:OnClickClose()
        end
    end
end


function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.newPlayerDefineText.text = DateUtil.TransLocalTimeByStr(i18NStr.LANTERN_TEAM_UP_DRAW_NEW_PLAYERS_DEFINE)
end

return M
