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
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class NewbieAreaLearningViewBinder
---@field subTitle UnityEngine.UI.Text
---@field contentImg UnityEngine.UI.Image
---@field dialogue UnityEngine.GameObject
---@field content UnityEngine.UI.Text
---@field skip UnityEngine.GameObject
---@field detail UnityEngine.GameObject
---@field detailList UnityEngine.GameObject
---@field detail_content UnityEngine.RectTransform
---@field detailItem UnityEngine.GameObject
function M:OnBindVariable()
    ---@type NewbieAreaLearningViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type NewbieAreaModel
    self.newbieAreaModel = GameModules.ModelMgr:GetModel(EModelType.NewbieAreaModel)
    ---@type NewbieAreaConfigItem[]
    self.chapterConfig = nil;
    ---@type SimpleListView
    self.item_list_view = SimpleListView.new(self.uiElemsBinder.detail_content, self.uiElemsBinder.detailItem, self.OnInitItem, self.OnUpdateItem, self)
    self.words_list_view = SimpleListView.new(self.uiElemsBinder.keyWords.transform, self.uiElemsBinder.keyItem, self.OnInitKeyItem, self.OnUpdateKeyItem, self)
    self.timerTable = TimerTable.new()
end

function M:OnShow(chapter,guideConfig,isShowSelfBg)
    self.curChapter = chapter
    self.curGuideConfig = guideConfig
    self.isShowSelfBg = isShowSelfBg;
    self.curStep = 1;
    self.curIndex = 0;
    self.chapterConfig =self.newbieAreaModel:GetChapterConfig(self.curChapter)
    self.totalProgress = self:CalTotalProgress();
    self.allChapterList = self.newbieAreaModel:GetAllChapterList(self.curChapter);
    table.insert(self.allChapterList, {step=999,id=-1})--插入直接退出
    self.uiElemsBinder.guidebutton:SetActive(self.curGuideConfig~=nil)
    self:NextStep();
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandleSafe(self,item_info.itemGo, self.OnClickItem,item_info)
end

function M:OnClickItem(go,item_info)
    ---@type NewbieAreaConfigItem
    local config = item_info.data;
    if config.step == 999 then
        self:Close();
    else
        self.curStep = config.step;
        self.curIndex = config.innerIndex-1;
        self:NextStep();
        self.item_list_view:UpdateListData(self.allChapterList);
    end
end

---@param data NewbieAreaConfigItem
function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data.step == 1 then
        elemsBinder.text.text = i18NStr[data.sub_desc];
    elseif data.step == 2 then
        elemsBinder.text.text = i18NStr.PPT_practice;
    elseif data.step == 999 then
        elemsBinder.text.text = i18NStr.PPT_quit;
    else
        elemsBinder.text.text = i18NStr.PPT_term;
    end
    elemsBinder.select:SetActive(false)
    elemsBinder.doneIcon:SetActive(false)
    elemsBinder.todoIcon:SetActive(false)
    elemsBinder.closeIcon:SetActive(false)
    if data.step == 999 then
        elemsBinder.closeIcon:SetActive(true)
        elemsBinder.text.color = Color.New(217/255, 108/255, 108/255)
    else
        --if data.step <= self.curStep then
        --    if data.step < self.curStep then
        --        elemsBinder.doneIcon:SetActive(true)
        --        elemsBinder.text.color = Color.New(145/255, 217/255, 108/255)
        --    else
        --        if data.innerIndex <= self.curIndex then
        --            elemsBinder.doneIcon:SetActive(true)
        --            elemsBinder.text.color = Color.New(145/255, 217/255, 108/255)
        --        else
        --            elemsBinder.todoIcon:SetActive(true)
        --            elemsBinder.text.color = Color.New(255/255, 255/255, 255/255)
        --        end
        --    end
        --else
        --    elemsBinder.todoIcon:SetActive(true)
        --    elemsBinder.text.color = Color.New(255/255, 255/255, 255/255)
        --end
        if data.step <= 1 then
            elemsBinder.todoIcon:SetActive(true)
            elemsBinder.text.color = Color.New(108/255, 157/255, 196/255)
        else
            elemsBinder.doneIcon:SetActive(true)
            elemsBinder.text.color = Color.New(145/255, 217/255, 108/255)
        end
    end

    ---@type NewbieAreaConfigItem
    local curStepData;
    if self.curStep == 1 then
        curStepData = self.newbieAreaModel:GetCurStepConfig(self.curChapter,self.curStep,self.curIndex);
    else
        curStepData = self.newbieAreaModel:GetCurStepConfig(self.curChapter,self.curStep,1);
    end
    if curStepData and curStepData.id == data.id then
        elemsBinder.text.color = Color.New(255/255, 255/255, 255/255)
        elemsBinder.select:SetActive(true)
    end
end

function M:OnInitKeyItem(item_info)
    UITools.AddSelfClickHandleSafe(self,item_info.itemGo, self.OnClickKeyWord,item_info)
end

function M:OnUpdateKeyItem(item_info,data)
    item_info.elemsBinder.text.text = i18NStr["study_lexicon_title_dictionary_"..data];
end

function M:OnClickKeyWord(go,item_info)
    local val = tonumber(item_info.data);
    if val == 91 then
        UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.PointCalculate)
        return;
    end
    UIHelper.ShowView(UIViewDef.MahjongGlossary,val);
end

function M:NextStep()
    local stepConfig = self.chapterConfig[self.curStep]
    if stepConfig == nil then
        return
    end
    if #stepConfig <= self.curIndex then--下一阶段
        self.curStep = self.curStep + 1;
        if self.curStep > #self.chapterConfig then--结束教学
            return;
        else
            self.curIndex = 0;
        end
    end
    self.curIndex = self.curIndex + 1
    self.uiElemsBinder.redobutton:SetActive(false)
    self.uiElemsBinder.guidebutton:SetActive(false)
    self.uiElemsBinder.restartbutton:SetActive(false)
    if self.curStep == 1 then
        self:DrawStep1();
    elseif self.curStep == 2 then
        self:OnClickCloseDetail();
        self:PlayTransfer();
        self.timerTable:Append(function()
            self:DrawStep2();
        end,1.5,1);
    else
        self.uiElemsBinder.redobutton:SetActive(true)
        self.uiElemsBinder.restartbutton:SetActive(true)
        self.uiElemsBinder.guidebutton:SetActive(self.curGuideConfig~=nil)
        self:DrawStep3();
    end
    self:RefreshProgress();
end

function M:ShowStoryContent(content)
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
    self.cur_play_content = content;
    self.play_story_cor = coroutine.start(self.PrintStoryContent, self, content)
end

function M:StopPrintStory()
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
    self.uiElemsBinder.content.text = self.cur_play_content
end

--打字机效果
function M:PrintStoryContent(content)
    local tb = {}
    for char in string.gmatch(content,"[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb,char)
    end
    self.can_play_next = false
    local str = ""
    for k,v in pairs(tb) do
        str = str..v
        self.uiElemsBinder.content.text = str
        coroutine.wait(0.01)
    end
    self.can_play_next = true
end

function M:CalTotalProgress()
    local total = 0;
    for step, v in pairs(self.chapterConfig) do
        if step == 2 then
            total = total + 1;
        else
            total = total + #v;
        end
    end
    return total;
end

function M:RefreshProgress()
    local current = 0;
    for i = self.curStep,1,-1 do
        if i == self.curStep then
            if i == 2 then
                current = current + 1;
            else
                current = current + self.curIndex;
            end
        else
            if i == 2 then
                current = current + 1;
            else
                current = current + #self.chapterConfig[i];
            end
        end
    end
    local progress = current/self.totalProgress;
    self.uiElemsBinder.progressSlider.value = progress;
    self.uiElemsBinder.progress.text = string.format("%s/%s",current,self.totalProgress);
    CommonHelper.GameFlowLog("newby_main_mahjong_tab1_content",current,self.curChapter);
end

function M:DrawStep1()
    ---@type NewbieAreaConfigItem
    local subStepConfig = self.chapterConfig[self.curStep][self.curIndex];
    self.uiElemsBinder.contentImg.gameObject:SetActive(true)
    self.uiElemsBinder.transfer:SetActive(false)
    self.uiElemsBinder.keyWords:SetActive(false)
    self.uiElemsBinder.dialogue:SetActive(true)
    --self.uiElemsBinder.content.text = i18NStr[subStepConfig.main_desc];
    self:ShowStoryContent(i18NStr[subStepConfig.main_desc]);
    self.uiElemsBinder.subTitle.text = i18NStr[subStepConfig.sub_desc];
    self.uiElemsBinder.contentImg.sprite = LocalizationUtil.LoadSingleLanSprite(subStepConfig.show_param,"GuideImgs",self.uiResLoaderCmptCache)
    self.uiElemsBinder.contentImg:SetNativeSize();
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.dialogueRect);
    self.uiElemsBinder.dragObj:SetActive(true);
    self:CheckArrow();
    self.uiElemsBinder.contentRootAnimator:Play("ContentRoot_open",0,0)
end

function M:PlayTransfer()
    self.uiElemsBinder.subTitle.text = "";
    self:CheckArrow();
    self.uiElemsBinder.transfer:SetActive(true);
    self.uiElemsBinder.dialogue:SetActive(true)
    self.uiElemsBinder.contentImg.gameObject:SetActive(false)
    self.uiElemsBinder.keyWords:SetActive(false)
    --self.uiElemsBinder.content.text = i18NStr.newcomer_Mahjong_ppt_review_text;
    self:ShowStoryContent(i18NStr.newcomer_Mahjong_ppt_review_text);
end

function M:DrawStep2()
    self.uiElemsBinder.subTitle.text = "";
    self:CheckArrow();
    self.uiElemsBinder.transfer:SetActive(false);
    self.uiElemsBinder.dragObj:SetActive(false);
    local stepConfig = self.chapterConfig[self.curStep]--答题强制设为最后一题
    self.curIndex = #stepConfig;
    UIHelper.ShowView(UIViewDef.NewCaptainQuestion, self.curChapter,1,nil,UIViewDef.NewbieAreaLearning)
end

function M:DrawStep3()
    self:CheckArrow();
    self.uiElemsBinder.transfer:SetActive(false);
    self.uiElemsBinder.dragObj:SetActive(false);
    self.uiElemsBinder.contentImg.gameObject:SetActive(false)
    self.uiElemsBinder.keyWords:SetActive(true)
    self.uiElemsBinder.dialogue:SetActive(true)
    --self.uiElemsBinder.content.text = i18NStr.newcomer_Mahjong_ppt_end_text;
    self:ShowStoryContent(i18NStr.newcomer_Mahjong_ppt_end_text);
    self.uiElemsBinder.subTitle.text = i18NStr.newcomer_Mahjong_ppt_end;
    ---@type NewbieAreaConfigItem
    local subStepConfig = self.chapterConfig[self.curStep][self.curIndex];
    local list =  string.split(subStepConfig.show_param,',')
    self.words_list_view:UpdateListData(list);
end

function M:CheckArrow()
    self.uiElemsBinder.leftbutton:SetActive(false)
    self.uiElemsBinder.rightbutton:SetActive(false)
    local stepConfig = self.chapterConfig[self.curStep]
    if self.curStep == 1 then
        if self.curIndex <= 1 then
            self.uiElemsBinder.rightbutton:SetActive(true)
        elseif self.curIndex >= #stepConfig then
            self.uiElemsBinder.leftbutton:SetActive(true)
            self.uiElemsBinder.rightbutton:SetActive(true)
        else
            self.uiElemsBinder.leftbutton:SetActive(true)
            self.uiElemsBinder.rightbutton:SetActive(true)
        end
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfOnDrag(self, self.uiElemsBinder.dragObj, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.skip, self.OnClickSKip)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.detail, self.OnClickDetail)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.restartbutton, self.OnRestartbutton)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.redobutton, self.OnClickRedobutton)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.guidebutton, self.OnClickGuidebutton)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.leftbutton, self.OnClickLeft)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.rightbutton, self.OnClickRight)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.closeDetail, self.OnClickCloseDetail)
    UITools.AddSelfClickHandleSafe(self,self.uiElemsBinder.scroll_View, self.OnClickScroll)

    Event.AddSelfListener(self,InternalEvt.newerChapterQuestionClose,self.NextStep)
end

function M:OnRestartbutton()
    self.curStep = 1;
    self.curIndex = 0;
    self:NextStep();
end

function M:OnClickRedobutton()
    self.curStep = 2;
    self.curIndex = 0;
    self:NextStep();
end

function M:OnClickGuidebutton()
    local config = self.curGuideConfig
    if config == nil then
        return
    end
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    GameHelper.StopHallBGMTimer() --停止播放背景音乐的时候默认停止大厅bgm的循环
    --不开启
    self.guideModel:SetIsReview(true,false,true,self.isShowSelfBg)
    self.guideModel:SetGuideConfigEx(4,1)
    self.guideModel:SkipToStage(config.stage)
    self.guideModel:ResetStageStep()
    self.guideModel:StartGuide()
end

function M:OnClickSKip()
    if self.curStep == 3 then
        self:Close();
    else
        self.curStep = 3;
        self.curIndex = 0;
        self:NextStep();
    end

end

function M:OnClickDetail()
    self:ShowDetail();
end

function M:OnClickLeft()
    if self.curIndex <= 1 then
        return;
    end
    self.curIndex = self.curIndex - 2;
    self:NextStep();
end

function M:OnClickRight()
    self:NextStep();
end

function M:OnBeginDrag( eventData )

end

function M:OnDrag(eventData )
    -- body
end

function M:OnEndDrag(eventData )
    if eventData.position.x > eventData.pressPosition.x then--右
        self:OnClickLeft();
    else
        self:OnClickRight();
    end
end

function M:OnClickCloseDetail()
    self.uiElemsBinder.detailList:SetActive(false);
end

function M:OnClickScroll()
    self:StopPrintStory();
end

function M:ShowDetail()
    if self.uiElemsBinder.detailList.activeSelf then
        self.uiElemsBinder.detailList:SetActive(false);
        return;
    end
    self.uiElemsBinder.detailList:SetActive(true);
    self.item_list_view:UpdateListData(self.allChapterList);
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    CommonHelper.SetTaskViewAction(EnumDefine.TaskActionServer["ViewNewAreaChapter"..self.curChapter])
    self.timerTable:Clear();
    if self.play_story_cor ~= nil then
        coroutine.stop(self.play_story_cor)
        self.play_story_cor = nil
    end
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear();
        self.timerTable = nil
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
