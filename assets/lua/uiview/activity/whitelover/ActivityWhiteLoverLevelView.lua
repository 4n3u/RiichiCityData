--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/2/17 14:28:01
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)

local LevelType = {
    Story = 0,
    Boss = 1,
    EX  = 2
}

local lightColor = Color.New(1, 1, 1, 1)   
local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1) 

local TaskStatus = EnumDefine.TaskStatus

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.whiteLoverModel = GameModules.ModelMgr:GetModel(EModelType.WhiteLoverModel)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.bossBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.bossNode)
    self.storyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.storyNode)
    self.level_data = nil
    self.story_idx = 0  --剧本编号
    self.boss_idx = 0   --boss编号
    self.activity_id = nil
    self.grayMat = uiElemsBinder.grayImg.material
    self.normalMat = nil
end

function M:OnShow(data,activity_id)
    self.level_data = data
    self.activity_id = activity_id
    if self.level_data then
        self:RefreshLevelInfo()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    --Boss
    local bossBinder = self.bossBinder
    UITools.AddSelfClickHandle(self, bossBinder.challengeBtn, self.OnClickChallenge)
    --剧情
    local storyBinder = self.storyBinder
    UITools.AddSelfClickHandle(self, storyBinder.watchBtn, self.OnClickWatch)

    for idx,go in pairs(uiElemsBinder.awardList or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickGoodsItem,idx)
    end

    UITools.AddSelfClickHandle(self, uiElemsBinder.title.gameObject, self.OnClickTitleItem)
end

--取消订阅时间
function M:OnUnInitEvent()
   
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
end

function M:RefreshLevelInfo()
    local uiElemsBinder = self.uiElemsBinder
    local level_data = self.level_data
    local is_story = level_data.type == LevelType.Story
    local status = level_data.status

    if is_story then  --剧情
        --确定是那个一个剧本
        local levels = self.whiteLoverModel:GetLevelData()
        local idx = 0
        for k,v in pairs(levels or {}) do
            if v and v.type == LevelType.Story then
                idx = idx + 1
                if v.level == level_data.level then
                    break
                end
            end
        end

        self.story_idx = idx
        local story_cfg = self.whiteLoverModel:GetStoryByIdx(self.story_idx)
        uiElemsBinder.bossNode:SetActive(false)
        uiElemsBinder.storyNode:SetActive(true)
        local is_open = status ~= TaskStatus.Lock
        uiElemsBinder.levelName.text = is_open and  string.format("Ep.%s - %s",level_data.level, i18NStr[story_cfg.title or ""]) or i18NStr.ACT_TALENT_NOT_UNLOCK 
        
        local storyBinder = self.storyBinder
        storyBinder.watchBtn:SetActive(is_open)
        storyBinder.unLock:SetActive(not is_open)
        storyBinder.descStory.text = is_open and i18NStr[story_cfg.desc or ""] or i18NStr.activity_Marionette_btn_006 
        --关卡角色显示
        local roles = story_cfg.coverRole or {}
        if #roles >= 2 then
            storyBinder.storyRole1.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverLevel","role_"..roles[1])
            storyBinder.storyRole2.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverLevel","role_"..roles[2])
            storyBinder.storyRole1:SetNativeSize()
            storyBinder.storyRole2:SetNativeSize()
            storyBinder.storySingle.gameObject:SetActive(false)
            storyBinder.storyRole1.gameObject:SetActive(is_open)
            storyBinder.storyRole2.gameObject:SetActive(is_open)
        else
            storyBinder.storyRole1.gameObject:SetActive(false)
            storyBinder.storyRole2.gameObject:SetActive(false)
            storyBinder.storySingle.gameObject:SetActive(is_open)
            local role_id = roles[1] or 50000
            storyBinder.storySingle.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverLevel","role_"..role_id)
            storyBinder.storySingle:SetNativeSize()
        end
        --背景
        if story_cfg.coverBg  then
            uiElemsBinder.headerBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverLevel",story_cfg.coverBg)
        end

        local is_finish = status == TaskStatus.Finish or status == TaskStatus.Received

        if is_open == false or is_finish then
            uiElemsBinder.headerBg.material = self.grayMat
            storyBinder.storySingle.material = self.grayMat
            storyBinder.storyRole1.material = self.grayMat
            storyBinder.storyRole2.material = self.grayMat
        else
            uiElemsBinder.headerBg.material = self.normalMat 
            storyBinder.storySingle.material = self.normalMat
            storyBinder.storyRole1.material = self.normalMat
            storyBinder.storyRole2.material = self.normalMat
        end
    else 
        --确定是那个一个Boss
        local levels = self.whiteLoverModel:GetLevelData()
        local idx = 0
        for _,v in pairs(levels or {}) do
            if v and (v.type == LevelType.Boss or v.type == LevelType.EX)  then
                idx = idx + 1
                if v.level == level_data.level then
                    break
                end
            end
        end   
        self.boss_idx = idx
        --Boss
        local boss_confg = Configuration.boss_config[idx]
        if boss_confg == nil then
            return 
        end

        if boss_confg.special_boss then
            uiElemsBinder.hpBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverMain","center_levelinformation_progressrate_02_background")
            uiElemsBinder.hpFill.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverMain","center_levelinformation_progressrate_02_fill")
        else
            uiElemsBinder.hpBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverMain","center_levelinformation_progressrate_01_background")
            uiElemsBinder.hpFill.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverMain","center_levelinformation_progressrate_01_fill")
        end
        uiElemsBinder.hpBg:SetNativeSize()
        uiElemsBinder.hpFill:SetNativeSize()
        uiElemsBinder.bossNode:SetActive(true)
        uiElemsBinder.storyNode:SetActive(false)
        local is_lock = status == TaskStatus.Lock
        if level_data.type == LevelType.EX then
            uiElemsBinder.levelName.text = is_lock and i18NStr.activity_Marionette_btn_006 or string.format("Ex.%s - %s",level_data.level - 17,i18NStr[boss_confg.boss_name])
        else
            uiElemsBinder.levelName.text = is_lock and i18NStr.activity_Marionette_btn_006 or string.format("Ep.%s - %s",level_data.level,i18NStr[boss_confg.boss_name])
        end

        local bossBinder = self.bossBinder
        local is_open = status == TaskStatus.Doing or status == TaskStatus.Todo
        local is_finish = status == TaskStatus.Finish or status == TaskStatus.Received
        bossBinder.unLock:SetActive(is_lock)
        bossBinder.open:SetActive(is_open)
        bossBinder.pass:SetActive(is_finish)
        bossBinder.descBoss.text = is_lock and i18NStr.activity_Marionette_btn_006 or  i18NStr[boss_confg.level_desc]
        bossBinder.done:SetActive(is_finish)
        local boss_id = level_data.boss           

        if boss_id == 0 then
            --狼
            bossBinder.boss.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverBattle","boss_0_normal")
            bossBinder.boss:SetNativeSize()
            bossBinder.boss.transform.localScale = cache_vec3:Set(0.8,0.8,0.8)
            bossBinder.boss.transform.localPosition = cache_vec3:Set(3.4,416,0)
        else
            bossBinder.boss.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverLevel","boss_"..boss_id)
            bossBinder.boss:SetNativeSize()
            bossBinder.boss.transform.localScale = cache_vec3:Set(1,1,1)
            bossBinder.boss.transform.localPosition = cache_vec3:Set(-5,360,0)
        end
        bossBinder.boss.material = is_finish and self.grayMat or self.normalMat
        uiElemsBinder.headerBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverLevel",boss_confg.cover_scene )
        bossBinder.boss.gameObject:SetActive(not is_lock)

        local less_hp = level_data.bossCurHitPoints
        local total_hp = level_data.bossHitPoints
        if boss_confg.show_hp then
            total_hp = boss_confg.show_hp
            less_hp = boss_confg.show_hp - (level_data.bossHitPoints -  level_data.bossCurHitPoints)
        end

        if is_lock then
            bossBinder.hpSlider.fillAmount = less_hp / total_hp
            local show_hp = CommonHelper.SplitNumberByChar(less_hp,3,",")
            bossBinder.hpTxt.text = string.format("%s：%s",i18NStr.activity_Marionette_HP_001,show_hp)
        elseif is_finish then
            bossBinder.hpSlider.fillAmount = 0
            bossBinder.hpTxt.text = ""
        else
            bossBinder.hpSlider.fillAmount = less_hp / total_hp
            local show_hp = CommonHelper.SplitNumberByChar(less_hp,3,",")
            bossBinder.hpTxt.text = string.format("%s：%s",i18NStr.activity_Marionette_HP_001,show_hp)
        end

        if is_lock or is_finish then
            uiElemsBinder.headerBg.material = self.grayMat
        else
            uiElemsBinder.headerBg.material = self.normalMat 
        end

    end

    --奖励
    local awards = level_data.award    
    for idx,go in pairs(uiElemsBinder.awardList or {}) do
        if idx <= #awards then
            local data = awards[idx]
            if data.category == EnumDefine.Category.Title then
                uiElemsBinder.title.gameObject:SetActive(true)
                CommonHelper.LoadTitle(uiElemsBinder.title, data.itemId, self.uiResLoaderCmptCache)
                if status == EnumDefine.TaskStatus.Received then
                    uiElemsBinder.title.color = greyColor
                    uiElemsBinder.titleGet:SetActive(true)
                else
                    uiElemsBinder.title.color = lightColor
                    uiElemsBinder.titleGet:SetActive(false)
                end
            else
                go:SetActive(true)
                local elemsBinder = CommonHelper.GetUIElemBinder(go)
                local item_cfg = Configuration.item_config[data.itemId]
                elemsBinder.numTxt.text = data.count
                if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                    elemsBinder.icon.gameObject:SetActive(false)
                    if elemsBinder.avatarFrame ~= nil then
                        local frame_id = data.itemId
                        elemsBinder.avatarFrame:SetActive(true)
                        CommonHelper.SetAvatarFrame(frame_id,elemsBinder.avatarFrame.transform)
                    end
                else
                    elemsBinder.icon.gameObject:SetActive(true)
                    if elemsBinder.avatarFrame ~= nil then
                        elemsBinder.avatarFrame:SetActive(false) 
                    end
                    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                    elemsBinder.icon:SetNativeSize()
                    if item_cfg.type == EnumDefine.ItemType.Tablecloth then
                        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                    else
                        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
                    end
                end
                elemsBinder.mask:SetActive(status == EnumDefine.TaskStatus.Received)
            end
        else
            go:SetActive(false)
        end
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickChallenge()

    --活动是否已经结束
    local is_end = self.whiteLoverModel:GetIsExTime()
    if is_end then
        CommonHelper.ShowTips(i18NStr.activity_Marionette_tip_001)
        return 
    end
    
    CommonHelper.GameFlowLog("activity_FA_info_battle_click",self.level_data.level)
    local main_page_data = self.whiteLoverModel:GetMainPageData()
    if main_page_data then
        local less_num = self:GetItemNum()
        if less_num <= 0 then
            CommonHelper.ShowTips(i18NStr.activity_Marionette_btn_007)
        else
            UIHelper.ShowView(UIViewDef.ActivityWhiteLoverBattle,self.activity_id,self.level_data,self.boss_idx)
            self:Close()
        end
    end
end

function M:OnClickWatch()
    local is_act_end = self.whiteLoverModel:GetIsExTime()
    if is_act_end and self.level_data.status == EnumDefine.TaskStatus.Todo then
        CommonHelper.ShowTips(i18NStr.activity_Marionette_tip_001)
        return
    end
    CommonHelper.GameFlowLog("activity_FA_info_view_click",self.level_data.level)
    local story_cfg = self.whiteLoverModel:GetStoryByIdx(self.story_idx)
    CommonHelper.PlayStoryByConfig(story_cfg,function (id,skip)
        if skip then
            CommonHelper.GameFlowLog("activity_FA_story_skip_click",self.level_data.level)
        end
        if self.level_data and self.level_data.status ~= EnumDefine.TaskStatus.Finish and self.level_data.status ~= EnumDefine.TaskStatus.Received  then
            --标记已完成
            self.whiteLoverModel:fantasyAdvTriggerStory(self.activity_id,self.level_data.level)
        end
        self:Close()
    end,true)

end

function M:GetItemNum()
    local num = self.bagpackModel:GetItemNum(10071)
    return num
end

function M:OnClickGoodsItem(go,idx)
    
    local level_data = self.level_data
    if level_data == nil  then
        return
    end
    local id = level_data.award[idx].itemId
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnClickTitleItem(go)
    local level_data = self.level_data
    if level_data == nil  then
        return
    end
    local id = level_data.award[1].itemId
    UIHelper.ShowView(UIViewDef.TitleTipsPanel, id, go.transform.position)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.rewardTxt.text = i18NStr.ACT_WV_REWARDS_1

    local bossBinder = self.bossBinder
    bossBinder.unLockTxt.text = i18NStr.activity_Marionette_btn_006
    bossBinder.challengeTxt.text = i18NStr.activity_Marionette_btn_005

    local storyBinder = self.storyBinder
    storyBinder.watchTxt.text = i18NStr.activity_Marionette_btn_004
    storyBinder.unLockTxt.text = i18NStr.activity_Marionette_btn_006
end

return M
