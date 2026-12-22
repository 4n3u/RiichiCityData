
local M = class()
local DOTween = csharp.DOTween
local TimerTable = require "Common/TimerTable"
local DoraState = {
    Primary = 0,
    Middle  = 1
}


function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.lobbyModel           = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    self.doraEle              = nil
    self.itemEles             = {}
    self.select_idx           = 1
    self.pre_select_go        = nil
    self.user_data            = nil
    self.dora_idx             = 1
    self.timerTable           = TimerTable.new()
    self.data                 = {}
    self.cur_dora_state       = DoraState.Primary
    self.jumpPosList          = {}
    self:InitEvent()
    self:Init()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.doraEle = CommonHelper.GetUIElemBinder(elemsBinder.doraGo)
end

function M:Refresh(data,sub_idx)
    self.data = data
    local user_data = data.user
    self.user_data =  user_data
    local module_idx = user_data.moduleID
    local module_prgs = user_data.moduleProgressList
    --设置dora位置
    local dora_s = DoraState.Primary
    local last_module_idx = self.mahjongStudyModel:GetLastUnLockModuleId()
    if last_module_idx >= 4 then
        dora_s =DoraState.Middle
    end
    self:SetDora(last_module_idx,dora_s)
    self.select_idx = last_module_idx
    if sub_idx then
        self.select_idx = sub_idx;
    end
    --刷新各个模块的进度信息
    for idx,ele in pairs(self.itemEles or {}) do
        local data = module_prgs[idx]
        self:RefreshItem(idx,data)
    end
    self:RefreshItemInfo()
    self:SetSelectItem(self.select_idx)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    local items = elemsBinder.items
    for idx,go in pairs(items or {} ) do
        local ele = CommonHelper.GetUIElemBinder(go)
        UITools.AddSelfClickHandle(self,go, self.OnClickItem,idx)
        table.insert(self.itemEles,ele)
    end
    UITools.AddSelfClickHandle(self, elemsBinder.knowBtn, self.OnClickKnow)
    UITools.AddSelfClickHandle(self, elemsBinder.goBtn, self.OnClickGo)
    UITools.AddSelfClickHandle(self, elemsBinder.notOpenBtn, self.OnClickNotOpen)
    UITools.AddSelfClickHandle(self, elemsBinder.awardBtn, self.OnClickAward)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:OnClickItem(_,idx)
    if self.pre_select_go then
        self.pre_select_go:SetActive(false)
    end
    local elemsBinder = self.elemsBinder
    local ele = self.itemEles[idx]
    local pos = ele.icon.transform.position
    local module_prgs = self.user_data.moduleProgressList
    local module_data = module_prgs[idx]

    if not module_data.unlock then
        pos.y = pos.y + 0.4
        elemsBinder.tipNode:SetActive(false)
        elemsBinder.tipNode:SetActive(true)
        elemsBinder.tipNode.transform.position = pos
        elemsBinder.tipNode.transform.parent = ele.go.transform
        local module_name = i18NStr["ai_study_academy_exercise_module"..(idx -1)]
        local bef_model_data = module_prgs[idx - 1]
        local val = bef_model_data and bef_model_data.nextPoint or 0
        elemsBinder.tipTxt.text = string.format(i18NStr.ai_study_academy_exercise_locked_toast,module_name,val)
        ele.arrow:SetActive(false)
    else
        elemsBinder.tipNode:SetActive(false)
        ele.arrow:SetActive(true)
    end
    ele.selectFrame:SetActive(true)
    self.pre_select_go = ele.selectFrame
    
    if self.dora_idx == idx then
        ele.arrow.transform.localPosition = Vector3.New(11,364,0)
    else
        ele.arrow.transform.localPosition = Vector3.New(11,189,0)
    end

    self.select_idx = idx
    self:RefreshItemInfo()
    -- self.mahjongStudyModel:SetCacheIndependentChapterIdx(self.my_user_id,idx)
end

--选中某个item
function M:SetSelectItem(itemIdx)
    local elemsBinder = self.elemsBinder
    self:OnClickItem(nil,itemIdx)
    local offset = 0
    if itemIdx >= 3 then
        offset = itemIdx / #elemsBinder.items 
    else
        offset = (itemIdx - 1) / #elemsBinder.items 
    end
    elemsBinder.scrollView.horizontalNormalizedPosition = offset
end

function M:ScrollTo(itemIdx)
    local elemsBinder = self.elemsBinder
    local offset = 0
    if itemIdx >= 3 then
        offset = itemIdx / #elemsBinder.items 
    else
        offset = (itemIdx - 1) / #elemsBinder.items 
    end
    elemsBinder.scrollView.horizontalNormalizedPosition = offset 
end

function M:OnClickKnow(go)

end

function M:OnClickGo()
    --是否在匹配中
    local is_contest_matching = self.lobbyModel:IsMahjongStudyMatch()
    if is_contest_matching then
        CommonHelper.ShowTips(i18NStr.ai_study_academy_pk_matching)
        return
    end

    local data = self.data
    local unfinish_data = data.unfinishedPractice
    local has_continue = false
    if unfinish_data == nil then
        return
    end
    if unfinish_data.practiceID ~= "" then
        has_continue = true
    end
    local module_prgs = self.user_data.moduleProgressList
    local module_data = module_prgs[self.select_idx]
    local select_idx = self.select_idx
    CommonHelper.GameFlowLog("study_academy_start")
    CommonHelper.GameFlowLog("study_academy_start",module_data.moduleID)
    if has_continue then
        local continue_idx = unfinish_data.type
        local msg = i18NStr.ai_study_academy_popup_ctn
        local m_id = unfinish_data.moduleID or 1
        local module_name = i18NStr["ai_study_academy_exercise_module"..m_id]
        local times = math.min(unfinish_data.answerTimes,unfinish_data.questionNum)
        msg = string.format(msg,module_name,times,unfinish_data.questionNum)
        UIHelper.ShowView(UIViewDef.CommonConfirm, msg, function ()
            --继续
            UIHelper.ShowView(UIViewDef.MahjongStudyQA,false,true,nil,unfinish_data.practiceID)
        end,function ()
            self.mahjongStudyModel:mjPracticeEnd(unfinish_data.practiceID,module_data.moduleID)
        end)
        return
    else
        UIHelper.ShowView(UIViewDef.MahjongStudyQA,false,false,module_data.moduleID)
    end
end

function M:OnClickNotOpen()
    CommonHelper.ShowTips(i18NStr.ai_study_academy_exercise_locked)
    local data = self.data
    local module_prgs = self.user_data.moduleProgressList
    local module_data = module_prgs[self.select_idx]
    if module_data == nil then
        return
    end
    CommonHelper.GameFlowLog("study_academy_lock",module_data.moduleID)
end

function M:RefreshItem(idx,data)
    local ele = self.itemEles[idx]
    ele.locked:SetActive(false)
    ele.selectFrame:SetActive(false)
    ele.arrow:SetActive(false)
    local cur_pro = data.points / data.maxPoints
    local is_unlock = data.unlock
    ele.fill.fillAmount = cur_pro
    ele.locked:SetActive(not is_unlock)
    ele.progressNode:SetActive(is_unlock)
    ele.mask:SetActive(not is_unlock)
    ele.progressTxt.text = string.format(i18NStr.ai_study_academy_exercise_progress,math.min(data.points,data.maxPoints),data.maxPoints)
end

function M:RefreshItemInfo()

    local user_datas = self.user_data
    if user_datas == nil then
        return
    end
    local elemsBinder = self.elemsBinder
    local idx  = self.select_idx
    elemsBinder.giftNum.text = "1"
    elemsBinder.giftSelect:SetActive(false)
    local chapter_datas = user_datas.moduleProgressList
    local cp_data = chapter_datas[idx]
    local is_unlock = cp_data.unlock
    if not is_unlock then     
        elemsBinder.notOpenBtn:SetActive(true)
        elemsBinder.goBtn:SetActive(false)
        elemsBinder.claimed:SetActive(false)
    else
        elemsBinder.goBtn:SetActive(true)
        elemsBinder.notOpenBtn:SetActive(false)
        elemsBinder.claimed:SetActive(cp_data.isAward)
    end
    local desc = i18NStr["ai_study_academy_exercise_module"..idx.."_text"]
    elemsBinder.contentTxt.text = desc
end


function M:DoraJumpTo(points)
    self.timerTable:Append(function ()
        
        self.elemsBinder.scrollView.enabled = false
        local seq = DOTween.Sequence()
        seq:SetAutoKill(true)
        self.jumpPosList = {}
        for  k,idx in pairs(points or {}) do
            local itemEle = self.itemEles[idx]
            local go = itemEle.doraNode
            local item = {go = go,idx = idx}
            table.insert(self.jumpPosList,item)
        end
        self:JumpNext(1)
    end,1,1)
end

function M:JumpNext(idx)
    local item = self.jumpPosList[idx]
    if item then
        self:ScrollTo(item.idx)
        local doraEle = self.doraEle
        local points = {}
        local end_pos = item.go.position
        local began_pos = doraEle.go.transform.position
        local mpos = Vector3.New((end_pos.x + began_pos.x) / 2,(began_pos.y + end_pos.y)+ 0.2,0)
        table.insert(points,mpos)
        table.insert(points,end_pos)
        doraEle.go.transform:DOPath(points,0.5, csharp.PathType.CatmullRom, csharp.PathMode.Ignore):OnComplete(function()
            if item.idx == 4 then
                doraEle.animator.enabled = true
                doraEle.animator:Play("")
                doraEle.animator:Play("DoraGo_Switch")
                self.cur_dora_state = DoraState.Middle
            end
            self:JumpNext(idx + 1)
        end)

        --检查箭头位置
        if self.select_idx == self.dora_idx then
            local selectEle = self.itemEles[self.select_idx]
            selectEle.arrow.transform.localPosition = Vector3.New(11,189,0)
        end
        self.dora_idx = item.idx
    else
        self.elemsBinder.scrollView.enabled = true
        self.jumpPosList = {}
    end
end

function M:SetDora(idx,state)
    local itemEle = self.itemEles[idx]
    local doraEle = self.doraEle
    doraEle.go:SetActive(true)
    doraEle.animator.enabled = false
    doraEle.go.transform.position = itemEle.doraNode.position
    doraEle.dora1:SetActive(state == DoraState.Primary)
    doraEle.dora2:SetActive(state == DoraState.Middle)
    self.cur_dora_state = state
    self.dora_idx = idx
end

function M:OnClickAward(go)
    local chapter_data = self.user_data.moduleProgressList[self.select_idx]
    if chapter_data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 34012, num = 1}, go.transform.position)
end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil 
     end
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    for k, ele in pairs(self.itemEles or {}) do
        ele.lockedTxt.text = i18NStr.ai_study_academy_exercise_locked
    end
    local elemsBinder = self.elemsBinder
    elemsBinder.notOpenTxt.text = i18NStr.ai_study_academy_exercise_btn_locked
    elemsBinder.tipTxt2.text = i18NStr.ai_study_academy_process_reward

end

return M