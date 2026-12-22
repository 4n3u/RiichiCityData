--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/21 11:44:09
    Comment: 个人信息基础界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local HeadInfoView = require "UIView/Common/HeadInfoView"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local SimpleListView = require "UIView/Common/SimpleListView"
---@class PersonalBaseView:HeadInfoView
local M = class(HeadInfoView)
local cache_vec3 = Vector3.New(0, 0, 0)
local cache_vec2 = Vector2.New(0, 0, 0)
local tab_clolors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(170 / 255, 168 / 255, 255 / 255),
    [3] = Color.New(168 / 255, 168 / 255, 168 / 255, 26 / 255),
}

local idx_to_gametype = {
    [1] = EnumDefine.GamePlayType.Rank,
    [2] = EnumDefine.GamePlayType.Match,
    [3] = EnumDefine.GamePlayType.Friend
}

local lizhi_mahjong_cfg = {
    [1] = {
        name_pos = {x = -189,y = 1.5},
        icon_pos = {x = -189,y = -20},
        tip_pos  = {x = -189,y = -30},
        bg_pos   = {x = -189,y = -100}
    },
    [2] = {
        name_pos = {x = 41,y = 1.5},
        icon_pos = {x = 41,y = -20},
        tip_pos  = {x = 41,y = -30},
        bg_pos   = {x = 41,y = -100}
    },
    [3] = {
        name_pos = {x = 276,y = 1.5},
        icon_pos = {x = 276,y = -30},
        tip_pos  = {x = 276,y = -30},
        bg_pos   = {x = 276,y = -100}
    },
}

local tw_mahjong_cfg = {

    [1] = {
        name_pos = {x = -373,y = 1.5},
        icon_pos = {x = -373,y = -20},
        tip_pos  = {x = -373,y = -30},
        bg_pos   = {x = -373,y = -100}
    },
    [2] = {
        name_pos = {x = -164,y = 1.5},
        icon_pos = {x = -164,y = -20},
        tip_pos  = {x = -164,y = -30},
        bg_pos   = {x = -164,y = -100}
    },
    [3] = {
        name_pos = {x = 263,y = 1.5},
        icon_pos = {x = 263,y = -30},
        tip_pos  = {x = 263,y = -30},
        bg_pos   = {x = 263,y = -100}
    },
    [4] = {
        name_pos = {x = 50,y = 1.5},
        icon_pos = {x = 50,y = -20},
        tip_pos  = {x = 50,y = -30},
        bg_pos   = {x = 50,y = -100}
    },
}


function M:ctor()
end

function M:OnInit(viewGo)
    self.position = EnumDefine.HeadPosition.Personal
    self.super.OnInit(self, viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
    --self.game_toggle = MultiToggleComp.new(uiElemsBinder.game_toggle, 1, tab_clolors, self.OnGameTypeChange, self)
    self.role_list_view = SimpleListView.new(uiElemsBinder.headContent, uiElemsBinder.headItem, self.OnInitRoleHead, self.OnUpdateRoleHead, self)
    self.curSelectedRoleList = nil
    ---@type UserBrief  当前界面的角色简介数据
    self.curUserBriefData = nil
    self.twBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.infoBG1)  
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()  
end

function M:OnRefresh(userID, is_popup, player_count,anonymous_name)
    self:OnShow(userID, is_popup, player_count,anonymous_name)
end

function M:OnShow(userID, is_popup, player_count,anonymous_name,subView)
    self.userID = userID
    self.is_popup = is_popup
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.playerModel = playerModel
    self.user_base_datas = {}
    self.player_count = player_count
    self.subView = subView
    local idx = 1
    --如果是自己，先查看是否有缓存数据 避免界面闪烁
    if playerModel:GetUserID() == userID then
        local user_base_datas = playerModel:GetMyUserBaseDatas()
        local game_type = idx_to_gametype[idx]
        if user_base_datas[game_type] ~= nil then
            self.user_base_datas[idx] = user_base_datas[game_type]
            --還是會刷新一次
            self.playerModel:userBaseData(self.userID, game_type, player_count)
            self.super.OnShow(self, user_base_datas[game_type][player_count], player_count,anonymous_name)
        else
            self.super.OnShow(self, nil, player_count,anonymous_name)
        end
        GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.CheckSelfProfile)
    else
        local user_base_data = self:GetUserBaseData(idx, self.player_count)
        if not user_base_data then
            self.playerModel:userBaseData(self.userID, idx_to_gametype[idx], self.player_count)
        end
        self.super.OnShow(self, nil, player_count,anonymous_name)
    end

    --申请简介消息
    playerModel:userBrief(userID)
    --为0获取所有角色列表
    playerModel:getRoleInfo(0)
    self.cur_select_idx = idx

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.changeNameBtn:SetActive(not is_popup)
    uiElemsBinder.changeTitle:SetActive(not is_popup)
    uiElemsBinder.changeRankBtn:SetActive(not is_popup)
    self:ChangeFavorTitleState(not is_popup)
    self:ChangeHightLightTitleState(not is_popup)
    self:ChangeRankTitleState(not is_popup)
    uiElemsBinder.signatureBg:SetActive(not is_popup)
    uiElemsBinder.signaturePopBg:SetActive(is_popup)
    uiElemsBinder.signatureBtn.gameObject:SetActive(not is_popup)

    if is_popup then
        uiElemsBinder.titleImg.transform.localPosition = Vector3.New(-115.83,53.096,0)
        uiElemsBinder.nameBg.transform.localPosition = Vector3.New(-110.5,-20.12,0)
        uiElemsBinder.signatureShow.transform.localPosition = Vector3.New(-773,-333,0)
    else
        uiElemsBinder.titleImg.transform.localPosition = Vector3.New(-122.1,52.5,0)
        uiElemsBinder.nameBg.transform.localPosition = Vector3.New(-119.1,-19.1,0)

        uiElemsBinder.signatureShow.transform.localPosition = Vector3.New(-1062.8,-362.5,0)
    end

    self:OnNutureRedUpdate()
    if self.subView ~= nil then
        UIHelper.ShowView(UIViewDef.AvatarAndTitle, self.subView)
    end
    self:InitLayout()
end

--订阅事件
function M:OnInitEvent()
    self.super.OnInitEvent(self)

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.copyIDBtn, self.OnClickCopyIDBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.captainCertification, self.OnClickCaptainCertification)
    UITools.AddSelfClickHandle(self, uiElemsBinder.personalCarteBtn, self.OnClickPersonalCarteBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.changeNameBtn, self.OnClickChangeName)
    UITools.AddSelfClickHandle(self, uiElemsBinder.customHeadClick, self.OnClickCustomHeadClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.titleImg.gameObject, self.OnClickTitle)
    UITools.AddSelfClickHandle(self, uiElemsBinder.changeTitle, self.OnClickChangeTitle)
    UITools.AddSelfClickHandle(self, uiElemsBinder.firstRankedIcon.gameObject, self.OnClickRank,4)
    UITools.AddSelfClickHandle(self, uiElemsBinder.secondRankedIcon.gameObject, self.OnClickRank,3)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taiWanRankedIcon.gameObject, self.OnClickTw)


    UITools.AddSelfClickHandle(self, uiElemsBinder.headNode, self.OnClickHeadNode)
    UITools.AddSelfButtonClick(self, uiElemsBinder.changeHistoryBtn, self.OnClickChangeHistoryBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.changeRankBtn, self.OnClickChangeRankBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.changeRoleBtn, self.OnClickAddRoleBtn)

    --Event.AddSelfListener(self, NetEvt.userBaseData, self.OnUserBaseData)
    Event.AddSelfListener(self, NetEvt.userBriefData, self.OnUserBriefData)
    Event.AddSelfListener(self, NetEvt.updateFavorRole, self.RefershFavorRoleInfo)
    Event.AddSelfListener(self, NetEvt.updateCareerHighLight, self.OnUpdateCareerHighLight)
    Event.AddSelfListener(self, NetEvt.getNewerCertificate, self.OnGetCaptainCertification)
    Event.AddSelfListener(self, NetEvt.updateNewerCertificate, self.OnUpdateCaptainCertification)
    Event.AddSelfListener(self, NetEvt.updateUserLevelShow, self.OnUpdateUserLevelShow)

    --Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.OnNutureRedUpdate)
end

function M:OnNutureRedUpdate()
--[[
    local isHaveTitleRed,isHaveHeadFrameRed,isHaveCustomAvatarRed
    if self.is_popup then
        isHaveTitleRed = false
        isHaveHeadFrameRed = false
        isHaveCustomAvatarRed = false
    else
        isHaveTitleRed = self.playerModel:IsHaveTitleRed()
        isHaveHeadFrameRed = self.playerModel:IsHaveHeadFrameRed()
        isHaveCustomAvatarRed = self.playerModel:IsHaveCustomAvatarRed()
    end
    self.uiElemsBinder.titleReddot:SetActive(isHaveTitleRed)
    self.uiElemsBinder.roleHeadRed:SetActive(isHaveHeadFrameRed or isHaveCustomAvatarRed)
    local checkRed = GameModules.ModelMgr:GetModel(EModelType.RedDotModel):GetRedDotState(EnumDefine.RedPointEnum.PersonalCarte)
    self.uiElemsBinder.personalCarteRed:SetActive(checkRed)
]]
    if not self.is_popup then
        self:RegisterRed(RedEnumDefine.RedName.ChangeHeadOrFrame,self.uiElemsBinder.roleHeadRed)
        self:RegisterRed(RedEnumDefine.RedName.ChangeTitle,self.uiElemsBinder.titleReddot)
    end
end

function M:OnUserBaseData(user_base_data)
    self.user_base_data = user_base_data
    self.super.OnUserBaseData(self,user_base_data)
end


function M:OnClose()
    self.super.OnClose(self)
    self.user_base_datas = nil
    self.cache_hand_cards = nil
    self.using_hand_cards = nil
    self.using_hand_space = nil
    self.cache_hand_space = nil
end

function M:InitLayout()
    --初始化布局，16张布局
    local twBinder = self.twBinder
    local show_tw = GameParam.IsOpenTaiWanMatch
    local pos_cfg = lizhi_mahjong_cfg

    --如果是别人的信息，这里需要判断喜爱
    if self.userID ~= self.my_user_id then  
        show_tw = GameParam.IsOpenTaiWanMatch and (self.curUserBriefData and self.curUserBriefData.gameFavorTag == 1)
    end

    if show_tw then
        pos_cfg = tw_mahjong_cfg
        twBinder.titleBg:SetActive(false)
        twBinder.title_txt:SetActive(false)
    else
        twBinder.titleBg:SetActive(true)
        twBinder.title_txt:SetActive(true)
    end

    for k,name in ipairs(twBinder.names or {}) do
        local icon = twBinder.icons[k]
        local tip = twBinder.tips[k]
        local bg = twBinder.bgs[k]
        local cfg = pos_cfg[k]
        if cfg then
            name.anchoredPosition = cache_vec2:Set(cfg.name_pos.x,cfg.name_pos.y)
            tip.anchoredPosition = cache_vec2:Set(cfg.tip_pos.x,cfg.tip_pos.y)
            icon.anchoredPosition = cache_vec2:Set(cfg.icon_pos.x,cfg.icon_pos.y)
            bg.anchoredPosition = cache_vec2:Set(cfg.bg_pos.x,cfg.bg_pos.y)
            if k == 4 then
                icon.gameObject:SetActive(true)
                tip.gameObject:SetActive(true)
                name.gameObject:SetActive(true)
                bg.gameObject:SetActive(true)
            end
        else
            icon.gameObject:SetActive(false)
            tip.gameObject:SetActive(false)
            name.gameObject:SetActive(false)
            bg.gameObject:SetActive(false)
        end
    end
end


function M:GetUserBaseData(idx, player_count)
    if self.user_base_datas == nil then
        return
    end
    local user_base_data = self.user_base_datas[idx]
    if user_base_data == nil then
        return
    end
    return user_base_data[player_count]
end

--[[
    父UI调用
]]
function M:UpdatePlayerCount(player_count)
    self.player_count = player_count
    local user_base_data = self:GetUserBaseData(self.cur_select_idx, self.player_count)
    self.super.UpdatePlayerCount(self, player_count, user_base_data)
end

function M:ShowHandCard(uiElemsBinder, idx, flag, is_hu_card, is_cover)
    local cardGo, cache_tab, using_tab = UIHelper.GetChildObjByCache(uiElemsBinder.handsRoot, uiElemsBinder.cardBg, idx, self.cache_hand_cards, self.using_hand_cards)
    local elemsBinder = UIHelper.ShowCardFlag(cardGo, flag, self.uiResLoaderCmptCache)
    if self.cache_hand_cards == nil then
        self.cache_hand_cards = cache_tab
        self.using_hand_cards = using_tab
    end
    elemsBinder.selectBg:SetActive(is_hu_card)
    if is_hu_card then
        cardGo.transform.localScale = cache_vec3:Set(1.1, 1.1, 1.1)
    else
        cardGo.transform.localScale = cache_vec3:Set(1, 1, 1)
    end
    if is_cover then
        UIHelper.ShowCardBack(cardGo, self.uiResLoaderCmptCache)
    end
end

function M:ShowHandCardSpace(uiElemsBinder, idx)
    local cardSpace, cache_tab, using_tab = UIHelper.GetChildObjByCache(uiElemsBinder.handsRoot, uiElemsBinder.cardSpace, idx, self.cache_hand_space, self.using_hand_space)
    if self.cache_hand_space == nil then
        self.cache_hand_space = cache_tab
        self.using_hand_space = using_tab
    end
end

function M:OnClickCopyIDBtn()
    csharp.NativeBridge.CopyTextToClipboard(self:GetUserBaseData(self.cur_select_idx, self.player_count).userID)
    CommonHelper.ShowTips(i18NStr.TOURNAMENT_BUILD_COPY_SUCCESS_TIPS)
end

function M:OnClickPersonalCarteBtn()
    if self.is_popup then
        UIHelper.ShowView(UIViewDef.PersonalCarte,self.userID)
    else
        UIHelper.ShowView(UIViewDef.PersonalCarteEnter)
    end
    CommonHelper.GameFlowLog("profile_card_icon_click")
end

function M:OnClickCaptainCertification()
    ---@type NewCaptainTaskModel
    local newCaptainTaskModel = GameModules.ModelMgr:GetModel(EModelType.NewCaptainTaskModel);
    if self.curUserBriefData.certificated ~= true then
        if self.playerModel:GetUserID() == self.userID then
            if newCaptainTaskModel:IsNewCaptainUser() then--新用户
                if CommonHelper.IsInGameScene() then
                    UIHelper.ShowView(UIViewDef.NewCaptainHelp,2);
                else
                    UIHelper.ShowView(UIViewDef.NewCaptainTask,true);
                    UIHelper.HideView(UIViewDef.PersonalCenter);
                end
            else
                if CommonHelper.IsInGameScene() ~= true then
                    UIHelper.ShowView(UIViewDef.NewCaptainSignature,1,self.userID,self.curUserBriefData.roleID,self.curUserBriefData.skinID,self.curUserBriefData.model,true);
                    UIHelper.HideView(UIViewDef.PersonalCenter);
                end
            end
        else
            CommonHelper.ShowTips(i18NStr.NEWCAPTAIN_TOAST1);
        end
        CommonHelper.GameFlowLog("activity_newcaptain_certificate_entry", 0);
    else
        UIHelper.ShowView(UIViewDef.NewCaptainSignature,2,self.userID,self.curUserBriefData.roleID,self.curUserBriefData.skinID,self.curUserBriefData.model);
        CommonHelper.GameFlowLog("activity_newcaptain_certificate_entry", 1);
    end
    self.uiElemsBinder.newCaptainReddot:SetActive(false)
    if self.playerModel:GetUserID() == self.userID then
        csharp.CryptoPrefs.SetInt("newcaptainpersonal",1)
    end
    Event.Brocast(InternalEvt.nurturanceRedUpdate);
end

function M:OnClickChangeName()
    UIHelper.ShowView(UIViewDef.ChangeName)
end

function M:OnClickCustomHeadClick()
    if self.is_popup then
        return
    end
    UIHelper.ShowView(UIViewDef.AvatarAndTitle, 1)
end

function M:OnClickTitle()
    if self.is_popup then
        return
    end
    UIHelper.ShowView(UIViewDef.AvatarAndTitle, 3)
end

function M:OnClickChangeTitle()
    if self.is_popup then
        return
    end
    UIHelper.ShowView(UIViewDef.AvatarAndTitle, 3)
end

function M:OnClickRank(_,player_count)
    local game_type = idx_to_gametype[self.cur_select_idx]
    if player_count == 3 then
        UIHelper.ShowView(UIViewDef.GameStageDesc,game_type, self.curUserBriefData.threeStage, player_count)
    elseif player_count == 4 then
        UIHelper.ShowView(UIViewDef.GameStageDesc,game_type, self.curUserBriefData.fourStage, player_count)
    end
end

function M:OnClickTw()
    local game_type = idx_to_gametype[self.cur_select_idx]
    UIHelper.ShowView(UIViewDef.GameStageDesc,game_type, self.curUserBriefData.twStageLevel, 4,true)
end

function M:OnClickHeadNode()
    if not self.is_popup then
        UIHelper.ShowView(UIViewDef.AvatarAndTitle, 2)
    end
end

function M:OnUpdateUserLevelShow(ret_data, req_data)
    self.playerModel:userBrief(self.userID)
end

function M:OnUserBriefData(ret_data, req_data)
    ---@type UserBrief
    local userBriefData = ret_data.data
    ---@type UserBrief
    log("the userBriefData is %s",TableUtil.ToString(userBriefData))
    self.curUserBriefData = userBriefData
    self:RefershHighLightHu(userBriefData.highLightHu)
    self:RefershSegmentInfo(userBriefData.threeStage,userBriefData.fourStage,userBriefData.twStageLevel,userBriefData.threePT,userBriefData.fourPt,userBriefData.twStagePt,userBriefData)
    self:RefershFavorRoleInfo(userBriefData.favorRoleList)
    self:RefershCollectInfo(userBriefData.collect)
    self:OnGetCaptainCertification()
    Event.Brocast(NetEvt.updateSign, nil, nil, userBriefData.sign)  --更新外部签名
    self:InitLayout()
end

function M:RefershCollectInfo(collect)
    local splitStr = i18NStr.PERSONAL_RENEWAL_OUTFIT_COUNT
    local splitStr2 = i18NStr.PERSONAL_RENEWAL_CHARACTER_COUNT
    self.uiElemsBinder.roleText.text = string.format(splitStr2,collect.roleCount)
    self.uiElemsBinder.jewelryText.text = string.format(splitStr,collect.equipCount)
    self.uiElemsBinder.titleText.text = string.format(splitStr,collect.titleCount)
    self.uiElemsBinder.skinNumText.text = string.format(splitStr,collect.skinCount)
end

function M:OnUpdateCareerHighLight(hightLightHudata)
    self.curUserBriefData.highLightHu = hightLightHudata
    self:RefershHighLightHu(hightLightHudata)
end

function M:OnGetCaptainCertification()
    if self.curUserBriefData == nil then
        return;
    end
    local open_cur_live_model = self.settingModel:GetLiveModelSettingTakeEffect(EnumDefine.LiveType.PersonalInfo)
    if (self.anonymous_name or open_cur_live_model) and self.playerModel:GetUserID() ~= self.userID then
        self.uiElemsBinder.captainCertification:SetActive(false)
        self.uiElemsBinder.personalCarteBtn:SetActive(false)
    else
        ---@type userCertificate
        self.uiElemsBinder.captainCertification:SetActive(true)
        self.uiElemsBinder.personalCarteBtn:SetActive(true)
    end

    if  self.curUserBriefData.certificated then
        self.uiElemsBinder.captainText.text = i18NStr.NEWCAPTAIN_CERTIFICATE_CERTIFIED;
        self.uiElemsBinder.captainCertificationIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PersonalNewInfo", "career_captaincertification")
    else
        self.uiElemsBinder.captainText.text = i18NStr.NEWCAPTAIN_CERTIFICATE_UNCERTIFIED;
        self.uiElemsBinder.captainCertificationIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PersonalNewInfo", "career_captaincertification_un")
    end
    if self.playerModel:IsHaveNewCaptainRed() and self.playerModel:GetUserID() == self.userID then
        self.uiElemsBinder.newCaptainReddot:SetActive(true)
    else
        self.uiElemsBinder.newCaptainReddot:SetActive(false)
    end
end

function M:OnUpdateCaptainCertification()
    self.uiElemsBinder.captainText.text = i18NStr.NEWCAPTAIN_CERTIFICATE_CERTIFIED;
end

---@param favorRoleList FavorRole[]
function M:RefershFavorRoleInfo(favorRoleList)
    if not favorRoleList then
        favorRoleList = {}
    end
    --[[table.sort(favorRoleList,function(a, b)
        if a.feelValue == b.feelValue then
            return a.roleId > b.roleId
        end
        return a.feelValue > b.feelValue
    end)]]
    --代表雀士
    local roleListData = {}
    for i=1,5 do
        if favorRoleList[i]  then
            table.insert(roleListData, favorRoleList[i])
        else
            if not self.is_popup then
                table.insert(roleListData,{isNull = true})
            end
        end
    end
    self.curSelectedRoleList = roleListData
    self.role_list_view:UpdateListData(roleListData)
end

function M:RefershSegmentInfo(threeStage,fourStage,taiwanStage,threePT,fourPt,taiwanPt,userBriefData)
    if threeStage and threeStage > 0 then
        self.uiElemsBinder.firstRankedIcon.gameObject:SetActive(true)
        UIHelper.LoadRankedIcon(self.uiElemsBinder.firstRankedIcon,fourStage, 4,self.uiResLoaderCmptCache)
        self.uiElemsBinder.firstNoRecordTips.text = ""
        self.uiElemsBinder.threePTText.text = threePT..i18NStr.SATGE_RANK_PT
    else
        self.uiElemsBinder.firstRankedIcon.gameObject:SetActive(false)
        self.uiElemsBinder.firstNoRecordTips.gameObject:SetActive(true)
        self.uiElemsBinder.firstNoRecordTips.text = i18NStr.PERSONAL_RENEWAL_NO_RECORD
        self.uiElemsBinder.threePTText.text = ""
    end

    if fourStage and fourStage > 0 then
        self.uiElemsBinder.secondRankedIcon.gameObject:SetActive(true)
        UIHelper.LoadRankedIcon(self.uiElemsBinder.secondRankedIcon,threeStage, 3,self.uiResLoaderCmptCache)
        self.uiElemsBinder.secondNoRecordTips.text = ""
        self.uiElemsBinder.fourPtText.text = fourPt..i18NStr.SATGE_RANK_PT
    else
        self.uiElemsBinder.secondRankedIcon.gameObject:SetActive(false)
        self.uiElemsBinder.secondNoRecordTips.gameObject:SetActive(true)
        self.uiElemsBinder.secondNoRecordTips.text = i18NStr.PERSONAL_RENEWAL_NO_RECORD
        self.uiElemsBinder.fourPtText.text = ""
    end

    if taiwanStage and taiwanStage > 0 then
        self.uiElemsBinder.taiWanRankedIcon.gameObject:SetActive(true)
        UIHelper.LoadRankedIcon(self.uiElemsBinder.taiWanRankedIcon,taiwanStage, 4,self.uiResLoaderCmptCache,true)
        self.uiElemsBinder.twNoRecordTips.text = ""
        self.uiElemsBinder.twPTText.text = taiwanPt..i18NStr.SATGE_RANK_PT
    else
        self.uiElemsBinder.taiWanRankedIcon.gameObject:SetActive(false)
        self.uiElemsBinder.twNoRecordTips.gameObject:SetActive(true)
        self.uiElemsBinder.twNoRecordTips.text = i18NStr.PERSONAL_RENEWAL_NO_RECORD
        self.uiElemsBinder.twPTText.text = taiwanPt..i18NStr.SATGE_RANK_PT
    end

    local levelShow = userBriefData.levelShow[1]
    if levelShow then
        if levelShow == EnumDefine.LeisureModelType.MatchWin and userBriefData.championNum == 0 then
            self.uiElemsBinder.threeRankedIcon.gameObject:SetActive(false)
            self.uiElemsBinder.threeNoRecordTips.gameObject:SetActive(true)
            self.uiElemsBinder.threeNoRecordTips.text = i18NStr.PERSONAL_RENEWAL_NO_RECORD
            self.uiElemsBinder.leisurerankName.text = ""
        else
            self.uiElemsBinder.threeNoRecordTips.gameObject:SetActive(false)
            self.uiElemsBinder.threeNoRecordTips.text = ""
            self.uiElemsBinder.threeRankedIcon.gameObject:SetActive(true)
            self:LoadRankShowIcon(userBriefData)
        end
    else
        self.uiElemsBinder.threeRankedIcon.gameObject:SetActive(false)
        self.uiElemsBinder.threeNoRecordTips.gameObject:SetActive(true)
        self.uiElemsBinder.threeNoRecordTips.text = i18NStr.PERSONAL_RENEWAL_NO_RECORD
        self.uiElemsBinder.leisurerankName.text = ""
    end
end

function M:LoadRankShowIcon(userBriefData)
    local levelShowType = userBriefData.levelShow[1]
    self.uiElemsBinder.leisurerankName.text = i18NStr["PERSONAL_RENEWAL_ACHIEVE_NAME_"..levelShowType]
    if levelShowType == EnumDefine.LeisureModelType.MatchWin then
        local championNum = userBriefData.championNum
        if championNum and championNum > 0 then
            self.uiElemsBinder.threeRankedText.text = string.format(i18NStr.PERSONAL_RENEWAL_ACHIEVE_TIMES,championNum)
            self.uiElemsBinder.threeRankedIcon.sprite = self.uiResLoaderCmptCache:LoadSprite("Icon/LeisureRankedIcon", "ranked_match")
            self.uiElemsBinder.threeRankedIcon:SetNativeSize()
        end
    else
        local gamePlayType = self.playerModel:TranslateLeisureGameType(levelShowType)
        local casualLevel = userBriefData.casualLevels[tostring(gamePlayType)]
        self.uiElemsBinder.threeRankedText.text = casualLevel.pt..i18NStr.SATGE_RANK_PT
        UIHelper.LoadLeisureRankedIcon(self.uiElemsBinder.threeRankedIcon,gamePlayType,casualLevel.level,self.uiResLoaderCmptCache)
    end
end

---@param highLightHuData HighLightHu
function M:RefershHighLightHu(highLightHuData)
    local uiElemsBinder = self.uiElemsBinder
    if highLightHuData == nil then
        return
    end
    --手牌信息
    if self.using_hand_cards ~= nil then
        UIHelper.RecycleObj(self.cache_hand_cards, self.using_hand_cards)
        UIHelper.RecycleObj(self.cache_hand_space, self.using_hand_space)
        UIHelper.HideLeftObjByCache(self.cache_hand_cards)
        UIHelper.HideLeftObjByCache(self.cache_hand_space)
    end


    for k,v in pairs(highLightHuData.fangList or {}) do
        if v == EMjFangType.fangTypeQiQiangYi or  v == EMjFangType.fangTypeBaXianGuoHai then
            highLightHuData.maxHuHandCards = {0xa1,0xa3,0xa5,0xa7,0xa9,0xab,0xad,0xaf}
            highLightHuData.maxHuFuLouList = {}
            highLightHuData.maxHuCard = -1
            break
        end
    end


    --最大胡牌手牌
    local maxHuHandCards = highLightHuData.maxHuHandCards
    local max_hu_card_num = 0
    if not FunctionUtil.IsLuaNil(maxHuHandCards) and #maxHuHandCards > 0 then
        GameHelper.SortHands(maxHuHandCards)
        local handsRoot = uiElemsBinder.handsRoot
        --先显示手牌，然后显示附露， 在显示胡的牌，中间的加一个Space间隔
        local cardIdx = 0
        local is_skip_hu = false --自摸的时候需要去掉手牌上的hu的牌
        local is_tianhu = FunctionUtil.IsLuaNil(highLightHuData.maxHuCard) or highLightHuData.maxHuCard == 0
        local maxHuCard = highLightHuData.maxHuCard
        local hands_len = #maxHuHandCards
        for _, flag in ipairs(maxHuHandCards) do
            if is_tianhu and _ == hands_len then
                --天胡
                maxHuCard = flag
            elseif flag == highLightHuData.maxHuCard and not is_skip_hu then
                is_skip_hu = true
            else
                cardIdx = cardIdx + 1
                self:ShowHandCard(uiElemsBinder, cardIdx, flag)
                max_hu_card_num = max_hu_card_num + 1
            end
        end
        cardIdx = cardIdx + 1
        self:ShowHandCardSpace(uiElemsBinder, cardIdx)
        --附露
        local maxHuFuLouList = highLightHuData.maxHuFuLouList
        if not FunctionUtil.IsLuaNil(maxHuFuLouList)  then
            for _, fu_lou_info in ipairs(maxHuFuLouList) do
                if GameHelper.IsActionChi(fu_lou_info.actionType) then
                    GameHelper.SortHands(fu_lou_info.groupCards)
                end
                if GameHelper.IsActionGang(fu_lou_info.actionType) and #fu_lou_info.groupCards < 4 then
                    if fu_lou_info.actionType == EMjActionType.ActionBuGang then
                        if #fu_lou_info.groupCards <= 2 then
                            table.insert(fu_lou_info.groupCards, fu_lou_info.buGangPengCard)
                        end
                    end
                    table.insert(fu_lou_info.groupCards, fu_lou_info.card)
                end

                if fu_lou_info.actionType == EMjActionType.ActionPeng and #fu_lou_info.groupCards < 3 then
                    table.insert(fu_lou_info.groupCards, fu_lou_info.card)
                end
                if GameHelper.IsActionChi(fu_lou_info.actionType) and #fu_lou_info.groupCards < 3 then
                    table.insert(fu_lou_info.groupCards, fu_lou_info.card)
                    GameHelper.SortHands(fu_lou_info.groupCards)
                end
            end
            GameHelper.SortFuLouList(maxHuFuLouList)
            for _, fu_lou_info in ipairs(maxHuFuLouList) do
                --暗杠红色在中间
                if fu_lou_info.actionType == EMjActionType.ActionAnGang then
                    for __, flag in ipairs(fu_lou_info.groupCards) do
                        if GameHelper.IsChiBaoPai(flag) and (__ ~= 2 or __ ~= 3) then
                            local swap_card = fu_lou_info.groupCards[2]
                            fu_lou_info.groupCards[2] = flag
                            fu_lou_info.groupCards[__] = swap_card
                            break
                        end
                    end
                end
                for __, flag in ipairs(fu_lou_info.groupCards) do
                    cardIdx = cardIdx + 1
                    local is_cover = fu_lou_info.actionType == EMjActionType.ActionAnGang and (__ == 1 or __ == 4)
                    self:ShowHandCard(uiElemsBinder, cardIdx, flag, false, is_cover)
                    max_hu_card_num = max_hu_card_num + 1
                end
            end
        end

        cardIdx = cardIdx + 1
        self:ShowHandCardSpace(uiElemsBinder, cardIdx)
        if maxHuCard > 0 then
            cardIdx = cardIdx + 1
            self:ShowHandCard(uiElemsBinder, cardIdx, maxHuCard, true)
            max_hu_card_num = max_hu_card_num + 1
        end

        uiElemsBinder.yimanNametxt.text = self:GetPaiPuName(highLightHuData.maxHuFang,highLightHuData.fangList,highLightHuData.maxHuBashPoints,highLightHuData.isExistYiMan,highLightHuData.gamePlay,highLightHuData.gameMode)
        uiElemsBinder.noBigHuTips.gameObject:SetActive(false)
        uiElemsBinder.yimanNametxt.gameObject:SetActive(true)
    else
        uiElemsBinder.noBigHuTips.gameObject:SetActive(true)
        uiElemsBinder.yimanNametxt.gameObject:SetActive(false)
    end
--[[    if not self.is_popup then
        self:ChangeHightLightTitleState(true)
    end]]
    if self.is_popup then
        uiElemsBinder.yimanNametxt.transform.localPosition = Vector3.New(140,70.7,0)
    else
        uiElemsBinder.yimanNametxt.transform.localPosition = Vector3.New(50,70.7,0)
    end
    uiElemsBinder.yiman_img.gameObject:SetActive(false)
    --根据麻将子数量控制缩放
    local cardScale,cardAnchoredPosition
    if max_hu_card_num <= 13 then
        cardScale = 0.56
    elseif max_hu_card_num <= 14 then
        cardScale = 0.5
    elseif max_hu_card_num <= 15 then
        cardScale = 0.47
    elseif max_hu_card_num <= 16 then
        cardScale = 0.44
    elseif max_hu_card_num <= 17 then
        cardScale = 0.41
    elseif max_hu_card_num <= 20 then
        cardScale = 0.35
    else
        cardScale = 0.32
    end
    uiElemsBinder.handsRoot.localScale = Vector3.New(cardScale, cardScale, cardScale)
end

function M:OnInitRoleHead(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.addBtn.gameObject, self.OnClickAddRoleBtn, item_info)
end

---@param data FavorRole|table
function M:OnUpdateRoleHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data and data.isNull then
        elemsBinder.addBtn.gameObject:SetActive(true)
        elemsBinder.headInfo:SetActive(false)
        return
    end
    elemsBinder.addBtn.gameObject:SetActive(false)
    elemsBinder.headInfo:SetActive(true)
    elemsBinder.roleHead.sprite = UIHelper.LoadHeadSimple(data.roleId, data.skinId,data.model, self.uiResLoaderCmptCache)
    local str,isJuexing = self.playerModel:GetFeelLvNameStr(data.cultivateStatus,data.feelValue,data.oathValue,true)
    local bgStr = isJuexing and "career_avatar_frame_2" or "career_avatar_frame_1"
    elemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.PersonalNewInfo, bgStr)
    elemsBinder.favorText.text = str
    local lantype = LocalizationUtil.GetLanguage() 
    if lantype == LanguageType.English then
        elemsBinder.favorText.resizeTextMaxSize = 20
        elemsBinder.favorText.fontSize = 20
    else
        elemsBinder.favorText.resizeTextMaxSize = 24
        elemsBinder.favorText.fontSize = 24
    end
  
end

function M:OnClickAddRoleBtn()
    if not self.is_popup then
        UIHelper.ShowView(UISubViewDef.RoleChoose,TableUtil.CloneTable(self.curSelectedRoleList))
    end
end

function M:OnClickChangeHistoryBtn()
    UIHelper.ShowView(UISubViewDef.HonorChange)
end

function M:OnClickChangeRankBtn()
    UIHelper.ShowView(UIViewDef.RecordChoose,self.curUserBriefData)
end

function M:GetPaiPuName(maxHuFang,fangList,maxHuBashPoints,isExistYiMan,gamePlay,gameMode)
    if gamePlay == EnumDefine.GamePlayType.TaiWanRank or gamePlay == EnumDefine.GamePlayType.LeisureTaiWan or gameMode == EnumDefine.GameModeType.TaiWan then
        return string.format(i18NStr.TAI_MAHJONG_GAME_TAI,maxHuFang)
    end
    
    if isExistYiMan == false and maxHuFang >= 13 then    ---特殊，累计役满
        return i18NStr.PERSONAL_RENEWAL_HANDS_15
    end
    local yimanNum = math.modf(maxHuFang/13)
    --如果是役满，显示番名
    if yimanNum == 1 then
        if not fangList or #fangList <= 0 then
            return ""
        end
        local i18Str1 = i18NStr.PERSONAL_RENEWAL_HANDS_5..": "
        local resultStr = ""
        for i,fan_type in pairs(fangList)do
            if i == #fangList then
                resultStr = resultStr .. i18NStr["GAME_FANG_NAME_" .. fan_type]
            else
                resultStr = resultStr .. i18NStr["GAME_FANG_NAME_" .. fan_type] .. ": "
            end
        end
        return i18Str1..resultStr
        --如果是非役满，只显示XXX番
    elseif yimanNum == 0 then
        return self:GetFanName(maxHuFang,maxHuBashPoints)
    else
        return self:GetYimanFanName(yimanNum)
    end
end

function M:GetYimanFanName(num)
    if num == 2 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_10
    elseif num == 3 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_11
    elseif num == 4 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_12
    elseif num == 5 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_13
    elseif num == 6 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_14
    elseif num == 7 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_16
    elseif num == 8 then
        return i18NStr.PERSONAL_RENEWAL_HANDS_17
    end
    return ""
end

function M:GetFanName(num,maxHuBashPoints)
    local resultStr = ""
    if num == 1 then
        resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_6 --1飜
    elseif num == 2 then
        resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_7 --2飜
    elseif num == 3 then
        resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_8 --3飜
    elseif num == 4 then
        resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_9 --4飜
    end
    if num >= 5 then
        resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_1 --滿貫
        --6-7跳满
        if num >= 6 then
            resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_2 --跳滿
        end
        --倍满
        if num >= 8 then
            resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_3 --倍滿
        end
        --三倍满
        if num >= 11 then
            resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_4 --三倍滿
        end
    else
        if maxHuBashPoints >= 2000 then
            resultStr = i18NStr.PERSONAL_RENEWAL_HANDS_1 --滿貫
        end
    end
    return resultStr
end

function M:ChangeHightLightTitleState(showBtn)
    self.uiElemsBinder.title1Bg1:SetActive(showBtn)
    self.uiElemsBinder.title1Bg2:SetActive(not showBtn)
    self.uiElemsBinder.changeHistoryBtn.gameObject:SetActive(showBtn)
end

function M:ChangeFavorTitleState(showBtn)
    self.uiElemsBinder.title2Bg1:SetActive(showBtn)
    self.uiElemsBinder.title2Bg2:SetActive(not showBtn)
    self.uiElemsBinder.changeRoleBtn.gameObject:SetActive(showBtn)
end

function M:ChangeRankTitleState(showBtn)
    self.uiElemsBinder.title3Bg1:SetActive(showBtn)
    self.uiElemsBinder.title3Bg2:SetActive(not showBtn)
    self.uiElemsBinder.changeRankBtn.gameObject:SetActive(showBtn)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

---@class UserBrief
---@field userID number 用户Id
---@field nickname string 昵称
---@field titleID number 称号
---@field roleID number 角色
---@field skinID number 皮肤
---@field model number 模型
---@field profileFrameID number 头像框
---@field sign string 玩家签名
---@field threeStage number 3麻段位
---@field fourStage number 4麻段位
---@field championNum number 大会优胜数
----@field certificated number 是否认证
---@field highLightHu number 高光胡牌
---@field collect number 收藏
---@field favorRoleList number 代表角色
---@field isCanApply number 是否是否能申请好友
---@field isBlock number 是否屏蔽信息

---@class HighLightHu
---@field maxHuPoints number 最大胡牌分数
---@field maxHuHandCards string 最大胡牌手牌
---@field maxHuFuLouList number 最大胡牌副露列表
---@field maxHuCard number 最大胡牌的胡牌麻将子
---@field maxHuBashPoints number 最大胡牌基本点数
---@field maxHuFang number 最大胡牌番数
---@field fangList number[] 番型列表
---@field quanFeng number 圈风
---@field changCi number 场次
---@field benChangShu number[] 本场次
---@field paipuId number 牌谱id
---@field handId number 对局id

return M
