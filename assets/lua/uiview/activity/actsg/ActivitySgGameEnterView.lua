--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/08/06 18:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()


end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    ---@type SgProwlerModel
    self.sgProwlerModel = GameModules.ModelMgr:GetModel(EModelType.SgProwlerModel)
    self.goods = {}
    for idx,go in pairs(uiElemsBinder.goods or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        self.goods[idx] = ele
    end
    self.awardEle = CommonHelper.GetUIElemBinder(uiElemsBinder.awardTip)
    self.activity_id = nil
    self.is_rec_reward = false
end

function M:OnShow(activity_id)
    self.activity_id = activity_id
    self:OnSgGameInfo()
    self.sgProwlerModel:sgGameInfo(self.activity_id)
    local isPopGuide = csharp.CryptoPrefs.GetInt("sg_game_pop_guide",0)
    if isPopGuide == 0 then
        UIHelper.ShowView(UIViewDef.ActivitySgGuide,3)
        csharp.CryptoPrefs.SetInt("sg_game_pop_guide",1)
    end
    self:PlayActBgm()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.helpBtn,self.OnClickHelp)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.rankBtn,self.OnClickRank)
    UITools.AddSelfClickHandle(self,uiElemsBinder.startBtn,self.OnClickStart)
    UITools.AddSelfButtonClick(self,uiElemsBinder.skillBtn,self.OnClickSkillBtn)

    uiElemsBinder.rayCastMask.onPointEvent = function()
    
        if self.awardEle.go.activeSelf  then
            self.awardEle.go:SetActive(false)
        end
    end

    --物体goods
    for idx,ele in pairs(self.goods or {}) do
        UITools.AddSelfClickHandle(self,ele.go,self.OnClickGoods,idx)
    end
    --网络事件
    Event.AddSelfListener(self, NetEvt.sgGameInfo, self.OnSgGameInfo)
    Event.AddSelfListener(self, NetEvt.sgReceiveGameProgressAward, self.OnSgReceiveGameProgressAward)
    Event.AddSelfListener(self, InternalEvt.on_sg_page_router, self.OnSgPageRouter)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickHome()
    self.sgProwlerModel:ComeHome()
end

function M:OnClickHelp()
    CommonHelper.GameFlowLog("activity_sg_game_main_btn_info_click")
    UIHelper.ShowView(UIViewDef.ActivitySgGuide,3)
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_sg_game_main_btn_back_click")
    if self.is_rec_reward then
        self.sgProwlerModel:sgInfo(self.activity_id)
    end
    Event.Brocast(InternalEvt.on_sg_page_router,1)
    self:Close()
end

function M:OnClickRank()
    CommonHelper.GameFlowLog("activity_sg_game_main_btn_rank_click")
    UIHelper.ShowView(UIViewDef.ActivitySgGameRank,self.activity_id)
end

function M:RefershSkillBtn()
    local game_data = self.sgProwlerModel:GetGameData()
    self.uiElemsBinder.skillBtn:SetState(game_data.hasPlayed and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray)
end

function M:OnClickSkillBtn()
    local game_data = self.sgProwlerModel:GetGameData()
    if game_data.hasPlayed then
        UIHelper.ShowView(UIViewDef.ActivitySgGameSkillSimple)
    else
        CommonHelper.ShowTips(i18NStr.sg_activity_tips_mods)
    end
end

function M:OnClickStart()

    CommonHelper.GameFlowLog("activity_sg_game_main_btn_start_click")
    Event.Brocast(InternalEvt.cancelAllMatch)
    local game_data = self.sgProwlerModel:GetGameData()
    if game_data.hasPlayed then
        UIHelper.ShowView(UIViewDef.ActivitySgGameSkill)
    else
        UIHelper.ShowView(UIViewDef.SgGameMain)
    end
end

function M:OnClickGoods(go,idx)
    local game_data = self.sgProwlerModel:GetGameData()
    if game_data == nil then
        return
    end
    local progressList = game_data.progressList
    local award_data = progressList[idx]
    if award_data == nil then
        return 
    end

    --是否可以领取
    local status = award_data.status
    if status == EnumDefine.TaskStatus.Finish then
        CommonHelper.GameFlowLog("activity_sg_game_main_btn_item_claim",idx)
        self.sgProwlerModel:sgReceiveGameProgressAward(self.activity_id,award_data.id,0)
        return
    end

    local award = award_data.awardList[1]
    if award == nil then
        return 
    end

    CommonHelper.GameFlowLog("activity_sg_game_main_btn_item_click",idx)

    local cfg = Configuration.item_config[award.itemId]
    if cfg then
        local awardEle = self.awardEle
        awardEle.go.transform.position = go.transform.position
        awardEle.go:SetActive(true)
        local elemsBinder = CommonHelper.GetUIElemBinder(awardEle.goodsItem)
        if cfg.type == EnumDefine.ItemType.AvatarFrame then
            if elemsBinder.avatarFrame ~= nil then
                local scale = Vector3.New(0.7,0.7, 0.7)
                CommonHelper.SetAvatarFrame(award.itemId,elemsBinder.avatarFrame.transform,nil,scale)
            end
            elemsBinder.icon.gameObject:SetActive(false)
        else
            elemsBinder.icon.sprite = UIHelper.LoadItemIcon(cfg, 0, self.uiResLoaderCmptCache)
            elemsBinder.icon:SetNativeSize()
        end
        elemsBinder.numTxt.text = award.count
        if cfg.frame == nil or cfg.frame == "" then
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_items")
        else
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg.frame)
        end
        elemsBinder.maskFlag:SetActive(status >= EnumDefine.TaskStatus.Received)
        --[[if cfg.type == EnumDefine.ItemType.AvatarFrame then
            awardEle.icon.gameObject:SetActive(false)
            awardEle.avatar:SetActive(true)
            CommonHelper.SetAvatarFrame(award.itemId,awardEle.avatar.transform)    
        else
            awardEle.avatar:SetActive(false)
            awardEle.icon.gameObject:SetActive(true)
            awardEle.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg.icon)
            awardEle.icon:SetNativeSize()
        end
        awardEle.pgName.text = award_data.rate.."%"]]
    end
end

function M:OnClose()
    
end

--界面销毁
function M:OnDestroy()
end

function M:OnSgGameInfo(data,req_data)

    local game_data = self.sgProwlerModel:GetGameData()
    if game_data == nil then
        return
    end

    local progressList = game_data.progressList
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.score.text = game_data.score
    local max_time = progressList[#progressList].awardTimes
    local cur_time = game_data.allTimes
    local prcent = cur_time / max_time
    uiElemsBinder.pgSlider.value = prcent

    for idx,ele in pairs(self.goods or {}) do
        local item = progressList[idx]
        if item.status == EnumDefine.TaskStatus.Received then
            ele.open:SetActive(true)
            ele.close:SetActive(false)
        else
            ele.open:SetActive(false)
            ele.close:SetActive(true)
        end

        if item.status == EnumDefine.TaskStatus.Finish then
            ele.fX_Sparks:SetActive(true)
            ele.redPoint:SetActive(true)
            ele.closeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySgGameEnter","center_award_icon_selected")
        else
            ele.fX_Sparks:SetActive(false)
            ele.redPoint:SetActive(false)
            ele.closeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySgGameEnter","center_award_icon")
        end
        ele.closeImg:SetNativeSize()
    end
    self:RefershSkillBtn(game_data)
end

function M:OnSgReceiveGameProgressAward(data,req_data,rewards)
    --刷新数据
    self:OnSgGameInfo()
    if rewards then
        CommonHelper.ShowReward(rewards)
    end
    self.is_rec_reward = true
end

function M:OnSgPageRouter(router_idx)
    if router_idx == 2 then
        self:PlayActBgm()
    end
    
end

function M:PlayActBgm()
    SoundManager.PlayWithPath("actsg", "bgm_game_graze", SoundType.back,true)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.highestTxt.text = i18NStr.sg_activity_text_highest_score
    uiElemsBinder.pgName.text = i18NStr.sg_activity_text_progress
    uiElemsBinder.startTxt.text = i18NStr.sg_activity_btn_start
end

return M
