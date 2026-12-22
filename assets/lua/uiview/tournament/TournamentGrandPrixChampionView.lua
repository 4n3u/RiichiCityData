--[[
    Copyright(c) HappyWoods
    Creator     : chase.chen
    Date        : 2023/2/23 20:16:08
    Comment: 大奖赛结算界面(包括胜利和失败,显示具体排名)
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
local rank_en_suffix = {
    [1] = "tournament_text_st",
    [2] = "tournament_text_nd",
    [3] = "tournament_text_rd",
    [4] = "tournament_text_th",
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type FavorabilitySettlementModel
    self.favorabilitySettlementModel = GameModules.ModelMgr:GetModel(EModelType.FavorabilitySettlement)
end

function M:OnShow(office_room_over)
    self.office_room_over = office_room_over
    self.timerTable = TimerTable.new()
    local is_win = office_room_over.rank <= office_room_over.qualifyNum
    local uiElemsBinder = self.uiElemsBinder
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    if office_room_over.rank == 1 then
        uiElemsBinder.animator:Play("TournamentChampionPanel_vfx_Anima")
    else
        uiElemsBinder.animator:Play("TournamentChampionPanel_NOvfx")
    end
    
    if office_room_over.userAward == nil or #office_room_over.userAward <= 0 then
        uiElemsBinder.centerLayout:SetActive(false)
        uiElemsBinder.centerLayoutNoAward:SetActive(true)
        uiElemsBinder.tipTxt:SetActive(false)
        local nameBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.centerLayoutNoAward)
        nameBinder.gameDescTxt.text = i18NStr.TOURNAMENT_CHAMPION_NOAWARD
        nameBinder.nickNameTxt.text = office_room_over.userNickname
        uiElemsBinder.simpleBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentGrandPrix", "grand_icon_champion3")
        if office_room_over.rank == 1 then
            uiElemsBinder.championNode:SetActive(true)
        else
            uiElemsBinder.championNode:SetActive(false)
        end
    else
        uiElemsBinder.centerLayout:SetActive(true)
        uiElemsBinder.centerLayoutNoAward:SetActive(false)
        uiElemsBinder.tipTxt:SetActive(true)
        local nameBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.centerLayout)
        nameBinder.nickNameTxt.text = office_room_over.userNickname
        local matchName =  LuaUtil.StringFormat(i18NStr.TOURNAMENT_MATCH_NAME, i18NStr["TOURNAMENT_MATCH_NAME_PLYAER_"..office_room_over.playerCount], office_room_over.matchJoinNum)
        if office_room_over.rank == 1 then
            --冠军
            nameBinder.gameDescTxt.text = string.format(i18NStr.TOURNAMENT_CHAMPION_TIPS, matchName)
            uiElemsBinder.simpleBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentGrandPrix", "grand_img_champion")
            uiElemsBinder.championNode:SetActive(true)
        else
            --非冠军
            nameBinder.gameDescTxt.text = string.format(i18NStr.TOURNAMENT_CHAMPION_AWARD, matchName)
            uiElemsBinder.simpleBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentGrandPrix", "grand_icon_champion")
            uiElemsBinder.championNode:SetActive(false)
        end
    end
    
    uiElemsBinder.win_num_txt.text = office_room_over.titleNum
    local userAward = office_room_over.userAward
    self:ShowCapture(false)
    self.award_list_view = SimpleListView.new(uiElemsBinder.rewardLayout, uiElemsBinder.rewardItem, self.OnInitAwardGoods, self.OnUpdateAwardGoods, self)
    if userAward == nil then
        userAward = {}
    end
    self.award_list_view:UpdateListData(userAward)
    uiElemsBinder.timeTxt.text = os.date("%Y.%m.%d %H:%M", os.time())
    SoundManager.Play(EnumDefine.SoundName.TournamentResultChampion, SoundType.UIBg)
    local isBigFirst = GameModules.ModelMgr:GetModel(EModelType.ReviewGuide):CheckGrandPrixFirstGuide(office_room_over)
    if is_win or isBigFirst then
        self.timerTable:Append(self.OnAnimationEnd, 1.35, 1, self, true)
    end
    
    local cur_language =  LocalizationUtil.GetLanguage()
    local lans = {LanguageType.Japanese, LanguageType.ChineseTraditional, LanguageType.English, LanguageType.Korean, LanguageType.ChineseSimplified}
    local rank_nodes = uiElemsBinder.rank_nodes
    for _, lan in ipairs(lans) do
        if cur_language == lan and office_room_over.rank ~= 1 then
            rank_nodes[_]:SetActive(true)
        else
            rank_nodes[_]:SetActive(false)
        end
    end
    for _, txt in ipairs(uiElemsBinder.ranks) do
        txt.text = office_room_over.qualifyRank
    end
    -- if office_room_over.rank == 1 then
    --     uiElemsBinder.titleImg.gameObject:SetActive(true)
    -- else
    --     uiElemsBinder.titleImg.gameObject:SetActive(false)
    -- end
    local qualifyRank = office_room_over.qualifyRank
    if cur_language == LanguageType.English and qualifyRank > 1 then
        local res_name = rank_en_suffix[qualifyRank]
        if res_name == nil then
            if qualifyRank >= 4 and qualifyRank <= 20 then
                res_name = rank_en_suffix[4]
            elseif qualifyRank >= 21 then
                local mod = qualifyRank % 10
                res_name = rank_en_suffix[mod]
                if res_name == nil then
                    res_name = rank_en_suffix[4]
                end
            end
            
        end
        uiElemsBinder.rankSuffix.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Champion, res_name)
        uiElemsBinder.rankSuffix:SetNativeSize()
    end

    -- local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    -- local room_data = matchModel:GetGrandPrixDataByOfficialId(self.office_room_over.timingID);
    -- if room_data.signItemList ~= nil then
    --     uiElemsBinder.costValue.text = "x"..room_data.signItemList[1].num;
    -- end
    if office_room_over.qualifyRank == 1 then
        uiElemsBinder.rT:SetActive(true)
    else
        uiElemsBinder.rT:SetActive(false)
    end
    --[[local isNeedPop = self.favorabilitySettlementModel:GetIsNeedPop()
    self.uiElemsBinder.moreTimeBtn.gameObject:SetActive(not isNeedPop)]]
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.screenshotBtn, self.OnClickScreenShot)
   -- UITools.AddSelfButtonClick(self, uiElemsBinder.moreTimeBtn, self.OnClickMoreTime)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okBtn, self.OnClickOk)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:StopAll()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:ShowCapture(b)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.screenshotBtn.gameObject:SetActive(not b)
    --uiElemsBinder.moreTimeBtn.gameObject:SetActive(not b)
    uiElemsBinder.okBtn.gameObject:SetActive(not b)

    uiElemsBinder.captureNode.gameObject:SetActive(b)
    uiElemsBinder.qRCode:SetActive(b)
end

function M:OnClickScreenShot()
    self:ShowCapture(true)
    self.timerTable:Append(function()
        GameModules.UIMgr:HideClickEffect()
        local uiCamera = GameModules.UIMgr:GetCamera()
        local texture = csharp.ScreenCaptureComp.CaptureWithCamera(uiCamera, DeviceManager.GetScreenWidth(), DeviceManager.GetScreenHeight())
        self:ShowCapture(false)
        UIHelper.ShowView(UIViewDef.ShareScreen,texture,2)
    end, 0.001, 1)
   
end

function M:OnClickMoreTime()
    self:Close()
    --打开官方赛界面
    UIHelper.ShowView(UIViewDef.TournamentOffice,nil,EnumDefine.MatchType.GrandPrix)
    --Event.Brocast(InternalEvt.auto_sign_office_match, self.office_room_over.officialID)
    --CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.AgainOffice, self.office_room_over.officialID)
end

function M:OnClickOk()
    local isNeedPop = self.favorabilitySettlementModel:GetIsNeedPop()
    if isNeedPop then
        local back_handler = function()
            UIHelper.HideView(UIViewDef.TournamentGrandPrixChampion)
            UIHelper.HideView(UIViewDef.FavorabilitySettlement)
            --打开官方赛界面
            UIHelper.ShowView(UIViewDef.TournamentOffice,nil,EnumDefine.MatchType.Full)
        end
       --[[ local again_handler = function()
            UIHelper.HideView(UIViewDef.TournamentGrandPrixChampion)
            UIHelper.HideView(UIViewDef.FavorabilitySettlement)
            --打开官方赛界面
            UIHelper.ShowView(UIViewDef.TournamentOffice,nil,EnumDefine.MatchType.GrandPrix)
        end
        self.favorabilitySettlementModel:CheckPopFavorability(back_handler,again_handler,true,1500)]]
        self.favorabilitySettlementModel:CheckPopFavorability(back_handler)
    else
        self:Close()
        --打开官方赛界面
        UIHelper.ShowView(UIViewDef.TournamentOffice,nil,EnumDefine.MatchType.Full)
    end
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
            elemsBinder.icon.gameObject:SetActive(true)
            if elemsBinder.avatarFrame ~= nil then
                elemsBinder.avatarFrame:SetActive(false)
            end
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        end

     
        elemsBinder.lockRoot:SetActive(cfg_item.is_lock == 1)
        local item_type = cfg_item.type
        if item_type == EnumDefine.ItemType.Tablecloth then
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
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

function M:OnAnimationEnd()
    if not GameModules.ModelMgr:GetModel(EModelType.ReviewGuide):CheckGrandPrixFirstGuidePop(self.office_room_over) then
        CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.BigReward)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)

    --处理文字超框问题
    if LocalizationUtil.GetLanguage() == LanguageType.English then

        uiElemsBinder.lan_txt[4].fontSize = 30
        uiElemsBinder.lan_txt[5].fontSize = 30
        --cn 的更长
        uiElemsBinder.tagJpImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Champion, "tournament_frame_titles_cn")
        uiElemsBinder.tagVFXImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Champion, "tournament_frame_titles_cn")
        uiElemsBinder.tagJpImg:SetNativeSize()
        uiElemsBinder.tagVFXImg:SetNativeSize()
    end
end

return M
