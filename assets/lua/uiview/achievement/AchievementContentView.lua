--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/11/1 10:26:33
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIListView = require "UIView/Common/UIListView"
local M = class(UIViewBase)
local TaskStatus = EnumDefine.TaskStatus
local cache_vec3 = Vector3.New(0, 0, 0)

local tab_clolors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(28 / 255, 110 / 255, 157 / 255),
}

local ShowType = {
    All = 1,
    Have = 2,
    NotHave = 3
}

local AchType2Key = {
    [EnumDefine.AchievementType.RankingRiser] = {
        key = "ACHIEVE_TITLE_10000",
        spr = "Act_icon_Entranc_et_0"
    },
    [EnumDefine.AchievementType.MatchConqueror] = {
        key = "ACHIEVE_TITLE_20000",
        spr = "Act_icon_Entranc_et_1"
    },
    [EnumDefine.AchievementType.YakuCollector] = {
        key = "ACHIEVE_TITLE_30000",
        spr = "Act_icon_Entranc_et_2"
    },
    [EnumDefine.AchievementType.BusinessMogul] =  {
        key = "ACHIEVE_TITLE_40000",
        spr = "Act_icon_Entranc_et_3"
    },
    [EnumDefine.AchievementType.TalesOfTheCity] = {
        key = "ACHIEVE_TITLE_50000",
        spr = "Act_icon_Entranc_et_4"
    },
    [EnumDefine.AchievementType.TeamMemories] = {
        key = "ACHIEVE_TITLE_60000",
        spr = "Act_icon_Entranc_et_5"
    }
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.achievementModel = GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.ach_list_view = UIListView.new(uiElemsBinder.achListView, self.OnInitAchItem,self.OnUpdateAchItem, self)
    self.show_tab = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnChangeTab, self)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.ach_type = nil
    self.show_type = 1
    self.star_eles = {}
    self.progressList = {}
    self.move_to_new = true
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
end

function M:OnShow(ach_type)
    self.ach_type = ach_type or EnumDefine.AchievementType.RankingRiser
    local catch_data = self.achievementModel:GetProgressDataByType(self.ach_type)
    if catch_data and self.achievementModel:GetReqState(self.ach_type) == false then
        self:OnAchieveProgressInfo()
    else
        self.achievementModel:achieveProgressInfo({self.ach_type})
    end
    self:RefreshBaseInfo()
    self:RefreshEnterAllRedPoint()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    for idx,go in pairs(uiElemsBinder.goods) do
        UITools.AddSelfClickHandle(self,go,self.OnClickGoods,idx)
    end
    Event.AddSelfListener(self, InternalEvt.achieveProgressInfo, self.OnAchieveProgressInfo)
    Event.AddSelfListener(self, InternalEvt.achieveReceiveAward, self.OnAchieveReceiveAward)
    Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.OnUpdateRedPoint)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:CleanRedPoint()
end

--界面销毁
function M:OnDestroy()
end

function M:CleanRedPoint()
--[[    --存在红点，但是没有奖励的，在关闭的时候要清除一下
    local wait_to_clean_ids = {}
    for k,data in pairs(self.progressList or {}) do
        local show_red = self:GetRedPointShow(data.achieveId)
        if show_red then
            if #data.award <= 0 then
               table.insert(wait_to_clean_ids,data.achieveId)
            end
        end
    end
    --批量清除红点
    if #wait_to_clean_ids > 0 then
        self.playerModel:DisableRedByType(EnumDefine.NurturanceRedStatus.Achievement,nil,wait_to_clean_ids)
    end]]

    local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.AchievementEnter,self.ach_type})
    self.redTreeModel:TryClearAllChildRed(redPath,function(childNode)
        if string.find(childNode.name, RedEnumDefine.RedName.AchievementCheck) then
            return true
        else
            return false
        end
    end)
end

function M:RefreshBaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local cfg = AchType2Key[self.ach_type]
    uiElemsBinder.name.text = i18NStr[cfg.key]
    uiElemsBinder.dir.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Achievement",cfg.spr)
end

function M:OnChangeTab(idx,pre_idx)
    if idx == self.show_type then
        return 
    end
    self.show_type = idx
    local uiElemsBinder = self.uiElemsBinder
    local show_list = self:GetListByShowType()
    self.ach_list_view:UpdateListData(show_list)
    uiElemsBinder.emptyNode:SetActive(#show_list <= 0)

    uiElemsBinder.icon2:SetActive(#show_list <= 0 and self.show_type == ShowType.NotHave)
    uiElemsBinder.icon:SetActive(#show_list <= 0 and self.show_type ~= ShowType.NotHave)
    uiElemsBinder.emptyTxt.text = (#show_list <= 0 and self.show_type == ShowType.NotHave) and i18NStr.ACHIEVE_TITLE_HELP2 or i18NStr.ACHIEVE_TITLE_HELP
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickHome()
    self:Close()
    UIHelper.HideView(UIViewDef.AchievementMain)
end

function M:OnClickGoods(go,idx)

end

function M:OnInitAchItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.goodEles =  {}
    item_info.bigGoodEles = {}
    UITools.AddSelfClickHandle(self, elemsBinder.achItem, self.OnClickAchItem, item_info)
    for idx,go in pairs(elemsBinder.rewards or {}) do
        item_info.goodEles[idx] =  CommonHelper.GetUIElemBinder(go)
        UITools.AddSelfClickHandle(self, go, self.OnClickGoodsItem, item_info,idx)
    end

    for idx,go in pairs(elemsBinder.singleReward or {}) do
        item_info.bigGoodEles[idx] =  CommonHelper.GetUIElemBinder(go)
        UITools.AddSelfClickHandle(self, go, self.OnClickGoodsItem, item_info,idx)
    end

    return item_info
end

function M:OnUpdateAchItem(item_info, data, data_idx)
    
    local elemsBinder = item_info.elemsBinder
    local goodEles = item_info.goodEles
    local bigGoodEles = item_info.bigGoodEles
    local can_rec = data.status == TaskStatus.Finish
    local is_done =  data.status == TaskStatus.Received
    local spr = can_rec and "Act_badge_frame_bg_available" or "Act_badge_frame_bg_0"
    spr = is_done and "Act_badge_frame_bg" or spr

    local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.AchievementEnter,self.ach_type,data.achieveId})
    self:RegisterRed(redPath,elemsBinder.redPoint)

    local is_en = LocalizationUtil.GetLanguage() == LanguageType.English
    --local show_red = self:GetRedPointShow(data.achieveId)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAchievementIcon(data.achieveId)
    elemsBinder.name.text = i18NStr["ACHIEVE_NAME_"..data.achieveId]
    elemsBinder.getTimeNode:SetActive(data.finishAt ~= 0 and not can_rec)
    elemsBinder.getTime.text = DateUtil.FormatServerTime3(data.finishAt)
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Achievement",spr)
    elemsBinder.recTxt.gameObject:SetActive(can_rec)
    elemsBinder.getWayDes.text = i18NStr["ACHIEVE_CON_"..data.achieveId]
    elemsBinder.times.text = data.finishAt == 0 and string.format("<color=#ffa610>%s</color>/%s",data.times,data.awardTimes) or ""
    elemsBinder.reward:SetActive(#data.award > 0 and not is_done and not can_rec)
    --elemsBinder.redPoint:SetActive(show_red)
    elemsBinder.desc.gameObject:SetActive(is_done and is_en == false )
    elemsBinder.descEn.gameObject:SetActive(is_done and is_en)
    elemsBinder.getWay:SetActive((not can_rec) and (not is_done))
    elemsBinder.desc.text = i18NStr["ACHIEVE_SHOW_"..data.achieveId]
    elemsBinder.descEn.text = i18NStr["ACHIEVE_SHOW_"..data.achieveId]
    elemsBinder.singleLayout:SetActive(can_rec and #data.award > 0)

    --奖励
    for idx,ele in pairs(bigGoodEles or {}) do
        if idx <= #data.award then
            local aw = data.award[idx]
            local cfg = Configuration.item_config[aw.itemId]
            if cfg then
                ele.item:SetActive(true)
                if cfg.type == EnumDefine.ItemType.AvatarFrame then
                    ele.avatar:SetActive(true)
                    ele.icon.gameObject:SetActive(false)
                    CommonHelper.SetAvatarFrame(aw.itemId,ele.avatar)
                elseif cfg.type == EnumDefine.ItemType.PersonalHead then
                    elemsBinder.icon.gameObject:SetActive(true)
                    elemsBinder.icon.sprite = UIHelper.LoadCustomHead(aw.itemId,nil,nil,nil,self.uiResLoaderCmptCache)
                else
                    ele.icon.gameObject:SetActive(true)
                    ele.avatar:SetActive(false)
                    ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg.icon)
                end
            else
                ele.item:SetActive(false)
            end
        else
            ele.item:SetActive(false)
        end
    end

    --大个的奖励
    for idx,ele in pairs(goodEles or {}) do
        if idx <= #data.award then
            local aw = data.award[idx]
            local cfg = Configuration.item_config[aw.itemId]
            if cfg then
                ele.item:SetActive(true)
                if cfg.type == EnumDefine.ItemType.AvatarFrame then
                    ele.avatar:SetActive(true)
                    ele.icon.gameObject:SetActive(false)
                    CommonHelper.SetAvatarFrame(aw.itemId,ele.avatar)
                elseif cfg.type == EnumDefine.ItemType.PersonalHead then
                    ele.icon.gameObject:SetActive(true)
                    ele.icon.sprite = UIHelper.LoadCustomHead(aw.itemId,nil,nil,nil,self.uiResLoaderCmptCache)
                else
                    ele.icon.gameObject:SetActive(true)
                    ele.avatar:SetActive(false)
                    ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg.icon)
                end
            else
                ele.item:SetActive(false)
            end
        else
            ele.item:SetActive(false)
        end
    end

end

function M:GetRedPointShow(id)
    local red_map = self.playerModel:GetRedMapByType(EnumDefine.NurturanceRedStatus.Achievement) or {}
    return red_map[id] == true
end

function M:GetRedPointMoveIdx(show_list)
    local red_map = self.playerModel:GetRedMapByType(EnumDefine.NurturanceRedStatus.Achievement) or {}
    local red_ids = {}
    for id,v in pairs(red_map or {}) do
        local cfg = Configuration.achievement_config[id]
        if v and cfg and cfg.type == self.ach_type then
            table.insert(red_ids,id)
        end
    end
    table.sort(red_ids,function(a,b)
        return a < b
    end)

    local first_id = red_ids[1]
    if first_id then
        for idx,v in pairs(show_list or {}) do
            if v.achieveId == first_id then
                return idx
            end
        end
    end
end

function M:OnClickAchItem(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    if data.status == TaskStatus.Finish and data.award and #data.award > 0 then
        self.achievementModel:achieveReceiveAward(data.achieveId)
        --self.playerModel:DisableRedByType(EnumDefine.NurturanceRedStatus.AchieveSplAward,data.achieveId)
    else
        UIHelper.ShowView(UIViewDef.AchievementInfo,data)
        local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.AchievementEnter,self.ach_type,data.achieveId})
        self.redTreeModel:TryClearAllChildRed(redPath)
    end

    --[[if self:GetRedPointShow(data.achieveId) then
        self.playerModel:DisableRedByType(EnumDefine.NurturanceRedStatus.Achievement,data.achieveId)
    end]]
end

function M:OnAchieveProgressInfo(data,req_data)
    local progress_data = self.achievementModel:GetProgressDataByType(self.ach_type)
    if progress_data == nil then
        return 
    end
    --一般数据
    local uiElemsBinder = self.uiElemsBinder
    local has_reward = #progress_data.award > 0
    local reward_spr = has_reward and "Act_title_star_bg_0" or "Act_title_star_bg_2"
    uiElemsBinder.progressNum .text = math.floor((progress_data.finishCnt /  progress_data.totalCnt) * 100 ).."%"
    uiElemsBinder.progress.fillAmount = progress_data.finishCnt / progress_data.totalCnt
    uiElemsBinder.progressTxt.text = string.format("<color=#ffed2a>%s</color>/%s",progress_data.finishCnt,progress_data.totalCnt)
    uiElemsBinder.goodsNode:SetActive(has_reward)
    uiElemsBinder.rewardTxt.gameObject:SetActive(has_reward)
    uiElemsBinder.space:SetActive(not has_reward)
    uiElemsBinder.rewardBg.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("Achievement",reward_spr)
    --奖励
    for idx,award in pairs(progress_data.award or {}) do
        if award.category == EnumDefine.Category.Title then
            uiElemsBinder.titleIcon.gameObject:SetActive(true)
            CommonHelper.LoadTitle(uiElemsBinder.titleIcon, award.itemId, self.uiResLoaderCmptCache)
        else
            local go = uiElemsBinder.goods[idx]
            go:SetActive(true)
            self:SetItemInfo(go,award)
        end
    end

    --星级分类
    self.progressList = progress_data.progressList
    local star_infos = {} 
    for k,v in pairs(self.progressList or {}) do
        if star_infos[v.level] == nil then
            star_infos[v.level] =  { num = 0,all = 0 }
        end
        star_infos[v.level].all = star_infos[v.level].all + 1
        if v.status == TaskStatus.Finish or  v.status == TaskStatus.Received  then
            star_infos[v.level].num =  star_infos[v.level].num + 1
        end
    end

    for k,v in ipairs(star_infos) do
        local info_txt = uiElemsBinder.starList[k]
        info_txt.text = string.format("<color=#ffffff>%s</color>/%s",v.num,v.all)
    end
    local show_list = self:GetListByShowType()
    --刷新列表

    --完成整个的奖励
    for idx,v in pairs(progress_data.award or {}) do
        if v.category == EnumDefine.Category.Title then --称号
            uiElemsBinder.titleIcon.gameObject:SetActive(true)
            CommonHelper.LoadTitle(uiElemsBinder.titleIcon, v.itemId, self.uiResLoaderCmptCache)
        else
            local go = uiElemsBinder.goods[idx]
            self:SetItemInfo(go,v)
        end
    end
    self.ach_list_view:UpdateListData(show_list)
    uiElemsBinder.emptyNode:SetActive(#show_list <= 0)

    if self.move_to_new then
        local aim_idx = self:GetRedPointMoveIdx(show_list) 
        if aim_idx then
            self.ach_list_view:ScrollTo(aim_idx)
        end
        self.move_to_new = false
    end
end

function M:OnUpdateRedPoint()
    self.ach_list_view:ReloadDatas()
    self:RefreshEnterAllRedPoint()
end

function M:RefreshEnterAllRedPoint()
--[[
    local is_show_red = false
    local red_point_list = self.playerModel:GetRedMapByType(EnumDefine.NurturanceRedStatus.Achievement)
    for id,show_red in pairs(red_point_list or {}) do
        if show_red then
            --判断是哪一类的
            local cfg = Configuration.achievement_config[id]
            if cfg and cfg.type == self.ach_type then
                is_show_red = true
                break
            end
        end
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tabAllRedPoint:SetActive(is_show_red)
]]

    local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.AchievementEnter,self.ach_type})
    self:RegisterRed(redPath,self.uiElemsBinder.tabAllRedPoint)
end

function M:OnAchieveReceiveAward()
    self.ach_list_view:ReloadDatas()
end

function M:GetListByShowType()
    local origin_list = self.progressList
    local new_list = {}
    if self.show_type == ShowType.All then
        self:SortAchList(origin_list)
        return origin_list
    end
    for k,v in pairs(origin_list or {}) do
        if self.show_type == ShowType.Have then
            if v.status == TaskStatus.Finish or  v.status == TaskStatus.Received then
                table.insert(new_list,v)
            end
 
        elseif self.show_type == ShowType.NotHave then
            if v.status == TaskStatus.Todo then
                table.insert(new_list,v)
            end
           
        end
    end

    if self.show_type == ShowType.Have then
        self:SortAchListByGetTime(new_list)
    else
        self:SortAchList(new_list)
    end
    return new_list
end

function M:SortAchList(aim_list)
    table.sort(aim_list,function(a,b)
            return a.achieveId < b.achieveId
    end)
end

function M:SortAchListByGetTime(aim_list)
    table.sort(aim_list,function(a,b)
        local get_time_a = a.finishAt
        local get_time_b = b.finishAt
        if get_time_a > get_time_b then
            return true
        elseif get_time_a < get_time_b then
            return false
        else
            return a.achieveId < b.achieveId
        end
end)

end

function M:SetItemInfo(go,award)
    local ele = CommonHelper.GetUIElemBinder(go)
    local itemId = award.itemId
    local item_cfg = Configuration.item_config[itemId]

    if item_cfg then
        ele.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
        ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        ele.lockRoot.gameObject:SetActive(false)
        ele.numTxt.text = award.count
        ele.icon:SetNativeSize()
        ele.avatarFrame:SetActive(false)
        ele.icon.gameObject:SetActive(true)

        local item_type = item_cfg.type
        if item_type == EnumDefine.ItemType.Tablecloth then
            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.AvatarFrame then
            --头像框
            ele.avatarFrame:SetActive(true)
            ele.icon.gameObject:SetActive(false)
            CommonHelper.SetAvatarFrame(itemId,ele.avatarFrame.transform)
        elseif item_type == EnumDefine.ItemType.PersonalHead then
            ele.icon.sprite = UIHelper.LoadCustomHead(itemId,nil,nil,nil,self.uiResLoaderCmptCache)
            ele.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
            ele.icon:SetNativeSize()
        else
            ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end
    end
end

function M:OnClickGoodsItem(go,item_info,idx)
    local data = item_info.data 
    if data then
        local award = data.award[idx]
        if award then
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = award.itemId, num = 1}, go.transform.position)
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.show_tab:UpdateName({i18NStr.ACHIEVE_TAB_001,i18NStr.ACHIEVE_TAB_002,i18NStr.ACHIEVE_TAB_003})
    uiElemsBinder.title.text = i18NStr.ACHIEVE_TITLE_NAME
    uiElemsBinder.rewardTxt.text = i18NStr.ACHIEVE_EXP_001
    local ele = CommonHelper.GetUIElemBinder(uiElemsBinder.achItem)
    ele.getTxt.text = i18NStr.ACHIEVE_TIME_001
    ele.recTxt.text = i18NStr.ACHIEVE_BAT_003
    ele.getWayTxt.text = i18NStr.ACHIEVE_EXP_002
    ele.rewardTxt.text = i18NStr.ACHIEVE_EXP_003
end

return M
