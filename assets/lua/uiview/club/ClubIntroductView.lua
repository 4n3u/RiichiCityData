--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local UIViewBase       = require "Modules/UIView/UIViewBase"
local TimerTable       = require "Common/TimerTable"
local SimpleListView   = require "UIView/Common/SimpleListView"
local MultiToggleComp  = require "UIView.Common.MultiToggleComp"

local M                = class(UIViewBase)

local tab_clolors = {
    Color.New(1,1,1, 1),
    Color.New(39/255, 76/255, 117/255, 1),
}


function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.roleSortModel        = GameModules.ModelMgr:GetModel(EModelType.RoleSortModel)
    self.club_data            = nil
    self.tag_eles             = {}
    self.roleBinder           = CommonHelper.GetUIElemBinder(uiElemsBinder.changeRoleShow)
    self.roleListView         = SimpleListView.new(self.roleBinder.content, self.roleBinder.roleItem, self.OnInitRoleItem, self.OnUpdateRoleItem, self)
    self.bgListView           = SimpleListView.new(self.roleBinder.content2, self.roleBinder.bgItem, self.OnInitBgItem, self.OnUpdateBgItem, self)
   
    self.tabs                 = MultiToggleComp.new(self.roleBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    for k,go in pairs(uiElemsBinder.tags or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.tag_eles,ele)
    end
    self.curSelectData        = nil
    self.curSelectBg          = nil
    self.timerTable           = nil
    self.share_texture        = nil
    self.share_data           = nil
end

function M:OnShow(club_data,share_data,callback)
    self.callback = callback
    self.club_data = club_data

    if not self.clubModel.is_init_skin_info then
        self.playerModel:getUserAllRoleSkin()
    end
  
    self.share_data = share_data
    self.timerTable = TimerTable.new()
    self:RefreshClubInfo()
    self:RefreshRoleInfo()
    self:RefreshBgInfo()

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.editBtn, self.OnClickEdit)
    UITools.AddSelfClickHandle(self, uiElemsBinder.saveBtn, self.OnClickSave)
    UITools.AddSelfClickHandle(self, uiElemsBinder.downBtn, self.OnClickDown)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lineBtn, self.OnClickLine)
    UITools.AddSelfClickHandle(self, uiElemsBinder.xBtn, self.OnClickX)
    UITools.AddSelfClickHandle(self, uiElemsBinder.fBBtn, self.OnClickFB)
    UITools.AddSelfClickHandle(self, uiElemsBinder.dsBtn, self.OnClickDs)
    local roleBinder = self.roleBinder
    UITools.AddSelfClickHandle(self, roleBinder.changeRoleMask, self.OnClickChangeClose)
    UITools.AddSelfClickHandle(self, roleBinder.changeRoleCloseBtn, self.OnClickChangeClose)
    Event.AddSelfListener(self, NetEvt.clubShareSettingSet, self.OnClubShareSettingSet)
    Event.AddSelfListener(self, NetEvt.getUserAllRoleSkin, self.OnGetUserAllRoleSkin)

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

function M:RefreshBgInfo()
    if self.share_data == nil then
        return
    end
    local bg_list = {}
    for i = 1,8 do
        local item = {id = i}
        table.insert(bg_list,item)
    end
    local cur_id = self.share_data.backboardId
    self.curSelectBg = {id = cur_id}
    self.bgListView:UpdateListData(bg_list)
    self.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubIntroduct","center_di_"..self.curSelectBg.id)
end

function M:RefreshRoleInfo()
    local uiElemsBinder = self.uiElemsBinder
    if self.share_data == nil then
        return
    end
    self.curSelectData = {
        roleID = self.share_data.roleID,
        skinID = self.share_data.skinID,
        model = self.share_data.model
    }
    self.curUserRoleSkinInfo = self.playerModel:GetUserRoleSkinInfo()
    self.curUserRoleSkinInfo = self.roleSortModel:GetNormalSortRoles(self.curUserRoleSkinInfo)
    self.roleListView:UpdateListData(self.curUserRoleSkinInfo)
    UIHelper.LoadRoleImg(self.curSelectData.roleID,self.curSelectData.skinID,self.curSelectData.model, self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.PersonalCarte)
end

function M:RefreshClubInfo()
    local uiElemsBinder = self.uiElemsBinder
    local data = self.club_data
    if data == nil then
        return
    end
    uiElemsBinder.idVal.text = data.clubId
    uiElemsBinder.numVal.text = string.format("%s/%s",data.memberCount,data.memberLimit)
    uiElemsBinder.activeVal.text = data.totalActivity
    uiElemsBinder.levelVal.text = data.level
    uiElemsBinder.desVal.text = data.declaration
    uiElemsBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(data.badgeId)
    uiElemsBinder.clubName.text = data.name
    --标签
    for k,ele in pairs(self.tag_eles or {}) do
        local tag_data = data.tags[k]
        if tag_data == nil then
            ele.go:SetActive(false)
        else
            ele.go:SetActive(true)
            ele.name.text = i18NStr["Club_Tags_"..tag_data]
        end
    end

    --medal
    if data.clubMedalId and data.clubMedalId > 0 then
        uiElemsBinder.clubMedal.gameObject:SetActive(true)
        uiElemsBinder.clubMedal.sprite = self.uiResLoaderCmptCache:LoadClubMedal(data.clubMedalId)
        uiElemsBinder.clubMedalName.text = CommonHelper.GetClubMedalName(data.clubMedalId)
    else
        uiElemsBinder.clubMedal.gameObject:SetActive(false)
    end

end

function M:OnClickDown()

    self:TakePhoto(function ()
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
    end)    
end

function M:OnClickLine()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://www.line.me")
    else
        self:TakePhoto(function ()
            CommonHelper.LineShareTexture(self.share_texture)
        end)
    end

end

function M:OnClickX()

    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://x.com")
    else
        self:TakePhoto(function ()
            CommonHelper.TwitterShareTexture(self.share_texture, "")
        end)
    end   
end

function M:OnClickFB()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://www.facebook.com/login")
    else
        self:TakePhoto(function ()
            CommonHelper.FacebookShareTexture(self.share_texture)
        end)
    end
end

function M:OnClickDs()
    if not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        csharp.Application.OpenURL("https://discord.com")
    else
        self:TakePhoto(function ()
            CommonHelper.DiscordShareTexture(self.share_texture)
        end)
    end

end

function M:TakePhoto(callback)
    
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.shareNode:SetActive(false)
    uiElemsBinder.closeBtn:SetActive(false)
    uiElemsBinder.editBtn:SetActive(false)
    uiElemsBinder.centerRtf.transform.localScale = Vector3(1.18,1.18, 1)
    self.timerTable:Append(function()
        GameModules.UIMgr:HideClickEffect()
        local uiCamera = GameModules.UIMgr:GetCamera()
        self.share_texture = csharp.ScreenCaptureComp.CaptureWithCamera(uiCamera, DeviceManager.GetScreenWidth(), DeviceManager.GetScreenHeight())
        uiElemsBinder.shareNode:SetActive(true)
        uiElemsBinder.closeBtn:SetActive(true)
        uiElemsBinder.editBtn:SetActive(true)
        uiElemsBinder.centerRtf.transform.localScale = Vector3(1,1, 1)
        if callback then
            callback()
        end
    end, 0.005, 1)
end

function M:OnClubShareSettingSet()
    self:OnClickChangeClose()
end

function M:OnGetUserAllRoleSkin()
    self.clubModel.is_init_skin_info = true
    self:RefreshRoleInfo()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickEdit()
    local uiElemsBinder = self.uiElemsBinder
    local roleBinder = self.roleBinder
    roleBinder.go:SetActive(true)
    uiElemsBinder.saveBtn:SetActive(true)
    uiElemsBinder.editBtn:SetActive(false)
    uiElemsBinder.shareNode:SetActive(false)
end

function M:OnClickSave()
    local uiElemsBinder = self.uiElemsBinder
    local roleBinder = self.roleBinder
    uiElemsBinder.saveBtn:SetActive(true)
    uiElemsBinder.editBtn:SetActive(false)
    roleBinder.go:SetActive(false)
    --请求数据
    self.clubModel:clubShareSettingSet(self.curSelectData.roleID,self.curSelectData.skinID,self.curSelectData.model,self.curSelectBg.id)
end

function M:OnClickChangeClose()
    local uiElemsBinder = self.uiElemsBinder
    local roleBinder = self.roleBinder
    roleBinder.go:SetActive(false)
    uiElemsBinder.saveBtn:SetActive(false)
    uiElemsBinder.editBtn:SetActive(true)
    uiElemsBinder.shareNode:SetActive(true)
end

function M:OnInitBgItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.head, self.OnClickBgItem, item_info)
end

function M:OnUpdateBgItem(item_info, data, data_idx)
    local elemsBinder  = item_info.elemsBinder
    elemsBinder.headImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubIntroduct","bottom_frame_"..data.id)
    elemsBinder.selectFlag:SetActive(self.curSelectBg and self.curSelectBg.id == data.id )
    if data.id == 1 then
        elemsBinder.bgName.text = i18NStr.ROLE_Vielle_DETAILS_Default
    else
        elemsBinder.bgName.text = ""
    end
end

function M:OnInitRoleItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.head, self.OnClickHeadItem, item_info)
end

function M:OnUpdateRoleItem(item_info, data, data_idx)
    if data.skinID == 1001202 or data.skinID == 1001203 then
        data.model = nil
    end
    local elemsBinder  = item_info.elemsBinder
    elemsBinder.headImg.sprite = UIHelper.LoadHeadSimple(data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
    elemsBinder.selectFlag:SetActive(self.curSelectData and self.curSelectData.roleID == data.roleID and self.curSelectData.skinID == data.skinID and self.curSelectData.model == data.model)
end

function M:OnClickBgItem(go,item_info)
    local uiElemsBinder  = self.uiElemsBinder
    self.curSelectBg = item_info.data
    self.bgListView:ReloadDatas()
    uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ClubIntroduct","center_di_"..self.curSelectBg.id)
end

function M:OnClickHeadItem(go,item_info)
    local uiElemsBinder  = self.uiElemsBinder
    self.curSelectData = item_info.data
    self.roleListView:ReloadDatas()
    UIHelper.LoadRoleImg(self.curSelectData.roleID,self.curSelectData.skinID,self.curSelectData.model, self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.PersonalCarte)
end

function M:OnTabChange(idx,pre_idx)
    local roleBinder = self.roleBinder
    roleBinder.roleScroll:SetActive(idx == 1)
    roleBinder.bgScroll:SetActive(idx == 2)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tagTxt.text      = i18NStr.Club_Create_Title_3
    uiElemsBinder.idTxt.text       = i18NStr.Club_Info_ID
    uiElemsBinder.numTxt.text      = i18NStr.Club_Join_Show_List_Name_2
    uiElemsBinder.levelTxt.text    = i18NStr.Club_Level
    uiElemsBinder.activeTxt.text   = i18NStr.Club_Join_Show_List_Name_3
    uiElemsBinder.seasonTxt.text   = i18NStr.Club_Card_Season_Display 
    uiElemsBinder.warTxt.text      = i18NStr.Club_War
    uiElemsBinder.desTxt.text      = i18NStr.Club_Create_Title_1
    uiElemsBinder.saveText.text = i18NStr.ACHIEVE_BAT_007
    uiElemsBinder.editText.text = i18NStr.BUILD_ROLE_EDIT_EDIT_BTN
    uiElemsBinder.tagTxt2.text = i18NStr.Club_Info
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.tabs:UpdateName({i18NStr.CHARACTER,i18NStr.Club_Card_Background})


end

return M

