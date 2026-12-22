--[[
    Copyright(c) LanwuGame
    Creator     : liaoguobiao
    Date        : 3/25/2020
    Comment:  头像相关信息 公用UI
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
---@class HeadInfoView:UIViewBase
local M = class(UIViewBase)

--共用的头像View所在位置
EnumDefine.HeadPosition = { 
    Hall = "Hall",
    Personal = "Personal",
    Room = "Room",
}

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.nameTxt.text = " "
    self.is_select_tw = false
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.roleHead ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.roleHead, self.OnClickRoleInfoBtn)
    end
    Event.AddSelfListener(self, NetEvt.userBaseData, self.OnUserBaseData)
    --userBaseData
    Event.AddSelfListener(self, NetEvt.homeUserData, self.OnHomeUserData)
    Event.AddSelfListener(self, NetEvt.updateNickname, self.OnUpdateNickName)
    Event.AddSelfListener(self, NetEvt.updateRoleInfo, self.OnUpdateRoleInfo)
    Event.AddSelfListener(self,NetEvt.equipAvatarFrame,self.OnUpdateAvatarFrame)
    --OnUpdateAvatarHead
    Event.AddSelfListener(self,NetEvt.updateHead,self.OnUpdateAvatarHead)
    Event.AddSelfListener(self,InternalEvt.viewAvatarFrame,self.OnViewAvatarFrame)
    Event.AddSelfListener(self,NetEvt.cmd_profile_frame_change,self.OnUpdateAvatarFrame)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnShow(user_base_data, player_count,anonymous_name)
    self.player_count = player_count or 4
    self.user_base_data = user_base_data
    self.anonymous_name = anonymous_name
    self:UpdateHeadInfo()
end

function M:OnClose()
    self.user_base_data = nil
end

function M:OnDestroy()
    UITools.RemoveSelfClickHandle(self)
end

function M:UpdatePlayerCount(player_count, user_base_data,is_select_tw)
    self.player_count = player_count or 4
    self.is_select_tw = is_select_tw
    if user_base_data ~= nil then
        self.user_base_data = user_base_data
        self:UpdateHeadInfo()
    end
end

function M:UpdateHeadInfo()
    if self.user_base_data == nil then
        return
    end
    local user_base_data = self.user_base_data
    if user_base_data.player_count and user_base_data.player_count ~= self.player_count then
        self.player_count = user_base_data.player_count
    end
    self:RefreshNickName()
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.stageProgress ~= nil then
        if user_base_data.stageNextPt == 0 then
            uiElemsBinder.stageProgress.progress = 1
        else
            uiElemsBinder.stageProgress.progress = user_base_data.stagePt / user_base_data.stageNextPt
        end
    end
    if uiElemsBinder.stageProgress2 ~= nil then
        if user_base_data.stageNextPt == 0 then
            uiElemsBinder.stageProgress2.fillAmount = 1
        else
            uiElemsBinder.stageProgress2.fillAmount = user_base_data.stagePt / user_base_data.stageNextPt
        end
    end

    if uiElemsBinder.stageProgressTxt ~= nil then
        if user_base_data.stageNextPt == 0 then
            uiElemsBinder.stageProgressTxt.text = user_base_data.stagePt
        else
            uiElemsBinder.stageProgressTxt.text = string.format("%s<color=#B9C6FF>/ %s</color>", user_base_data.stagePt, user_base_data.stageNextPt)
        end
    end

    if uiElemsBinder.stageProgressNewTxt ~= nil then
        uiElemsBinder.stageProgressNewTxt.text = user_base_data.stagePt
        if user_base_data.stageNextPt == 0 then
            uiElemsBinder.stageProgressTxt2.text = ""
        else
            uiElemsBinder.stageProgressTxt2.text = "/" .. user_base_data.stageNextPt
        end
    end
    if uiElemsBinder.headImg ~= nil then
        uiElemsBinder.headImg.sprite = UIHelper.LoadCustomHead(user_base_data.headID, user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache)
    end
    if uiElemsBinder.headRawImg ~= nil then
        local headSprite = UIHelper.LoadCustomHead(user_base_data.headID, user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache)
        if headSprite ~= nil then
            uiElemsBinder.headRawImg.texture = headSprite.texture
        end
    end
    if uiElemsBinder.commRankIconStar ~= nil then
  
        UIHelper.LoadRankedIcon(self.uiElemsBinder.commRankIconStar,user_base_data.stageLevel, self.player_count,self.uiResLoaderCmptCache,self.is_select_tw)
    end
    if uiElemsBinder.titleImg ~= nil then
        CommonHelper.LoadTitle(uiElemsBinder.titleImg, user_base_data.titleID, self.uiResLoaderCmptCache)
    end
    if uiElemsBinder.rTxt ~= nil then
        uiElemsBinder.rTxt.text = string.format("%s", user_base_data.rValue / 1000)
    end
    
    local is_popup = self.ParentView.is_popup
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    if uiElemsBinder.headImg2 ~= nil then    
        local skin_id = user_base_data.skinID
        local role_id = user_base_data.roleID
        local model = user_base_data.model
        local headID = user_base_data.headID
        local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
        if my_user_id == user_base_data.userID then
             skin_id = playerModel:GetHallSkinID()
             role_id = playerModel:GetHallRoleID()
             model = playerModel:GetHallModel()
             headID = playerModel:GetUserHeadID()
        end
        uiElemsBinder.headImg2.sprite = UIHelper.LoadCustomHead(headID,role_id, skin_id,model, self.uiResLoaderCmptCache)
    end
    
    if uiElemsBinder.frame ~= nil then
        local frame_id = user_base_data.profileFrameID
        local frameGo = CommonHelper.SetAvatarFrame(frame_id,uiElemsBinder.frame.transform)
    end

    if uiElemsBinder.frameGuide ~= nil and (not is_popup) then
        local is_finsh_view = playerModel:GetIsViewAvatarState()
        local is_new_user = (user_base_data.profileFrameID ~= nil and user_base_data.profileFrameID ~= 0)
        if is_finsh_view == false and is_new_user == false then
            uiElemsBinder.frameGuide:SetActive(true)
        else
            uiElemsBinder.frameGuide:SetActive(false)
        end
    end
    CommonHelper.SetHeadTag(uiElemsBinder.headTag, user_base_data.headTag, self.uiResLoaderCmptCache)
end

function M:RefreshNickName()
    if self.user_base_data ~= nil then
        if self.anonymous_name then
            self.uiElemsBinder.nameTxt.text = tostring(self.anonymous_name)
            if self.uiElemsBinder.commNameShow then
                UIHelper.SetCommNameTagShow(self.uiElemsBinder.commNameShow,self.uiResLoaderCmptCache,tostring(self.anonymous_name),self.user_base_data.userTag,EnumDefine.NameTagLayoutType.Mid)
            end
        else
            if self.user_base_data.userID == nil then
                self.uiElemsBinder.nameTxt.text = self.user_base_data.nickname
                if self.uiElemsBinder.commNameShow then
                    UIHelper.SetCommNameTagShow(self.uiElemsBinder.commNameShow,self.uiResLoaderCmptCache,self.user_base_data.nickname,self.user_base_data.userTag,EnumDefine.NameTagLayoutType.Mid)
                end
            else
                self.uiElemsBinder.nameTxt.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.PersonalInfo,self.user_base_data)
                if self.uiElemsBinder.commNameShow then
                    UIHelper.SetCommNameTagShow(self.uiElemsBinder.commNameShow,self.uiResLoaderCmptCache,CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.PersonalInfo,self.user_base_data),self.user_base_data.userTag,EnumDefine.NameTagLayoutType.Mid)
                end
            end
        end
    end
end

function M:OnNetEvtModifyNickName(name)
    self:RefreshNickName()
end

function M:OnClickRoleInfoBtn(go)
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    if self.user_base_data.userID == my_user_id then
        UIHelper.ShowView(UIViewDef.PersonalCenter, self.player_count)
    else
        UIHelper.ShowView(UIViewDef.PersonalPopup, self.user_base_data.userID)
    end
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.Head, self.position)
end

function M:OnUserBaseData(user_base_data)
    if user_base_data then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player) 
        local my_user_id = playerModel:GetUserID()
        if self.isOwnPlayer then
            if my_user_id == user_base_data.userID and self.player_count == user_base_data.playerCount then
                self.user_base_data = playerModel:GetHomeUserBaseData(self.player_count,self.is_select_tw)
                self:UpdateHeadInfo()
            end
        else
            self.user_base_data = user_base_data
            self:UpdateHeadInfo()
        end
    end
end

function M:OnHomeUserData()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local user_base_data = playerModel:GetHomeUserBaseData(self.player_count,self.is_select_tw)
    self.user_base_data = user_base_data
    self:UpdateHeadInfo()
end

function M:OnUpdateNickName(success, data, req_data)
    if not success then
        return
    end
    if self.user_base_data ~= nil then
        self.user_base_data.nickname = req_data.name
    end
    self:RefreshNickName()  
end

function M:OnUpdateAvatarFrame(data,req_data)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local user_base_data = playerModel:GetHomeUserData()
    if self.uiElemsBinder.frame ~= nil and user_base_data then
        local frame_id = user_base_data.profileFrameID
        CommonHelper.SetAvatarFrame(frame_id,self.uiElemsBinder.frame.transform)
    end
end

function M:OnUpdateAvatarHead(data,req_data)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local user_base_data = playerModel:GetHomeUserData()
    if user_base_data then
        self.user_base_data.headID = user_base_data.headID
        self.user_base_data.profileFrameID = user_base_data.profileFrameID
        self:UpdateHeadInfo()
    end
end

function M:OnViewAvatarFrame(flag)

    if flag and  self.uiElemsBinder.frameGuide then
        self.uiElemsBinder.frameGuide:SetActive(false)
    end
end

function M:OnUpdateRoleInfo(data, req_data)
    --[[if self.user_base_data ~= nil then
        self.user_base_data.roleID = req_data.roleID
        self.user_base_data.skinID = req_data.skinID
        self.user_base_data.model = req_data.model
    end]]
    self:UpdateHeadInfo()
end

function M:UpdateLanguage()
    --LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.stageName ~= nil then
        uiElemsBinder.stageName = i18NStr.STAGE_NAME
    end
end

return M