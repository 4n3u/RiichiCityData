--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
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

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class HallDiyDesignViewBinder
---@field closeBtn UnityEngine.GameObject
---@field hallDiyDesignMainDetails UnityEngine.GameObject
---@field hallDiyDesignCommon UnityEngine.GameObject
---@field hallDiyDesignSkin UnityEngine.GameObject

function M:OnBindVariable()
    ---@type HallDiyDesignViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
end


function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    self.hallDiyDesignCommonView = self:CreateChildView(nil, UISubViewDef.HallDiyDesignDoubleCommon, uiElemsBinder.hallDiyDesignCommon)
    self.hallDiyDesignMainDetailsView = self:CreateChildView(nil, UISubViewDef.HallDiyDesignMainDoubleDetails, uiElemsBinder.hallDiyDesignMainDetails)
    self.hallDiyDesignSkinView = self:CreateChildView(nil, UISubViewDef.HallDiyDesignDoubleSkin, uiElemsBinder.hallDiyDesignSkin)
end

---@param data DecoratItemData 装饰品数据
function M:OnShow(data)
    self.timerTable = TimerTable.new()
    self.isNewDesign = false --方案是否处于新建中的状态，（玩家编辑完皮肤后方案就不属于新建中的了）
    self.isDesignNewDesign = false --是否是打算新建一个方案的标识
    if data == nil then
        self.isNewDesign = true
        self.isDesignNewDesign = true
        self.editorDecoratItemData = self.hallDiyDesignModel:InitNewDesignData(true)
        Event.Brocast(InternalEvt.OnChangeHallInfo,self.editorDecoratItemData)
        --self:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.Main)
        self.hallDiyDesignMainDetailsView:Show()
        self.curShowDesignType = EnumDefine.HallDiyDesignType.Role
    else
        self.editorDecoratItemData = data
        self.curShowDesignType = EnumDefine.HallDiyDesignType.Main
    end
    self.hallDiyDesignModel:SetCurEditorDesignData(self.editorDecoratItemData)
    Event.Brocast(InternalEvt.UseCurHallInfo,self.editorDecoratItemData,true)
    self:OnRefershView()
    CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_edit")

    self.hallDiyDesignModel:SetLive2DBgCache()

    local isShowRule = csharp.PlayerPrefs.GetInt("halldiy_double_show", 0)
    if isShowRule == 0 then
        self:OnClickRule()
        csharp.PlayerPrefs.SetInt("halldiy_double_show", 1)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.ruleBtn,self.OnClickRule)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnRefershView()
    self:OnRefershViewByDesignType(self.curShowDesignType)
    self:RefershRoleShow()
end

function M:OnRefershViewByDesignType(designType,isVice)
    local preShowDesignType = TableUtil.DeepCopy(self.curShowDesignType)
    self.curShowDesignType = designType
    self.uiElemsBinder.hallDiyDesignCommon:SetActive(self.curShowDesignType > EnumDefine.HallDiyDesignType.Skin)
    self.uiElemsBinder.hallDiyDesignMainDetails:SetActive(self.curShowDesignType == EnumDefine.HallDiyDesignType.Main)
    self.uiElemsBinder.hallDiyDesignSkin:SetActive(self.curShowDesignType == EnumDefine.HallDiyDesignType.Skin)
    self.uiElemsBinder.changeRoleModelBtn:SetActive(false)
    self.uiElemsBinder.changeHallBgTimeBtn:SetActive(false)
    self.uiElemsBinder.changeLive2DHallBgTimeBtn:SetActive(false)
    if designType == EnumDefine.HallDiyDesignType.Main then
        self.hallDiyDesignMainDetailsView:Show(isVice)
    elseif designType == EnumDefine.HallDiyDesignType.Skin then
        CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_skin_select")
        self.hallDiyDesignSkinView:Show(preShowDesignType,isVice)
    elseif designType == EnumDefine.HallDiyDesignType.Role or designType == EnumDefine.HallDiyDesignType.HallBg or designType == EnumDefine.HallDiyDesignType.HallBgm
            or designType == EnumDefine.HallDiyDesignType.HallEff or designType == EnumDefine.HallDiyDesignType.ClickEff  then
        if designType == EnumDefine.HallDiyDesignType.Role then
            CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_character_select")
        elseif designType == EnumDefine.HallDiyDesignType.HallBg then
            CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_background_select")
        elseif designType == EnumDefine.HallDiyDesignType.HallBgm then
            CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_bgm_select")
        elseif designType == EnumDefine.HallDiyDesignType.HallEff then
            CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_animation_select")
        elseif designType == EnumDefine.HallDiyDesignType.ClickEff then
            --CommonHelper.GameFlowLog("homepage3_bottom_lobby_plan_animation_select")
        end
        self.hallDiyDesignCommonView:Show(isVice)
    end

end

function M:RefershRoleShow()


end

function M:OnClickClose( ... )
    UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.scale_setting_tips_quit, function()
        --self.hallDiyDesignModel:editHomePage(self.hallDiyDesignModel:GetCurEditorDesignData())
        self.hallDiyDesignModel:Reset2DBgCache()
        UIHelper.ShowView(UIViewDef.HallDiyDesignMain)
        self:Close()
    end,nil,nil,i18NStr.EMAIL_REGIST_BTN_NAME,i18NStr.scale_setting_cancel)
end

function M:OnClickRule()
    UIHelper.ShowView(UIViewDef.CommonPopupRegular, i18NStr.Lobby_Custom_Two_Rule_Title, i18NStr.Lobby_Custom_Two_Rule_Text)
end

function M:OnClose()
    self.hallDiyDesignModel:ClearCurEditorDesignData()
    --Event.Brocast(InternalEvt.SHOW_HALL_ROLE)
    Event.Brocast(InternalEvt.OnDisableInterAccordingLevel)
    if not self.isSaveAndUse then
        Event.Brocast(InternalEvt.UseCurHallInfo)
    end
    self.isSaveAndUse = nil
    Event.Brocast(InternalEvt.HIDE_MATCHING_VIEW)
    local isNotPlayDefBgmOnReturn = self.hallDiyDesignModel:GetPlayDefBgmOnReturn()
    if isNotPlayDefBgmOnReturn then
        self.hallDiyDesignModel:SetPlayDefBgmOnReturn(false)
        return
    end
    GameHelper.PlayDefaultBGM(true)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
