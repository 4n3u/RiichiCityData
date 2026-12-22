local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase);
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
--题目样式
local QuestionStyle = {
    None=0,
    Pictrure=1,
    Tile=2,
}

--按钮样式
local ButtonStyle = {
    Verticle=1,
    Horizontal=2,
}

--选项样式
local OptionsStyle = {
    Text=1,
    Tile=2,
    Action=3,
}

local optionPos = {
   [1]={{-0.5,105.3},{-0.5,-142}},
   [2]={{-0.5,-13},{-0.5,-118}},
}
local action_to_sprite_name = {
    [EMjActionType.ActionZuoChi] = "Inning_btn_operate_chi",
    [EMjActionType.ActionZhongChi] = "Inning_btn_operate_chi",
    [EMjActionType.ActionYouChi] = "Inning_btn_operate_chi",

    [EMjActionType.ActionPeng] = "Inning_btn_operate_peng",

    [EMjActionType.ActionMingGang] = "Inning_btn_operate_gang",
    [EMjActionType.ActionBuGang] = "Inning_btn_operate_gang",
    [EMjActionType.ActionAnGang] = "Inning_btn_operate_gang",

    [EMjActionType.ActionChiHu] = "Inning_btn_operate_ronghe",
    [EMjActionType.ActionZiMo] = "Inning_btn_operate_zimo",

    [EMjActionType.ActionLiZhi] = "Inning_btn_operate_lizhi",

    [EMjActionType.ActionPullNorth] = "Inning_btn_operate_babei",
}
function M:ctor( ... )

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.curQuestionProgress = "1_1";
    self.curQuesitionIndex = 1;
    self.curChapterIndex = 1;
    self.curQuestionData = nil;
    ---@type NewCaptainTaskModel
    self.newCaptainTaskModel = GameModules.ModelMgr:GetModel(EModelType.NewCaptainTaskModel);
    ---@type NewbieAreaModel
    self.newbieAreaModel = GameModules.ModelMgr:GetModel(EModelType.NewbieAreaModel);
    self.options_1 = CommonHelper.GetUIElemBinder(self.uiElemsBinder.optionsStyle_1);
    self.options_2 = CommonHelper.GetUIElemBinder(self.uiElemsBinder.optionsStyle_2);

    self.options_1_comp = MultiToggleComp.new(self.options_1.btnList, nil, nil, self.OnOptionsSelect, self,self.OnOptionsSelect)
    self.options_2_comp = MultiToggleComp.new(self.options_2.btnList, nil, nil, self.OnOptionsSelect, self,self.OnOptionsSelect)
    self.optionsBtnBinder_1 = {};
    self.optionsBtnBinder_2 = {};
    for i, v in pairs(self.options_1.btnList) do
        self.optionsBtnBinder_1[i] = CommonHelper.GetUIElemBinder(v);
    end
    for i, v in pairs(self.options_2.btnList) do
        self.optionsBtnBinder_2[i] = CommonHelper.GetUIElemBinder(v);
    end
    self.curSelectOptions = nil;
    self.curSelectCorrect = false;
end

function M:OnShow(chapterIndex,questionIndex,taskData,questionType)
    local strs = string.split(self.curQuestionProgress, "_");
    ---@type TaskProgress
    self.taskData = taskData;
    self.curSelectOptions = nil;
    self.curSelectCorrect = false;
    self.curQuesitionIndex = questionIndex;
    self.curChapterIndex = chapterIndex;
    self.questionType = questionType;
    self.curQuestionData = self:GetQuestionConfig(self.curChapterIndex,self.curQuesitionIndex);
    self.answerRecord = {};--答题记录
    self:NextQuestion(0);
end

function M:GetQuestionConfig(curChapterIndex,curQuesitionIndex)
    if self.questionType == UIViewDef.NewbieAreaLearning then
        return self.newbieAreaModel:GetQuestionConfig(curChapterIndex,curQuesitionIndex)
    else
        return self.newCaptainTaskModel:GetQuestionConfig(curChapterIndex,curQuesitionIndex);
    end
end

function M:GetChapterQuestion(curChapterIndex)
    if self.questionType == UIViewDef.NewbieAreaLearning then
        return self.newbieAreaModel:GetChapterQuestion(curChapterIndex)
    else
        return self.newCaptainTaskModel:GetChapterQuestion(curChapterIndex);
    end
end

function M:ShowTips(isRight)
    self.uiElemsBinder.popup:SetActive(true);
    self.uiElemsBinder.normal:SetActive(false);
    if isRight then
        self.uiElemsBinder.correct:SetActive(true);
        self.uiElemsBinder.wrong:SetActive(false);
        self.uiElemsBinder.tips.text = i18NStr[self.curQuestionData.right_tips];
        self:ShowRightBtn();
    else
        self.uiElemsBinder.correct:SetActive(false);
        self.uiElemsBinder.wrong:SetActive(true);
        self.uiElemsBinder.tips.text = i18NStr.ERR_XXX;
    end
end

function M:CloseTips()
    self.uiElemsBinder.popup:SetActive(false);
    self.uiElemsBinder.correct:SetActive(false);
    self.uiElemsBinder.wrong:SetActive(false);
    self.uiElemsBinder.normal:SetActive(true);
end

function M:OnOptionsSelect(idx, pre_select_idx,isSend)
    if self.curSelectOptions ~= nil and self.curSelectCorrect == true then--已经选出正确答案
        return;
    end
    self:RevertOptions();
    self:CloseTips();
    local binder = self["optionsBtnBinder_"..self.curQuestionData.option_style][idx];
    local frameBg = "center_prizebutton_btn_2_btn_frame_wrong";
    local result_bg = "center_prizebutton_btn_2_btn_icon_wrong";
    binder.frame_result.gameObject:SetActive(true);
    self.answerRecord[self.curQuesitionIndex] = idx;
    if self.curQuestionData.answer ~= idx then--回答错误
        frameBg = "center_prizebutton_btn_2_btn_frame_wrong";
        result_bg = "center_prizebutton_btn_2_btn_icon_wrong";
        self.curSelectCorrect = false;
        self:ShowTips(false);
        SoundManager.Play("newcaptain_error", SoundType.UI)
        binder.animation:Play("Button_Press",0,0);
        CommonHelper.GameFlowLog("activity_newcaptain_quiz_wrong", self.curQuestionData.id);
    else
        frameBg = "center_prizebutton_btn_3_frame_right";
        result_bg = "center_prizebutton_btn_icon_right";
        self.curSelectCorrect = true;
        self:ShowTips(true);
        if self.taskData and isSend ~= false and self.taskData.status ~= EnumDefine.TaskStatus.Received then
            self.newCaptainTaskModel:newerChapterAnswer(self.curChapterIndex-1,self.curQuesitionIndex);
            if self.curQuesitionIndex >= self.taskData.awardTimes then
                CommonHelper.ShowTips(i18NStr.NEWCAPTAIN_QUIZ_TOAST);
            end
        end
        SoundManager.Play("newcaptain_right", SoundType.UI)
        binder.animation:Play("Button_Press",0,0);
    end
    self.curSelectOptions = idx;
    binder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewCaptainQuestion",frameBg);
    binder.frame_result.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewCaptainQuestion",result_bg);
end

function M:NextQuestion(index)
    if index == nil then
        index = 1;
    end
    self.uiElemsBinder.animRoot:Play("NCQP_Refresh",0,0);
    local list = self:GetChapterQuestion(self.curChapterIndex);
    if list ~= nil then
        self.curQuesitionIndex = self.curQuesitionIndex + index;
        if self.curQuesitionIndex > 0 and self.curQuesitionIndex <= #list then
            self.curSelectOptions = nil;
            self.curSelectCorrect = false;
            self.curQuestionData = list[self.curQuesitionIndex];
            self:RefreshQuestion();
        else
            if self.curQuesitionIndex > #list then
                self.curQuesitionIndex = #list;
            else
                self.curQuesitionIndex = 1;
            end
        end
        self:CheckRightAndLeftBtn();
        if self.taskData  ~= nil and self.taskData.times >= self.curQuesitionIndex and self.curQuesitionIndex < self.taskData.awardTimes then
            self:ShowRightBtn();
        end
    end
end

function M:ShowRightBtn()
    local list = self:GetChapterQuestion(self.curChapterIndex);
    if self.curQuesitionIndex < #list then
        self.uiElemsBinder.right:SetActive(true);
    end
end

function M:HideRightBtn()
    self.uiElemsBinder.right:SetActive(true);
end

function M:CheckRightAndLeftBtn()
    local list = self:GetChapterQuestion(self.curChapterIndex);
    if self.questionType == UIViewDef.NewbieAreaLearning then
        if #list == 1 then
            self.uiElemsBinder.left:SetActive(false);
            self.uiElemsBinder.right:SetActive(false);
        elseif self.curQuesitionIndex >= #list then
            self.uiElemsBinder.right:SetActive(false);
            self.uiElemsBinder.left:SetActive(true);
        elseif self.curQuesitionIndex <= 1 then
            self.uiElemsBinder.left:SetActive(false);
            self.uiElemsBinder.right:SetActive(true);
        else
            self.uiElemsBinder.left:SetActive(true);
            self.uiElemsBinder.right:SetActive(true);
        end
    else
        if self.curQuesitionIndex >= #list then
            self.uiElemsBinder.right:SetActive(false);
            self.uiElemsBinder.left:SetActive(true);
        elseif self.curQuesitionIndex <= 1 then
            self.uiElemsBinder.left:SetActive(false);
            self.uiElemsBinder.right:SetActive(false);
        else
            self.uiElemsBinder.left:SetActive(true);
            self.uiElemsBinder.right:SetActive(false);
        end
    end

end

function M:RevertOptions()
    local btnListBinder = self["optionsBtnBinder_"..self.curQuestionData.option_style];
    local btnList = self["options_"..self.curQuestionData.option_style].btnList;
    for i, v in pairs(btnListBinder) do
        local option = self.curQuestionData.options[i];
        if option ~= nil then
            btnList[i]:SetActive(true);
            v.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewCaptainQuestion","center_prizebutton_btn_3_frame");
            v.frame_result.gameObject:SetActive(false)
        else
            btnList[i]:SetActive(false);
        end
    end
end

function M:RefreshQuestion()
    if self.using_hand_cards ~= nil then
        UIHelper.RecycleObj(self.cache_hand_cards, self.using_hand_cards)
        UIHelper.RecycleObj(self.cache_hand_space, self.using_hand_space)
        UIHelper.HideLeftObjByCache(self.cache_hand_cards)
        UIHelper.HideLeftObjByCache(self.cache_hand_space)
    end

    self:CloseTips();
    local main_desc = i18NStr[self.curQuestionData.main_desc];
    local sub_desc = i18NStr[self.curQuestionData.sub_desc];
    self.uiElemsBinder.mainDesc.text = main_desc;
    self.uiElemsBinder.subDesc.text = sub_desc;
    for i, v in pairs(QuestionStyle) do
        if self.uiElemsBinder["style_"..v] then
            self.uiElemsBinder["style_"..v]:SetActive(false);
        end
    end
    for i, v in pairs(ButtonStyle) do
        if self.uiElemsBinder["optionsStyle_"..v] then
            self.uiElemsBinder["optionsStyle_"..v]:SetActive(false);
        end
    end
    if self.uiElemsBinder["style_"..self.curQuestionData.style] then
        self.uiElemsBinder["style_"..self.curQuestionData.style]:SetActive(true);
    end
    if self.uiElemsBinder["optionsStyle_"..self.curQuestionData.option_style] then
        self.uiElemsBinder["optionsStyle_"..self.curQuestionData.option_style]:SetActive(true);
    end
    --选项处理
    local btnListBinder = self["optionsBtnBinder_"..self.curQuestionData.option_style];
    local btnList = self["options_"..self.curQuestionData.option_style].btnList;
    for i, v in pairs(btnListBinder) do
        local option = self.curQuestionData.options[i];
        if option ~= nil then
            btnList[i]:SetActive(true);
            v.content.gameObject:SetActive(option.type == OptionsStyle.Text);
            v.action.gameObject:SetActive(option.type == OptionsStyle.Action);
            v.cardBg:SetActive(option.type == OptionsStyle.Tile);
            v.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewCaptainQuestion","center_prizebutton_btn_3_frame");
            v.frame_result.gameObject:SetActive(false)
            if option.type == OptionsStyle.Text then
                v.content.text = i18NStr[option.content];
            elseif option.type == OptionsStyle.Tile then
                local flag = GameHelper.ConvertSimpleNameToFlag(option.content);
                UIHelper.ShowCardFlag(v.cardBg, flag, self.uiResLoaderCmptCache);
            elseif option.type == OptionsStyle.Action then
                v.action.sprite =  LocalizationUtil.GetLanSprite(action_to_sprite_name[EMjActionType[option.content]],"RoomBtns_40001")
                v.action:SetNativeSize();
            end
        else
            btnList[i]:SetActive(false);
        end
    end
    local optionsPos = optionPos[self.curQuestionData.option_style];
    --题目处理
    if self.curQuestionData.style == QuestionStyle.Pictrure then
        if self.curQuestionData.picture_language == 1 then
            self.uiElemsBinder.questionImg.sprite = LocalizationUtil.GetLanSprite(self.curQuestionData.show_param,"NewCaptainQuestion",self.uiResLoaderCmptCache) --self.uiResLoaderCmptCache:LoadAtlasSpr("NewCaptainQuestion", self.curQuestionData.show_param);
        else
            self.uiElemsBinder.questionImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewCaptainQuestion", self.curQuestionData.show_param);
        end

        self.uiElemsBinder.questionImg:SetNativeSize();
        optionsPos = optionsPos[2];
    elseif self.curQuestionData.style == QuestionStyle.Tile then
        local flagStr = string.split(self.curQuestionData.show_param, ",");
        for i, v in ipairs(flagStr) do
            local flag = GameHelper.ConvertSimpleNameToFlag(v);
            self:ShowHandCard(self.uiElemsBinder, i, flag);
        end
        optionsPos = optionsPos[2];
    else
        optionsPos = optionsPos[1];
    end
    if self.uiElemsBinder["optionsStyle_"..self.curQuestionData.option_style] then
        self.uiElemsBinder["optionsStyle_"..self.curQuestionData.option_style].transform.localPosition = Vector3(optionsPos[1], optionsPos[2], 0);
    end
    if self.taskData ~= nil and self.taskData.status ~= EnumDefine.TaskStatus.Received then
        if self.taskData.times >= self.curQuesitionIndex then
            self:OnOptionsSelect(self.curQuestionData.answer,0,false);
        end
    elseif self.taskData == nil and self.answerRecord[self.curQuesitionIndex] ~= nil then--显示上一次答题的记录
        self:OnOptionsSelect(self.answerRecord[self.curQuesitionIndex],0,false);
    end
    local list = self:GetChapterQuestion(self.curChapterIndex);
    self.uiElemsBinder.progressVal.text = self.curQuesitionIndex.."/"..#list;
end

function M:ShowHandCard(uiElemsBinder, idx, flag)
    local cardGo, cache_tab, using_tab = UIHelper.GetChildObjByCache(uiElemsBinder.handsRoot, uiElemsBinder.cardBg, idx, self.cache_hand_cards, self.using_hand_cards)
    local elemsBinder = UIHelper.ShowCardFlag(cardGo, flag, self.uiResLoaderCmptCache)
    if self.cache_hand_cards == nil then
        self.cache_hand_cards = cache_tab
        self.using_hand_cards = using_tab
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.right, self.OnRight)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.left, self.OnLeft)
end

function M:OnRight()
    self:NextQuestion(1);
end

function M:OnLeft()
    self:NextQuestion(-1);
end

function M:OnClickClose()
    self:Close();
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    Event.Brocast(InternalEvt.newerChapterQuestionClose)
    if self.using_hand_cards ~= nil then
        self.cache_hand_cards = nil
        self.cache_hand_space = nil
    end
end

--界面销毁
function M:OnDestroy()

end

return M;