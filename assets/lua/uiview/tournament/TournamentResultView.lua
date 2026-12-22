--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/29 16:53:16
    Comment: 大會戰結果界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

local function GetCurRoundName(total, cur)
    if cur == 1 then
        return i18NStr.TOURNAMENT_RESULT_STAGE_NAME_START
    end
    if total == 1 then
        return i18NStr.TOURNAMENT_RESULT_STAGE_NAME_START
    end
    if total == 2 then
        if cur == 1 then
            return i18NStr.TOURNAMENT_RESULT_STAGE_NAME_START
        else
            return i18NStr.TOURNAMENT_RESULT_STAGE_NAME_FINAL
        end
    end
    if total == 3 then
        if cur == 1 then
            return i18NStr.TOURNAMENT_RESULT_STAGE_NAME_START
        elseif cur == 2 then
            return i18NStr.TOURNAMENT_RESULT_STAGE_NAME_SEMIFINAL
        else
            return i18NStr.TOURNAMENT_RESULT_STAGE_NAME_FINAL
        end
    end

    if total == 4 then
        if cur == 1 then
            return i18NStr.TOURNAMENT_RESULT_STAGE_NAME_START
        elseif cur == 2 then
            return string.format(i18NStr.TOURNAMENT_RESULT_STAGE_NAME_ROUND, cur)
        elseif cur == 3 then
            return i18NStr.TOURNAMENT_RESULT_STAGE_NAME_SEMIFINAL
        else
            return i18NStr.TOURNAMENT_RESULT_STAGE_NAME_FINAL
        end
    end
end

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(office_room_over)
    SoundManager.PauseAudioByType(SoundType.back,true)
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    self.office_room_over = office_room_over

    local cur_stage = office_room_over.matchStage
    if office_room_over.status ~= EnumDefine.OfficialSign.Deal then
        cur_stage = cur_stage - 1
    end

    local is_game_over = office_room_over.isGameOver --cur_stage == office_room_over.stageNum
    local is_win = office_room_over.rank <= office_room_over.qualifyNum

    if is_win and is_game_over and office_room_over.rank ~= 1 then
        is_win = false
    end
    uiElemsBinder.fail_root:SetActive(not is_win)
    uiElemsBinder.win_root:SetActive(is_win)
    
    local is_show_close = not is_win or is_game_over
    --uiElemsBinder.closeBtn:SetActive(is_show_close)
    uiElemsBinder.closeBtn:SetActive(false)
    
    --去掉
    uiElemsBinder.more_time_btn:SetActive(false)
    uiElemsBinder.round_layout:SetActive(false)
    local round_list = uiElemsBinder.round_list
    if not is_win then
        round_list = uiElemsBinder.round_faild_list
    end
    local round_root
    for _, root in ipairs(round_list) do
        if _ == office_room_over.stageNum then
            round_root = root
            root:SetActive(true)
        else
            root:SetActive(false)
        end
    end
    if round_root == nil then
        logError("not match round info %s", TableUtil.ToString(office_room_over))
        return
    end

    local roundElemsBinder = CommonHelper.GetUIElemBinder(round_root)
    local cur_win_num = 0
    local total_num = office_room_over.matchJoinNum
    local win_bg_key = "tournament_icon_champion"
    local win_name_key = "tournament_text_champion"
    if not is_win then
        win_bg_key = "tournament_icon_champion2"
        win_name_key = "tournament_text_champion2"
    end
    roundElemsBinder.bg_win.sprite = LocalizationUtil.GetLanSprite(win_bg_key, EnumDefine.AtlasName.TournamentResult, self.uiResLoaderCmptCache)
    if roundElemsBinder.bg_win2 ~= nil then
        roundElemsBinder.bg_win2.sprite = LocalizationUtil.GetLanSprite(win_bg_key, EnumDefine.AtlasName.TournamentResult, self.uiResLoaderCmptCache)
    end
    roundElemsBinder.icon_win.sprite = LocalizationUtil.GetLanSprite(win_name_key, EnumDefine.AtlasName.TournamentResult, self.uiResLoaderCmptCache)
    roundElemsBinder.icon_win:SetNativeSize()
    --根节点的动画会先隐藏round节点，所以需要延迟播放
    local delay_play_anim_fun = function()
        logWarn("delay_play_anim_fun %s", cur_stage)
        for i = 1,  office_room_over.stageNum do
            local node = roundElemsBinder.node_list[i]
            local elemsBinder = CommonHelper.GetUIElemBinder(node)
            if i == (cur_stage + 1) then
                if is_win then
                    elemsBinder.close:SetActive(true)
                    elemsBinder.open:SetActive(false)
                    elemsBinder.closeAnimator:Play("Tocloseunlock_vfx_Anima")
                    self.timerTable:Append(function ()
                        elemsBinder.close:SetActive(false)
                        elemsBinder.open:SetActive(true)
                        elemsBinder.openAnimator:Play("ToOpen_vfx_Anima")
                       end, 1, 1)
                else
                    elemsBinder.close:SetActive(true)
                    elemsBinder.open:SetActive(false)
                    elemsBinder.closeAnimator:Play("Toclosenolock_vfx_Anima")
                end
            elseif i <= cur_stage then
                elemsBinder.close:SetActive(false)
                elemsBinder.open:SetActive(true)
                --elemsBinder.openAnimator:Play("ToOpenNormail_vfx_Anima")
                elemsBinder.openAnimator:Play("ToOpen_vfx_Anima")
            else
                elemsBinder.close:SetActive(true)
                elemsBinder.open:SetActive(false)
                elemsBinder.closeAnimator:Play("TocloseunlockNormal_vfx_Anima")
            end
        end
    end

    for i = 1,  office_room_over.stageNum do
        local node = roundElemsBinder.node_list[i]
        local elemsBinder = CommonHelper.GetUIElemBinder(node)
        elemsBinder.closeAnimator = elemsBinder.close:GetComponent("Animator")
        elemsBinder.openAnimator = elemsBinder.open:GetComponent("Animator")
        if i == (cur_stage + 1) then
            if is_win then
                elemsBinder.close:SetActive(true)
                elemsBinder.open:SetActive(false)
            else
                elemsBinder.close:SetActive(true)
                elemsBinder.open:SetActive(false)
            end
        elseif i <= cur_stage then
            elemsBinder.close:SetActive(false)
            elemsBinder.open:SetActive(true)
        else
            elemsBinder.close:SetActive(true)
            elemsBinder.open:SetActive(false)
        end
        --elemsBinder.round_name.text = GetCurRoundName(office_room_over.stageNum, i)
        elemsBinder.name_txt.text = string.format("%d", total_num)
        total_num = math.ceil((office_room_over.qualifyNum * total_num) / office_room_over.playerCount)
        if i == cur_stage then
            cur_win_num = total_num
        end
        if elemsBinder.last_txt ~= nil then
            elemsBinder.last_txt.text = i18NStr.TOURNAMENT_RESULT_RANKING_AWARD
        end
    end
    local progress = cur_stage / office_room_over.stageNum
    local size = roundElemsBinder.bar_bg.sizeDelta
    size.x = size.x * progress
    roundElemsBinder.bar_bg.sizeDelta = size
    uiElemsBinder.round_progress.text = office_room_over.leftTable--office_room_over.stageNum - cur_stage 
    -- if cur_stage == office_room_over.stageNum then
    --     uiElemsBinder.round_layout:SetActive(false)
    -- end

    if is_game_over then
        uiElemsBinder.lose_num.text = office_room_over.rank
        uiElemsBinder.win_num.text = office_room_over.rank
        if is_win then
            uiElemsBinder.round_progress_name.text = ""
            uiElemsBinder.round_progress.text = ""
            uiElemsBinder.zhuo_name.text = ""
            uiElemsBinder.title_success_img.sprite = LocalizationUtil.GetLanSprite("tournament_text_title3", EnumDefine.AtlasName.TournamentResult, self.uiResLoaderCmptCache)
            uiElemsBinder.title_success_img:SetNativeSize()
            if office_room_over.rank == 1 then
                if roundElemsBinder.bg ~= nil then
                    roundElemsBinder.bg:SetActive(true)
                end
                if roundElemsBinder.bg_lose ~= nil then
                    roundElemsBinder.bg_lose:SetActive(false)
                end
            else
                if roundElemsBinder.bg ~= nil then
                    roundElemsBinder.bg:SetActive(false)
                end
                if roundElemsBinder.bg_lose ~= nil then
                    roundElemsBinder.bg_lose:SetActive(true)
                end
            end
            uiElemsBinder.more_time_btn:SetActive(false)
            uiElemsBinder.win_final:SetActive(true)
            uiElemsBinder.win_num.gameObject:SetActive(false)
        else
            if roundElemsBinder.bg ~= nil then
                roundElemsBinder.bg:SetActive(false)
            end
            if roundElemsBinder.bg_lose ~= nil then
                roundElemsBinder.bg_lose:SetActive(true)
            end
            --失败
            uiElemsBinder.final_node:SetActive(true)
            uiElemsBinder.middle_node:SetActive(false)
            local failFinalBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.final_node)
            failFinalBinder.final_rank_txt.text = office_room_over.rank
            local awards = office_room_over.userAward
            if awards ~= nil then
                self.award_list_view = SimpleListView.new(failFinalBinder.goodsGrid, failFinalBinder.goodsItem, self.OnInitAwardGoods, self.OnUpdateAwardGoods, self)
                self.award_list_view:UpdateListData(awards)
            end
            failFinalBinder.tips.gameObject:SetActive(awards ~= nil and #awards > 0)
        end
    else
        if is_win then
            uiElemsBinder.win_num.text = office_room_over.qualifyRank
            uiElemsBinder.title_success_img.sprite = LocalizationUtil.GetLanSprite("tournament_text_title1", EnumDefine.AtlasName.TournamentResult, self.uiResLoaderCmptCache)
            uiElemsBinder.title_success_img:SetNativeSize()
        else
            uiElemsBinder.lose_num.text = cur_win_num + 1
            uiElemsBinder.final_node:SetActive(false)
            uiElemsBinder.middle_node:SetActive(true)
        end
    end
    --去掉
    uiElemsBinder.final_node:SetActive(false)
    uiElemsBinder.middle_node:SetActive(false)
    if is_win then
        uiElemsBinder.animator:Play("TournamentResultPanelWin_vfx_Anima")
        uiElemsBinder.animator:Update(0)
        SoundManager.Play(EnumDefine.SoundName.MatchPromotion, SoundType.UIBg)
    else
        local cur_lan = LocalizationUtil.GetLanguage()
        if cur_stage == office_room_over.stageNum and (cur_lan == LanguageType.Korean or cur_lan == LanguageType.Japanese) then
            uiElemsBinder.title_fail_img.sprite = LocalizationUtil.GetLanSprite("tournament_text_tiitle4", EnumDefine.AtlasName.TournamentResult, self.uiResLoaderCmptCache)
            uiElemsBinder.title_fail_img:SetNativeSize()
        end
        uiElemsBinder.animator:Play("TournamentResultPanelLose_vfx_Anima")
        uiElemsBinder.animator:Update(0)
    end

    if is_win and (cur_stage / office_room_over.stageNum) < 1 then
        --记录临时结束信息
        GameModules.ModelMgr:GetModel(EModelType.Match):SetTempRoomOverData(office_room_over)
    else
        GameModules.ModelMgr:GetModel(EModelType.Match):SetTempRoomOverData(nil)
    end

    csharp.AnimEventTrigger.GetOrAdd(self.ViewGo).luaFunc = function(idx)
        if idx == 1 then
            delay_play_anim_fun()
        else
            --发送准备好了消息
            -- if not is_show_close then
            --     GameModules.ModelMgr:GetModel(EModelType.Match):readyOfficialNext(office_room_over.officialID, office_room_over.matchID, cur_stage + 1)
            -- end
        end
    end

    if is_game_over then
        --冠军显示冠军界面
        self.timerTable:Append(function()
            UIHelper.ShowView(UIViewDef.TournamentChampion, office_room_over)
            self:Close()
        end, 3, 1)
    else
        self.timerTable:Append(function()
             --发送准备好了消息
             if not is_show_close then
                GameModules.ModelMgr:GetModel(EModelType.Match):readyOfficialNext(office_room_over.officialID, office_room_over.matchID, cur_stage + 1)
            end
        end, 2.5, 1)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.more_time_btn, self.OnClickMoreTime)
    UITools.AddSelfClickHandle(self, uiElemsBinder.gift_btn, self.OnClickGift)

    Event.AddSelfListener(self, NetEvt.readOfficialMatch, self.OnReadOfficialMatch)
    Event.AddSelfListener(self , NetEvt.cmd_official_stage_left, self.OnCMDOfficialStageLeft)
    Event.AddSelfListener(self, NetEvt.readyOfficialNext, self.OnReadyOfficialNext)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
    --打开官方赛界面
    UIHelper.ShowView(UIViewDef.TournamentOffice,nil,EnumDefine.MatchType.Full)
    GameHelper.PlayDefaultBGM()
end

function M:OnClickMoreTime()
    self:Close()
    --打开官方赛界面
    UIHelper.ShowView(UIViewDef.TournamentOffice,nil,EnumDefine.MatchType.Full)
    Event.Brocast(InternalEvt.auto_sign_office_match, self.office_room_over.officialID)
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.AgainOffice, self.office_room_over.officialID)
end

function M:OnClickGift()
    --office_room_over.officialID
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    local list_data = matchModel:GetOfficeListData()
    if list_data ~= nil then
        for idx, data in ipairs(list_data) do
            if data.officialID == self.office_room_over.officialID then
                CommonHelper.ShowMessageBoxBtn1(i18NStr["TOURNAMENT_OFFICE_AWARD_" .. idx])
                return
            end
        end
    end
    local lang = LocalizationUtil.GetLanguageCode() 
    matchModel:readOfficialMatch(lang)
end

function M:OnClickAwardGoods(go, item_info)
    UIHelper.ShowView(UIViewDef.ItemTips, item_info.data, go.transform.position)
end

function M:OnInitAwardGoods(item_info)
    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickAwardGoods, item_info)
end

function M:OnUpdateAwardGoods(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local category = data.category
    if category == nil or category == EnumDefine.Category.Item then
        local cfg_item = Configuration.item_config[data.itemID]
        if cfg_item == nil then
            logError("cfg_item not exist %s", data.itemID)
            return
        end

        --头像框
        if cfg_item.type == EnumDefine.ItemType.AvatarFrame then
            elemsBinder.icon.gameObject:SetActive(false)
            if elemsBinder.avatarFrame ~= nil then
                elemsBinder.avatarFrame:SetActive(true)
                local frame_id = data.itemID
                CommonHelper.SetAvatarFrame(frame_id,elemsBinder.avatarFrame.transform)
            end
        else
            if elemsBinder.avatarFrame ~= nil then
                elemsBinder.avatarFrame:SetActive(false)
            end
            elemsBinder.icon.gameObject:SetActive(true)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        end
      
        elemsBinder.lockRoot:SetActive(cfg_item.is_lock == 1)
        local item_type = cfg_item.type
        if item_type == EnumDefine.ItemType.Tablecloth then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect  then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        else
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg_item.frame)
    elseif category == EnumDefine.Category.Skin then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Skin, data.itemID)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_light")
    elseif category == EnumDefine.Category.Emotion then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Emoji, data.itemID)
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_light")
    end
    
    elemsBinder.numTxt.text = data.num
    elemsBinder.icon:SetNativeSize()
end

function M:OnReadOfficialMatch()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    local list_data = matchModel:GetOfficeListData()
    if list_data ~= nil then
        for idx, data in ipairs(list_data) do
            if data.officialID == self.office_room_over.officialID then
                CommonHelper.ShowMessageBoxBtn1(i18NStr["TOURNAMENT_OFFICE_AWARD_" .. idx])
                return
            end
        end
    end
end

function M:OnCMDOfficialStageLeft(data)
    if data ~= nil and data.left ~= nil then
        self.uiElemsBinder.round_progress.text = data.left
    end
end

function M:OnReadyOfficialNext(data)
    --打开匹配界面
    --UIHelper.ShowView(UIViewDef.OfficeMatching, {rule = {playerCount = 3}})
    if self.office_room_over.playerCount == 3 then
        UIHelper.ShowView(UIViewDef.OfficeMatching3P, {rule = {playerCount = self.office_room_over.playerCount}})
    else
        UIHelper.ShowView(UIViewDef.OfficeMatching, {rule = {playerCount = self.office_room_over.playerCount}})
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.more_time_txt.text = i18NStr.TOURNAMENT_RESULT_ONE_MORE_TIME
    uiElemsBinder.round_progress_name.text = i18NStr.TOURNAMENT_RESULT_WAIT_NAME
    uiElemsBinder.zhuo_name.text = i18NStr.TOURNAMENT_RESULT_ZHUO_NAME
    uiElemsBinder.fail_txt.text = i18NStr.TOURNAMENT_RESULT_TITLE_FAIL

    local failFinalBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.final_node)
    LocalizationUtil.UpdateUILanguage(failFinalBinder)
end

return M
