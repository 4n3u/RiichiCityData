local PlayerHead = require "UIView/Common/PlayerHead"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type AKBattleModel
    self.akBattleModel = GameModules.ModelMgr:GetModel(EModelType.AKBattleModel)

    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self.playerHead = PlayerHead.new(self.uiElemsBinder.playerHead, self.uiResLoaderCmptCache)

    self.share_texture = nil
    self.isCanGetAward = false
    self.activityInfo = nil
end

function M:OnShow()
    self.activityInfo = self.akBattleModel:GetActivityInfo()
    self.isCanGetAward = not self.activityInfo.shareAwardsReceived
    self:UpdateView()
    self:Capture()
end

function M:UpdateView()
    local uiElemsBinder = self.uiElemsBinder
    local team = self.activityInfo.team

    local playerData = self.playerModel:GetMyUserBaseData()
    UIHelper.SetCommNameTagShow(uiElemsBinder.playerName, self.uiResLoaderCmptCache, playerData.nickname, playerData.userTag, EnumDefine.NameTagLayoutType.Left)
    uiElemsBinder.playerIDText.text = "ID: " .. playerData.userID
    self.playerHead:SetDataByUserBaseData(playerData)

    uiElemsBinder.shareTipsText:SetActive(self.isCanGetAward)
    uiElemsBinder.redRole:SetActive(team == EnumDefine.EastWestBattleTeam.East)
    uiElemsBinder.buleRole:SetActive(team == EnumDefine.EastWestBattleTeam.West)

    uiElemsBinder.joinText.text = i18NStr["ACTIVITY_AK_EW_SHARE_TIP" .. team]
end

function M:Capture()
    local uiElemsBinder =  self.uiElemsBinder

    self.share_texture = CommonHelper.CaptureWithUICamera()
    uiElemsBinder.shareImg.texture = self.share_texture

    uiElemsBinder.center:SetActive(false)
    uiElemsBinder.popView:SetActive(true)

    self:UpdatePopViewSize()
end

function M:UpdatePopViewSize()
    local rect = self.ViewGo.transform.rect
    self.uiElemsBinder.popViewCenter.sizeDelta = Vector2(rect.width, rect.height) * 0.837
end

function M:TryGetShareAward()
    if not self.isCanGetAward then
        return
    end
    self.isCanGetAward = false
    self.akBattleModel:eastWestBattleReceive()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder =  self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.facebookButton, self.OnFacebookButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.xButton, self.OnXButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.lineButton, self.OnLineButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.downloadButton, self.OnDownloadButtonClick)

    Event.AddSelfListener(self, InternalEvt.ON_RESOLUTION_CHANGE, self.OnResolutionChange)
    Event.AddSelfListener(self, NetEvt.eastWestBattleReceive, self.OnEastWestBattleReceive)
end

function M:OnClickClose()
    self:Close()
end

function M:OnFacebookButtonClick()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://www.facebook.com/login")
    else
        CommonHelper.FacebookShareTexture(self.share_texture)
    end
    self:TryGetShareAward()
end

function M:OnXButtonClick()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://x.com")
    else
        CommonHelper.TwitterShareTexture(self.share_texture, "")
    end
    self:TryGetShareAward()
end

function M:OnLineButtonClick()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://www.line.me")
    else
        CommonHelper.LineShareTexture(self.share_texture)
    end
    self:TryGetShareAward()
end

function M:OnDownloadButtonClick()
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
    self:TryGetShareAward()
end

function M:OnResolutionChange()
    self:UpdatePopViewSize()
end

function M:OnEastWestBattleReceive(data)
    CommonHelper.ShowReward(data)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.share_texture = nil
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M