--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/4/4 16:48:36
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(tex,shareType)
    self.shareType = shareType
    if tex == nil then
        local uiCamera = GameModules.UIMgr:GetCamera()
        --self.ViewGo:SetActive(false)
        self.share_texture = csharp.ScreenCaptureComp.CaptureWithCamera(uiCamera, DeviceManager.GetScreenWidth(), DeviceManager.GetScreenHeight())
        --self.ViewGo:SetActive(true)
    else
        self.share_texture = tex;
    end
    --local bgSize = Vector3(self.share_texture.width*0.75,self.share_texture.height*0.75,0)
    --local screenSize = Vector3(bgSize.x-10,bgSize.y-10,0)
    --self.uiElemsBinder.shareImgTran.sizeDelta = screenSize
    --self.uiElemsBinder.bgTran.sizeDelta = bgSize
    self.timerTable = TimerTable.new();
    self.uiElemsBinder.shareImg.texture = self.share_texture;
    local date = os.date("%Y.%m.%d %H:%M:%S",os.time());
    self.uiElemsBinder.time.text = date;
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        self.uiElemsBinder.facebookShare:SetActive(false)
        self.uiElemsBinder.twitterShare:SetActive(false)
        self.uiElemsBinder.lineShare:SetActive(false)
        self.uiElemsBinder.disscardShare:SetActive(false)
    end
    if AppInfo.Channel == ChannelName.dmm then
        self.uiElemsBinder.lineShare:SetActive(false)
    end
    -- local qr = "grand_erweima_dajiangsai"
    -- if _type == 1 then
    --     qr = "grand_erweima_meirisai"
    -- end
    -- self.uiElemsBinder.qRCode.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentShare", qr)

    if self.shareType == 3 then
        ---@type PlayerModel
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local isGetEnjoyReward = playerModel:GetCurUserIsAward()
        if not isGetEnjoyReward and (csharp.Application.isMobilePlatform or csharp.Application.isEditor) then
            self.uiElemsBinder.rewardText.gameObject:SetActive(true)
            self.uiElemsBinder.rewardText.text = i18NStr.namecard_module_tips_share_get
        else
            self.uiElemsBinder.rewardText.gameObject:SetActive(false)
        end
    else
        self.uiElemsBinder.rewardText.gameObject:SetActive(false)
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
end

function M:OnClickClose( ... )
    self.uiElemsBinder.animator:Play("ShareScreenPanel_Close",0,0)
    self:DelayClose(GameParam.NormalPopDelayTime);
end

function M:OnFacebookShare( ... )
    if self.shareType == 3 then
        GameModules.ModelMgr:GetModel(EModelType.Player):getUserShareAward()
        CommonHelper.GameFlowLog("profile_card_base_share_fb_click")
    end
    CommonHelper.FacebookShareTexture(self.share_texture)
end

function M:OnTwitterShare( ... )
    if self.shareType == 3 then
        GameModules.ModelMgr:GetModel(EModelType.Player):getUserShareAward()
        CommonHelper.GameFlowLog("profile_card_base_share_tw_click")
    end
    CommonHelper.TwitterShareTexture(self.share_texture, "")
end

function M:OnDisscardShare( ... )
    if self.shareType == 3 then
        GameModules.ModelMgr:GetModel(EModelType.Player):getUserShareAward()
        --CommonHelper.GameFlowLog("profile_card_base_share_tw_click")
    end
    CommonHelper.DiscordShareTexture(self.share_texture)
end

function M:OnLineShare( ... )
    if AppInfo.Channel == ChannelName.dmm then
        return
    end
    if self.shareType == 3 then
        GameModules.ModelMgr:GetModel(EModelType.Player):getUserShareAward()
        CommonHelper.GameFlowLog("profile_card_base_share_line_click")
    end
    CommonHelper.LineShareTexture(self.share_texture)
end

function M:OnSave( ... )
    if self.shareType == 3 then
        CommonHelper.GameFlowLog("profile_card_base_share_dl_click")
    end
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
end

return M
