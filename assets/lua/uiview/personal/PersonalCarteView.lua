--[[
    %@des
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local M = class(UIViewBase)

function M:ctor()
end

local componentIdToType =
{
    EnumDefine.CarteComponentType.Component1,
    EnumDefine.CarteComponentType.Component2,
    EnumDefine.CarteComponentType.Component3,
    EnumDefine.CarteComponentType.Component4,
    EnumDefine.CarteComponentType.Component5,
    EnumDefine.CarteComponentType.Component6,
    EnumDefine.CarteComponentType.Component7,
    EnumDefine.CarteComponentType.Component8,
    EnumDefine.CarteComponentType.Component9,
    EnumDefine.CarteComponentType.Component10,
}

local componentIdToIndex =
{
    [EnumDefine.CarteComponentType.Component1] = 1,
    [EnumDefine.CarteComponentType.Component2] = 2,
    [EnumDefine.CarteComponentType.Component3] = 3,
    [EnumDefine.CarteComponentType.Component4] = 4,
    [EnumDefine.CarteComponentType.Component5] = 5,
    [EnumDefine.CarteComponentType.Component6] = 6,
    [EnumDefine.CarteComponentType.Component7] = 7,
    [EnumDefine.CarteComponentType.Component8] = 8,
    [EnumDefine.CarteComponentType.Component9] = 9,
    [EnumDefine.CarteComponentType.Component10] = 10,
}
--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class PersonalCarteViewBinder
---@field closeBtn UnityEngine.GameObject
---@field editBtn UnityEngine.GameObject
---@field photoBtn UnityEngine.GameObject
---@field shareBtn UnityEngine.GameObject
---@field saveBtn UnityEngine.GameObject
---@field shareTips UnityEngine.GameObject
---@field editorInfoBtn UnityEngine.GameObject
---@field copyBtn UnityEngine.GameObject
---@field changeRoleBtn UnityEngine.GameObject
---@field roleItem UnityEngine.GameObject
---@field changeRoleShow UnityEngine.GameObject
---@field playerRecordShow UnityEngine.GameObject
---@field fourToogle UnityEngine.GameObject
---@field threeToogle UnityEngine.GameObject
---@field meetingToogle UnityEngine.GameObject
---@field roleImg UnityEngine.UI.Image
---@field content UnityEngine.RectTransform

function M:OnBindVariable()
    ---@type PersonalCarteViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    self.roleListView = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.roleItem, self.OnInitRoleItem, self.OnUpdateRoleItem, self)
    self.isThreeStageToggle = UIToggleComp.new(self.uiElemsBinder.threeToogle, false, nil, function(is_select,idx)
        self:OnClickStageToggle(is_select,1)
    end,self)
    self.isFourStageToggle = UIToggleComp.new(self.uiElemsBinder.fourToogle, false, nil, function(is_select,idx)
        self:OnClickStageToggle(is_select,2)
    end,self)
    self.isMeettingToggle = UIToggleComp.new(self.uiElemsBinder.meetingToogle, false, nil, function(is_select,idx)
        self:OnClickStageToggle(is_select,3)
    end,self)
    self.componentBinderMap = {}
    ---@param componentsTrans UnityEngine.Transform
    for i,componentsTrans in pairs(uiElemsBinder.componentsList) do
        self.componentBinderMap[componentIdToType[i]] = CommonHelper.GetUIElemBinder(componentsTrans.gameObject)
    end
    ---@type userIntroCard
    self.curUserIntroCard = nil
    ---@type UserRoleSkinInfo[]
    self.curUserRoleSkinInfo = nil
    ---@type boolean 是否编辑态
    self.isEditor = false
    ---@type boolean 是否有修改
    self.isChanged = false
    ---是否点击了关闭
    self.isClose = false

    ---@type RoleSortModel
    self.roleSortModel = GameModules.ModelMgr:GetModel(EModelType.RoleSortModel)
end

function M:OnShow(userID)
    self.isClose = false
    self.isEditor = false
    self.isChanged = false
    self.timerTable = TimerTable.new()
    if userID and userID ~= "" then
        self.playerModel:getUserActiveIntroCard(userID)
        self:SetIsPop(true)
    else
        self.playerModel:getUserBasicIntroCardInfo()
        self:SetIsPop(false)
    end
    --[[if self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.PersonalCarte) then
        self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.PersonalCarte})
        self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.PersonalCarte,false)
        Event.Brocast(InternalEvt.nurturanceRedUpdate)
    end]]
end

function M:SetIsPop(pop)
    self.uiElemsBinder.saveBtn:SetActive(true)
    if pop then
        self.uiElemsBinder.rightTop:SetActive(false)
        self.uiElemsBinder.leftTop:SetActive(false)
        self.uiElemsBinder.bg:SetActive(false)
        self.uiElemsBinder.mask:SetActive(true)
        self.uiElemsBinder.shortBg:SetActive(true)
        self.uiElemsBinder.centerRect.transform.localScale = Vector3(0.86,0.86, 1)
        --self.uiElemsBinder.firstTipsText:SetActive(false)
    else
        self.uiElemsBinder.rightTop:SetActive(true)
        self.uiElemsBinder.leftTop:SetActive(true)
        self.uiElemsBinder.bg:SetActive(true)
        self.uiElemsBinder.mask:SetActive(false)
        self.uiElemsBinder.shortBg:SetActive(false)
        self.uiElemsBinder.centerRect.transform.localScale = Vector3(1,1,1)
        --local isGetEnjoyReward = self.playerModel:GetCurUserIsAward()
        --self.uiElemsBinder.firstTipsText:SetActive(not isGetEnjoyReward)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.editBtn,self.OnClickEditBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.photoBtn,self.OnClickPhotoBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.shareBtn,self.OnClickShareBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.saveBtn,self.OnClickSaveBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.copyBtn,self.OnClickCopyBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.changeRoleMask,self.OnClickCloseRoleChange)
    UITools.AddSelfClickHandle(self,uiElemsBinder.changeRoleCloseBtn,self.OnClickCloseRoleChange)
    UITools.AddSelfClickHandle(self,uiElemsBinder.playerRecordShowMask,self.OnClickCloseRecord)

    UITools.AddSelfClickHandle(self,uiElemsBinder.editorRecordBtn,self.OnClickEditorRecordBtn201)
    UITools.AddSelfClickHandle(self,uiElemsBinder.changeRoleBtn,self.OnClickChangeRoleBtn202)
    UITools.AddSelfClickHandle(self,uiElemsBinder.editorTextBtn300,self.OnClickEditorTextBtn300)
    UITools.AddSelfClickHandle(self,uiElemsBinder.editorTextBtn301,self.OnClickEditorTextBtn301)
    UITools.AddSelfClickHandle(self,uiElemsBinder.editorTextBtn302,self.OnClickEditorTextBtn302)
    UITools.AddSelfClickHandle(self,uiElemsBinder.editorTextBtn303,self.OnClickEditorTextBtn303)
    UITools.AddSelfClickHandle(self,uiElemsBinder.editorInfoBtn,self.OnClickEditorInfoBtn304)

    Event.AddSelfListener(self, NetEvt.getUserAllRoleSkin, self.OnGetUserAllRoleSkin)
    Event.AddSelfListener(self, NetEvt.getUserBasicIntroCardInfo, self.OnGetUserBasicIntroCardInfo)
    Event.AddSelfListener(self, NetEvt.editUserIntroCard, self.OnEditUserIntroCard)
    Event.AddSelfListener(self, NetEvt.getUserActiveIntroCard, self.OnGetUserActiveIntroCard)
    Event.AddSelfListener(self, NetEvt.getUserShareAward, self.OnGetUserShareAward)
    Event.AddSelfListener(self, InternalEvt.changeWordSucess, self.OnChangeWordSucess)
end

function M:OnGetUserAllRoleSkin()
    self:RefershRoleListView()
end

function M:OnGetUserBasicIntroCardInfo()
    self:RefershView()
end

function M:OnGetUserActiveIntroCard()
    self.uiElemsBinder.shareTips:SetActive(false)
    self:RefershView()
end

function M:OnEditUserIntroCard()
    CommonHelper.ShowTips(i18NStr.namecard_tips_save)
    self.isEditor = false
    self.isChanged = false
    self:RefershView()
end


function M:OnGetUserShareAward()
    self.uiElemsBinder.shareTips:SetActive(false)
end

function M:OnChangeWordSucess(carteComponentType,content)
    self.isChanged = true
    CommonHelper.ShowTips(i18NStr.namecard_tips_save)
    self.curUserIntroCard.components[componentIdToIndex[carteComponentType]].text = content
    self:RefershComponent(self.componentBinderMap[carteComponentType],self.curUserIntroCard.components[componentIdToIndex[carteComponentType]])
end

function M:RefershView()
    local elemsBinder = self.uiElemsBinder
    self.curUserIntroCard = self.playerModel:GetCurUserIntroCard()
    for i,componentData in pairs(self.curUserIntroCard.components) do
        local binder = self.componentBinderMap[componentData.id]
        if binder then
            self:RefershComponent(binder,componentData)
        end
    end
    if self.curUserIntroCard.inviteCode and self.curUserIntroCard.inviteCode ~= "" then
        elemsBinder.inviteCodeText1.text = i18NStr.namecard_title_refercode ..":".. self.curUserIntroCard.inviteCode
        elemsBinder.inviteCodeText2.text = self.curUserIntroCard.inviteCode
    else
        elemsBinder.inviteCodeText1.text = ""
        elemsBinder.inviteCodeText2.text = ""
    end
    self:RefershTopShow()
end

function M:RefershTopShow()
    self.uiElemsBinder.editorLayout:SetActive(self.isEditor)
    self.uiElemsBinder.sureLayout:SetActive(not self.isEditor)
    if not self.isEditor then
        self.timerTable:Append(function()
            for i,go in pairs(self.uiElemsBinder.editorBtnGoList) do
                go:SetActive(self.isEditor)
            end
        end,0.3,1)
    else
        for i,go in pairs(self.uiElemsBinder.editorBtnGoList) do
            go:SetActive(self.isEditor)
        end
    end
    if not self.isEditor then
        if csharp.Application.isMobilePlatform or csharp.Application.isEditor then
            --判断是否显示分享tips
            local isGetEnjoyReward = self.playerModel:GetCurUserIsAward()
            self.uiElemsBinder.shareTips:SetActive(not isGetEnjoyReward)
        else
            self.uiElemsBinder.shareTips:SetActive(false)
        end
    end
    self.uiElemsBinder.editorAnimator:Play(self.isEditor and "EditMode_Into" or "EditMode_close",0,0)
    self:SetEditorTitleState()
end

function M:SetEditorTitleState()
    if self.isEditor then
        self.uiElemsBinder.titleText.text = i18NStr.namecard_btn_edit
    else
        self.uiElemsBinder.titleText.text = i18NStr.namecard_btn_default
    end
end

---@param componentData userIntroCardComponent
function M:RefershComponent(binder,componentData)
    local componentId = componentData.id
    if componentId ==  EnumDefine.CarteComponentType.Component1 then
        ---头像
        binder.headShow100:SetActive(true)
        binder.headImg.sprite = UIHelper.LoadCustomHead(componentData.userInfo.headID,componentData.userInfo.roleID, componentData.userInfo.skinID,componentData.userInfo.model, self.uiResLoaderCmptCache)
        binder.headImg:SetNativeSize()
        CommonHelper.SetAvatarFrame(componentData.userInfo.profileFrameID,binder.frame,nil,Vector3.New(0.7,0.7,0.7))
    elseif componentId ==  EnumDefine.CarteComponentType.Component2 then
        ---昵称
        --binder.playerName.text = componentData.userInfo.nickname
        UIHelper.SetCommNameTagShow(binder.commNameShow,self.uiResLoaderCmptCache,componentData.userInfo.nickname,componentData.userInfo.userTag,EnumDefine.NameTagLayoutType.Left)
    elseif componentId ==  EnumDefine.CarteComponentType.Component3 then
        ---UID
        binder.idText.text = "ID:" .. componentData.userInfo.userID
    elseif componentId ==  EnumDefine.CarteComponentType.Component4 then
        ---段位信息
        for i,recordItemGo in pairs(binder.recordList) do
            local itemBinder = CommonHelper.GetUIElemBinder(recordItemGo)
            if i == 1 then
                self:SetRecordItem(itemBinder,componentData.stage4Enable,componentData.userInfo.fourPt,componentData.userInfo.fourStage,4)
            elseif i == 2 then
                self:SetRecordItem(itemBinder,componentData.stage3Enable,componentData.userInfo.threePt,componentData.userInfo.threeStage,3)
            elseif i == 3 then
                self:SetRecordItem(itemBinder,componentData.officialEnable,componentData.userInfo.championNum)
            end
        end
    elseif componentId ==  EnumDefine.CarteComponentType.Component5 then
        ---展示雀士
        binder.roleImg.gameObject:SetActive(true)
        if componentData.selectionInfo.skinID == 1001202 or componentData.selectionInfo.skinID == 1001203 then
            componentData.selectionInfo.model = nil
        end
        UIHelper.LoadRoleImg(componentData.selectionInfo.roleID,componentData.selectionInfo.skinID,componentData.selectionInfo.model, self.uiResLoaderCmptCache, binder.roleImg, EnumDefine.ShowRolePanel.PersonalCarte)--EnumDefine.ShowRolePanel.PersonalCarte)
        self.curSelectData = componentData.selectionInfo
        --binder.roleImg:SetNativeSize()
    elseif componentId ==  EnumDefine.CarteComponentType.Component6 then
        ---活动时间
        self:SetDesTextItem(binder,componentData.text,componentId)
    elseif componentId ==  EnumDefine.CarteComponentType.Component7 then
        ---偏好模式
        self:SetDesTextItem(binder,componentData.text,componentId)
    elseif componentId ==  EnumDefine.CarteComponentType.Component8 then
        ---偏好役种
        self:SetDesTextItem(binder,componentData.text,componentId)
    elseif componentId ==  EnumDefine.CarteComponentType.Component9 then
        ---雀风
        self:SetDesTextItem(binder,componentData.text,componentId)
    elseif componentId ==  EnumDefine.CarteComponentType.Component10 then
        ---一言
        if componentData.text == "" then
            binder.headInfoText.text = i18NStr["namecard_module_edit_null_"..componentId]
        else
            binder.headInfoText.text = componentData.text
        end
        binder.headInfoText.color = Color.New(207/255,231/255,251/255)
    end
end

function M:SetDesTextItem(binder,text,componentId)
    if text == "" then
        binder.desText.text = i18NStr["namecard_module_edit_null_"..componentId]
    else
        binder.desText.text = text
    end
    binder.desText.color = Color.New(49/255,79/255,113/255)
end

function M:SetRecordItem(itemBinder,isEnable,value,stageNum,playerCount)
    if isEnable then
        if playerCount and playerCount > 0 then
            if stageNum and stageNum > 0 then
                self:SetRecordItemState(itemBinder,true)
                UIHelper.LoadRankedIcon(itemBinder.duanweiIcon,stageNum, playerCount,self.uiResLoaderCmptCache)
                itemBinder.ptScoreText.text = value..i18NStr.SATGE_RANK_PT
            else
                self:SetRecordItemState(itemBinder,false)
                itemBinder.hideText.text = i18NStr.PERSONAL_RENEWAL_NO_RECORD
            end
        else
            --大会战
            if value and value > 0 then
                self:SetRecordItemState(itemBinder,true)
                itemBinder.ptScoreText.text = string.format(i18NStr.PERSONAL_RENEWAL_ACHIEVE_TIMES,value)
            else
                self:SetRecordItemState(itemBinder,false)
                itemBinder.hideText.text = i18NStr.PERSONAL_RENEWAL_NO_RECORD
            end
        end
    else
        self:SetRecordItemState(itemBinder,false)
        itemBinder.hideText.text = i18NStr.namecard_module_name_201_secrecy
    end
end

function M:SetRecordItemState(itemBinder,isShow)
    itemBinder.showItem:SetActive(isShow)
    itemBinder.hideItem:SetActive(not isShow)
end

function M:RefershRoleListView()
    self.isShowRole = true
    self.curUserRoleSkinInfo = self.playerModel:GetUserRoleSkinInfo()
    self.curUserRoleSkinInfo = self.roleSortModel:GetNormalSortRoles(self.curUserRoleSkinInfo)
    self.uiElemsBinder.changeRoleShow:SetActive(true)
    self.roleListView:UpdateListData(self.curUserRoleSkinInfo)
end


function M:OnInitRoleItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.head, self.OnClickHeadItem, item_info)
end

---@param data UserRoleSkinInfo
function M:OnUpdateRoleItem(item_info, data, data_idx)
    if data.skinID == 1001202 or data.skinID == 1001203 then
        data.model = nil
    end
    local elemsBinder  = item_info.elemsBinder
    elemsBinder.headImg.sprite = UIHelper.LoadHeadSimple(data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
    elemsBinder.selectFlag:SetActive(self.curSelectData and self.curSelectData.roleID == data.roleID and self.curSelectData.skinID == data.skinID and self.curSelectData.model == data.model)
end

function M:OnClickHeadItem(go,item_info)
    self.isChanged = true
    self.curSelectData = item_info.data
    self.curUserIntroCard.components[componentIdToIndex[EnumDefine.CarteComponentType.Component5]].selectionInfo = self.curSelectData
    self:RefershComponent(self.componentBinderMap[EnumDefine.CarteComponentType.Component5],self.curUserIntroCard.components[componentIdToIndex[EnumDefine.CarteComponentType.Component5]])
    self:RefershRoleListView()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickEditBtn()
    CommonHelper.GameFlowLog("profile_card_base_edit_click")
    self.isEditor = true
    self:RefershTopShow()
end

function M:OnClickPhotoBtn()
    CommonHelper.GameFlowLog("profile_card_base_screenshot_click")
    CommonHelper.CaptureScreenshot()
end

function M:OnClickShareBtn()
    CommonHelper.GameFlowLog("profile_card_base_share_click")
    --先隐藏顶部按钮,然后缩放再截图
    self.uiElemsBinder.leftTop:SetActive(false)
    self.uiElemsBinder.rightTop:SetActive(false)
    self.uiElemsBinder.centerRect.transform.localScale = Vector3(0.86,0.86, 1)
    self.uiElemsBinder.shortBg:SetActive(true)
    self.uiElemsBinder.copyBtn:SetActive(false)
    self.timerTable:Append(function()
        GameModules.UIMgr:HideClickEffect()
        local uiCamera = GameModules.UIMgr:GetCamera()
        local texture = csharp.ScreenCaptureComp.CaptureWithCamera(uiCamera, DeviceManager.GetScreenWidth(), DeviceManager.GetScreenHeight())
        UIHelper.ShowView(UIViewDef.ShareScreen,texture,3)
        self.uiElemsBinder.leftTop:SetActive(true)
        self.uiElemsBinder.rightTop:SetActive(true)
        self.uiElemsBinder.centerRect.transform.localScale = Vector3(1,1, 1)
        self.uiElemsBinder.shortBg:SetActive(false)
        self.uiElemsBinder.copyBtn:SetActive(true)
    end, 0.005, 1)
end

function M:OnClickSaveBtn()
    self.isEditor = false
    CommonHelper.GameFlowLog("profile_card_base_edit_save_click")
    if self.isChanged then
        self.playerModel:editUserIntroCard(self.curUserIntroCard.id,self.curUserIntroCard.components)
    else
        CommonHelper.ShowTips(i18NStr.namecard_tips_save)
        self:RefershTopShow()
    end
end

function M:OnClickCopyBtn()
    CommonHelper.GameFlowLog("profile_card_base_uid_click")
    local userId = self.curUserIntroCard.components[componentIdToIndex[EnumDefine.CarteComponentType.Component3]].userInfo.userID
    csharp.NativeBridge.CopyTextToClipboard(userId)
    CommonHelper.ShowTips(i18NStr.CONTACT_COPY_TIPS)
end

function M:OnClickCloseRoleChange()
    self.isShowRole = false
    FunctionUtil.SetCanvasGroupAlpha(self.uiElemsBinder.changeRoleCanvas, 0)
    self.uiElemsBinder.changeRoleShow:SetActive(false)
    CommonHelper.GameFlowLog("profile_card_base_edit_say_outedit",EnumDefine.CarteComponentType.Component5)
end

function M:OnClickCloseRecord()
    self.isShowRecord = false
    self.uiElemsBinder.playerRecordAnimator:Play("ACTP_TaskItem_close",0,0)
    self.timerTable:Append(function()
        self.uiElemsBinder.playerRecordShow:SetActive(false)
    end,0.3,1)
    CommonHelper.GameFlowLog("profile_card_base_edit_say_outedit",EnumDefine.CarteComponentType.Component4)
end

function M:OnClickStageToggle(isSelect,type)
    self.isChanged = true
    if type == 1 then
        self.curUserIntroCard.components[componentIdToIndex[EnumDefine.CarteComponentType.Component4]].stage3Enable = isSelect
    elseif type == 2 then
        self.curUserIntroCard.components[componentIdToIndex[EnumDefine.CarteComponentType.Component4]].stage4Enable = isSelect
    elseif type == 3 then
        self.curUserIntroCard.components[componentIdToIndex[EnumDefine.CarteComponentType.Component4]].officialEnable = isSelect
    end
    self:RefershComponent(self.componentBinderMap[EnumDefine.CarteComponentType.Component4],self.curUserIntroCard.components[componentIdToIndex[EnumDefine.CarteComponentType.Component4]])
end

function M:OnClickEditorRecordBtn201()
    self.isShowRecord = true
    CommonHelper.GameFlowLog("profile_card_base_edit_say_inedit",EnumDefine.CarteComponentType.Component4)
    self.uiElemsBinder.playerRecordShow:SetActive(true)
    local componentData = self.curUserIntroCard.components[componentIdToIndex[EnumDefine.CarteComponentType.Component4]]
    self.isThreeStageToggle:SetSelect(componentData.stage3Enable)
    self.isFourStageToggle:SetSelect(componentData.stage4Enable)
    self.isMeettingToggle:SetSelect(componentData.officialEnable)
end

function M:OnClickChangeRoleBtn202()
    CommonHelper.GameFlowLog("profile_card_base_edit_say_inedit",EnumDefine.CarteComponentType.Component5)
    self.playerModel:getUserAllRoleSkin()
end

function M:OnClickEditorTextBtn300()
    UIHelper.ShowView(UIViewDef.PersonalCarteEditor,EnumDefine.CarteComponentType.Component6)
    CommonHelper.GameFlowLog("profile_card_base_edit_back_close_click")
end

function M:OnClickEditorTextBtn301()
    UIHelper.ShowView(UIViewDef.PersonalCarteEditor,EnumDefine.CarteComponentType.Component7)
end

function M:OnClickEditorTextBtn302()
    UIHelper.ShowView(UIViewDef.PersonalCarteEditor,EnumDefine.CarteComponentType.Component8)
end

function M:OnClickEditorTextBtn303()
    UIHelper.ShowView(UIViewDef.PersonalCarteEditor,EnumDefine.CarteComponentType.Component9)
end

function M:OnClickEditorInfoBtn304()
    UIHelper.ShowView(UIViewDef.PersonalCarteEditor,EnumDefine.CarteComponentType.Component10)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("profile_card_base_back_click")
    if self.isShowRecord then
        self:OnClickCloseRecord()
    elseif self.isShowRole then
        self:OnClickCloseRoleChange()
    else
        if self.isEditor and self.isChanged then
            --询问玩家是否保存
            UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.namecard_tips_outedit,
                    function()
                        --保存后返回
                        CommonHelper.GameFlowLog("profile_card_base_edit_back_save_click")
                        self:OnClickSaveBtn()
                        self:ToClose()
                    end,
                    function()
                        CommonHelper.GameFlowLog("profile_card_base_edit_back_unsave_click")
                        --不保存退出
                        self:ToClose()
                    end,
                    function()
                        CommonHelper.GameFlowLog("profile_card_base_edit_back_close_click")
                    end,
                    i18NStr.namecard_tips_out_save, i18NStr.namecard_tips_out_notsave,false,false,i18NStr.namecard_btn_outedit)
        else
            self:ToClose()
        end
    end
end

function M:ToClose()
    self.uiElemsBinder.saveBtn:SetActive(false)
    if self.isClose then
        return
    end
    self.uiElemsBinder.panelAnimator:Play("PersonalCartePanel_close",0,0)
    self:DelayClose(0.8)
    self.isClose = true
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
