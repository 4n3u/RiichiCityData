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
local forceShowSpackIDs = {
    [EnumDefine.SpecialPackType.FirstPay]={"newcomer_sales_text5","newcomer_sales_text2"},
    [EnumDefine.SpecialPackType.VipPay]={"newcomer_sales_text4"},
    [EnumDefine.SpecialPackType.NewPoolGift]={"newcomer_sales_text1"},
    [EnumDefine.SpecialPackType.OptionalSkin]={"newcomer_sales_text3"},
    [EnumDefine.SpecialPackType.OptionalRole]={"newcomer_sales_text3"},
}
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class NewbieAreaMainViewBinder
---@field specialPackButton UnityEngine.GameObject
---@field wenQuanButton UnityEngine.GameObject
---@field newCaptain UnityEngine.GameObject
---@field qltsButton UnityEngine.GameObject
---@field backButton UnityEngine.GameObject
---@field backText UnityEngine.UI.Text
---@field upgradeText UnityEngine.UI.Text
---@field sendTable UnityEngine.UI.Text
---@field captainDesc UnityEngine.UI.Image
---@field captainMask UnityEngine.GameObject
---@field sendSan UnityEngine.UI.Text
---@field wenQuantime UnityEngine.UI.Text
---@field wenQuanName UnityEngine.UI.Image
---@field wenQuanMask UnityEngine.GameObject
---@field sendItem UnityEngine.UI.Text
---@field specialDesc UnityEngine.UI.Text
---@field specialMask UnityEngine.GameObject
---@field getRole UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type NewbieAreaMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type NewbieAreaModel
    self.newbieAreaModel = GameModules.ModelMgr:GetModel(EModelType.NewbieAreaModel)
    ---@type NewerAreaPageInfo
    self.mainData = nil;
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type RedTreeModel
    self.redModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)

end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.newbieAreaModel:newerAreaPage();
    self.curShowSpecialType = nil;
    self:CheckSpecialPackTips();
    CommonHelper.GameFlowLog("newby_main")
    self:PlayActMusic();
    local state = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.NewerPlayGuidePoint)
    if state then
        self.guideModel:StartSpecialGuide(4002)
        self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.NewerPlayGuidePoint,false)
        self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.NewerPlayGuidePoint})
    end
end

function M:PlayActMusic()
    local bg_name = "bgm_newcaptain"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name)
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backButton, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.specialPackButton, self.OnClickSpecialPack)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.wenQuanButton, self.OnClickWenQuan)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.qltsButton, self.OnClickQLTS)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.newCaptain, self.OnClickNewCaptain)

    Event.AddSelfListener(self,NetEvt.newerAreaPage,self.OnNewerAreaPage)
    Event.AddSelfListener(self, NetEvt.newerSurveySubmit, self.OnSubmitSurvey)
    Event.AddSelfListener(self, InternalEvt.newbieAreaAnimationPlay, self.OnNewbieAreaAnim)

    self:RegisterRed(RedEnumDefine.RedName.NewbieAreaSurvey, self.uiElemsBinder.wenquanRedPoint)
    self:RegisterRed(RedEnumDefine.RedName.NewbieMahjongStudy, self.uiElemsBinder.qltsRedPoint)
    self:RegisterRed(RedEnumDefine.RedName.NewbieAreaCaptain, self.uiElemsBinder.captainRedPoint)
end

---@param data NewerAreaPageInfo
function M:OnNewerAreaPage(data)
    self.mainData = data;
    if data.challengeStatus == 0 then
        self.uiElemsBinder.captainMask:SetActive(true)
        self.uiElemsBinder.captainTips:SetActive(false)
    else
        self.uiElemsBinder.captainMask:SetActive(false)
        self.uiElemsBinder.captainTips:SetActive(true)
    end
    if data.surveyStatus == 0 then
        self.uiElemsBinder.wenQuanButton:SetActive(false)
    else
        self.uiElemsBinder.wenQuanButton:SetActive(true)
        self.uiElemsBinder.wenQuantime.text = CommonHelper.GetLeftTime(CommonHelper.GetRemainTime(data.surveyEndAt));
    end
end

function M:CheckSpecialPackTips()
    local tips = {};
    for packType, list in pairs(forceShowSpackIDs) do
        local data = self.activityModel:GetSpecialPackByType(packType)
        if data then
            local isShow = true;
            if packType == EnumDefine.SpecialPackType.VipPay then
                if self.activityModel:IsVip() then
                    isShow = false;
                end
            end
            if isShow then
                --for i, v in ipairs(list) do
                --    table.insert(tips, v)
                --end
                table.insert(tips, {type=packType,tips=list[math.random(1, #list)]})
            end
        end
    end
    if #tips > 0 then
        local index = math.random(1,#tips)
        self.uiElemsBinder.specialTips:SetActive(true)
        self.uiElemsBinder.getRole.text = i18NStr[tips[index].tips];
        self.curShowSpecialType = tips[index].type;
    else
        self.uiElemsBinder.specialTips:SetActive(false)
        self.curShowSpecialType = nil;
    end

end

function M:OnSubmitSurvey()
    self.newbieAreaModel:newerAreaPage();
end

function M:OnNewbieAreaAnim()
    if self.uiElemsBinder then
        self.uiElemsBinder.animator:Play("NewbieAreaMain",0,0);
    end
end

function M:OnClickClose()
    self:Close();
end

function M:OnClickNewCaptain()
    CommonHelper.GameFlowLog("newby_main_newcaptain")
    if self.mainData == nil or self.mainData.challengeStatus == 0 then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return;
    end
    UIHelper.ShowView(UIViewDef.NewCaptainTask)

end

function M:OnClickSpecialPack()
    UIHelper.ShowView(UIViewDef.SpecialPack,nil,self.curShowSpecialType,nil,true)
    CommonHelper.GameFlowLog("newby_main_sales")
end
function M:OnClickWenQuan()
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity);
    self.activityData = self.activityModel:GetActivityData(EnumDefine.ActivityType.NewbieSurvey);
    UIHelper.ShowView(UIViewDef.ActivityNewbieSurvey,self.activityData);
    CommonHelper.GameFlowLog("newby_main_survey")
    self.redModel:TryClearRedByName(RedEnumDefine.RedName.NewbieAreaSurvey)
end
function M:OnClickQLTS()
    UIHelper.ShowView(UIViewDef.NewbieAreaMajhongUpgrageMain)
    CommonHelper.GameFlowLog("newby_main_mahjong")
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.activityModel:SetActivityCheckTag(EnumDefine.ActivityType.NewbieArea)
    self.activityModel:activityList();
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
