--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/2/27 16:40:38
    Comment:      新手教程列表
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)


local review_cfg = {
    [1] = {
        name = "story_300101_title",
        show_type = 1,
        poster = "stu_poster_01",
        desc = "",
        stage = 5,
        num = 1,
        log = 1,
    },
    [2] = {
        name = "story_300103_title",
        show_type = 1,
        poster = "stu_poster_02",
        desc = "",
        stage = 6,
        num = 2,
        log = 3,
    },
    [3] = {
        name = "story_300105_title",
        show_type = 1,
        poster = "stu_poster_03",
        desc = "",
        stage = 7,
        num = 3,
        log = 5,
    },
    [4] = {
        name = "GUIDE2026_TUTORIAL_TITLE_1", --初识麻将
        show_type = 2,
        poster = "stu_poster_04",
        desc = "GUIDE2026_TUTORIAL_SUBTITLE_1",
        info = "GUIDE2026_TUTORIAL_DES_1",
        stage = 8,
        num = 4,
        log = 6,
    },
    [5] = {
        name = "story_300107_title",
        show_type = 1,
        poster = "stu_poster_05",
        desc = "",
        stage = 9,
        num = 5,
        log = 7,
    },
    [6] = {
        name = "story_300109_title",
        show_type = 1,
        poster = "stu_poster_06",
        desc = "",
        stage = 10,
        num = 6,
        log = 9,
    },
    [7] = {
        name = "GUIDE2026_TUTORIAL_TITLE_2",
        show_type = 2,
        poster = "stu_poster_07_1",
        desc = "GUIDE2026_TUTORIAL_SUBTITLE_2",
        info = "GUIDE2026_TUTORIAL_DES_2",
        stage = 11,
        num = 7,
        log = 10,
    },
    [8] = {
        name = "GUIDE2026_TUTORIAL_TITLE_2",
        show_type = 2,
        poster = "stu_poster_07_2",
        desc = "GUIDE2026_TUTORIAL_SUBTITLE_3",
        info = "GUIDE2026_TUTORIAL_DES_3",
        stage = 12,
        num = 7,
        log = 11,
    },
    [9] = {
        name = "GUIDE2026_TUTORIAL_TITLE_4",
        show_type = 2,
        poster = "stu_poster_07_3",
        desc = "GUIDE2026_TUTORIAL_SUBTITLE_4",
        info = "GUIDE2026_TUTORIAL_DES_4",
        stage = 13,
        num = 7,
        log = 12,
    },
    [10] = {
        name = "story_300113_title",
        show_type = 1,
        poster = "stu_poster_08",
        desc = "",
        stage = 14,
        num = 8,
        log = 13,
    },
    [11] = {
        name = "GUIDE2026_TUTORIAL_TITLE_5",
        show_type = 2,
        poster = "stu_poster_09",
        desc = "GUIDE2026_TUTORIAL_SUBTITLE_5",
        info = "GUIDE2026_TUTORIAL_DES_5",
        stage = 15,
        num = 9,
        log = 14,
    },
    [12] = {
        name = "story_300116_title",
        show_type = 1,
        poster = "stu_poster_10",
        desc = "",
        stage = 16,
        num = 10,
        log = 15,
    }
}

local selectColor = Color.New(158 / 255,105 / 255,52 / 255)
local normalColor = Color.New(55 / 255,98 / 255,158 / 255)

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.guide_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitGuideItem, self.OnUpdateGuideItem, self)
    self.select_guide_idx = 1
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    self.guide_list_view:UpdateListData(review_cfg)
    self:RefreshRightInfo(review_cfg[self.select_guide_idx])
     --当前如果处于引导流程中
     local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
     if pre_proce_type == EProceStateType.Guide then
        uiElemsBinder.watchBtn:SetActive(false)
     end
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.watchBtn, self.OnClickWatch)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
end


function M:OnInitGuideItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickGuideItem, item_info)
end

function M:OnUpdateGuideItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local show_type = data.show_type
    elemsBinder.name.text = i18NStr[data.name]
    if data.desc and data.desc ~= "" then
        elemsBinder.descGo:SetActive(true)
        elemsBinder.desc.text = i18NStr[data.desc]
    else
        elemsBinder.descGo:SetActive(false)
    end

    elemsBinder.icon1:SetActive( show_type == 1)
    elemsBinder.icon2:SetActive(show_type == 2)
    elemsBinder.bg:SetActive(show_type == 1)
    elemsBinder.bg2:SetActive(show_type == 2)
    local num_spr = show_type == 1 and "blue_" or "gold_"
    elemsBinder.num.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GuideProcessReview",num_spr..data.num)
    elemsBinder.select:SetActive(false)
    elemsBinder.select2:SetActive(false)
    local select_go = elemsBinder.select
    if show_type == 2 then
        select_go = elemsBinder.select2
    end
    select_go:SetActive(data_idx == self.select_guide_idx)
    if show_type == 2 then
        elemsBinder.name.color = selectColor
        elemsBinder.desc.color = selectColor
    else
        elemsBinder.name.color = normalColor
        elemsBinder.desc.color = normalColor
    end
end

function M:OnClickGuideItem(go,item_info)
    local data_idx = item_info.data_idx
    local data = item_info.data
    self.select_guide_idx = data_idx
    self.guide_list_view:ReloadDatas()
    self:RefreshRightInfo(data)
end

function M:RefreshRightInfo(data)
    if data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    local poster = self.uiResLoaderCmptCache:LoadAtlasSpr("GuideProcessReview",data.poster)
    uiElemsBinder.poster.sprite = poster
    uiElemsBinder.chapterName.text = i18NStr[data.name]
    uiElemsBinder.chapterDesc.text = i18NStr[data.info or ""]
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    CommonHelper.GameFlowLog("homepage3_help_tutorial_close_click")
end

function M:OnClickWatch()

    local config = review_cfg[self.select_guide_idx]
    if config == nil then
        return
    end
    CommonHelper.GameFlowLog("homepage3_help_tutorial_view_click",config.log)
    local tip = i18NStr.guide_new_tip_auto
    UIHelper.ShowView(UIViewDef.CommonConfirm, tip, function()
        GameHelper.StopHallBGMTimer() --停止播放背景音乐的时候默认停止大厅bgm的循环
        --开启
        self.guideModel:SetIsReview(true,true)
        self.guideModel:SetGuideConfigEx(4,1)
        self.guideModel:SkipToStage(config.stage)
        self.guideModel:ResetStageStep()
        self.guideModel:StartGuide()
        CommonHelper.GameFlowLog("homepage3_help_tutorial_view_continuous_yes_click")
    end,function()
        GameHelper.StopHallBGMTimer() --停止播放背景音乐的时候默认停止大厅bgm的循环
        --不开启
        self.guideModel:SetIsReview(true,false)
        self.guideModel:SetGuideConfigEx(4,1)
        self.guideModel:SkipToStage(config.stage)
        self.guideModel:ResetStageStep()
        self.guideModel:StartGuide()
        CommonHelper.GameFlowLog("homepage3_help_tutorial_view_continuous_no_click")
    end,function()
        CommonHelper.GameFlowLog("homepage3_help_tutorial_view_continuous_close_click")
    end,i18NStr.guide_new_tip_auto_yes,i18NStr.guide_new_tip_auto_no)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.watchTxt.text = i18NStr.PLOT_VIEW
    uiElemsBinder.titleTxt.text = i18NStr.SETTINGS_TUTORIAL
end

return M
