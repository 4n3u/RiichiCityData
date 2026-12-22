
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local UIListView      = require "UIView/Common/UIListView"
local SimpleListView  = require "UIView.Common.SimpleListView"
local TimerTable      = require "Common/TimerTable"

local M = class()

local matchings = {
    {
        bg = "center_mission_item_01_frame",
        title = "center_mission_item_01_title",
        tag = "center_mission_item_01_gobutton_frame",
    },
    {
        bg = "center_mission_item_02_frame",
        title = "center_mission_item_02_title",
        tag = "center_mission_item_02_gobutton_frame",
    },
    {
        bg = "center_mission_item_03_frame",
        title = "center_mission_item_03_title",
        tag = "center_mission_item_03_gobutton_frame",
    },
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.lobbyModel           = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.rank_list_view       = nil
    self.matching_list_view   = nil
    self.cache_rank_icons     = {}
    self.cache_rank_bgs       = {}
    self.data                 = nil
    self.displayTable         = TimerTable.new()
    self.countDownTimer       = nil
    self.rank_data            = nil
    self.req_match_times      = {}
    self.is_enter_done        = false
    self.is_active            = false
    self.append_animators     = {}
    self.append_animators2    = {}
    self:InitEvent()
    self:Init()
    self:RefreshBaseInfo()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder       = self.elemsBinder
    self.rank_list_view     = UIListView.new(elemsBinder.rankListView, self.OnInitRankItem,self.OnUpdateRankItem, self)
    self.matching_list_view = SimpleListView.new(elemsBinder.content,elemsBinder.matchItem,self.OnInitMatchItem, self.OnUpdateMatchItem,self)
end

function M:RefreshBaseInfo()
    local elemsBinder       = self.elemsBinder
	local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    local nickName = self.playerModel:GetNickName()
    elemsBinder.head.sprite = UIHelper.LoadCustomHead(user_base_data.headID,user_base_data.roleID, user_base_data.skinID, user_base_data.model,self.uiResLoaderCmptCache);
    elemsBinder.name.text =  nickName
    CommonHelper.SetAvatarFrame(user_base_data.profileFrameID,elemsBinder.avatar)
end


function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, elemsBinder.head.gameObject, self.OnClickMyHead)
    for k,go in pairs(elemsBinder.awards or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickAward,k)
    end
end


function M:OnClickTip()

    local msg = i18NStr.ai_study_academy_pk_rank_description_text
    local sprite = self.uiResLoaderCmptCache:LoadTitle(17001)
    UIHelper.ShowView(UIViewDef.MahjongStudyContestTip,msg,sprite)
end

function M:OnClickMyHead()
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    UIHelper.ShowView(UIViewDef.PersonalPopup, my_user_id)
end

function M:OnInitMatchItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickMatchingItem, item_info)
end

function M:OnUpdateMatchItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local _,matchList = self.lobbyModel:IsMahjongStudyMatch()
    local is_mathing = false
    for k,v in pairs(matchList or {}) do
         if v.moduleId == data.moduleId then
            is_mathing = v.is_matching
            break            
         end
    end
    elemsBinder.locked:SetActive(false)
    local title = LocalizationUtil.GetLanSprite(data.title, "MahjongStudyContestMain", self.uiResLoaderCmptCache)
    elemsBinder.title.sprite = title
    elemsBinder.title:SetNativeSize()
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyContestMain",data.bg)
    elemsBinder.matchingBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyContestMain",data.tag)
    elemsBinder.pkBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyContestMain",data.tag)
    local is_locked = not data.unLock
    elemsBinder.locked:SetActive(is_locked)
    elemsBinder.matchingNode:SetActive(is_mathing)
    elemsBinder.pkNode:SetActive(not is_mathing)
    if self.is_enter_done == false then
        elemsBinder.animator.enabled = false
        elemsBinder.animator.enabled = true
        elemsBinder.animator:Update(-0.08 * data_idx)
        table.insert(self.append_animators2,elemsBinder)
    else
        elemsBinder.animator.enabled = false
    end
end

function M:RefreshMatch()
    self.matching_list_view:ReloadDatas()
end

function M:OnClickMatchingItem(go,item_info)
    local idx = item_info.data_idx
    if idx == 1 then
        CommonHelper.GameFlowLog("study_academy_pk_entry_1")
    elseif idx == 2 then
        CommonHelper.GameFlowLog("study_academy_pk_entry_2")
    elseif idx == 3 then
        CommonHelper.GameFlowLog("study_academy_pk_entry_3")
    end
    local data = item_info.data
    if data == nil then
        return
    end

    local is_locked = not data.unLock
    if is_locked then
        local msg = i18NStr["ai_study_academy_pk_condition_"..idx]
        CommonHelper.ShowTips(msg)
        return
    end
    --开始匹配
    local classifyId = data.classifyId
    local moduleId = data.moduleId
    local _,matchList = self.lobbyModel:IsMahjongStudyMatch()
    local is_mathing = false
    for k,v in pairs(matchList or {}) do
         if v.configID == classifyId then
            is_mathing = v.is_matching
            break            
         end
    end

    if is_mathing then
        --取消匹配
        self.mahjongStudyModel:mjPracticeBattleCancelMatch({classifyId})
    else
        local is_init = false
        if self.req_match_times[moduleId] == nil then
            self.req_match_times[moduleId] = 0
            is_init = true
        end
        local bef_time = self.req_match_times[moduleId]
        if os.time() - bef_time >= 1  then
            self.mahjongStudyModel:mjPracticeBattleMatch(classifyId,moduleId)
            self.req_match_times[moduleId] = os.time()
        end
    end
end

function M:OnClickAward(go,idx)
    --是否可以领取
    local task_data = self.game_data.TaskProgressWithAwards[1]
    if task_data == nil then
        return
    end
    local can_reward =  task_data.taskProgress.status == EnumDefine.TaskStatus.Finish
    if can_reward then
        self.mahjongStudyModel:mjPracticeBattleWeeklyAward()
    else
        local id = task_data.awards[idx].itemId
        local num = 1
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)    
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
            spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyContestMain","rank_icon_"..rank)
            self.cache_rank_icons[rank] = spr
        end

        local bg = self.cache_rank_bgs[rank]
        if bg == nil then
            bg = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyContestMain","rank_bg_"..rank)
        end
        elemsBinder.bg.sprite = bg
        elemsBinder.rankIcon.sprite = spr
    else
        elemsBinder.rankBg:SetActive(true)
        elemsBinder.rankIcon.gameObject:SetActive(false)
        elemsBinder.rank.text = rank
        local bg = self.cache_rank_bgs[4]
        if bg == nil then
            bg = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyContestMain","rank_bg_"..4)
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
    elemsBinder.fightingVal.text = data.value
    local nickname = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank, data)
    elemsBinder.name.text = nickname
    elemsBinder.head.sprite = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID, data.model,self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(data.profileFrameID,elemsBinder.avatar)
end

function M:OnClickRankHead(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local userId = data.userID
    UIHelper.ShowView(UIViewDef.PersonalPopup, userId)
end

function M:SetData(data)
    local elemsBinder = self.elemsBinder
    self.game_data = data
    --各个模块的数据
    self:RefrshMatch()
    --任务
    self:RefreshTask()
    --气泡是否消失
end

function M:ReplayAnim()
    if  self.is_enter_done == false then
        self.rank_list_view:ReloadDatas()
        self.matching_list_view:ReloadDatas()
        self.elemsBinder.handle.enabled = false
        self.displayTable:Append(function ()
            self.is_enter_done = true
            for k,v in pairs(self.append_animators or {}) do
                v.animator.enabled = false
                FunctionUtil.SetCanvasGroupAlpha(v.canvas,1)
                local pos = v.rtf.anchoredPosition
                pos.x = 0
                v.rtf.anchoredPosition = pos
            end
            self.elemsBinder.handle.enabled = true
            self.append_animators = {}
        end,1,1)    
    end
end

function M:SetRankData(rank_data,playaim)
    local elemsBinder = self.elemsBinder
    self.rank_data = rank_data
    local items = rank_data.items
    self.rank_list_view:UpdateListData(items)
    if self.is_active then
        if self.is_enter_done == false then
            self.elemsBinder.handle.enabled = false
            self.displayTable:Append(function ()
                self.is_enter_done = true
                for k,v in pairs(self.append_animators or {}) do
                    v.animator.enabled = false
                    FunctionUtil.SetCanvasGroupAlpha(v.canvas,1)
                    local pos = v.rtf.anchoredPosition
                    pos.x = 0
                    v.rtf.anchoredPosition = pos
                end
                self.elemsBinder.handle.enabled = true
                self.append_animators = {}
            end,1,1)
        end
    end

    if #items > 0 then
        elemsBinder.empty:SetActive(false)
    else
        elemsBinder.empty:SetActive(true)
    end

    local myData = rank_data.selfItem
    elemsBinder.fightingVal.text = myData.value
    local my_rank = myData.rank
    if my_rank >= 1000 then
        my_rank = "999+"
    elseif my_rank <= -1 then
        my_rank = i18NStr.ai_study_academy_pk_absent
    end

    if not playaim then
        self.mahjongStudyModel:SetCacheRankData({rank =  myData.rank})
    end
    elemsBinder.myRank.text = my_rank
end

function M:PlayRankAnim()
    local rank_data = self.rank_data
    if rank_data == nil then
        return
    end
    local myData = rank_data.selfItem
    local cache_rank_data = self.mahjongStudyModel:GetCacheRankData()
    if cache_rank_data and myData.rank ~= cache_rank_data.rank then
        if myData.rank > cache_rank_data.rank then
            --下降
            self:PlayRankChangeAni(-1)
        else
            --上升
            self:PlayRankChangeAni(1)
        end
    end
    self.mahjongStudyModel:SetCacheRankData({ rank = myData.rank })
end



function M:RefrshMatch()

    local data = self.game_data
    local list_tb = {}
    local modules = data.modules
    table.sort(modules,function(a,b)
        return a.moduleId < b.moduleId
    end)

    for idx,v in pairs(matchings or {}) do
        local m_data = modules[idx]
        local item = {
            bg         = v.bg,
            title      = v.title,
            tag        = v.tag,
            moduleId   = m_data.moduleId,
            classifyId = m_data.classifyId,
            unLock     = m_data.unLock
        }
        table.insert(list_tb,item)
    end
    self.matching_list_view:UpdateListData(list_tb)
    self.displayTable:Append(function ()
        for k,v in pairs(self.append_animators2 or {}) do
            v.animator.enabled = false
            FunctionUtil.SetCanvasGroupAlpha(v.canvas,1)
        end
        self.append_animators2 = {}
    end,1,1)
end

function M:RefreshTask()

    --任务状态
    local task_data = self.game_data.TaskProgressWithAwards[1]
    if task_data == nil then
       return
    end

    local elemsBinder = self.elemsBinder
    local has_avatar = false
    for k,go in pairs(elemsBinder.awards or {}) do
        local award = task_data.awards[k]
        if award then
            local ele = CommonHelper.GetUIElemBinder(go)
            go:SetActive(true)
            local itemId = award.itemId
            local item_cfg = Configuration.item_config[itemId]
            if item_cfg then
                local item_type = item_cfg.type
                if item_type == EnumDefine.ItemType.AvatarFrame then
                    ele.avatar.gameObject:SetActive(true)
                    ele.goods.gameObject:SetActive(false)
                    CommonHelper.SetAvatarFrame(itemId,ele.avatar)
                    ele.num.text = "x"..award.count
                    has_avatar = true
                else
                    ele.avatar.gameObject:SetActive(false)
                    ele.goods.gameObject:SetActive(true)
                    ele.goods.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                    ele.goods:SetNativeSize()
                    ele.num.text = "x"..award.count
                end
            end

            --是否领取
            if task_data.taskProgress.status == EnumDefine.TaskStatus.Received then
                ele.mask:SetActive(true)
                has_avatar = false
            else
                ele.mask:SetActive(false)
            end

            if task_data.taskProgress.status == EnumDefine.TaskStatus.Finish then
                ele.redPoint:SetActive(true)
            else
                ele.redPoint:SetActive(false)
            end
        else
            go:SetActive(false)
        end
    end

    local taskProgress = task_data.taskProgress
    elemsBinder.progressTxt.text = string.format("%s/%s",taskProgress.times,taskProgress.awardTimes)
    elemsBinder.progress.fillAmount = taskProgress.times / taskProgress.awardTimes

    local show_bubble = has_avatar
    elemsBinder.bubble:SetActive(show_bubble)

end

function M:SetActive(flag)
    self.go:SetActive(flag)
    self.is_active = flag
end

function M:StopCountDownTimer()
    
    if self.countDownTimer then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
end

function M:Destroy()
    if self.displayTable then
        self.displayTable:Clear()
        self.displayTable = nil
    end
    self:StopCountDownTimer()
end

function M:PlayRankChangeAni(dir)
    local elemsBinder = self.elemsBinder
    local anim_name = ""
    if dir == -1 then
        anim_name = "MS_RankAnim_Down"
    elseif dir == 1 then
        anim_name = "MS_RankAnim_Up"
    end
    elemsBinder.rankAnim.enabled = true
    elemsBinder.rankAnim:Play(anim_name)
    self:StopCountDownTimer()
    self.countDownTimer = self.displayTable:Append(function ()
        elemsBinder.rankAnim.enabled = false
    end,1,1)
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    local matchItemEle = CommonHelper.GetUIElemBinder(elemsBinder.matchItem)
    matchItemEle.matchingTxt.text = i18NStr.ai_study_academy_pk_matching
    matchItemEle.pkTxt.text = i18NStr.ai_study_academy_pk_match
    elemsBinder.pkName.text = i18NStr.ai_study_academy_pk_pt
    
    local rankEle = CommonHelper.GetUIElemBinder(elemsBinder.rankItem)
    rankEle.fightingName.text = i18NStr.ai_study_academy_pk_pt

    elemsBinder.headerTitle.text = i18NStr.ai_study_academy_pk_task_weekly
    elemsBinder.bubbleContent.text = i18NStr.ai_study_academy_pk_task_firstly
    elemsBinder.emptyDesc.text = i18NStr.RANK_EMPTY_NEW
end

return M