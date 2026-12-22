--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/4/4 16:48:36
    Comment:
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow(tex,_type)
    CommonHelper.GameFlowLog("activity_invite_share_click")
    self:SetInfo()
    self:SetTitleImg()
    self:SetCurRoleImg()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        self.uiElemsBinder.facebookShare:SetActive(false)
        self.uiElemsBinder.twitterShare:SetActive(false)
        self.uiElemsBinder.lineShare:SetActive(false)
        self.uiElemsBinder.disscardShare:SetActive(false)
    end
    if tex == nil then
        local uiCamera = GameModules.UIMgr:GetCamera()
        --self.ViewGo:SetActive(false)
        self.share_texture = csharp.ScreenCaptureComp.CaptureWithCamera(uiCamera, DeviceManager.GetScreenWidth(), DeviceManager.GetScreenHeight())
        --self.ViewGo:SetActive(true)
    else
        self.share_texture = tex;
    end
    local bgSize = Vector3(self.share_texture.width*0.75,self.share_texture.height*0.75,0)
    local screenSize = Vector3(bgSize.x-10,bgSize.y-10,0)
    self.uiElemsBinder.shareImgTran.sizeDelta = screenSize
    self.uiElemsBinder.bgTran.sizeDelta = bgSize
    self.timerTable = TimerTable.new();
    self.uiElemsBinder.shareImg.texture = self.share_texture;
end

function M:SetInfo()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local inviteActivityData = self.activityModel:GetInvitedActivityData()
    self.uiElemsBinder.inviteText.text = inviteActivityData.inviteCode
    local userBaseData3 = playerModel:GetHomeUserBaseData(3)
    local userBaseData4 = playerModel:GetHomeUserBaseData(4)
    local threeStage = userBaseData3.stageLevel
    local fourStage = userBaseData4.stageLevel
    self.uiElemsBinder.playerText.text = userBaseData3.nickname
    if threeStage > fourStage then
        UIHelper.LoadRankedIcon(self.uiElemsBinder.frameIcon,threeStage, 3,self.uiResLoaderCmptCache)
    else
        UIHelper.LoadRankedIcon(self.uiElemsBinder.frameIcon,fourStage, 4,self.uiResLoaderCmptCache)
    end
    --self.uiElemsBinder.frameIcon:SetNativeSize()
end


function M:SetCurRoleImg()
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local curRoleID  = playerModel:GetHallRoleID()
    local roleInfo = playerModel:GetRoleInfoById(curRoleID)
    local role_cfg = Configuration.role_config[roleInfo.roleID]
    if role_cfg == nil then
        logError("role_cfg is nil role_info %s", TableUtil.ToString(roleInfo))
        return
    end
    UIHelper.LoadRoleImg(role_cfg.id, 0,roleInfo.model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
end

function M:SetTitleImg()
    local random_index = math.random(1,3)
    local titleImgStr = "center_biaoti_"..random_index
    self.uiElemsBinder.titleImg.sprite = LocalizationUtil.GetLanSprite(titleImgStr, "ActivityInviteShare", self.uiResLoaderCmptCache)
    self.uiElemsBinder.titleImg:SetNativeSize()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeShare, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.facebookShare, self.OnFacebookShare)
    UITools.AddSelfClickHandle(self, uiElemsBinder.twitterShare, self.OnTwitterShare)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lineShare, self.OnLineShare)
    UITools.AddSelfClickHandle(self, uiElemsBinder.saveImg, self.OnSave)
    UITools.AddSelfClickHandle(self, uiElemsBinder.disscardShare, self.OnDisscardShare)
end

function M:OnClickClose( ... )
    self.uiElemsBinder.animator:Play("ActivityInviteSharePanel_Close",0,0)
    self:DelayClose(GameParam.NormalPopDelayTime);
end

function M:OnFacebookShare( ... )
    CommonHelper.GameFlowLog("activity_invite_share_facebook_click")
    CommonHelper.FacebookShareTexture(self.share_texture)
end

function M:OnDisscardShare( ... )
    --CommonHelper.GameFlowLog("activity_invite_share_facebook_click")
    CommonHelper.DiscordShareTexture(self.share_texture)
end

function M:OnTwitterShare( ... )
    CommonHelper.GameFlowLog("activity_invite_share_twitter_click")
    CommonHelper.TwitterShareTexture(self.share_texture, "")
end

function M:OnLineShare( ... )
    CommonHelper.GameFlowLog("activity_invite_share_line_click")
    CommonHelper.LineShareTexture(self.share_texture)
end

function M:OnSave( ... )
    CommonHelper.GameFlowLog("activity_invite_share_save_click")
    local save_file_path, save_file_name = CommonHelper.SaveTexture(self.share_texture)
    CommonHelper.MoveTSaveTexture(save_file_path, save_file_name)
    if csharp.Application.platform == csharp.RuntimePlatform.WindowsPlayer
            or csharp.Application.isEditor
            or csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer
            or csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer then
        CommonHelper.ShowTips(i18NStr.SAVE_PHOTO_SUCCESS_PC_TIP)
    else
        CommonHelper.ShowTips(i18NStr.SAVE_PHOTO_SUCCESS_TIPS)
    end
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
    self.share_texture = nil
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
