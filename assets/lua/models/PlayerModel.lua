
---@class SkinInfo
---@field skinID number
---@field name string
---@field isOwn boolean
---@field source number
---@field isCanGet boolean
---@field ownemoticon boolean
---@field isRecentWear boolean
---@field expirationTime number


---@class PlayerModel
local M = class()

local RSP = {}

--此模块使用到的事件定义
NetEvt.userBaseData = "userBaseData"
NetEvt.homeUserData = "homeUserData"
NetEvt.setRoleCoordSize = "setRoleCoordSize"
NetEvt.getTitleList = "getTitleList"
NetEvt.getHeadList = "getHeadList"
NetEvt.updateHead = "updateHead"
NetEvt.updateTitle = "updateTitle"
NetEvt.updateNickname = "updateNickname"
NetEvt.userCheckContent = "userCheckContent"
NetEvt.changeRoleRemark = "changeRoleRemark"
NetEvt.userBriefData = "userBriefData"  --用户简介更新
NetEvt.updateFavorRole = "updateFavorRole" --代表雀士更新
NetEvt.updateSign = "updateSign" --玩家签名更新
NetEvt.updateCareerStyleTab = "updateCareerStyleTab" --更新用户展示标签
NetEvt.userWelfareInfo = "userWelfareInfo"

NetEvt.getPaipuUserGames = "getPaipuUserGames" --牌谱更新
NetEvt.updateCareerHighLight = "updateCareerHighLight" --更新用户高光
NetEvt.userCareerStats = "userCareerStats"  --更新履历数据
NetEvt.getSystemHighLightHu = "getSystemHighLightHu" --更新最近大和

NetEvt.getRoleInfo = "getRoleInfo"
NetEvt.getSkinInfo = "getSkinInfo"
NetEvt.getRoleAndSkin = "getRoleAndSkin"
NetEvt.updateRoleInfo = "updateRoleInfo"
NetEvt.roleWearSkin = "roleWearSkin"
NetEvt.updateCurRoleInfo = "updateCurRoleInfo"


NetEvt.userDetailStats = "userDetailStats"
NetEvt.userDetailStatsV2 = "userDetailStatsV2"
NetEvt.userDetailStatsV2Info = "userDetailStatsV2Info"
NetEvt.refershPersonalData = "refershPersonalData"

--养成
NetEvt.getCultivateInfo = "getCultivateInfo"
NetEvt.giveCultivateGift = "giveCultivateGift"
NetEvt.getAwakenInfo = "getAwakenInfo"
NetEvt.userAwaken = "userAwaken"
NetEvt.addRoleStar = "addRoleStar"


--头像框
NetEvt.equipAvatarFrame = "equipAvatarFrame"

--账号绑定
NetEvt.sendEmailCode = "sendEmailCode"
NetEvt.bindEmail = "bindEmail"
InternalEvt.viewAvatarFrame = "viewAvatarFrame"

--称号获得红点
InternalEvt.titleGetRed = "titleGetRed"
--养成红点刷新
InternalEvt.nurturanceRedUpdate = "nurturanceRedUpdate"
InternalEvt.clearNurturanceRedUpdate = "clearNurturanceRedUpdate"
InternalEvt.titleRedUpdate = "titleRedUpdate"
InternalEvt.updateRoleName = "updateRoleName"
InternalEvt.VamAvatar_Refersh = "VamAvatar_Refersh"

InternalEvt.ON_CHANGE_PLAYER_COUNT = "ON_CHANGE_PLAYER_COUNT"
InternalEvt.local_change_role_model = "local_change_role_model"
InternalEvt.sysn_role_model = "sysn_role_model"

InternalEvt.ON_CHANGE_PLAYERINFO = "ON_CHANGE_PLAYERINFO"
InternalEvt.SHOW_HALL_ROLE = "SHOW_HALL_ROLE"
InternalEvt.HIDE_HALL_ROLE = "HIDE_HALL_ROLE"
InternalEvt.HIDE_MATCHING_VIEW = "HIDE_MATCHING_VIEW"
InternalEvt.Play_Role_Anim = "Play_Role_Anim"
InternalEvt.SHOW_HALL_CURROLE = "SHOW_HALL_CURROLE"
InternalEvt.Refersh_Design_Arrow = "Refersh_Design_Arrow"
InternalEvt.PLAY_HALL_ROLE_INTO = "PLAY_HALL_ROLE_INTO"
InternalEvt.OnDisableInterAccordingLevel = "OnDisableInterAccordingLevel"
--InternalEvt.SHOW_HALL_ROLE2D = "SHOW_HALL_ROLE2D"

InternalEvt.titleNodeOnlyShow = "titleNodeOnlyShow"
InternalEvt.farmeNodeOnlyShow = "farmeNodeOnlyShow"
InternalEvt.customHeadNodeOnlyShow = "customHeadNodeOnlyShow"
InternalEvt.playHallAnimator = "playHallAnimator"
InternalEvt.game_quality_change = "game_quality_change"
InternalEvt.SET_TABLE_ACTIVE = "SET_TABLE_ACTIVE"

InternalEvt.forceCloseMsg = "forceCloseMsg"

--称号筛选条件
InternalEvt.dongfengToggle = "dongfengToggle"
InternalEvt.banzhuangToggle = "banzhuangToggle"
InternalEvt.xinxingToggle = "xinxingToggle"
InternalEvt.xiayueToggle = "xiayueToggle"
InternalEvt.yangyanToggle = "yangyanToggle"
InternalEvt.yinheToggle = "yinheToggle"
InternalEvt.toggleAll = "toggleAll"
InternalEvt.toggle100 = "toggle100"
InternalEvt.toggle500 = "toggle500"

--特殊角色任務
NetEvt.roleTask = "roleTask"
NetEvt.roleTaskAward = "roleTaskAward"

InternalEvt.playChargingBgm = "playChargingBgm"
InternalEvt.chargingRewardTips = "chargingRewardTips"
InternalEvt.openChargingAwakeView = "openChargingAwakeView"

InternalEvt.hideGiftBuyState = "hideGiftBuyState"
InternalEvt.changeRoleModel = "changeRoleModel"
InternalEvt.changeRoleVoiceModel = "changeRoleVoiceModel"


--名片系统
NetEvt.getUserIntroCardBriefInfo = "getUserIntroCardBriefInfo"
NetEvt.getUserBasicIntroCardInfo = "getUserBasicIntroCardInfo"
NetEvt.editUserIntroCard = "editUserIntroCard"
NetEvt.getUserActiveIntroCard = "getUserActiveIntroCard"
NetEvt.getUserShareAward = "getUserShareAward"
NetEvt.getUserAllRoleSkin = "getUserAllRoleSkin"
NetEvt.sensitiveWordCheck = "sensitiveWordCheck"

NetEvt.getUserGameBan = "getUserGameBan"

InternalEvt.changeWordSucess = "changeWordSucess"

InternalEvt.skin_change_state = "skin_change_state"

InternalEvt.common_skin_part_trigger = "common_skin_part_trigger"
InternalEvt.skin_game_trigger = "skin_game_trigger"
InternalEvt.skin_game_trigger_ruyuesp = "skin_game_trigger_ruyuesp"
InternalEvt.skin_game_trigger_vamsp = "skin_game_trigger_vamsp"
InternalEvt.skin_game_trigger_vam_timeline = "skin_game_trigger_vam_timeline"
InternalEvt.skin_game_trigger_yc = "skin_game_trigger_yc"
InternalEvt.skin_game_trigger_jglsp = "skin_game_trigger_jglsp"
InternalEvt.skin_game_trigger_cxlinsp = "skin_game_trigger_cxlinsp"
InternalEvt.skin_game_trigger_cxlintt = "skin_game_trigger_cxlintt"
InternalEvt.on_aierxi_ur_trigger = "on_aierxi_ur_trigger"
InternalEvt.on_aierxi_ur_game_state = "on_aierxi_ur_game_state"
InternalEvt.on_luoqiya_sp_trigger = "on_luoqiya_sp_trigger"

InternalEvt.hide_hall_vice_role = "hide_hall_vice_role"

InternalEvt.auto_match_btn_flag = "auto_match_btn_flag"

InternalEvt.skin_game_trigger_fjsp = "skin_game_trigger_fjsp"
InternalEvt.skin_game_trigger_fjsp_close = "skin_game_trigger_fjsp_close"
InternalEvt.skin_game_trigger_fjsp_close_state = "skin_game_trigger_fjsp_close_state"

InternalEvt.show_skin_click_go = "show_skin_click_go"
InternalEvt.show_role_search = "show_role_search"
InternalEvt.on_skillPreview_close = "on_skillPreview_close"

InternalEvt.bupoUrSkinChange = "bupoUrSkinChange"
InternalEvt.bupoUrGameExit = "bupoUrGameExit"
InternalEvt.bupoUrGameEnter = "bupoUrGameEnter"
InternalEvt.bupoUrChanDou = "bupoUrChanDou"
InternalEvt.bupoUrNextLevel = "bupoUrNextLevel"
InternalEvt.bupoUrGameHide = "bupoUrGameHide"

InternalEvt.only_refersh_bg = "only_refersh_bg"

NetEvt.updateRoleSort = "updateRoleSort"
NetEvt.resetRoleSort = "resetRoleSort"
NetEvt.updateRoleHide = "updateRoleHide"
NetEvt.getRoleHideInfo = "getRoleHideInfo"
NetEvt.getRoleVoices  = "getRoleVoices"

NetEvt.stageRank  = "stageRank"

NetEvt.updateUserLevelShow = "updateUserLevelShow"
NetEvt.userCasualCollect = "userCasualCollect"
NetEvt.userCasualReceive = "userCasualReceive"
NetEvt.userCasualProgress = "userCasualProgress"
NetEvt.userCasualInfo = "userCasualInfo"

NetEvt.upgradeSkinList = "upgradeSkinList"
NetEvt.skinUpgrade = "skinUpgrade"
NetEvt.updateDiscordToken = "updateDiscordToken"

InternalEvt.on_leisurerank_chaneg  = "on_leisurerank_chaneg"

---@type PlayerModel
local _instance
local last_select_player_count_key = "last_select_player_count_key"
local is_select_taiwan = "is_select_taiwan"

--初始化
function M:Init()
    _instance = self
    self.ach_can_pop = true
    self.is_select_taiwan = nil
    self.last_select_player_count = csharp.CryptoPrefs.GetInt(last_select_player_count_key, 4)
    self.changedRole = false;
    self.tile_list_data = {}
    ---@type CustomHeadListData[]
    self.custom_head_list_data = {}
    ---@type table<number,CustomHeadListData[]>
    self.custom_type_head_list_data = {}
    self.role_audio_local_set = {}
    self.custom_local_vals = {}
    self.role_voice_model_map = {}
    self.role_voices_list = nil
end

function M:ClearChangeRoleState()
    self.changedRole = false;
end

function M:GetChangeRoleState()
    return self.changedRole;
end

function M:SetChangeRoleState(flag)
    self.changedRole = flag
end

--清理
function M:Release()
    _instance = nil
end

function M:GetIsAchCanPop()
    return self.ach_can_pop
end

function M:SetAchCanPop(flag)
    self.ach_can_pop = flag
end

function M:SetSelectPlayerCount(player_count)
    self.last_select_player_count = player_count
    csharp.CryptoPrefs.SetInt(last_select_player_count_key, player_count)
end

function M:SetSelectTaiWan(flag)
    self.is_select_taiwan = flag
    local val = 0
    if flag then
        val = 1
    end
    local user_id = self:GetUserID() or "empty"
    local key = is_select_taiwan..user_id
    csharp.CryptoPrefs.SetInt(key, val)
end

function M:GetSelectPlayerCount()
    return self.last_select_player_count
end

function M:GetIsSelectTaiWan()

    if self.is_select_taiwan == nil then
        local user_id = self:GetUserID() or "empty"
        local key = is_select_taiwan..user_id
        self.is_select_taiwan = csharp.CryptoPrefs.GetInt(key, 0) == 1
    end
    return self.is_select_taiwan
end

function M:OnSDKLoginBack(data, session)
    self.login_data = data
    self.login_session = session
end

function M:GetUserID()
    if self.login_data ~= nil then
        return self.login_data.user.id
    else
        logError("login_data is nil")
    end
end

function M:GetNickName()
    if self.login_data ~= nil then
        return self.login_data.user.nickname
    else
        logError("login_data is nil")
    end 
end

function M:GetRoleVoicesList()
    return self.role_voices_list
end

--获取最近穿戴的皮肤id
function M:GetRecentlyWearSkin(role_id)
    if self.role_list_data ~= nil then
        for k, v in pairs(self.role_list_data) do
            if v.roleID == role_id then
                return v.recentSkinId 
            end
        end
    end
    return 0
end

function M:UpdateRecentlyWearSkin(role_id,skin_id,model,isChangeGameData,isOnlyChangeData)
    if self.role_list_data ~= nil then
        local target = nil
        for k, v in pairs(self.role_list_data) do
            if v.roleID == role_id then
                target = v
                break
            end
        end
        if target then
            target.recentSkinId = skin_id
            if model ~= nil then
                target.model = model
            end
        end
    end
    if isChangeGameData then
        ---@type HallDiyDesignModel
        local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
        hallDiyDesignModel:ChangeMatchRoleInfo(role_id,skin_id,model)
    end
    if isOnlyChangeData then
        return
    end
    Event.Brocast(NetEvt.userHomePage)
end

function M:GetRoleInfoById(role_id)
    if self.role_list_data ~= nil then
        local target = nil
        for k, v in pairs(self.role_list_data) do
            if v.roleID == role_id then
                target = v
                break
            end
        end
        return target
    end
end

function M:SetRoleAudioLanCode(role_id,val)
    local key = string.format("%s%s",PrefsKey.role_auido_local_set,role_id)
    local str = csharp.PlayerPrefs.SetString(key,val)
    self.role_audio_local_set[key] = val
end

function M:GetRoleAudioLanCode(role_id)
    local key = string.format("%s%s",PrefsKey.role_auido_local_set,role_id)
    if self.role_audio_local_set[key] then
        return self.role_audio_local_set[key]
    else
        local str = csharp.PlayerPrefs.GetString(key,"")
        if str == "" then
            local def_val = LocalizationUtil.GetLanguageCode()
            return def_val
        else
            self.role_audio_local_set[key] = str
            return str
        end 
    end
end

function M:SetCustomCacheVal(role_id,val)
    local key = string.format("%s%s",PrefsKey.custom_local_val,role_id)
    local str = csharp.PlayerPrefs.SetString(key,val)
    self.custom_local_vals[key] = val
end

function M:GetCustomCacheVal(role_id,default_val)
    local key = string.format("%s%s",PrefsKey.custom_local_val,role_id)
    if self.custom_local_vals[key] then
        return self.custom_local_vals[key]
    else
        local str = csharp.PlayerPrefs.GetString(key,"")
        if str == "" then
            return default_val
        else
            self.custom_local_vals[key] = str
            return str
        end 
    end
end

function M:GetUserData()
    return self.login_data.user
end

--获取对局外角色信息 大厅雀士
function M:GetHallModel()
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    return hallDiyDesignModel:GetUseModel()
end

function M:GetHallSkinID()
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    return hallDiyDesignModel:GetUseSkinID()
end

function M:GetHallRoleID()
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    return hallDiyDesignModel:GetCurRoleID()
end

--获取对局内角色信息
--使用的形态，针对一些角色才有意义
function M:GetUseModel()
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    return hallDiyDesignModel:GetMatchModel()
end

function M:GetUseSkinID()
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    return hallDiyDesignModel:GetMatchSkinID()
end

function M:GetCurRoleID()
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    return hallDiyDesignModel:GetCurMatchRoleID()
end

function M:GetUserHeadID()
    return self.userHeadId
end

function M:GetMyUserBaseDatas()
    return self.user_base_datas
end

function M:ChangeMyUserBaseDatas(roleData)
    local roleId = roleData.roleID
    local skinId = roleData.skinID
    local model = roleData.model
    local headID = roleData.headID
    self.useRoleID = roleId
    self.useSkinID = skinId
    self.useModel = model

    if headID then
        self.userHeadId = headID
    end
    if self.my_user_base_data then
        self.my_user_base_data.roleID = roleId
        self.my_user_base_data.skinID = skinId
        self.my_user_base_data.model = model
        if headID then
            self.my_user_base_data.headID = headID
        end
    end
    Event.Brocast(NetEvt.userBaseData, self.my_user_base_data)
    Event.Brocast(NetEvt.updateRoleInfo,nil,roleData)--, ret_data.data, req_data)
end

function M:SetMyUserBaseDataProfileFrameID(profileFrameID,isNeedRefersh)
    if self.my_user_base_data then
        self.my_user_base_data.profileFrameID = profileFrameID
    end
    if isNeedRefersh then
        Event.Brocast(NetEvt.userBaseData, self.my_user_base_data)
    end
end

function M:SetMyUserBaseDatatitleID(titleID,isNeedRefersh)
    if self.my_user_base_data then
        self.my_user_base_data.titleID = titleID
    end
    if isNeedRefersh then
        Event.Brocast(NetEvt.userBaseData, self.my_user_base_data)
    end
end

function M:GetMyUserBaseData()
    return self.my_user_base_data
end

function M:GetRoleListData()
    return self.role_list_data
end

function M:GetRoleSkinListData()
    return self.role_skin_list
end

function M:GetRoleInfo()
    return self.role_info
end

function M:GetHomeUserData()
    return self.home_user_data
end

function M:SetHomeUserData2D(is2D)
    if self.home_user_data then
        self.home_user_data.is2D = is2D
    end
end

function M:GetRoleCultivateStatus(role_id)
    for _, role_data in ipairs(self.role_list_data or {}) do
        if role_data.roleID == role_id then
            return  role_data.cultivateStatus
        end
    end
end

function M:GetIsViewAvatarState()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.VIEW_AVATAR_FRAME_STATE,0)
    return state == 1
end

function M:SetViewAvatarStateDone()
    csharp.PlayerPrefs.SetInt(PrefsKey.VIEW_AVATAR_FRAME_STATE,1)
end

function M:GetHomeUserBaseData(playerCount,isTw)
    local player_count = playerCount or self.last_select_player_count
    local home_user_data = self.home_user_data
    local base_data = self.user_base_datas[EnumDefine.GamePlayType.Rank][4]
    local user_data
    if home_user_data ~= nil then
        user_data = {}
        local key = tostring(player_count)
        user_data.nickname = home_user_data.nickname
        user_data.userTag = home_user_data.userTag
        user_data.roleID = home_user_data.roleID
        user_data.skinID = home_user_data.skinID
        user_data.player_count = player_count
        user_data.titleID = base_data.titleID
        user_data.profileFrameID = home_user_data.profileFrameID
        user_data.model = home_user_data.model
        user_data.headID = home_user_data.headID or home_user_data.HeadID

        if isTw then
            user_data.stageLevel = home_user_data.twStageLevel
            user_data.stagePt = home_user_data.twStagePt
            user_data.stageNextPt = home_user_data.twStageNextPt
            user_data.rValue = 0
        else
            user_data.stageLevel = home_user_data.stageLevelMap[key]
            user_data.stagePt = home_user_data.stagePtMap[key]
            user_data.stageNextPt = home_user_data.stageNextPtMap[key]
            user_data.rValue = home_user_data.rValueMap[key]
        end
    else
        --user_data = base_data
    end

    return user_data
end

function M:UpdateUserFrame( id )
    if self.home_user_data ~= nil and id ~= nil then
        self.home_user_data.profileFrameID = id;
    end
end

function M:GetMaxStageLevel( ... )
    local home_user_data = self.home_user_data;
    if home_user_data ~= nil then
        local stage3 = home_user_data.stageLevelMap["3"];
        local stage4 = home_user_data.stageLevelMap["4"];
        return math.max(stage3,stage4);
    end
    return -1;
end

function M:GetStageLevelByPlayerCount(playerCount)
    local home_user_data = self.home_user_data;
    if home_user_data ~= nil then
        local stage4 = home_user_data.stageLevelMap[tostring(playerCount)];
        return stage4
    end
    return -1
end

function M:GetFourStageLevel( ... )
    local home_user_data = self.home_user_data;
    if home_user_data ~= nil then
        local stage4 = home_user_data.stageLevelMap["4"];
        return stage4
    end
    return -1
end

function M:IsOwnRoleBySkinID(skinID)
    local roleID = math.floor(skinID/100)
    local roleInfo = self:GetRoleInfoById(roleID)
    return roleInfo ~= nil and roleInfo.isOwn
end
--判断是否拥有角色
function M:CheckRoleIsOwn(role_id)
    local role=self:GetRoleInfoById(role_id)
    return role~=nil and role.isOwn
end

function M:IsOwnSkin(roleID, skinID)
    if self.role_skin_list == nil then
        return
    end

    local skin_list_data = self.role_skin_list[roleID]
    if skin_list_data == nil then
        return
    end
    for _, skin_data in ipairs(skin_list_data) do
        if skin_data.skinID == skinID then
            return skin_data.isOwn
        end
    end
end

function M:GetSkinListByRoleId(role_id)
    if self.role_skin_list == nil then
        return
    end
    local skin_list_data = self.role_skin_list[role_id]
    if skin_list_data == nil then
        return
    end
    return skin_list_data
end

function M:CheckRoleSkin( roleID )
    if self.role_skin_list == nil then
        return false
    end
    local skin_list_data = self.role_skin_list[roleID]
    if skin_list_data == nil then
        return false
    end
    return true
end

--缓存好感度值
function M:SetFeelValueData(data)
    self.feel_value_data = data
end

function M:GetFeelValueData()
    return self.feel_value_data
end

function M:CleanFeelValueData()
    self.feel_value_data = nil
end

function M:GetMixiaoVoiceModel()
    return self.role_voice_model_map[EnumDefine.SpecialRole.MiXiao] or 0
end

function M:SetMixiaoVoiceModel(voiceModel)
    self.role_voice_model_map[EnumDefine.SpecialRole.MiXiao] = voiceModel
end

--缓存吸血鬼角色经验值
function M:SetBloodSuckerData(data)
    self.blood_sucker_data = data
end

function M:GetBloodSuckerData()
    return self.blood_sucker_data
end

function M:CleanBloodSuckerData()
    self.blood_sucker_data = nil
end

function M:GetDongFengToggle()
    local dongfengToggleValue = csharp.CryptoPrefs.GetInt(InternalEvt.dongfengToggle, 1)
    local banzhuangToggleValue = csharp.CryptoPrefs.GetInt(InternalEvt.banzhuangToggle, 1)
    return dongfengToggleValue == 1,banzhuangToggleValue == 1
end

function M:GetNoramlAndDirectiveToggle()

    local normal_val = csharp.CryptoPrefs.GetInt(PrefsKey.personal_data_normal, 1)
    local directive_val = csharp.CryptoPrefs.GetInt(PrefsKey.personal_data_directive, 1)
    return normal_val == 1,directive_val == 1
end

function M:GetChangCiToggle()
    local xinxingToggleValue = csharp.CryptoPrefs.GetInt(InternalEvt.xinxingToggle, 1)
    local xiayueToggleValue = csharp.CryptoPrefs.GetInt(InternalEvt.xiayueToggle, 1)
    local yangyanToggleValue = csharp.CryptoPrefs.GetInt(InternalEvt.yangyanToggle, 1)
    local yinheToggleValue = csharp.CryptoPrefs.GetInt(InternalEvt.yinheToggle, 1)
    return xinxingToggleValue == 1,xiayueToggleValue == 1,yangyanToggleValue == 1,yinheToggleValue == 1
end

function M:GetDuiJuToggle()
    local toggleAllValue = csharp.CryptoPrefs.GetInt(InternalEvt.toggleAll, 1)
    local toggle100Value = csharp.CryptoPrefs.GetInt(InternalEvt.toggle100, 0)
    local toggle500Value = csharp.CryptoPrefs.GetInt(InternalEvt.toggle500, 0)
    return toggleAllValue == 1,toggle100Value == 1,toggle500Value == 1
end

function M:GetCurToggleMsgData()
    local dongfengToggleValue,banzhuangToggleValue = self:GetDongFengToggle()
    local xinxingToggleValue,xiayueToggleValue,yangyanToggleValue,yinheToggleValue = self:GetChangCiToggle()
    local toggleAllValue,toggle100Value,toggle500Value = self:GetDuiJuToggle()
    local dongfengToggleData = {}
    local changciToggleData = {}
    local duijuToggleData
    if dongfengToggleValue then
        table.insert(dongfengToggleData,1)
    end
    if banzhuangToggleValue then
        table.insert(dongfengToggleData,2)
    end
    if xinxingToggleValue then
        table.insert(changciToggleData,1)
    end
    if xiayueToggleValue then
        table.insert(changciToggleData,2)
    end
    if yangyanToggleValue then
        table.insert(changciToggleData,3)
    end
    if yinheToggleValue then
        table.insert(changciToggleData,4)
    end

    if toggleAllValue then
        duijuToggleData = 0
    elseif toggle100Value then
        duijuToggleData = 100
    elseif toggle500Value then
        duijuToggleData = 500
    end

    return dongfengToggleData,changciToggleData,duijuToggleData
end

function M:GetLeisureRankType(leisureRankType)
    if leisureRankType == nil then
        logError("leisureRankType is nil!")
        return 1
    end
    local userBaseData = self:GetMyUserBaseData()
    local casualLevels = userBaseData.casualLevels or {}
    local casualLevel = casualLevels[tostring(leisureRankType)]
    if casualLevel then
        return casualLevel.level
    end
    logError("casualLevel is nil!")
    return 1
end

function M:GetLeisureRankValue(leisureRankType)
    if leisureRankType == nil then
        logError("leisureRankType is nil!")
        return 1
    end
    local userBaseData = self:GetMyUserBaseData()
    local casualLevels = userBaseData.casualLevels or {}
    local casualLevel = casualLevels[tostring(leisureRankType)]
    if casualLevel then
        return casualLevel.pt,casualLevel.maxPt,casualLevel.minPt
    end
    logError("casualLevel is nil!")
end

function M:TranslateLeisureGameType(personalLeisureType)
    if personalLeisureType == EnumDefine.LeisureModelType.CasualTotal then
        return EnumDefine.LeisureGameModeType.All
    elseif personalLeisureType == EnumDefine.LeisureModelType.Bleeding then
        return EnumDefine.LeisureGameModeType.Bleed
    elseif personalLeisureType == EnumDefine.LeisureModelType.Seventeen then
        return EnumDefine.LeisureGameModeType.Seventeen
    elseif personalLeisureType == EnumDefine.LeisureModelType.Taiwan then
        return EnumDefine.LeisureGameModeType.TaiWan
    elseif personalLeisureType == EnumDefine.LeisureModelType.OneGame then
        return EnumDefine.LeisureGameModeType.OneRoundFight
    elseif personalLeisureType == EnumDefine.LeisureModelType.Match then
        return EnumDefine.LeisureGameModeType.SelfBuild
    elseif personalLeisureType == EnumDefine.LeisureModelType.Command then
        return EnumDefine.LeisureGameModeType.DirectiveWar
    end
    logError("not find personalLeisureType translate!!")
end

function M:TranslateLeisureType(personalLeisureType)
    if personalLeisureType == EnumDefine.LeisureGameModeType.All then
        return EnumDefine.LeisureModelType.CasualTotal
    elseif personalLeisureType == EnumDefine.LeisureGameModeType.Bleed then
        return EnumDefine.LeisureModelType.Bleeding
    elseif personalLeisureType == EnumDefine.LeisureGameModeType.Seventeen then
        return EnumDefine.LeisureModelType.Seventeen
    elseif personalLeisureType == EnumDefine.LeisureGameModeType.TaiWan then
        return EnumDefine.LeisureModelType.Taiwan
    elseif personalLeisureType == EnumDefine.LeisureGameModeType.OneRoundFight then
        return EnumDefine.LeisureModelType.OneGame
    elseif personalLeisureType == EnumDefine.LeisureGameModeType.SelfBuild then
        return EnumDefine.LeisureModelType.Match
    elseif personalLeisureType == EnumDefine.LeisureGameModeType.DirectiveWar then
        return EnumDefine.LeisureModelType.Command
    end
    logError("not find personalLeisureType translate!!")
end

--友人房里面的转化用
function M:TranslateFriendLeisureType(personalLeisureType)
    if personalLeisureType == EnumDefine.GameModeType.Bleed then
        return EnumDefine.LeisureGameModeType.Bleed
    elseif personalLeisureType == EnumDefine.GameModeType.Seventeen then
        return EnumDefine.LeisureGameModeType.Seventeen
    elseif personalLeisureType == EnumDefine.GameModeType.TaiWan then
        return EnumDefine.LeisureGameModeType.TaiWan
    elseif personalLeisureType == EnumDefine.GameModeType.DirectiveWar then
        return EnumDefine.LeisureGameModeType.DirectiveWar
    end
    return -1
end

--获取角色展示的名字，如果有昵称展示昵称
function M:InnerGetRoleRealName(roleInfo)
    if roleInfo.remark ~= nil and roleInfo.remark ~= "" then
        return roleInfo.remark
    end
    --local role_cfg = Configuration.role_config[roleInfo.roleID]
    return CommonHelper.GetRoleDefaultNickName(roleInfo.roleID,roleInfo.skinID,roleInfo.model)
end

function M:GetRoleRealName(roleInfo, skinId, isHallMain)
    skinId = skinId or roleInfo.recentSkinId
    if roleInfo.roleID == EnumDefine.SpecialRole.Gemini then
        -- 双子有两个名字
        if skinId ~= 1004102 then
            skinId = 0
        end
        local strSkinId = tostring(skinId)
        if FunctionUtil.IsLuaNil(roleInfo.remarkMap) or FunctionUtil.IsLuaNil(roleInfo.remarkMap[strSkinId]) then
            return CommonHelper.GetRoleDefaultNickName(roleInfo.roleID, skinId, roleInfo.model)
        else
            return roleInfo.remarkMap[strSkinId]
        end
    elseif roleInfo.roleID == EnumDefine.SpecialRole.MiXiao then
        if skinId ~= 1005702 then
            skinId = 0
        end
        local strSkinId = tostring(skinId)
        if FunctionUtil.IsLuaNil(roleInfo.remarkMap) or FunctionUtil.IsLuaNil(roleInfo.remarkMap[strSkinId]) then
            if isHallMain then
                return CommonHelper.GetRoleDefaultNickNameHallMain(roleInfo.roleID, skinId, roleInfo.model)
            else
                return CommonHelper.GetRoleDefaultNickName(roleInfo.roleID, skinId, roleInfo.model)
            end
        else
            return roleInfo.remarkMap[strSkinId]
        end
    else
        return self:InnerGetRoleRealName(roleInfo)
    end
end

function M:GetRoleNotShowMsgFlag()
    return self.roleNotShowMsgFlag
end

function M:SetRoleNotShowMsgFlag(flag)
    self.roleNotShowMsgFlag = flag
end

--不破弥霄在主界面有特殊名字显示 isHallMain控制
function M:GetCurRoleRealName(skinId,isHallMain)
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    local data = hallDiyDesignModel:GetCurHallDiyDesignData()
    local roleID = data.roleID
    local roleInfo = self:GetRoleInfo()
    if nil == roleInfo or nil == roleInfo.roleList then
        return ""
    end
    local roleList = roleInfo.roleList
    for i,roleInfo in pairs(roleList)do
        if roleID == roleInfo.roleID then
            return self:GetRoleRealName(roleInfo, skinId or roleInfo.recentSkinId,isHallMain)
        end
    end
    return i18NStr["role_name_" .. roleID]
end

function M:GetRoleStartStateList()
    --取得星标排序用的列表，返回星标排序和非星标排序的情况列表
    local starList = {}
    local noStarList = {}
    local roleInfo = self:GetRoleInfo()
    roleInfo = TableUtil.DeepCopy(roleInfo)
    if nil == roleInfo or nil == roleInfo.roleList then
        return starList,noStarList
    end
    --TODO 测试用 实际上完全是服务端返回的列表
    for i,roleInfo in pairs(roleInfo.roleList)do
        if roleInfo.isOwn then
            if roleInfo.isStar then
                table.insert(starList,roleInfo)
            else
                table.insert(noStarList,roleInfo)
            end
        end
    end
    return starList,noStarList
end

function M:GetCurTileDesc(titleId,orignTitleDesc)
    local titleDesc = orignTitleDesc
    for i,v in pairs(self.tile_list_data or {}) do
        if v.titleID == titleId and v.requireTimes and v.requireTimes > 0 then
            local finalDes = "("..v.userTimes.."/"..v.requireTimes..")"
            titleDesc = titleDesc..finalDes
            break
        end
    end
    return titleDesc
end

function M:IsTileHave(titleId)
    for i,v in pairs(self.tile_list_data or {}) do
        if v.titleID == titleId then
            return v.titleState ~= EnumDefine.TitleState.lock
        end
    end
    return false
end

function M:GetCurCustomFaremList()
    return self.custom_head_list_data
end

function M:GetTileHaveList()
    local tileHaveList = {}
    local titleListCopy = TableUtil.DeepCopy(self.tile_list_data or {})
    for index, title_data in ipairs(titleListCopy) do
        if not (title_data.titleState == EnumDefine.TitleState.lock and title_data.ownerDisplay) then
            if title_data.titleState < EnumDefine.TitleState.lock then
                title_data.itemID = title_data.titleID
                table.insert(tileHaveList,title_data)
            end
        end
    end
    return tileHaveList
end

function M:GetTileName(titleID)
    local title_name = i18NStr["title_name_"..titleID]
    if title_name and title_name ~= "" then
        local key_str = "称号・"
        if LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
            key_str = "稱號·"
        elseif LocalizationUtil.GetLanguage() == LanguageType.English then
            key_str = "Title -"
        elseif LocalizationUtil.GetLanguage() == LanguageType.Korean then
            key_str = "칭호・"
        elseif LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified then
            key_str = "称号·"
        end
        local res_name = string.gsub(title_name,key_str,"")
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            res_name = string.gsub(res_name,"-","",1)
        end
        return res_name
    else
        return ""
    end
end

--region 红点

function M:IsGuideState()
    local state = self:GetGuideState() == 0
    return state
end

function M:SetGuideState()
    local playerID = self:GetUserID() or ""
    csharp.PlayerPrefs.SetInt(PrefsKey.GUIDEFINISH..playerID, 1)
    Event.Brocast(NetEvt.drawRed)
end

function M:GetGuideState()
    local playerID = self:GetUserID() or ""
    return csharp.PlayerPrefs.GetInt(PrefsKey.GUIDEFINISH..playerID, 0)
end

function M:GetNewCaptainCertificateState()
    if _instance.my_user_base_data and _instance.my_user_base_data.isNewerCertificated then
        return _instance.my_user_base_data.isNewerCertificated;
    end
    return false;
end

function M:GetFeelLvNameStr(cultivateStatus,FeelValue,oathValue,isPlayerBase)
    local cur_level,need_exp,remain_exp = self:GetFeelLvData(cultivateStatus,FeelValue,oathValue)
    local str,isJuexing
    if cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken then
        local nameStr = i18NStr.CHARACTER_BOND_AFFECTION_1 --isPlayerBase and i18NStr.CHARACTER_BOND_AFFECTION_1 or i18NStr.CHARACTER_BOND_AFFECTIONPOINT
        str = LuaUtil.ReplaceSpace(nameStr .. "Lv."..cur_level) --i18NStr.PERSONAL_RENEWAL_MS_LV..cur_level
    else
        str = LuaUtil.ReplaceSpace(i18NStr.PERSONAL_RENEWAL_MS_LV..cur_level)
    end
    if cur_level >= 5 or cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken then
        isJuexing = true
    else
        isJuexing = false
    end
    return str,isJuexing
end

function M:GetFeelLvData(cultivateStatus,FeelValue,oathValue)
    local cur_level = nil
    local next_need_exp = 0
    local remain_exp = 0
    if cultivateStatus < EnumDefine.CultivateStatus.FinishedAwaken then
        local charging_config = Configuration.charging_config
        local maxLv  = #charging_config
        local max_cfg = charging_config[maxLv]
        local max_exp = max_cfg.exp
        if cultivateStatus == EnumDefine.CultivateStatus.UnableCultivate then
            FeelValue = 0
        elseif cultivateStatus == EnumDefine.CultivateStatus.AbleCultivate then
            FeelValue = FeelValue
        elseif cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
            FeelValue = max_exp
        elseif cultivateStatus == EnumDefine.CultivateStatus.FinishedAwaken then
            FeelValue = max_exp
        end
        for lv, config in ipairs(charging_config) do
            if FeelValue < config.exp then
                cur_level = lv-1
            elseif lv >= maxLv then
                cur_level = maxLv
            end
            if cur_level ~= nil then
                if cur_level == 0 then
                    next_need_exp = charging_config[1].exp
                    remain_exp = FeelValue
                else
                    if cur_level == maxLv then
                        next_need_exp = config.exp - charging_config[maxLv-1].exp
                        remain_exp = config.exp
                    else
                        next_need_exp = config.exp - charging_config[cur_level].exp
                        remain_exp = FeelValue - charging_config[cur_level].exp
                    end
                end
                break
            end
        end
    elseif cultivateStatus <= EnumDefine.CultivateStatus.FinishedOath then
        if oathValue < 2000 then
            cur_level = 0
            next_need_exp = 2000
            remain_exp = oathValue
        elseif oathValue < 5000 then
            cur_level = 1
            next_need_exp = 3000
            remain_exp = oathValue - 2000
        elseif oathValue >= 5000 then
            cur_level = 2
        end
    end
    return cur_level, next_need_exp,remain_exp
end

function M:GetRoleNurturanceRed(redType,param)
    --local state = csharp.PlayerPrefs.GetInt(PrefsKey.nurturancered..redType..param,0)
    if not self.redDotMap or not self.redDotMap[redType] then
        return false
    end
    local isHaveRed = self.redDotMap[redType][param] and true or false
    return isHaveRed
end

--点掉养成红点
function M:ClickNurturanceRed(redType,paramId)
    if not self.redDotMap or not paramId or not redType then
        return
    end
    if self.redDotMap[redType] == nil then
        self.redDotMap[redType] = {}
    end
    self.redDotMap[redType][paramId] = false
    --csharp.PlayerPrefs.SetInt(PrefsKey.nurturancered..redType..paramId,0)
    self:clearRedDot(redType,paramId)
end


function M:DisableRedByType(redType,paramId,Ids)
    
    if not self.redDotMap then
        return
    end
    if self.redDotMap[redType] == nil then
        self.redDotMap[redType] = {}
    end
    if paramId then
        self.redDotMap[redType][paramId] = false
    end
    if Ids then
        for _,id in pairs(Ids or {}) do
            self.redDotMap[redType][id] = false
        end
    end
    self:clearRedDot(redType,paramId,Ids)
end

--激活养成红点
function M:ActiveNurturanceRed(redType,paramId)
    if not self.redDotMap then
        return
    end
    if self.redDotMap[redType] == nil then
        self.redDotMap[redType] = {}
    end
    self.redDotMap[redType][paramId] = true
    --csharp.PlayerPrefs.SetInt(PrefsKey.nurturancered..redType..paramId,1)
end

--是否有档案红点
function M:IsHaveRoleRecordRed(roleId)
    for i=1,5 do
        local isShowRed = self:GetRoleNurturanceRed(EnumDefine.NurturanceRedStatus.Record,roleId * 100 + i)
        if isShowRed == true then
            return true
        end
    end
    return false
end

--是否有自定义头像红点
function M:IsHaveCustomAvatarRed()
    if self.redDotMap == nil then
        return false
    end
    local reds = self.redDotMap[EnumDefine.NurturanceRedStatus.ATSystem]
    if reds then
        return reds[8]
    end
    return false
end

--是否有称号红点
function M:IsHaveTitleRed(roleId)
    if self.redDotMap == nil then
        return false
    end
    local reds = self.redDotMap[EnumDefine.NurturanceRedStatus.ATSystem]
    if reds then
        return reds[2]
    end
    return false
end

--是否有头像框红点
function M:IsHaveHeadFrameRed()
    if self.redDotMap == nil then
        return false
    end
    local reds = self.redDotMap[EnumDefine.NurturanceRedStatus.ATSystem]
    if reds then
        return reds[1]
    end
    return false
end

function M:IsHaveNewCaptainRed()
    ---@type NewCaptainTaskModel
    local newCaptainTaskModel = GameModules.ModelMgr:GetModel(EModelType.NewCaptainTaskModel);
    if newCaptainTaskModel:IsNewCaptainUser() == false and newCaptainTaskModel:HasSign() == false then
        local state = csharp.CryptoPrefs.GetInt("newcaptainpersonal",0)
        return state == 0;
    end
    return false;
end

--是否有主界面雀氏红点  目前只有档案
function M:IsHaveRoleHeadRecordRed()
    return self:CheckRedTypeHaveRed(EnumDefine.NurturanceRedStatus.Record) or self:CheckRedTypeHaveRed(EnumDefine.NurturanceRedStatus.RoleSpecialTask)
end

--是否是第一次播放该角色的档案
function M:IsFirstPlayRecord(roleId)
    if not self.redDotMap then
        return false
    end
    local isFirstPlayRecord = self.redDotMap[EnumDefine.NurturanceRedStatus.Record][roleId]
    return isFirstPlayRecord
end


function M:IsRoleSpecialTaskRed(roleId)
    local red_type = EnumDefine.NurturanceRedStatus.RoleSpecialTask
    if not self.redDotMap or not self.redDotMap[red_type] then
        return false
    end
    local isHaveRed = self.redDotMap[red_type][roleId] and true or false
    return isHaveRed
end

function M:CheckRedTypeHaveRed(redType)
    if self.redDotMap == nil then
        return false
    end
    for i,boolean in pairs(self.redDotMap[redType] or {}) do
        if boolean == true then
            return true
        end
    end
    return false
end

function M:GetRedMapByType(redType)
    if self.redDotMap == nil then
        return
    end
    return self.redDotMap[redType] or {}
end

function M:RefershRedInfo(data)
    self = _instance
    local redDatas = data.redDots
    local isRefershFarmeBag = false
    for i,redData in pairs(redDatas) do
        local redType = redData.model
        local paramId = redData.id
        if not self.redDotMap then
            self.redDotMap = {}
        end
        if self.redDotMap[redType] == nil then
            self.redDotMap[redType] = {}
        end
        local isJump = false
        if redType == EnumDefine.NurturanceRedStatus.Record then
            local roleId = paramId // 100
            local roleConfig = Configuration.role_config[roleId]
            local isDisable = roleConfig.isOpenArchives == 0
            if isDisable then
                isJump = true
            end
        end
        if not isJump then
            self.redDotMap[redType][paramId] = true
        end
        --self:ActiveNurturanceRed(redType,paramId)
        if redData.model == EnumDefine.NurturanceRedStatus.HeadFarme then
            isRefershFarmeBag = true
        end
    end
    --如果获得新头像，主动刷新头像背包
    if isRefershFarmeBag then
        local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
        bagpackModel:userProfileFrame()
    end
    Event.Brocast(InternalEvt.nurturanceRedUpdate, redDatas)
end

function M:SetFjSpSkinState(state)
    self.fjSpSkinState = state
end

function M:GetFjSpSkinState()
    return self.fjSpSkinState
end

function M:GetBuPoUrState()
    return 1
end

function M:GetLeisureCollectList()
    return self.leisureCollectList or {}
end

function M:GetLeisureProgressData()
    return self.leisureProgressData or {}
end

--endregion

-----
function M:redDot()
    local data = {}
    HttpUtil.MjGamePost("mixed_client/redDot", data, RSP.redDot, data)
end

function M:clearRedDot(redType,paramId,ids)
    local data = {model = redType,Id = paramId,ids = ids}
    HttpUtil.MjGamePost("mixed_client/clearRedDot", data, RSP.clearRedDot, data)
end

function M:userBaseData(userID, gameplay, playerCount)
    local data = {userID = userID, gameplay = gameplay, playerCount = playerCount}
    HttpUtil.MjGamePost("users/userBaseData", data, RSP.userBaseData, data)
end

function M:updateDiscordToken(discordId,token)
    local data = {discordId = discordId, token = token}
    HttpUtil.MjGamePost("users/updateDiscordToken", data, RSP.updateDiscordToken, data)
end

function M:homeUserData()
    HttpUtil.MjGamePost("users/homeUserData", nil, RSP.homeUserData, nil)
end

function M:setRoleCoordSize(roleID,skinID,roleX,roleY,roleSize,skinX2D,skinY2D,skinSize2D,is2D)
    local data = {roleID=roleID,skinID=skinID,skinX=roleX,skinY=roleY,skinSize=roleSize,skinX2D=skinX2D,skinY2D=skinY2D,skinSize2D=skinSize2D,is2D=is2D};
    HttpUtil.MjGamePost("users/setSkinCoordSize", data, RSP.setRoleCoordSize, data)
end

function M:getTitleList()
    HttpUtil.MjGamePost("users/getTitleList", nil, RSP.getTitleList, nil)
end

--获取自定义头像框信息
function M:getHeadList()
    HttpUtil.MjGamePost("users/getHeadList", nil, RSP.getHeadList, nil)
end

function M:updateHead(headID)
    local data = {headID = headID}
    HttpUtil.MjGamePost("users/updateHead", data, RSP.updateHead, data)
end


function M:updateTitle(titleID,isSync)
    local data = {titleID = titleID,isSync = isSync}
    HttpUtil.MjGamePost("users/updateTitle", data, RSP.updateTitle, data)
end

function M:updateNickname(name, isNew)
    local data = {name = name, isNew = isNew}
    HttpUtil.MjGamePost("users/updateNickname", data, RSP.updateNickname, data,true)
end

function M:userCheckContent(content)
    local data = {content = content}
    HttpUtil.MjGamePost("users/userCheckContent", data, RSP.userCheckContent, data,true)
end

function M:changeRoleRemark(roleID, remark, skinID)
    local data = {roleID = roleID, remark = remark, skinID = skinID}
    HttpUtil.MjGamePost("users/changeRoleRemark", data, RSP.changeRoleRemark, data,true)
end

--[[
    角色ID 为0时获取使用的角色信息和角色列表  不为0时获取选择的角色信息
    is_from_update:前端是用，购买的时候主动刷新
]]
function M:getRoleInfo(roleID, is_from_update)
    local data = {roleID = roleID}
    HttpUtil.MjGamePost("users/getRoleInfo", data, RSP.getRoleInfo, {roleID = roleID, is_from_update = is_from_update})
end

function M:getSkinInfo(roleID)
    local data = {roleID = roleID}
    HttpUtil.MjGamePost("users/getSkinInfo", data, RSP.getSkinInfo, data)
end

function M:getRoleAndSkin(roleID, skinID)
    local data = {roleID = roleID, skinID = skinID}
    HttpUtil.MjGamePost("users/getRoleAndSkin", data, RSP.getRoleAndSkin, data)
end

function M:updateRoleInfo(roleID, skinID, model, isOnlyRefershData)
    local data = {roleID = roleID, skinID = skinID, model = model, inGame = true}
    local req_data = {roleID = roleID, skinID = skinID, model = model, inGame = true, isOnlyRefershData = isOnlyRefershData}
    HttpUtil.MjGamePost("users/updateRoleInfo", data, RSP.updateRoleInfo, req_data)
end

function M:roleWearSkin(roleID, skinID,model,isOnlyChangeData)
    local data = {roleID = roleID, skinID = skinID,model=model,inGame = true}
    local req_data = {roleID = roleID, skinID = skinID,model=model,inGame = true,isOnlyChangeData = isOnlyChangeData}
    HttpUtil.MjGamePost("users/roleWearSkin", data, RSP.roleWearSkin, req_data)
end

function M:userDetailStats(userID, gameplay, playerCount)
    local data = {userID = userID, playerCount = playerCount, gameplay = gameplay}
    HttpUtil.MjGamePost("stats/userDetailStats", data, RSP.userDetailStats, data)
end

function M:userDetailStatsV2(userID, gameplay, playerCount,gameMode)
    if gameplay == 1001 then
        local round,stageType,dataType = self:GetCurToggleMsgData()
        local data = {userID = userID, playerCount = playerCount, gameplay = gameplay,round = round,stageType = stageType,dataType = dataType,gameMode = gameMode}
        HttpUtil.MjGamePost("stats/userDetailStatsV2", data, RSP.userDetailStatsV2, data)
    else
        local data = {userID = userID, playerCount = playerCount, gameplay = gameplay,gameMode = gameMode}
        HttpUtil.MjGamePost("stats/userDetailStatsV2", data, RSP.userDetailStatsV2, data)
    end
end

function M:userDetailStatsV2Info(userID, gameplay, playerCount)
    local round,stageType,dataType = self:GetCurToggleMsgData()
    local data = {userID = userID, playerCount = playerCount, gameplay = gameplay,round = round,stageType = stageType}
    HttpUtil.MjGamePost("stats/userDetailStatsV2Info", data, RSP.userDetailStatsV2Info, data)
end

--养成
function M:getCultivateInfo(roleId)
    local data = {roleId = roleId}
    HttpUtil.MjGamePost("users/getCultivateInfo", data, RSP.getCultivateInfo, data)
end

function M:giveCultivateGift(itemID, roleID,model)
    local data = {itemID = itemID, roleID = roleID,model = model}
    HttpUtil.MjGamePost("users/giveCultivateGift", data, RSP.giveCultivateGift, data)
end

function M:getAwakenInfo(roleID)
    local data = {roleID = roleID}
    HttpUtil.MjGamePost("users/getAwakenInfo", data, RSP.getAwakenInfo, data)
end

function M:userAwaken(roleID,remark)
    self.ach_can_pop = false
    local data = {roleID = roleID,remark = remark}
    HttpUtil.MjGamePost("users/userAwaken", data, RSP.userAwaken, data)
end

function M:addRoleStar(roleID,isSet)
    local data = {roleID = roleID,isSet=isSet}
    HttpUtil.MjGamePost("users/addRoleStar", data, RSP.addRoleStar, data)
end

function M:completeNew()
    HttpUtil.MjGamePost("users/completeNew", nil, RSP.completeNew, nil)
end

function M:completeCourse()
    HttpUtil.MjGamePost("users/completeCourse", nil, RSP.completeCourse, nil)
end

function M:sendEmailCode(email,codeType,lang)

    local data = {email = email,codeType = codeType,lang = lang}
    HttpUtil.MjGamePost("users/sendEmailCode", data, RSP.sendEmailCodeRsp, data)
end
 
function M:bindEmail(email,code,passwd)
 
    local data = {email = email,code = code,passwd = passwd}
    HttpUtil.MjGamePost("users/bindEmail", data, RSP.bindEmail, data)
end

--头像框
function M:equipAvatarFrame(itemID,isSync)
    local data = {itemID = itemID,isSync = isSync}
    HttpUtil.MjGamePost("backpack/equipItem", data, RSP.equipAvatarFrame, data)
end

---新版个人资料协议新增
-- 用户履历
function M:userCareerStats(userId,playerCount,gameplay,statsType)
    local data = {userId = userId, playerCount = playerCount, gameplay = gameplay, statsType = 2}
    HttpUtil.MjGamePost("stats/userCareerStats", data, RSP.userCareerStatsRsp, data)
end

function RSP.userCareerStatsRsp(ret_data, req_data)
    for _, detial_data in ipairs(ret_data.data) do
        detial_data.userID = _instance:GetUserID()
    end
    Event.Brocast(NetEvt.userCareerStats, ret_data.data, req_data)
end

-- 牌谱对局数据
function M:getPaipuUserGames(paipuId)
    --去掉牌谱id
    local atIndex = string.find(paipuId, "@")
    if atIndex then
        local extracted = string.sub(paipuId, 1, atIndex - 1)
        paipuId = extracted
    end
    local data = {paipuId = paipuId}
    HttpUtil.MjGamePost("stats/getPaipuUserGames", data, RSP.getPaipuUserGamesRsp, data)
end

function RSP.getPaipuUserGamesRsp(ret_data, req_data)

    Event.Brocast(NetEvt.getPaipuUserGames, ret_data, req_data)
end

-- 更新用户高光
function M:updateCareerHighLight(handId,custom,hightLightHudata)
    local data = {handId = handId,custom = custom}
    HttpUtil.MjGamePost("stats/updateCareerHighLight", data, RSP.updateCareerHighLightRsp, hightLightHudata)
end


--角色任务
function M:roleTask(roleID)
    local data = {roleID = roleID}
    HttpUtil.MjGamePost("users/roleTask", data, RSP.roleTask,data)
end

function M:roleTaskAward(roleID)
    local data = {roleID = roleID}
    HttpUtil.MjGamePost("users/roleTaskAward", data, RSP.roleTaskAward,data)
end

function M:changeRoleModel(roleID,model)
   local data = {roleID = roleID,model = model}
   HttpUtil.MjGamePost("users/changeRoleModel", data, RSP.changeRoleModel,data)
end

function M:changeRoleVoiceModel(roleID,model)
    local data = {roleID = roleID,model = model}
    HttpUtil.MjGamePost("users/changeRoleVoiceModel", data, RSP.changeRoleVoiceModel,data)
end


function M:getRoleVoiceModel(roleID)
    local data = {roleID = roleID}
    HttpUtil.MjGamePost("users/getRoleVoiceModel", data, RSP.getRoleVoiceModel,data)
end

function M:updateRoleSort(updateRoleSortEntitys)
    local data = {list = updateRoleSortEntitys}
    HttpUtil.MjGamePost("users/updateRoleSort", data, RSP.updateRoleSort, data)
end

function M:resetRoleSort(roleID)
    local data = {}
    HttpUtil.MjGamePost("users/resetRoleSort", data, RSP.resetRoleSort, data)
end

function M:updateRoleHide(roleID,isSet)
    local data = {roleID = roleID,isSet = isSet}
    HttpUtil.MjGamePost("users/updateRoleHide", data, RSP.updateRoleHide, data)
end

function M:getRoleHideInfo()
    local data = {}
    HttpUtil.MjGamePost("users/getRoleHideInfo", data, RSP.getRoleHideInfo, data)
end

function M:getRoleVoices(ignore)
    local t = os.date("*t", CommonHelper.GetCurrSrvTime())
    local data = {month = t.month,day = t.day,ignore = ignore}
    HttpUtil.MjGamePost("users/getRoleVoices", data, RSP.getRoleVoices, data)
end

function RSP.getRoleHideInfo(ret_data,req_data)
    local self = _instance

    Event.Brocast(NetEvt.getRoleHideInfo, ret_data.data)
end


function RSP.updateRoleSort(ret_data,req_data)
    local self = _instance

    Event.Brocast(NetEvt.updateRoleSort, ret_data.data)
end

function RSP.resetRoleSort(ret_data,req_data)
    local self = _instance

    Event.Brocast(NetEvt.resetRoleSort, ret_data)
end

function RSP.updateRoleHide(ret_data,req_data)
    local self = _instance

    Event.Brocast(NetEvt.updateRoleHide, ret_data)
end

function RSP.changeRoleModel(ret_data,req_data)
    for _,role_data in pairs(_instance.role_list_data or {}) do
        if role_data.roleID == req_data.roleID then
            role_data.model = req_data.model
            break
        end
    end
    Event.Brocast(InternalEvt.changeRoleModel, ret_data)
end

function RSP.changeRoleVoiceModel(ret_data,req_data)
    ---@type PlayerModel
    local self = _instance
    if self.role_voice_model_map == nil then
        self.role_voice_model_map = {}
    end
    self.role_voice_model_map[req_data.roleID] = req_data.model
    CommonHelper.ShowTips(i18NStr.ROLE_YAYOI_VOICE_CHANGE_SUCCESS)
    Event.Brocast(InternalEvt.changeRoleVoiceModel, ret_data)
end

function RSP.getRoleVoiceModel(ret_data,req_data)
    ---@type PlayerModel
    local self = _instance
    if self.role_voice_model_map == nil then
        self.role_voice_model_map = {}
    end
    local roleID = req_data.roleID
    local model = ret_data.data
    self.role_voice_model_map[req_data.roleID] = model
    Event.Brocast(InternalEvt.getRoleVoiceModel, ret_data)
end

function RSP.roleTask(ret_data,req_data)
    if ret_data then
        Event.Brocast(NetEvt.roleTask, ret_data.data,req_data)
    end
end

function RSP.roleTaskAward(ret_data,req_data)
    --更新taskstatus
    for _, role_data in ipairs(_instance.role_list_data) do
        if role_data.roleID == req_data.roleID then
            role_data.taskStatus = EnumDefine.RoleTaskStatus.Received
            break
        end
    end
    --去掉红点
    _instance:DisableRedByType(EnumDefine.NurturanceRedStatus.RoleSpecialTask,req_data.roleID)
    Event.Brocast(NetEvt.roleTaskAward, ret_data,req_data)
end

function RSP.updateCareerHighLightRsp(ret_data, hightLightHudata)

    Event.Brocast(NetEvt.updateCareerHighLight, hightLightHudata)
end

-- 用户简介
function M:userBrief(userId)
    local data = {userId = userId}
    HttpUtil.MjGamePost("users/userBrief", data, RSP.userBriefRsp, data)
end

function RSP.userBriefRsp(ret_data, req_data)

    Event.Brocast(NetEvt.userBriefData, ret_data, req_data)
end

-- 更新玩家签名
function M:updateSign(sign)
    local data = {sign = sign}
    HttpUtil.MjGamePost("users/updateSign", data, RSP.updateSignRsp, data)
end

function RSP.updateSignRsp(ret_data, req_data)
    if GameModules.CheckHttpCode(ret_data,false) then
--[[        if self.user_base_datas ~= nil then
            for _, base_datas in pairs(self.user_base_datas) do
                for __, base_data in pairs(base_datas) do
                    base_data.nickname = req_data.name
                end
            end
        end]]
        Event.Brocast(NetEvt.updateSign, true, ret_data, req_data.sign)
    else
        Event.Brocast(NetEvt.updateSign, false, ret_data, req_data.sign)
    end
end

-- 更新代表雀士
---@class FavorRole
---@field roleId number 角色
---@field skinId number 皮肤
---@field model number 模型
---@field headID number 头像
---@field feelValue number 好感值
---@field oathValue number 誓约值
---@field cultivateStatus number 角色养成状态

---@param favorRoles FavorRole[]
function M:updateFavorRole(favorRoles)
    local data
    if not favorRoles or #favorRoles <= 0 then
        data = {}
    else
        data = {favorRoles = favorRoles}
    end
    HttpUtil.MjGamePost("users/updateFavorRole", data, RSP.updateFavorRoleRsp, data)
end

function RSP.updateFavorRoleRsp(ret_data, req_data)
    Event.Brocast(NetEvt.updateFavorRole, req_data.favorRoles)
end

--更新最近大和
function M:getSystemHighLightHu()
    local data = {}
    HttpUtil.MjGamePost("stats/getSystemHighLightHu", data, RSP.getSystemHighLightHuRsp, data)
end

function RSP.getSystemHighLightHuRsp(ret_data, req_data)
    Event.Brocast(NetEvt.getSystemHighLightHu, ret_data.data)
end

--更新用户展示标签
---@param type StyleTab
function M:updateCareerStyleTab(type,playerCount,gameplay)
    local data = {tab = type,playerCount = playerCount,gameplay = gameplay}
    HttpUtil.MjGamePost("stats/updateCareerStyleTab", data, RSP.updateCareerStyleTabRsp, data)
end

function RSP.updateCareerStyleTabRsp(ret_data, req_data)
    Event.Brocast(NetEvt.updateCareerStyleTab, req_data.tab)
end

--拿到福利信息
function M:userWelfareInfo()
    HttpUtil.MjGamePost("store/userWelfareInfo", nil, RSP.userWelfareInfo)
end

function RSP.userWelfareInfo(ret_data, req_data)
    Event.Brocast(NetEvt.userWelfareInfo, ret_data.data)
end

--region 名片系统


---@class introCardUserInfo
---@field titleID number
---@field nickname string
---@field roleID number
---@field skinID number
---@field model number
---@field profileFrameID number
---@field threeStage number
---@field threePt number
---@field fourStage number
---@field fourPt number
---@field championNum number

---@class userIntroCardComponent
---@field id number
---@field text string
---@field stage3Enable boolean
---@field stage4Enable boolean
---@field officialEnable boolean
---@field userInfo introCardUserInfo
---@field selectionInfo selectionInfo

---@class userIntroCard
---@field id number
---@field inviteCode string
---@field components userIntroCardComponent[]

---@class userBasicIntroCardInfo
---@field basicCard userIntroCard
---@field isAward boolean

---@class selectionInfo
---@field roleID number
---@field skinID number
---@field model number

---@class userIntroCardBriefInfo
---@field activeCardID number
---@field isAward boolean

---@class UserRoleSkinInfo
---@field skinID number
---@field roleID number
---@field model number

function M:GetUserIntroCardBriefInfo()
    return self.userIntroCardBriefInfoData
end

function M:GetCurUserIntroCard()
    return self.curUserIntroCard
end

function M:GetCurUserIsAward()
    return self.curUserIsAward
end

function M:GetUserRoleSkinInfo()
    return self.userRoleSkinInfo
end

function M:GetPlayerGameFavorTag()
    --获取玩家的喜爱类型
    local tag = GameModules.ModelMgr:GetModel(EModelType.SDK):GetGameFaverTag()
    return tag
end

--获取玩家名片系统简要信息
function M:getUserIntroCardBriefInfo()
    HttpUtil.MjGamePost("users/getUserIntroCardBriefInfo", nil, RSP.getUserIntroCardBriefInfo)
end

function RSP.getUserIntroCardBriefInfo(ret_data, req_data)
    ---@type PlayerModel
    local self = _instance
    ---@type userIntroCardBriefInfo
    self.userIntroCardBriefInfoData = ret_data.data
    Event.Brocast(NetEvt.getUserIntroCardBriefInfo)
end

--获取玩家基础名片信息
function M:getUserBasicIntroCardInfo()
    HttpUtil.MjGamePost("users/getUserBasicIntroCardInfo", nil, RSP.getUserBasicIntroCardInfo)
end

function RSP.getUserBasicIntroCardInfo(ret_data, req_data)
    ---@type PlayerModel
    local self = _instance
    ---@type userIntroCard
    self.curUserIntroCard = ret_data.data.basicCard
    ---@type boolean
    self.curUserIsAward = ret_data.data.isAward
    Event.Brocast(NetEvt.getUserBasicIntroCardInfo)
end

--编辑玩家名片
function M:editUserIntroCard(cardID,components)
    local data = {cardID = cardID,components = components}
    HttpUtil.MjGamePost("users/editUserIntroCard", data, RSP.editUserIntroCard,data)
end

function RSP.editUserIntroCard(ret_data, req_data)
    ---@type PlayerModel
    local self = _instance
    self.curUserIntroCard.components = req_data.components
    Event.Brocast(NetEvt.editUserIntroCard)
end

--获取玩家展示中的名片信息 其他地方打开
function M:getUserActiveIntroCard(userID)
    local data = {userID = userID}
    HttpUtil.MjGamePost("users/getUserActiveIntroCard", data, RSP.getUserActiveIntroCard,data)
end

function RSP.getUserActiveIntroCard(ret_data, req_data)
    ---@type PlayerModel
    local self = _instance
    ---@type userIntroCard
    self.curUserIntroCard = ret_data.data.card
    Event.Brocast(NetEvt.getUserActiveIntroCard)
end

--领取分享奖励
function M:getUserShareAward(userID)
    local isGetEnjoyReward = self:GetCurUserIsAward()
    if not isGetEnjoyReward then
        HttpUtil.MjGamePost("users/getUserShareAward", nil, RSP.getUserShareAward)
    end
end

function RSP.getUserShareAward(ret_data, req_data)
    ---@type PlayerModel
    local self = _instance
    self.curUserIsAward = true
    CommonHelper.ShowReward({[1] = {itemID = 11002, num = 1}})
    Event.Brocast(NetEvt.getUserShareAward)
end

--获取玩家所拥有的雀士的所有皮肤，包括原皮
function M:getUserAllRoleSkin()
    HttpUtil.MjGamePost("users/getUserAllRoleSkin", nil, RSP.getUserAllRoleSkin)
end

function RSP.getUserAllRoleSkin(ret_data, req_data)
    ---@type PlayerModel
    local self = _instance
    ---@type UserRoleSkinInfo[]
    self.userRoleSkinInfo = ret_data.data
    Event.Brocast(NetEvt.getUserAllRoleSkin)
end

--敏感词检测
function M:sensitiveWordCheck(content)
    local data = {content = content}
    HttpUtil.MjGamePost("mixed_client/sensitiveWordCheck", data, RSP.sensitiveWordCheck,data)
end

function RSP.sensitiveWordCheck(ret_data, req_data)
    ---@type PlayerModel
    local self = _instance
    if GameModules.CheckHttpCode(ret_data,false) then
        Event.Brocast(NetEvt.sensitiveWordCheck, true, ret_data, req_data)
    else
        Event.Brocast(NetEvt.sensitiveWordCheck, false, ret_data, req_data)
    end
end

--获取禁赛信息
function M:getUserGameBan(gamePlay)
    local data = {gamePlay = gamePlay}
    HttpUtil.MjGamePost("users/getUserGameBan", data, RSP.getUserGameBan,data)
end

function RSP.getUserGameBan(ret_data, req_data)
    ---@type PlayerModel
    local self = _instance
    local banEndTime = ret_data.data.banEndTime
    Event.Brocast(NetEvt.getUserGameBan, banEndTime)
end

--endregion


-----

function RSP.bindEmail(data, req_data)
 
    if _instance.login_data ~= nil then
        _instance.login_data.user.email = req_data.email
    end
    -- 返回新数据
    Event.Brocast(NetEvt.bindEmail, data, req_data)
end

function RSP.sendEmailCodeRsp(data,req_data)

    Event.Brocast(NetEvt.sendEmailCode, data, req_data)
end

function RSP.redDot(data,req_data)
    self = _instance
    local redDatas = data.data.redDots
    self.redDotMap = {}
    for i,redData in pairs(redDatas) do
        local redType = redData.model
        local paramId = redData.id
        local isJump = false
        if redType == EnumDefine.NurturanceRedStatus.Record then
            local roleId = paramId // 100
            local roleConfig = Configuration.role_config[roleId]
            local isDisable = roleConfig.isOpenArchives == 0
            if isDisable then
                isJump = true
            end
        end
        if not isJump then
            if self.redDotMap[redType] == nil then
                self.redDotMap[redType] = {}
            end
            self.redDotMap[redType][paramId] = true
            self:ActiveNurturanceRed(redType,paramId)
        end
    end
    Event.Brocast(InternalEvt.nurturanceRedUpdate, redDatas, req_data)
end

function RSP.clearRedDot(data,req_data)

    Event.Brocast(InternalEvt.nurturanceRedUpdate, data, req_data)
end

function RSP.updateDiscordToken(data,req_data)

end

function RSP.userBaseData(ret_data, req_data)

    Configuration.fix_version_role_and_skin(ret_data.data)
    ret_data.data.userID = req_data.userID
    if ret_data.data and ret_data.data.playerCount ~= req_data.playerCount then
        ret_data.data.playerCount = req_data.playerCount
    end
    if req_data.userID == _instance:GetUserID() then
        if _instance.user_base_datas == nil then
            _instance.user_base_datas = {}
        end
        _instance.useRoleID = ret_data.data.roleID
        _instance.useSkinID = ret_data.data.skinID
        _instance.useModel = ret_data.data.model
        _instance.userHeadId = ret_data.data.headID
        if _instance.user_base_datas[req_data.gameplay] == nil then
            _instance.user_base_datas[req_data.gameplay] = {}
        end
        _instance.user_base_datas[req_data.gameplay][req_data.playerCount] = ret_data.data
        _instance.my_user_base_data = ret_data.data

        --同步更新titleId 
        if _instance.user_base_datas ~= nil then
            for _, base_datas in pairs(_instance.user_base_datas) do
                for __, base_data in pairs(base_datas) do
                    base_data.titleID = ret_data.data.titleID
                end
            end
        end
    end
    Event.Brocast(NetEvt.userBaseData, ret_data.data, req_data)
end


function RSP.homeUserData(ret_data, req_data)
    _instance.home_user_data = ret_data.data
    Event.Brocast(NetEvt.homeUserData, ret_data.data, req_data)
end

function RSP.setRoleCoordSize( ret_data,req_data )
    Event.Brocast(NetEvt.setRoleCoordSize, ret_data.data,req_data)
end

function RSP.getTitleList(ret_data)
    Configuration.filter_title_list(ret_data.data)
    _instance.tile_list_data = ret_data.data
    Event.Brocast(NetEvt.getTitleList, ret_data.data)
end

---@class CustomHeadListData
---@field headID number 头像ID
---@field headState EnumDefine.HeadState 头像ID
---@field expiredAt number 到期时间
---@field createAt number 获取时间
---@field type EnumDefine.HeadType 头像类型
---@field roleID number 角色ID
---@field skinID number 皮肤ID
---@field model number

function RSP.getHeadList(ret_data)
    local self = _instance
    --Configuration.filter_title_list(ret_data.data)
    --版本兼容道具
    local item_config = Configuration.item_config
    local list = {}
    for i,data in pairs(ret_data.data) do
        if data.roleID == 0 then
            if item_config[data.headID] then
               table.insert(list,data)
            end
        else
            table.insert(list,data)
        end
    end

    self.custom_head_list_data = list
   
    for i,data in pairs(self.custom_head_list_data) do
        local type = data.type
        if not self.custom_type_head_list_data[type] then
            self.custom_type_head_list_data[type] = {}
        end
        --版本兼容
        if data.roleID == 0 then
            if item_config[data.headID] then
                table.insert(self.custom_type_head_list_data[type],data) 
            end
        else
            table.insert(self.custom_type_head_list_data[type],data)
        end
    end
    Event.Brocast(NetEvt.getHeadList, ret_data.data)
end

function RSP.updateHead(ret_data,req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    local self = _instance
    self.userHeadId = req_data.headID
    if self.home_user_data then
        self.home_user_data.headID = req_data.headID
    end
    if self.user_base_datas then
        for _, base_datas in pairs(self.user_base_datas or {}) do
            for __, base_data in pairs(base_datas or {}) do
                base_data.headID = req_data.headID
            end
        end
    end
    --Configuration.filter_title_list(ret_data.data)
    local isSucess = ret_data.data
    if isSucess then
        for i,data in pairs(self.custom_head_list_data) do
            if data.headState == EnumDefine.HeadState.using then
                data.headState = EnumDefine.HeadState.Acquired
            end
            if data.HeadID == ret_data.HeadID then
                data.headState = EnumDefine.HeadState.using
            end
        end
        Event.Brocast(NetEvt.updateHead, ret_data.data)
    end
end

--获得当前自定义头像
function M:GetCurCustomHeadId()
    local customHeadId = 1
    for i,data in pairs(self.custom_head_list_data or {}) do
        if data.headState == EnumDefine.HeadState.using then
            customHeadId = data.headID
            break
        end
    end
    return customHeadId
end

function M:GetMatchingTopData()
    return self.matchingTopData or {}
end

function RSP.updateTitle(ret_data, req_data)
    local self = _instance
    Event.Brocast(NetEvt.updateTitle, ret_data.data, req_data)
    --更新下个人信息
    self:userBaseData(self:GetUserID(), EnumDefine.GamePlayType.Rank, 4)
    if req_data.isSync then
        ---@type HallDiyDesignModel
        local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
        hallDiyDesignModel:userHomePage()
    end
end

function RSP.changeRoleRemark(ret_data, req_data)
    if GameModules.CheckHttpCode(ret_data,false) then

        if req_data.roleID == EnumDefine.SpecialRole.Gemini then
            local roleInfo = _instance:GetRoleInfoById(req_data.roleID)
            if roleInfo then
                if not roleInfo.remarkMap then
                    roleInfo.remarkMap = {}
                end
                if req_data.skinID == 1004102 then
                    roleInfo.remarkMap["1004102"] = req_data.remark
                elseif req_data.skinID == 1005702 then
                    roleInfo.remarkMap["1005702"] = req_data.remark
                else
                    roleInfo.remarkMap["0"] = req_data.remark
                end
            end
        end

        if req_data.remark == "" then
            req_data.remark = LuaUtil.ReplaceSpaceComplete(CommonHelper.GetRoleDefaultNickName(req_data.roleID, req_data.skinID, req_data.model))
        end

        Event.Brocast(InternalEvt.updateRoleName,req_data.roleID,req_data.remark,req_data.skinID)
        Event.Brocast(NetEvt.changeRoleRemark, true, ret_data, req_data)
    else
        Event.Brocast(NetEvt.changeRoleRemark, false, ret_data, req_data)
    end
end

function RSP.userCheckContent(ret_data, req_data)
    local self = _instance
    Event.Brocast(NetEvt.userCheckContent, ret_data, req_data)
end

function RSP.updateNickname(ret_data, req_data)
    local self = _instance
    if GameModules.CheckHttpCode(ret_data,false) then
        if self.user_base_datas ~= nil then
            for _, base_datas in pairs(self.user_base_datas) do
                for __, base_data in pairs(base_datas) do
                    base_data.nickname = req_data.name
                end
            end
        end
        if self.login_data ~= nil then
            self.login_data.user.nickname = req_data.name
        end
        if self.home_user_data ~= nil then
            self.home_user_data.nickname = req_data.name
        end

        --保存最后一次登录的user_name_.....
        csharp.CryptoPrefs.SetString("last_login_user_name",req_data.name)
        Event.Brocast(NetEvt.updateNickname, true, ret_data, req_data)
    else
        Event.Brocast(NetEvt.updateNickname, false, ret_data, req_data)
    end
end

function RSP.getRoleInfo(ret_data, req_data)
    local self = _instance
    if ret_data.data.roleList ~= nil then
        Configuration.filter_role_list(ret_data.data.roleList)
    end
    if req_data.roleID == 0 then
        if ret_data.data.roleList ~= nil then
            self.role_list_data = ret_data.data.roleList
        end
        if ret_data.data.useRoleID ~= nil then
            self.useRoleID = ret_data.data.useRoleID
        end
        if ret_data.data.useSkinID ~= nil then
            self.useSkinID = ret_data.data.useSkinID
        end

        if ret_data.data.model ~= nil then
            self.useModel = ret_data.data.useModel
        end
        if ret_data.data.headID ~= nil then
            self.userHeadId = ret_data.data.headID
        end
        self.role_info = ret_data.data
    else
        if self.role_list_data ~= nil then
            local update_role_data = ret_data.data.roleList[1]
            for __, update_role_data in ipairs(ret_data.data.roleList) do
                for _, role_data in ipairs(self.role_list_data) do
                    if role_data.roleID == update_role_data.roleID then
                        role_data.isOwn = update_role_data.isOwn
                        role_data.isCanGet = update_role_data.isCanGet
                        role_data.FeelValue = update_role_data.FeelValue
                        role_data.oathValue = update_role_data.oathValue
                        role_data.cultivateStatus = update_role_data.cultivateStatus
                        role_data.recentSkinId = update_role_data.recentSkinId
                        break
                    end
                end
            end
        end
    end
    
    Event.Brocast(NetEvt.getRoleInfo, ret_data.data, req_data)
end

function RSP.getSkinInfo(ret_data, req_data)
    local self = _instance
    Configuration.filter_skin_list(ret_data.data)
    self.skin_list_data = ret_data.data
    if req_data.roleID ~= nil then
        if self.role_skin_list == nil then
            self.role_skin_list = {}
        end
        self.role_skin_list[req_data.roleID] = ret_data.data
    end
    Event.Brocast(NetEvt.getSkinInfo, ret_data.data, req_data)
end

function RSP.getRoleAndSkin(ret_data, req_data)
    Configuration.filter_skin_list(ret_data.data.skinList)
    Event.Brocast(NetEvt.getRoleAndSkin, ret_data.data, req_data)
end

function RSP.roleWearSkin( ret_data, req_data )
    if req_data.roleID and req_data.skinID then
        --更新最近穿戴
        _instance:UpdateRecentlyWearSkin(req_data.roleID,req_data.skinID,req_data.model,nil,req_data.isOnlyChangeData)
    end
    Event.Brocast(NetEvt.roleWearSkin, ret_data.data, req_data)
end

function RSP.updateRoleInfo(ret_data, req_data)
    if req_data.roleID ~= nil then
        _instance.useRoleID = req_data.roleID
    end
    if req_data.skinID ~= nil then
        _instance.useSkinID = req_data.skinID
    end

    if req_data.model ~= nil  then
        _instance.useModel = req_data.model
    end
    if ret_data.headID ~= nil then
        _instance.userHeadId = ret_data.headID
    end
    if req_data.roleID and req_data.skinID then
        --更新最近穿戴
        _instance:UpdateRecentlyWearSkin(req_data.roleID,req_data.skinID,req_data.model,true,req_data.isOnlyRefershData)
    end
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    local isSyncInGame = hallDiyDesignModel:GetIsSynchronous()
    if isSyncInGame then
        hallDiyDesignModel:userHomePage(nil,nil,true,req_data.isOnlyRefershData)
    end


    Event.Brocast(NetEvt.updateRoleInfo, ret_data.data, req_data)
    if _instance ~= nil then
        local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
        if pre_proce_type ~= EProceStateType.Guide and not req_data.isOnlyRefershData then
            _instance.changedRole = true;
        end
        _instance:homeUserData()
        Event.Brocast(InternalEvt.forceCloseMsg)
    end
end

function RSP.userDetailStats(ret_data, req_data)
    for _, detial_data in ipairs(ret_data.data) do
        detial_data.userID = _instance:GetUserID()
    end
    Event.Brocast(NetEvt.userDetailStats, ret_data.data, req_data)
end

function RSP.userDetailStatsV2(ret_data, req_data)
    for _, detial_data in ipairs(ret_data.data) do
        detial_data.userID = _instance:GetUserID()
    end
    Event.Brocast(NetEvt.userDetailStatsV2, ret_data.data, req_data)
end

function RSP.userDetailStatsV2Info(ret_data, req_data)
    Event.Brocast(NetEvt.userDetailStatsV2Info, ret_data.data.roomCount, req_data)
end

function RSP.getCultivateInfo(ret_data, req_data)
    _instance.cultivate_info = ret_data.data
    Event.Brocast(NetEvt.getCultivateInfo, ret_data.data,req_data)
end

function RSP.giveCultivateGift(ret_data, req_data)
    --减少物品数量
    local self = _instance
    if self.cultivate_info ~= nil then
        self.cultivate_info.leftGive = self.cultivate_info.leftGive - 1
        for _, item in ipairs(self.cultivate_info.itemList) do
            if item.itemID == req_data.itemID then
                item.num = item.num - 1
                break
            end
        end
    end
    --更新角色信息
    local pre_feel_value,pre_oath_value
    if self.role_list_data ~= nil then
        for _, role_info in ipairs(self.role_list_data) do
            if role_info.roleID == req_data.roleID then
                pre_feel_value = role_info.FeelValue
                pre_oath_value = role_info.oathValue
                role_info.FeelValue = ret_data.data.feelValue
                role_info.cultivateStatus = ret_data.data.cultivateStatus
                role_info.oathValue = ret_data.data.oathValue
                break
            end
        end
    end
    --self:getRoleInfo(req_data.roleID)
    self:getCultivateInfo(req_data.roleID)
    Event.Brocast(NetEvt.giveCultivateGift, ret_data.data, req_data, pre_feel_value,pre_oath_value)
    ---@type ArchivesModel
    local archivesModel=GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)
    archivesModel:userRoleCombineInfoAll()
end

function RSP.getAwakenInfo(ret_data, req_data)
    _instance.awaken_item_infos = ret_data.data
    Event.Brocast(NetEvt.getAwakenInfo, ret_data.data, req_data)
end

function RSP.userAwaken(ret_data, req_data)
    local self = _instance
    if self.role_list_data ~= nil then
        for _, role_data in ipairs(self.role_list_data) do
            if role_data.roleID == req_data.roleID then
                role_data.cultivateStatus = EnumDefine.CultivateStatus.FinishedAwaken
                break
            end
        end
        local skinID = 0
        for _, skin_cfg_item in pairs(Configuration.role_skin_config) do
            if skin_cfg_item.role_id == req_data.roleID and skin_cfg_item.source == EnumDefine.SkinSource.Awaken then
                skinID = skin_cfg_item.skin_id
                break
            end
        end
        if skinID ~= 0 and self.role_skin_list ~= nil then
            local skin_list = self.role_skin_list[req_data.roleID]
            if skin_list ~= nil then
                for k,v in pairs(skin_list) do
                    if v.skinID == skinID then
                        v.isOwn = true;
                    end
                end
            end
        end
    end
    self:getAwakenInfo(req_data.roleID)
    --刷新暂时取消吧
    --self:getRoleInfo(0)
    Event.Brocast(NetEvt.userAwaken, ret_data.data, req_data)
end

function RSP.addRoleStar(ret_data, req_data)
    local self = _instance
    if self.role_list_data ~= nil then
        local starPriority = 0
        local noStarPriority = 0
        for _, role_data in ipairs(self.role_list_data) do
            if role_data.isStar then
                if role_data.priority > starPriority then
                    starPriority = role_data.priority
                end
            elseif role_data.priority > 0 then
                if role_data.priority > starPriority then
                    noStarPriority = role_data.priority
                end
            end
        end
        starPriority = starPriority + 1
        noStarPriority = noStarPriority + 1
        for _, role_data in ipairs(self.role_list_data) do
            if role_data.roleID == req_data.roleID then
                if req_data.isSet == true then
                    role_data.starTime = os.time()
                    role_data.priority = starPriority
                else
                    role_data.starTime = 0
                    role_data.priority = noStarPriority
                end
                role_data.isStar = req_data.isSet
                break
            end
        end
    end
    Event.Brocast(NetEvt.addRoleStar, ret_data.data, req_data)
end

function RSP.equipAvatarFrame(ret_data,req_data)
    local self = _instance
    --点掉头像框红点
    self:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.HeadFarme,req_data.itemID)
    if GameModules.CheckHttpCode(ret_data,false) then
        if self.user_base_datas ~= nil then
            for _, base_datas in pairs(self.user_base_datas) do
                for __, base_data in pairs(base_datas) do
                    base_data.profileFrameID = req_data.itemID
                end
            end
        end
    
        if self.home_user_data then
            self.home_user_data.profileFrameID = req_data.itemID
        end
        Event.Brocast(NetEvt.equipAvatarFrame, ret_data.data, req_data)
        if req_data.isSync then
            ---@type HallDiyDesignModel
            local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
            hallDiyDesignModel:userHomePage()
        end
    end
end

function RSP.completeNew()
    local self = _instance
    self:SetGuideState()
end

function RSP.getRoleVoices(ret_data,req_data)
    if not req_data.ignore then
        _instance.role_voices_list = ret_data.data
    end
    Event.Brocast(NetEvt.getRoleVoices, ret_data.data, req_data)
end

function RSP.completeCourse(ret_data,req_data)

    log("the ret data is %s",TableUtil.ToString(ret_data))
end


function M:stageRank(playerCount)
    local data = {playerCount = playerCount}
    HttpUtil.MjGamePost("activity/stageRank", data, RSP.stageRank, data)
end

function RSP.stageRank(ret_data, req_data)
    local self = _instance
    self.matchingTopData = ret_data.data
    Event.Brocast(NetEvt.stageRank, ret_data.data, req_data)
end

--休闲场改版
---@class LeisureTableData
---@field collectList number[]

--休闲场信息（段位与收藏）
function M:userCasualInfo()
    local data = {}
    HttpUtil.MjGamePost("users/userCasualInfo", data, RSP.userCasualInfo, data)
end

function RSP.userCasualInfo(ret_data, req_data)
    local self = _instance
    self.leisureCollectList = ret_data.data.collectList
    Event.Brocast(NetEvt.userCasualInfo, ret_data.data, req_data)
end

--休闲场任务信息
function M:userCasualProgress()
    local data = {}
    HttpUtil.MjGamePost("users/userCasualProgress", data, RSP.userCasualProgress, data)
end

function RSP.userCasualProgress(ret_data, req_data)
    local self = _instance
    self.leisureProgressData = ret_data.data
    Event.Brocast(NetEvt.userCasualProgress, ret_data.data, req_data)
end

--休闲场领奖
function M:userCasualReceive(taskId)
    local data = {taskId = taskId}
    HttpUtil.MjGamePost("users/userCasualReceive", data, RSP.userCasualReceive, data)
end

function RSP.userCasualReceive(ret_data, req_data)
    local self = _instance
    local rewards = ret_data.data.awards
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    Event.Brocast(NetEvt.userCasualReceive, ret_data.data, req_data)
end

--休闲场收藏玩法
function M:userCasualCollect(gameplay,isCollect)
    local data = {gameplay = gameplay,isCollect = isCollect}
    HttpUtil.MjGamePost("users/userCasualCollect", data, RSP.userCasualCollect, data)
end

function RSP.userCasualCollect(ret_data, req_data)
    local self = _instance
    self.leisureCollectList = ret_data.data.collectList
    Event.Brocast(NetEvt.userCasualCollect, ret_data.data, req_data)
end

function M:updateUserLevelShow(levelShow)
    local data = {levelShow = levelShow}
    HttpUtil.MjGamePost("users/updateUserLevelShow", data, RSP.updateUserLevelShow, data)
end

function RSP.updateUserLevelShow(ret_data, req_data)
    ---@type PlayerModel
    local self = _instance
    --[[if self.my_user_base_data then
        self.my_user_base_data.levelShow = req_data.levelShow
    end]]
    Event.Brocast(NetEvt.updateUserLevelShow, ret_data.data, req_data)
end

function M:skinUpgrade(skinID)
    local data = {skinID = skinID}
    HttpUtil.MjGamePost("users/skinUpgrade", data, RSP.skinUpgrade, data)
end

function RSP.skinUpgrade(ret_data, req_data)
    Event.Brocast(NetEvt.skinUpgrade, ret_data.data, req_data)
end

function M:upgradeSkinList()
    local data = {}
    HttpUtil.MjGamePost("users/upgradeSkinList", data, RSP.upgradeSkinList, data)
end

function RSP.upgradeSkinList(ret_data, req_data)
    Event.Brocast(NetEvt.upgradeSkinList, ret_data.data, req_data)
end

return M