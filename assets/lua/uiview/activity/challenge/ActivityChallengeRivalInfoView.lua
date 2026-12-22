--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/9/5 11:29:47
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.challengeModel = GameModules.ModelMgr:GetModel(EModelType.ChallengeModel)
    self.rival_info = nil
    self.challenge_type = 0
    self.role_lv = 0
end

function M:OnShow(rival_info, challenge_type, role_lv, activity_data,is_ex_time)

    log("rival_info is %s",TableUtil.ToString(rival_info))
    self.activity_data = activity_data
    self.rival_info = rival_info
    self.challenge_type = challenge_type
    self.role_lv = role_lv
    self.is_ex_time = is_ex_time
    self:RefreshRivalInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.challengeBtn,self.OnClickChallenge)

    for k,v in pairs(uiElemsBinder.rewards or {}) do
        UITools.AddSelfClickHandle(self,v,self.OnClickGoods,k)
    end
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

function M:OnClickClose()
    self:Close()
end

function M:OnClickChallenge()

    if self.is_ex_time then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end

    if self.rival_info then
        --判断行动点是否足够
        local main_page_data = self.challengeModel:GetMainPageData()
        local arena_data = self.challengeModel:GetArenaData(self.challenge_type)
        if arena_data.leftDefeatBossTimes <= 0 and self.rival_info.phase < 4 then
            --挑战次数不足
            CommonHelper.ShowTips(i18NStr.ACT_BATTLE_TIMES_LIMIT)
            return
        end
        if main_page_data.actPoints > 0 then
            UIHelper.ShowView(UIViewDef.ActivityChallengeBattle, self.activity_data, self.rival_info, self.challenge_type)
            self:Close()
        else
            --提示
            CommonHelper.ShowTips(i18NStr.ACT_BATTLE_POINTS_LIMIT)
        end
    end
end

function M:OnClickGoods(go,idx)

    local award =  self.rival_info.award[idx]
    if award then
        local id = award.itemId
        local num = award.count
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
    end
end

function M:RefreshRivalInfo()
    if self.rival_info then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.hpVal.text = self.rival_info.hitPoints
        uiElemsBinder.defenseVal.text = self.rival_info.def
        uiElemsBinder.attackVal.text = self.rival_info.atk

        if self.rival_info.phase>= 4 then
            uiElemsBinder.stage.gameObject:SetActive(false)
            uiElemsBinder.unKnow:SetActive(true)
            uiElemsBinder.role.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeArena", "blazingsoul_icon_npc_boss")
        else
            uiElemsBinder.unKnow:SetActive(false)
            uiElemsBinder.stage.gameObject:SetActive(true)
            uiElemsBinder.stage.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeArena","blazingsoul_text_"..self.rival_info.phase)
            uiElemsBinder.role.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeArena", "blazingsoul_icon_npc")
        end

        uiElemsBinder.flag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityChallengeRivalHead",string.format("blazingsoul_head_boss_%s_%s",self.challenge_type,self.rival_info.phase))
        local awards = self.rival_info.award
        local award_title = nil --称号
        local role_lv = self.role_lv
        local is_lock = role_lv < self.rival_info.openLevel 
        --奖励
        for k,v in pairs(uiElemsBinder.rewards) do
            if k<= #awards then
                local data = awards[k]
                local id = data.itemId
                if data.category == EnumDefine.Category.Title then
                    local title_cfg_item = Configuration.title_config[id]
                    if title_cfg_item then
                        award_title = true
                        CommonHelper.LoadTitle(uiElemsBinder.roleTitle, id, self.uiResLoaderCmptCache)
                    end
                else
                    local item_cfg = Configuration.item_config[id]
                    if item_cfg then
                        v:SetActive(true)
                        local ele = CommonHelper.GetUIElemBinder(v)
                        ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                        ele.lockRoot.gameObject:SetActive(false)
                        ele.use.gameObject:SetActive(false)
                        ele.numTxt.text = data.count
                        ele.icon:SetNativeSize()
                        ele.avatarFrame:SetActive(false)
                        ele.icon.gameObject:SetActive(true)
                        local item_type = item_cfg.type
                        if item_type == EnumDefine.ItemType.Tablecloth then
                            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                        elseif item_type == EnumDefine.ItemType.SpecialEffect then
                            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                            ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                        elseif item_type == EnumDefine.ItemType.AvatarFrame then
                            --头像框
                            ele.avatarFrame:SetActive(true)
                            ele.icon.gameObject:SetActive(false)
                            CommonHelper.SetAvatarFrame(itemId,ele.avatarFrame.transform)
                        elseif item_cfg.id == 10020 then
                            ele.icon.transform.localScale = cache_vec3:Set(0.6, 0.6, 0.6)
                        else
                            ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
                        end
                    end
                end

            else
                v:SetActive(false)
            end
        end

        if award_title then
            uiElemsBinder.roleTitle.gameObject:SetActive(true)
        else
            uiElemsBinder.roleTitle.gameObject:SetActive(false)
        end
        uiElemsBinder.hasRec.gameObject:SetActive( #awards <= 0)
        uiElemsBinder.suitableLv.text = string.format(i18NStr.ACT_CL_BATTLE_LV,self.rival_info.recommendLevel)
        uiElemsBinder.unLockNode:SetActive(is_lock)
        uiElemsBinder.challengeBtn:SetActive(not is_lock)
        uiElemsBinder.unLockTxt.text = string.format(i18NStr.ACT_CL_ARV_LV,self.rival_info.openLevel)
    end
end     

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.ACT_CL_RIVAL_INFO
    uiElemsBinder.challengeTxt.text = i18NStr.ACT_CL_TO_CL
    uiElemsBinder.hpName.text = i18NStr.ACT_CL_HP
    uiElemsBinder.defenseName.text = i18NStr.ACT_CL_DEFENSE
    uiElemsBinder.attackName.text = i18NStr.ACT_CL_ATTACK
    uiElemsBinder.rewardTxt.text = i18NStr.ACT_CL_WIN_REWARD
    uiElemsBinder.hasRec.text = i18NStr.ACT_CL_AWARD_GET
end

return M
