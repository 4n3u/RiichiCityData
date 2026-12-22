--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class OVLinkageShareViewBinder
---@field closeShare UnityEngine.GameObject
---@field facebookShare UnityEngine.GameObject
---@field twitterShare UnityEngine.GameObject
---@field lineShare UnityEngine.GameObject
---@field saveImg UnityEngine.GameObject
---@field shareRoot UnityEngine.GameObject
---@field logo1 UnityEngine.GameObject
---@field shareImgTran UnityEngine.RectTransform
---@field frame UnityEngine.RectTransform
---@field bgTran UnityEngine.RectTransform
---@field shareImg UnityEngine.UI.RawImage
---@field headImg UnityEngine.UI.Image
---@field playerNameText UnityEngine.UI.Text
---@field playerIdText UnityEngine.UI.Text
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type OVLinkageShareViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow(rewards)
    --self.timerTable = TimerTable.new()
    self.rewards = rewards
    ---@type SgSignPageData
    local signData = self.activityModel:GetOVSignPageData()
    self.isCanGetReward = not signData.shareAwardsReceived
    local user_base_data = self.playerModel:GetHomeUserData()
    local playerData = self.playerModel:GetMyUserBaseData()
    if playerData then
        self.uiElemsBinder.playerNameText.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.PersonalInfo,playerData)
        self.uiElemsBinder.playerIdText.text = string.format("ID：%s", playerData.userID)
        self.uiElemsBinder.headImg.sprite = UIHelper.LoadCustomHead(playerData.headID,playerData.roleID, playerData.skinID,playerData.model, self.uiResLoaderCmptCache)
        CommonHelper.SetAvatarFrame(user_base_data.profileFrameID,self.uiElemsBinder.frame)
    end
    CommonHelper.GameFlowLog("activity_ov_share_display")

    self.uiElemsBinder.shareRoot:SetActive(false)
    self.uiElemsBinder.bgTran.transform.localScale = cache_vec3:Set(1.19,1.19,1)
    GameModules.UIMgr:HideClickEffect()
    local uiCamera = GameModules.UIMgr:GetCamera()
    self.share_texture = csharp.ScreenCaptureComp.CaptureWithCamera(uiCamera, DeviceManager.GetScreenWidth(), DeviceManager.GetScreenHeight())
    self.uiElemsBinder.shareImg.texture = self.share_texture
    self.uiElemsBinder.bgTran.transform.localScale = cache_vec3:Set(1,1,1)
    self.uiElemsBinder.shareRoot:SetActive(true)

    --[[    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
            self.uiElemsBinder.facebookShare:SetActive(false)
            self.uiElemsBinder.twitterShare:SetActive(false)
            self.uiElemsBinder.lineShare:SetActive(false)
        end]]
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeShare, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.facebookShare, self.OnFacebookShare)
    UITools.AddSelfClickHandle(self, uiElemsBinder.twitterShare, self.OnTwitterShare)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lineShare, self.OnLineShare)
    UITools.AddSelfClickHandle(self, uiElemsBinder.saveImg, self.OnSave)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

--界面销毁
function M:OnDestroy()
end


function M:OnClickClose( ... )
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnFacebookShare( ... )
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://www.facebook.com/login")
    else
        CommonHelper.FacebookShareTexture(self.share_texture)
    end
    if self.isCanGetReward then
        self.activityModel:ovSignAward(self.rewards,1)
        self.isCanGetReward = false
    end
    CommonHelper.GameFlowLog("activity_ov_share_platform_click",3)
end

function M:OnTwitterShare( ... )
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://x.com")
    else
        CommonHelper.TwitterShareTexture(self.share_texture, i18NStr.act_ov_sign_in_dse3)
    end
    if self.isCanGetReward then
        self.activityModel:ovSignAward(self.rewards,1)
        self.isCanGetReward = false
    end
    CommonHelper.GameFlowLog("activity_ov_share_platform_click",1)
end

function M:OnLineShare( ... )
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://www.line.me")
    else
        CommonHelper.LineShareTexture(self.share_texture)
    end
    if self.isCanGetReward then
        self.activityModel:ovSignAward(self.rewards,1)
        self.isCanGetReward = false
    end
    CommonHelper.GameFlowLog("activity_ov_share_platform_click",2)
end

function M:OnSave( ... )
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
    if self.isCanGetReward then
        self.activityModel:ovSignAward(self.rewards,1)
        self.isCanGetReward = false
    end
    CommonHelper.GameFlowLog("activity_ov_share_platform_click",0)
end

function M:OnClose()

end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M