--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/23 11:48:41
    Comment: 引導對話框
]]
--local TimerTable = require "Common/TimerTable"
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
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.syleBinders = {}
    local uiElemsBinder = self.uiElemsBinder
    for _, styleGo in ipairs(uiElemsBinder.styles) do
        self.syleBinders[_] = CommonHelper.GetUIElemBinder(styleGo)
    end
    self.pageElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.pagePanel)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.guideModel = guideModel

    --下一帧执行，保证BlurBg不会capture到当前界面
    local uiElemsBinder = self.uiElemsBinder
    local pageElemsBinder = self.pageElemsBinder
    -- local cur_cfg_item = self.guideModel:GetCurGuideCfg()
    -- if cur_cfg_item.page ~= nil then
    --     uiElemsBinder.pagePanel:SetActive(true)
    --     pageElemsBinder.leftArrowBtn:SetActive(false)
    --     pageElemsBinder.rightArrowBtn:SetActive(false)
    --     GameModules.UIMgr:HideClickEffect()
    --     --登录场景的时候capture下背景
    --     local SceneBgCameraGo = csharp.GameObject.Find("SceneBgCamera")
    --     if SceneBgCameraGo ~= nil then
    --         local camera = SceneBgCameraGo:GetComponent("Camera")
    --         pageElemsBinder.blurBg.sceneCamera = camera
    --     end
    --     self.next_frame_timer = Timer.New(function()
    --         self:RefreshGuideStep()
    --         self.next_frame_timer = nil
    --     end, 0.1, 1, false)
    --     self.next_frame_timer:Start()
    -- else
    --     self:RefreshGuideStep()
    -- end

    self:RefreshGuideStep()
end

function M:OnRefresh()
    self:RefreshGuideStep()
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.bg, self.OnClickBg)
    UITools.AddSelfButtonClick(self, uiElemsBinder.eventMask, self.OnClickEventMask)

    local pageElemsBinder = self.pageElemsBinder
    UITools.AddSelfClickHandle(self, pageElemsBinder.skipBtn.gameObject, self.OnClickSkipBtn)
    UITools.AddSelfClickHandle(self, pageElemsBinder.leftArrowBtn, self.OnClickLeftArrow)
    UITools.AddSelfClickHandle(self, pageElemsBinder.rightArrowBtn, self.OnClickRightArrow)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.next_frame_timer ~= nil then
        self.next_frame_timer:Stop()
        self.next_frame_timer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:RefreshGuideStep()
    local uiElemsBinder = self.uiElemsBinder
    local cur_cfg_item = self.guideModel:GetCurGuideCfg()
    uiElemsBinder.pagePanel:SetActive(cur_cfg_item.page ~= nil)
    local pageElemsBinder = self.pageElemsBinder
    if cur_cfg_item.page ~= nil then
        for _, pageGo in ipairs(pageElemsBinder.pages) do
            pageGo:SetActive(_ == cur_cfg_item.page)
        end
    end
    
    local elemsBinder
    if cur_cfg_item.style ~= nil then
        elemsBinder = self.syleBinders[cur_cfg_item.style]
    end
    for _, style in ipairs(uiElemsBinder.styles) do
        if cur_cfg_item.style == nil then
            style:SetActive(false)
        else
            style:SetActive(_ == cur_cfg_item.style)
        end
    end
    if cur_cfg_item.sound ~= nil then
        SoundManager.PlayWithRole("guide",0,0, cur_cfg_item.sound, SoundType.Guide)
    end
    if cur_cfg_item.role_img ~= nil then
        elemsBinder.roleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Guide, cur_cfg_item.role_img)
    end
    if cur_cfg_item.style ~= nil and cur_cfg_item.style == 3 then
        self.syleBinders[3].roleImg.gameObject:SetActive(true)
    else
        self.syleBinders[3].roleImg.gameObject:SetActive(false)
    end
    elemsBinder.contentTxt.text = i18NStr[cur_cfg_item.content]
    if cur_cfg_item.page ~= nil then
        --通用截图
        if cur_cfg_item.page == 5 then
            local page_sprite = cur_cfg_item.page_sprite
            if LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
                page_sprite = page_sprite .. "_cn"
            elseif LocalizationUtil.GetLanguage() == LanguageType.English then
                page_sprite = page_sprite .. "_en"
            end
            pageElemsBinder.pageImg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.GuideImgs, page_sprite)
        end
        pageElemsBinder.titleTxt.text = i18NStr[cur_cfg_item.title]

        pageElemsBinder.leftArrowBtn:SetActive(not cur_cfg_item.hide_left_arrow)
        pageElemsBinder.rightArrowBtn:SetActive(not cur_cfg_item.hide_right_arrow)
    end
    
end

function M:OnClickBg()
    self.guideModel:GoToNextStep()
end

function M:OnClickEventMask()

end

function M:OnClickSkipBtn()
    GameModules.ModelMgr:GetModel(EModelType.Guide):SkipGuide()
end

function M:OnClickLeftArrow()
    self.guideModel:ForwardStep()
end

function M:OnClickRightArrow()
    self.guideModel:GoToNextStep()
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.continueTxt.text = i18NStr.GUIDE_CONTINUE
    for _, elemsBinder in ipairs(self.syleBinders) do
        elemsBinder.titleTxt.text = i18NStr["GUIDE_STYLE_TITLE_" .. _]
    end

    local pageElemsBinder = self.pageElemsBinder
    for idx, txt in ipairs(pageElemsBinder.page1_txts)  do
        txt.text = i18NStr["guide_page1_name_" .. idx]
    end
    for idx, txt in ipairs(pageElemsBinder.page2_txts)  do
        txt.text = i18NStr["guide_page2_name_" .. idx]
    end
    for idx, txt in ipairs(pageElemsBinder.page3_txts)  do
        txt.text = i18NStr["guide_page3_name_" .. idx]
    end
    for idx, txt in ipairs(pageElemsBinder.page4_txts)  do
        txt.text = i18NStr["guide_page4_name_" .. idx]
    end

    LocalizationUtil.UpdateUILanguage(pageElemsBinder)
end

return M
