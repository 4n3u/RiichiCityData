
local SimpleListView = require "UIView.Common.SimpleListView"
local M    = class()


local ClubSeasonStatus = {
    None    = 0, -- 未配置任何赛季
    Waiting = 1, -- 等待开启（season=即将开始的赛季）
    Ongoing = 2, -- 进行中
    Ended   = 3, -- 已结束（season=刚结束的赛季，展示最终结果；nextSeason=下赛季，已配置才有）
}

local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.award_eles           = {}
    self.club_eles            = {}
    self.rankAwardData        = nil
    self.show_rewards         = {}
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
    self:InitData()
end

function M:Init()
    local elemsBinder = self.elemsBinder

    for k, go in pairs(elemsBinder.awards or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.award_eles,ele)
    end


    for k, go in pairs(elemsBinder.clubs or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.club_eles,ele)
    end
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    for k,go in pairs(elemsBinder.awards or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnCliclAwardItem,k)
    end
    for k,go in pairs(elemsBinder.clubs or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickInfoItem,k)
    end
    Event.AddSelfListener(self, NetEvt.clubSeasonInfo, self.OnClubSeasonInfo)
end

function M:InitData()
  
end

function M:SetActive(flag)
    self.go:SetActive(flag)
    if flag then
        self.clubModel:clubSeasonInfo()
    end
end

function M:IsActive()
    return self.go.activeSelf
end

function M:OnCliclAwardItem(go,idx)
    local award = self.show_rewards[idx]
    local id = award.itemId
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnClickInfoItem(go,idx)
    local award = self.rankAwardData[1]
    if idx == 1 then
        local spr = self.uiResLoaderCmptCache:LoadClubIcon(award.clubBadgeId)
        UIHelper.ShowView(UIViewDef.ClubTips,go.transform.position,spr,i18NStr["Club_Badge_Name_"..award.clubBadgeId],i18NStr["Club_Badge_Des_"..award.clubBadgeId])
    end
    if idx == 2 then
       local spr = self.uiResLoaderCmptCache:LoadClubMedal(award.clubMedalId)
       UIHelper.ShowView(UIViewDef.ClubTips, go.transform.position,spr,i18NStr["Club_Medal_Name_"..award.clubMedalId],i18NStr["Club_Medal_Des_"..award.clubMedalId])
    end
end

function M:OnClubSeasonInfo(_,req_data)

    local data = self.clubModel:GetClubSeasonData()
    if data == nil then
        return
    end
    local elemsBinder = self.elemsBinder
    local season = data.season
    local start_str = DateUtil.Date("%m.%d  %H:%M", season.startTime)
    local end_str = DateUtil.Date("%m.%d  %H:%M", season.endTime)
    local time_str = string.format(i18NStr.Club_Season1_Time or "",start_str,end_str)

    elemsBinder.timeTxt.text = time_str
    elemsBinder.timeTxt2.text = time_str
    if data.status == ClubSeasonStatus.None or data.status == ClubSeasonStatus.Waiting then
        --等待开启
        elemsBinder.closeNode:SetActive(true)
        elemsBinder.openNode:SetActive(false)
        return
    end

    elemsBinder.closeNode:SetActive(false)
    elemsBinder.openNode:SetActive(true)

    if data.clubRank <= 0 then
        elemsBinder.rankVal.text = i18NStr.RANK_UNRANKING
    else
        if data.clubRank > 1000 then
            elemsBinder.rankVal.text = "1000+"
        else
            elemsBinder.rankVal.text = data.clubRank
        end
    end
    elemsBinder.scoreVal.text = data.clubScore
    elemsBinder.perVal.text = data.myRank
    elemsBinder.perSVal.text = data.myScore
    local rankAwardData = data.rankAwards
    self.rankAwardData = rankAwardData

    --积分奖励统计
    local show_rewards = {}
    local find_awards = nil
    for k,item in ipairs(data.targetAwards or {}) do
        if data.clubScore  >= item.score then
            find_awards = item.awards
        end
    end

   --积分奖励
   if find_awards then
        for k,v in pairs(find_awards or {}) do
            table.insert(show_rewards,v)
        end
    end

    --排名奖励
    if #rankAwardData > 0 then
        for k,v in pairs(rankAwardData[1].awards or {}) do
            table.insert(show_rewards,v)
        end
    end
    self.show_rewards = show_rewards


    --还没有奖励
    if #show_rewards <= 0 then
        elemsBinder.notEmptyBg:SetActive(false)
        elemsBinder.emptyBg:SetActive(true)
    else
        elemsBinder.notEmptyBg:SetActive(true)
        elemsBinder.emptyBg:SetActive(false)

        --显示奖励
        for k,ele in pairs(self.award_eles or {}) do
            local award = show_rewards[k]
            if award then
                ele.go:SetActive(true)
                local item_cfg = Configuration.item_config[award.itemId]
                if  item_cfg then
                    ele.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
                    local item_type = item_cfg.type
                    if item_type == EnumDefine.ItemType.AvatarFrame then
                        ele.icon.gameObject:SetActive(false)
                        ele.avatarFrame:SetActive(true)
                        local scale = Vector3.New(0.7,0.7, 0.7)
                        CommonHelper.SetAvatarFrame(award.itemId,ele.avatarFrame.transform,nil,scale)
                    else
                        ele.icon.gameObject:SetActive(true)
                        ele.avatarFrame:SetActive(false)
                        ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                   
                        ele.numTxt.text = award.count
                        ele.icon:SetNativeSize()
                       
                        if item_type == EnumDefine.ItemType.Tablecloth then
                            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
                            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)                     
                        else
                            ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
                        end
                    end
                end
            else
                ele.go:SetActive(false)
            end    
        end

        if #rankAwardData > 0 then

            if rankAwardData[1].clubBadgeId > 0 then
                self.club_eles[1].go:SetActive(true)
                self.club_eles[1].icon.sprite =self.uiResLoaderCmptCache:LoadClubIcon(rankAwardData[1].clubBadgeId)
            else
                self.club_eles[1].go:SetActive(false)
            end

            if rankAwardData[1].clubMedalId > 0 then
                self.club_eles[2].go:SetActive(true)
                self.club_eles[2].icon.sprite =self.uiResLoaderCmptCache:LoadClubMedal(rankAwardData[1].clubMedalId)
            else
                self.club_eles[2].go:SetActive(false)
            end
            elemsBinder.emptyText2.gameObject:SetActive(false)
        else
            self.club_eles[2].go:SetActive(false)
            self.club_eles[1].go:SetActive(false)
            elemsBinder.emptyText2.gameObject:SetActive(find_awards ~= nil)
        end
    end
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    elemsBinder.comingTxt.text = i18NStr.Club_Season1_Waiting
    elemsBinder.openTitle.text = i18NStr.Club_Season1_Ranking_PT
    elemsBinder.rewardTitle.text = i18NStr.Club_Season1_Rewards_Current
    elemsBinder.subTitle1.text = i18NStr.Club_Season1_Ranking_All
    elemsBinder.subTitle2.text = i18NStr.Club_Season1_PT_All
    elemsBinder.subTitle3.text = i18NStr.Club_Season1_Ranking_Individual
    elemsBinder.subTitle4.text = i18NStr.Club_Season1_PT_Individual
    elemsBinder.subTitle5.text = i18NStr.Club_Season1_Rewards_Club
    elemsBinder.subTitle6.text = i18NStr.Club_Season1_Rewards_Member
    elemsBinder.emptyText.text = i18NStr.Club_Season1_Rewards_Null 
    elemsBinder.emptyText2.text = i18NStr.Club_Season1_Rewards_Null
    for k, ele in pairs(self.club_eles or {}) do
        ele.limitTxt.text = i18NStr.Club_Season1_Limit_Item 
    end
end

function M:Destroy()
    Event.RemoveSelfListener(self)
end

return M