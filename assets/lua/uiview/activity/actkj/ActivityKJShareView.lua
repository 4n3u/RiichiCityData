--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/10/17 17:27:18
    Comment: JD Sign
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel        = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.share_texture        = nil
    self.is_can_get_reward    = false
    self.activity_id          = nil
    self.shareReward          = nil
end

function M:OnShow(activity_id)
    self.activity_id = activity_id
    local sign_data = self.activityModel:GetLinkSignData()
    if sign_data == nil then
        self:Close()
        return
    end
    self.is_can_get_reward = not sign_data.shareAwardsReceived
    local list = {}
    for k,v in pairs(sign_data.shareAwards or {}) do    
        local item = {itemID = v.itemId,num = v.count,category = v.category}
        table.insert(list,item)
    end
    self.shareRewards  = list

    local uiElemsBinder = self.uiElemsBinder
    local user_base_data = self.playerModel:GetHomeUserData()
    local playerData = self.playerModel:GetMyUserBaseData()
    if playerData then
        uiElemsBinder.myName.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.PersonalInfo,playerData)
        uiElemsBinder.myId.text = string.format("ID: %s", playerData.userID)
        uiElemsBinder.head.sprite = UIHelper.LoadCustomHead(playerData.headID,playerData.roleID, playerData.skinID,playerData.model, self.uiResLoaderCmptCache)
        CommonHelper.SetAvatarFrame(user_base_data.profileFrameID,uiElemsBinder.avatar.transform)
    end
    --截图
    uiElemsBinder.ctrlNode:SetActive(false)
    uiElemsBinder.center.transform.localScale = cache_vec3:Set(1.178,1.178,1)
    GameModules.UIMgr:HideClickEffect()
    local uiCamera = GameModules.UIMgr:GetCamera()
    self.share_texture = csharp.ScreenCaptureComp.CaptureWithCamera(uiCamera, DeviceManager.GetScreenWidth(), DeviceManager.GetScreenHeight())
    uiElemsBinder.shareImg.texture = self.share_texture
    uiElemsBinder.center.transform.localScale = cache_vec3:Set(1,1,1)
    uiElemsBinder.ctrlNode:SetActive(true)
    CommonHelper.GameFlowLog("activity_kj_share_display")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.fbBtn, self.OnClickFB)
    UITools.AddSelfClickHandle(self, uiElemsBinder.xBtn, self.OnClickX)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lineBtn, self.OnClickLine) 
    UITools.AddSelfClickHandle(self, uiElemsBinder.dlBtn, self.OnClickDL) 
    UITools.AddSelfClickHandle(self, uiElemsBinder.dcBtn, self.OnClickDC) 
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickFB()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://www.facebook.com/login")
    else
        CommonHelper.FacebookShareTexture(self.share_texture)
    end
    if self.is_can_get_reward then
        self.is_can_get_reward = false
        self.activityModel:linkSignAward(self.activity_id,nil,1,self.shareRewards)
    end
    CommonHelper.GameFlowLog("activity_kj_share_platform_click",3)
    
end

function M:OnClickX()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://x.com")
    else
        CommonHelper.TwitterShareTexture(self.share_texture, i18NStr.act_kj_sigh_in_tag)
    end
    if self.is_can_get_reward then
        self.is_can_get_reward = false
        self.activityModel:linkSignAward(self.activity_id,nil,1,self.shareRewards)
    end
    CommonHelper.GameFlowLog("activity_kj_share_platform_click",1)
end

function M:OnClickLine()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://www.line.me")
    else
        CommonHelper.LineShareTexture(self.share_texture)
    end
    if self.is_can_get_reward then
        self.is_can_get_reward = false
        self.activityModel:linkSignAward(self.activity_id,nil,1,self.shareRewards)
    end
    CommonHelper.GameFlowLog("activity_kj_share_platform_click",2)
end

function M:OnClickDC()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://discord.com")
    else
        CommonHelper.DiscordShareTexture(self.share_texture)
    end
    if self.is_can_get_reward then
        self.is_can_get_reward = false
        self.activityModel:linkSignAward(self.activity_id,nil,1,self.shareRewards)
    end
    CommonHelper.GameFlowLog("activity_kj_share_platform_click",4)
end

function M:OnClickDL()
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
    if self.is_can_get_reward then
        self.is_can_get_reward = false
        self.activityModel:linkSignAward(self.activity_id,nil,1,self.shareRewards)
    end
    CommonHelper.GameFlowLog("activity_kj_share_platform_click",0)
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end


return M
