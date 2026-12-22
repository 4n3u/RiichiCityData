
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local TimerTable      = require "Common/TimerTable"
local UIListView      = require "UIView/Common/UIListView"
local M               = class()


local tab_clolors = {
    Color.New(255/255, 255/255, 255/255, 1),
    Color.New(209/255, 225/255, 246/255, 1),
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.rank_list_view       = nil
    self.is_active            = false
    self.data                 = nil
    self.multi_tab            = nil
    self.tab_idx              = 1
    self.rank_eles            = {}
    self.is_undoQuestion      = false
    self.cache_rank_icons     = {}
    self.cache_rank_bgs       = {}
    self.next_refresh_info    = false
    self.req_rank_flag        = false
    self.undoLeft             = 0
    self.undoTotal            = 0
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
   
    local elemsBinder   = self.elemsBinder
    self.multi_tab      = MultiToggleComp.new(elemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self) 
    self.rank_list_view = UIListView.new(elemsBinder.rankListView, self.OnInitRankItem,self.OnUpdateRankItem, self)
    for k,go in pairs(elemsBinder.ranks or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.rank_eles,ele)
    end
    self.req_rank_flag = false
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.pxTipBtn, self.OnClickPxTip)
    UITools.AddSelfClickHandle(self, elemsBinder.reviewBtn, self.OnClickReview)
    UITools.AddSelfClickHandle(self, elemsBinder.challengeBtn, self.OnClickChallenge)
    UITools.AddSelfClickHandle(self, elemsBinder.calculatorBtn, self.OnClickCalculator)
    UITools.AddSelfClickHandle(self, elemsBinder.freePracticeBtn, self.OnClickFreePractice)

    for k,ele in pairs(self.rank_eles or {}) do
       UITools.AddSelfClickHandle(self, ele.head.gameObject, self.OnClickRankItem,k)
    end

    UITools.AddSelfClickHandle(self, elemsBinder.head.gameObject, self.OnClickSelfInfo)

    Event.AddSelfListener(self, NetEvt.mjEffectHome, self.OnMjEffectHome)
    Event.AddSelfListener(self, NetEvt.mjEffectDailyRank,self.OnMjEffectDailyRank)
    Event.AddSelfListener(self, NetEvt.mjEffectDailyReview, self.OnMjEffectDailyReview)
    Event.AddSelfListener(self, NetEvt.mjEffectPracticeEnd,self.OnMjEffectPracticeEnd)
    Event.AddSelfListener(self, NetEvt.mjEffectDailyEnd,self.OnMjEffectDailyEnd)
    Event.AddSelfListener(self, InternalEvt.mahjong_px_qa_end,self.OnMahjongPxQaEnd)


    
    
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnTabChange(idx,pre_idx)
    local elemsBinder = self.elemsBinder
    elemsBinder.toDayNode:SetActive(idx == 1)
    elemsBinder.yDayNode:SetActive(idx == 2)
    self.tab_idx = idx
    if idx == 2 then
        --请求数据
        if self.req_rank_flag == false then
            self.mahjongStudyModel:mjEffectDailyRank(1)
        else
            local yesterday_rank_data = self.mahjongStudyModel:GetYesterDataRankData()
            if yesterday_rank_data == nil then
                return
            end
            self:RefreshMyRankData(yesterday_rank_data.userSelf,true) 
        end
    else
        if self.next_refresh_info then
            self.mahjongStudyModel:mjEffectHome()
            self.next_refresh_info = false
        else
        local page_data = self.mahjongStudyModel:GetPaiXiaoPageData()
            if page_data == nil then
                return
            end
            self:RefreshMyRankData(page_data.userSelf) 
        end
    end
end

function M:OnClickPxTip()
    UIHelper.ShowView(UIViewDef.CommonDes, "ai_study_efficiency_rule_title_3", "ai_study_efficiency_rule_text_3")
end

function M:OnClickReview()
    self.mahjongStudyModel:mjEffectDailyReview()
end

function M:OnClickChallenge()
    Event.Brocast(InternalEvt.cancelAllMatch)
    UIHelper.ShowView(UIViewDef.MahjongStudyQA,false,false,0,0,0,false,false,false,false,true)
end

function M:OnClickCalculator()
    UIHelper.ShowView(UIViewDef.MahjongStudyPxCal)
end

function M:OnClickRankItem(go,idx)
    local yesterday_rank_data = self.mahjongStudyModel:GetYesterDataRankData()
    if yesterday_rank_data == nil then
        return
    end
    local rank_data = yesterday_rank_data.items[idx]
    if rank_data then
        local userId = rank_data.userID
        UIHelper.ShowView(UIViewDef.PersonalPopup, userId)
    end
end

function M:OnClickSelfInfo()
    local userId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    UIHelper.ShowView(UIViewDef.PersonalPopup, userId)
end

function M:OnClickFreePractice()
    --自由练习
    if self.is_undoQuestion then
        
        local msg = string.format(i18NStr.ai_study_academy_popup_ctn,i18NStr.ai_study_efficiency_practice,self.undoTotal - self.undoLeft,self.undoTotal)
        UIHelper.ShowView(UIViewDef.CommonConfirm, msg, function ()
            --继续
            UIHelper.ShowView(UIViewDef.MahjongStudyQA,false,true,0,0,0,false,false,false,true)

        end,function ()
            UIHelper.ShowView(UIViewDef.MahjongStudyPxSet,function ()
                UIHelper.ShowView(UIViewDef.MahjongStudyQA,false,false,0,0,0,false,false,false,true)
            end)
        end)
    else
        UIHelper.ShowView(UIViewDef.MahjongStudyPxSet,function ()
            UIHelper.ShowView(UIViewDef.MahjongStudyQA,false,false,0,0,0,false,false,false,true)
        end)
    end
end

function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.head.gameObject, self.OnClickRankHead, item_info)
    return item_info    
end

function M:OnUpdateRankItem(item_info, data, data_idx)

    local elemsBinder = item_info.elemsBinder
    local rank = data.rank
    if rank <= 3 then
        elemsBinder.rankBg:SetActive(false)
        elemsBinder.rankIcon.gameObject:SetActive(true)
        local spr = self.cache_rank_icons[rank]
        if spr == nil then
            spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyPxMian","rank_icon_"..rank)
            self.cache_rank_icons[rank] = spr
        end

        local bg = self.cache_rank_bgs[rank]
        if bg == nil then
            bg = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyPxMian","rank_bg_"..rank)
        end
        elemsBinder.bg.sprite = bg
        elemsBinder.rankIcon.sprite = spr
    else
        elemsBinder.rankBg:SetActive(true)
        elemsBinder.rankIcon.gameObject:SetActive(false)
        elemsBinder.rank.text = rank
        local bg = self.cache_rank_bgs[4]
        if bg == nil then
            bg = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyPxMian","rank_bg_"..4)
        end
        elemsBinder.bg.sprite = bg
    end

    if self.is_enter_done == false and self.is_active then
        elemsBinder.animator.enabled = true
        elemsBinder.animator:Update(-0.08* data_idx)
        table.insert(self.append_animators,elemsBinder)
    else
        FunctionUtil.SetCanvasGroupAlpha(elemsBinder.canvas,1)
        elemsBinder.animator.enabled = false
    end
    elemsBinder.rateVal.text = data.avgRight.."%"
    elemsBinder.timeVal.text = DateUtil.FormatServerTime5(data.cost)

    local nickname = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank, data)
    elemsBinder.name.text = nickname
    elemsBinder.head.sprite = UIHelper.LoadCustomHead(data.headId,data.roleId, data.skinId, data.model,self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(data.frameId,elemsBinder.avatar)
end

function M:OnMjEffectHome(data,req_data)

    local page_data = self.mahjongStudyModel:GetPaiXiaoPageData()
    if page_data == nil then
        return
    end
 
    local elemsBinder = self.elemsBinder
    self.rank_list_view:UpdateListData(page_data.items)
    elemsBinder.empty:SetActive(#page_data.items <= 0)
    elemsBinder.timeVal.text = DateUtil.FormatServerTime5(page_data.todayAvgCost)
    elemsBinder.correctRateVal.text = page_data.todayAvgRight.."%"
    self.is_undoQuestion = page_data.undoQuestion
    self.undoLeft = page_data.undoLeft or 0
    self.undoTotal = page_data.undoTotal or 0
    local self_data = page_data.userSelf

    elemsBinder.name.text = self_data.nickName
    elemsBinder.head.sprite = UIHelper.LoadCustomHead(self_data.headId,self_data.roleId, self_data.skinId,self_data.model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(self_data.frameId,elemsBinder.avatar.transform)
    if self_data.rank <= 0 and self_data.discard == false then
        --未参与
        elemsBinder.reviewBtn:SetActive(false)
    else
        elemsBinder.reviewBtn:SetActive(true)
    end

    if self.tab_idx == 2 then
        return
    end
    self:RefreshMyRankData(self_data)
end

function M:RefreshMyRankData(self_data,flag)
    local elemsBinder = self.elemsBinder    
     --另一个部分
     if self_data.rank <= 0 then 
        --未参与
        elemsBinder.myRank.text = "--" 
        if flag then
            elemsBinder.seflNode:SetActive(true)
            elemsBinder.challengeBtn:SetActive(false)
            if self_data.discard == false then
                elemsBinder.infoExt:SetActive(false)
                elemsBinder.unJoin.text = i18NStr.ai_study_academy_pk_absent
            else
                elemsBinder.unJoin.text = ""
                elemsBinder.infoExt:SetActive(true)
                elemsBinder.cross1:SetActive(false)
                elemsBinder.cross2:SetActive(false)
                elemsBinder.rate1.text = self_data.avgRight.."%"
                elemsBinder.rate2.text = DateUtil.FormatServerTime5(self_data.cost)
            end
        else
            if self_data.discard == false then
                elemsBinder.challengeBtn:SetActive(true)
                elemsBinder.seflNode:SetActive(false)
                elemsBinder.unJoin.text = i18NStr.ai_study_academy_pk_absent
                elemsBinder.infoExt:SetActive(false)
            else
                elemsBinder.challengeBtn:SetActive(false)
                elemsBinder.seflNode:SetActive(true)
                elemsBinder.unJoin.text = ""
                elemsBinder.infoExt:SetActive(true)
                elemsBinder.cross1:SetActive(false)
                elemsBinder.cross2:SetActive(false)
                elemsBinder.rate1.text = self_data.avgRight.."%"
                elemsBinder.rate2.text = DateUtil.FormatServerTime5(self_data.cost)
            end
        end
    else
        elemsBinder.seflNode:SetActive(true)
        elemsBinder.challengeBtn:SetActive(false)
        elemsBinder.infoExt:SetActive(true)


        local show_str = self_data.rank 
        if self_data.rank >= 999 then
            show_str = "999+"
        end
        elemsBinder.myRank.text = self_data.discard and "--" or show_str
        elemsBinder.rate1.text = self_data.avgRight.."%"
        elemsBinder.rate2.text = DateUtil.FormatServerTime5(self_data.cost)
        if self_data.discard then
            elemsBinder.infoExt:SetActive(true)
            elemsBinder.cross1:SetActive(false)
            elemsBinder.cross2:SetActive(false)
        else
            elemsBinder.infoExt:SetActive(true)
            elemsBinder.crossVal1.text = string.format(i18NStr.ai_study_efficiency_outrank,(self_data.overAvgRight or 0).."%")  
            elemsBinder.crossVal2.text = string.format(i18NStr.ai_study_efficiency_outrank,(self_data.overAvgCost or 0).."%")  
            elemsBinder.cross1:SetActive(true)
            elemsBinder.cross2:SetActive(true)
        end
        elemsBinder.unJoin.text = ""
    end
  
end

function M:OnMjEffectDailyReview()
    UIHelper.ShowView(UIViewDef.MahjongStudyQA,false,false,0,0,0,false,false,false,false,false,true)
end

function M:OnMjEffectPracticeEnd()
    if self.is_active then
        self.mahjongStudyModel:mjEffectHome()
    end
end

function M:OnMjEffectDailyEnd()
    if self.is_active then
        self.mahjongStudyModel:mjEffectHome()
    end
end

function M:OnMahjongPxQaEnd(is_px_stu,is_px_challenge)
    if is_px_challenge then
        if self.tab_idx == 1 then
           --现在正处于tab1
           self.mahjongStudyModel:mjEffectHome()
        else
            self.next_refresh_info = true
        end
    end
end

function M:OnMjEffectDailyRank(data,req_data)
    
    local elemsBinder = self.elemsBinder
    local yesterday_rank_data = self.mahjongStudyModel:GetYesterDataRankData()
    if yesterday_rank_data == nil then
        return
    end
    self.req_rank_flag = true
    for i = 1,3 do
        local rank_data = yesterday_rank_data.items[i]
        local ele = self.rank_eles[i]
        if rank_data then
            ele.empty:SetActive(false)
            ele.notEmpty:SetActive(true)
            ele.name.text = rank_data.nickName
            ele.head.sprite =  UIHelper.LoadCustomHead(rank_data.headId,rank_data.roleId, rank_data.skinId,rank_data.model, self.uiResLoaderCmptCache)
            CommonHelper.SetAvatarFrame(rank_data.frameId,ele.avatar.transform)
            ele.rateVal1.text = rank_data.avgRight.."%"
            ele.rateVal2.text = DateUtil.FormatServerTime5(rank_data.cost) 
        else
            ele.empty:SetActive(true)
            ele.notEmpty:SetActive(false)
        end
    end

    local self_data = yesterday_rank_data.userSelf
    if self_data == nil then
        return
    end

    local self_data = yesterday_rank_data.userSelf
    self:RefreshMyRankData(self_data,true)
end

function M:OnClickRankHead(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local userId = data.userID
    UIHelper.ShowView(UIViewDef.PersonalPopup, userId)
end


function M:SetActive(flag)
    self.go:SetActive(flag)
    self.is_active = flag
    if flag then
        if self.tab_idx == 1 then
            self.mahjongStudyModel:mjEffectHome()
        else
            self.mahjongStudyModel:mjEffectDailyRank(1)
        end
    end

end

function M:Destroy()
    self:OnUnInitEvent()
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    elemsBinder.timeName.text = i18NStr.ai_study_efficiency_time_average
    elemsBinder.correctRateName.text = i18NStr.ai_study_efficiency_accurarcy_average
    elemsBinder.reviewTxt.text = i18NStr.ai_study_efficiency_review
    elemsBinder.challengeTxt.text = i18NStr.ai_study_efficiency_start
    self.multi_tab:UpdateName({i18NStr.ai_study_efficiency_today,i18NStr.ai_study_efficiency_yesterday})
    elemsBinder.emptyDesc.text = i18NStr.RANK_EMPTY_NEW

    for k,ele in pairs(self.rank_eles or {}) do
        ele.state.text = i18NStr.ai_study_efficiency_empty
    end
end

return M