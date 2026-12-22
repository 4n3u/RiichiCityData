--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class AILogShareScreenViewBinder
---@field closeShare UnityEngine.GameObject
---@field facebookShare UnityEngine.GameObject
---@field twitterShare UnityEngine.GameObject
---@field lineShare UnityEngine.GameObject
---@field saveImg UnityEngine.GameObject
---@field shareImg UnityEngine.UI.RawImage
---@field qRCodeOut UnityEngine.UI.Image
---@field time UnityEngine.UI.Text
---@field rewardText UnityEngine.UI.Text
---@field shareImgTran UnityEngine.RectTransform
---@field bgTran UnityEngine.RectTransform
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type AILogShareScreenViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow(tex,shareType)
    self.shareType = shareType
    if tex == nil then
        local uiCamera = GameModules.UIMgr:GetCamera()
        self.share_texture = csharp.ScreenCaptureComp.CaptureWithCamera(uiCamera, DeviceManager.GetScreenWidth(), DeviceManager.GetScreenHeight())
    else
        self.share_texture = tex --CommonHelper.RendertextureToTexture2D(tex)
    end
    self.timerTable = TimerTable.new();
    self.uiElemsBinder.shareImg.texture = self.share_texture;
    local actionData = self.activityModel:GetActivityData(EnumDefine.ActivityType.AIAnalyze)
    if actionData then
        self.activityModel:commonInfo(353001)
        local is_active = CommonHelper.GetLocalNewTagShow("act_ailog_val",1)
        if is_active then
            CommonHelper.SetLocalNewTagState("act_ailog_val",1)    
            self.activityModel:activityList()
        end
    end

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeShare, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.facebookShare, self.OnFacebookShare)
    UITools.AddSelfClickHandle(self, uiElemsBinder.twitterShare, self.OnTwitterShare)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lineShare, self.OnLineShare)
    UITools.AddSelfClickHandle(self, uiElemsBinder.saveImg, self.OnSave)
    UITools.AddSelfClickHandle(self, uiElemsBinder.disscardShare, self.OnDisscardShare)

    Event.AddSelfListener(self, NetEvt.commonInfo, self.OnShareActInfo)
    Event.AddSelfListener(self, NetEvt.commonReceiveAward, self.OnShareActReceiveAward)
end

function M:OnShareActInfo(data)
    local activityId = data.activityId
    local taskState = data.taskState
    if activityId == 353001 and (taskState == EnumDefine.TaskStatus.Todo or taskState == EnumDefine.TaskStatus.Finish) then
        self.uiElemsBinder.shareText.gameObject:SetActive(true)
        self.uiElemsBinder.shareText.text = i18NStr.ai_study_share_text
        self.isCanGetReward = true
    else
        self.uiElemsBinder.shareText.gameObject:SetActive(false)
    end
end

function M:OnShareActReceiveAward(rewards)
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    self.uiElemsBinder.shareText.gameObject:SetActive(false)
end

function M:OnClickClose( ... )
    self.uiElemsBinder.animator:Play("ShareScreenPanel_Close",0,0)
    self:DelayClose(GameParam.NormalPopDelayTime);
end

function M:OnFacebookShare( ... )
    self:SavePhoto()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://www.facebook.com/login")
    else
        CommonHelper.FacebookShareTexture(self.share_texture)
    end
    self:GetReward()
end

function M:OnTwitterShare( ... )
    self:SavePhoto()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://x.com")
    else
        CommonHelper.TwitterShareTexture(self.share_texture, i18NStr.ai_study_share_defult_text)
    end
    self:GetReward()
end


function M:OnDisscardShare( ... )
    self:SavePhoto()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://discord.com")
    else
        CommonHelper.DiscordShareTexture(self.share_texture)
    end
    self:GetReward()
end

function M:OnLineShare( ... )
    self:SavePhoto()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://developers.line.biz")
    else
        CommonHelper.LineShareTexture(self.share_texture)
    end
    self:GetReward()
end

function M:GetReward()
    local actionData = self.activityModel:GetActivityData(EnumDefine.ActivityType.AIAnalyze)
    if actionData and self.isCanGetReward then
        self.activityModel:commonReceiveAward(353001)
        self.isCanGetReward = false
    end
end

function M:OnSave( ... )
    self:SavePhoto()
    --[[if self.isCanGetReward then
        self.activityModel:commonReceiveAward(219001)
        self.isCanGetReward = false
    end]]
end

function M:SavePhoto()
    local tex = self:RendertextureToTexture2D2(self.share_texture)
    local save_file_path, save_file_name = CommonHelper.SaveTexture(tex)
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


function M:RendertextureToTexture2D2(texture)
    require 'tolua.reflection'
    tolua.loadassembly('UnityEngine.CoreModule');
    local t = typeof("UnityEngine.TextureFormat");
    local instance = tolua.createinstance( t )
    local enumField = tolua.getfield(t,"RGBA32")
    local enum = enumField:Get(instance)

    local width = texture.width;
    local height = texture.height;
    local texture2D = UnityEngine.Texture2D.New(width, height, enum, false);

    local currentRT = UnityEngine.RenderTexture.active;
    local renderTexture = UnityEngine.RenderTexture.GetTemporary(texture.width, texture.height, 32)

    tolua.loadassembly('Assembly-CSharp');
    local Graphics = typeof('UnityEngine.Graphics')
    local Blit = tolua.getmethod(Graphics, 'Blit',typeof('UnityEngine.Texture'),typeof('UnityEngine.RenderTexture'));
    Blit:Call(texture, renderTexture)

    UnityEngine.RenderTexture.active = renderTexture;
    texture2D:ReadPixels(UnityEngine.Rect.New(0, 0, renderTexture.width, renderTexture.height), 0, 0);
    texture2D:Apply();

    UnityEngine.RenderTexture.active = currentRT;
    UnityEngine.RenderTexture.ReleaseTemporary(renderTexture);

    return texture2D;
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.uiElemsBinder.shareText.gameObject:SetActive(false)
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

end

return M

