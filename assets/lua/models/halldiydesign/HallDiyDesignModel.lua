--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/11/29 12:07:06
    Comment: 
]]

---@class DecoratItemData 装饰品数据
---@field IsRand boolean 是否随机
---@field RandItemIDs number[] 随机物品列表
---@field ItemType number 物品类型
---@field ItemID number 指定物品
---@field Category number 种类
---@field Model number 形态-针对皮肤  0.单曲循环 1.顺序播放 2.随机播放

---@class HallDiyDesignData 装饰品方案数据
---@field id number id
---@field items DecoratItemData[] 方案饰品列表
---@field skinSize2D number
---@field skinSize number
---@field skinX2D number
---@field skinY2D number
---@field skinX number
---@field skinY number
---@field is2D boolean
---@field roleID number
---@field skinID number
---@field model number
---@field isVice boolean
---@field viceIs2D boolean
---@field viceSkinSize2D number
---@field viceSkinSize number
---@field viceSkinX2D number
---@field viceSkinY2D number
---@field viceSkinX number
---@field viceSkinY number
---@field viceRoleID number
---@field viceSkinID number
---@field viceModel number
---@field backgroundState number 背景时间类型，0-根据设备时间变化，1-白天，2-黑夜



---@class HallDiyUserPageData 装饰品方案列表数据
---@field list HallDiyDesignData[] 方案饰品列表
---@field enterRand boolean
---@field useHomePageId number

---@class GameRole
---@field roleID number
---@field skinID number
---@field model number

---@class GamePageData 游戏内对局中的装备情况  头像框，称号，雀士
---@field roles GameRole[] 方案饰品列表
---@field titleIDs number[]
---@field profileFrames number[]
---@field isRoleRandom boolean
---@field isTitleRandom boolean
---@field isProfileFramesRandom boolean
---@field rankBgmModel number
---@field rankBgmItemList number[]
---@field suitLimit number

local TimerTable = require "Common/TimerTable"

---@class HallDiyDesignModel
---@field private _doubleDesignExcludedRoleIds table<number, boolean>
local M = class()
--网络消息
local RSP = {}
--此模块使用到的事件定义
NetEvt.homePageList = "homePageList"
NetEvt.updateHomePage = "updateHomePage"
NetEvt.addHomePage = "addHomePage"
NetEvt.editHomePage = "editHomePage"
NetEvt.useHomePage = "useHomePage"
NetEvt.editUserHomePage = "editUserHomePage"
NetEvt.userHomePage = "userHomePage"
NetEvt.removeHomePage = "removeHomePage"

InternalEvt.OnChangeEditorRoleInfo = "OnChangeEditorRoleInfo"
InternalEvt.OnChangeHallInfo = "OnChangeHallInfo"
InternalEvt.UseCurHallInfo = "UseCurHallInfo"
InternalEvt.OnChangeHallBgInfo = "OnChangeHallBgInfo"
InternalEvt.SHOW_HALL_DESIGN_CHANGE = "SHOW_HALL_DESIGN_CHANGE"
InternalEvt.force_cancle_red = "force_cancle_red"
InternalEvt.open_first_design = "open_first_design"
InternalEvt.hall_bg_state_change = "hall_bg_state_change"
InternalEvt.refersh_time_set = "refersh_time_set"

local _instance
--初始化
function M:Init()
    _instance = self
    -- 双雀士方案屏蔽的雀士 ID
    self._doubleDesignExcludedRoleIds = {
        [10017] = true, [10018] = true, [10019] = true, [10020] = true,
        [20008] = true, [20009] = true, [20010] = true, [20011] = true,
        [20014] = true,
    }
    ---@type HallDiyDesignData[]
    self.hallDiyDesignDatas = nil
    ---@type boolean
    self.isEnterRand = false
    ---@type string
    self.useHomePageId = nil
    ---@type HallDiyDesignData
    self.cureditorDesignData = nil
    ---@type HallDiyDesignData
    self.curViceRoleData = nil
    ---@type GamePageData
    self.gamePageData = nil

    self.trigger_sound_key = nil
    self.timerTable = TimerTable.new()
    self.rankTimerTable = TimerTable.new()
    self.delayRankTimerTable = TimerTable.new()
    self.cache_bgm_info = nil


end


function M:GetTriggerSoundKey()
    return self.trigger_sound_key
end

function M:SetTriggerSoundKey(key)
    self.trigger_sound_key = key
end

--清理
function M:Release()
    self:StopHallBGM()
    self:StopRankBGMTimer()
    _instance = nil
end

--获取方案数量
function M:GetDesignCount()
    if self.hallDiyDesignDatas then
        return #self.hallDiyDesignDatas
    end
    return 1
end

--获取副雀士的装饰品方案数据
---@return HallDiyDesignData
function M:GetViceRoleData()
    for i,v in pairs(self.hallDiyDesignDatas or {}) do
        if v.isVice then
            return v
        end
    end
end

--公用方法
--当前的装饰品方案数据
---@return HallDiyDesignData[]
function M:GetHallDiyDesignDatas()
    --[[---@type HallDiyDesignData
    local HallDiyDesignData = {}
    HallDiyDesignData.id = "asdasdasd"
    HallDiyDesignData.items = {}
    ---@type DecoratItemData
    local data1 = {}
    data1.Category = EnumDefine.Category.Skin
    data1.ItemID = 1000301
    data1.Model = 0
    table.insert(HallDiyDesignData.items,data1)
    ---@type DecoratItemData
    local data2 = {}
    data2.Category = EnumDefine.Category.Item
    data2.ItemType = EnumDefine.ItemType.HallBg
    data2.ItemID = 25002
    data2.Model = 0
    table.insert(HallDiyDesignData.items,data2)
    ---@type DecoratItemData
    local data3 = {}
    data3.Category = EnumDefine.Category.Item
    data3.ItemType = EnumDefine.ItemType.HallBGM
    data3.ItemID = 18003
    data3.Model = 0
    table.insert(HallDiyDesignData.items,data3)
    ---@type DecoratItemData
    local data4 = {}
    data4.Category = EnumDefine.Category.Item
    data4.ItemType = EnumDefine.ItemType.SceneEffect
    data4.ItemID = 24003
    data4.Model = 0
    table.insert(HallDiyDesignData.items,data4)
    HallDiyDesignData.is2D = false
    HallDiyDesignData.skinSize2D = 500
    HallDiyDesignData.skinX2D = 500
    HallDiyDesignData.skinY2D = 500

    local testDatas = {}
    for i=1,6 do
        table.insert(testDatas,HallDiyDesignData)
    end
    self.hallDiyDesignDatas = testDatas]]
    local designDatas = {}
    for i,v in pairs(self.hallDiyDesignDatas or {}) do
        if not v.isVice then
            table.insert(designDatas,v)
        end
    end
    return designDatas
end

function M:GetAllHallDiyDesignDatas()
    return self.hallDiyDesignDatas or {}
end

--对局外正在使用雀士，皮肤，形态

function M:GetUseModel()
    local hallDiyDesignData = self:GetCurHallDiyDesignData()
    if hallDiyDesignData.model then
        return hallDiyDesignData.model
    end
    return 0
end

function M:GetUseSkinID()
    local hallDiyDesignData = self:GetCurHallDiyDesignData()
    if hallDiyDesignData.skinID then
        return hallDiyDesignData.skinID
    end
    return 0
end

function M:GetCurRoleID()
    local hallDiyDesignData = self:GetCurHallDiyDesignData()
    if hallDiyDesignData.roleID then
        return hallDiyDesignData.roleID
    end
    return 10001
end

function M:GetUseHallBgId()
    local hallDiyDesignData = self:GetCurHallDiyDesignData()
    if hallDiyDesignData.items then
        for i,item in pairs(hallDiyDesignData.items) do
            if item.ItemType == EnumDefine.ItemType.HallBg then
                return item.ItemID
            end
        end
    end
end

function M:GetUseClickEffId()
    local hallDiyDesignData
    local cureditorDesignData = self:GetCurEditorDesignData()
    if cureditorDesignData then
        hallDiyDesignData = cureditorDesignData
    else
        hallDiyDesignData = self:GetCurHallDiyDesignData()
    end
    if hallDiyDesignData.items then
        for i,item in pairs(hallDiyDesignData.items) do
            if item.ItemType == EnumDefine.ItemType.ClickEff then
                return item.ItemID
            end
        end
    end
end

function M:GetCurClickEffId()
    local clickEffId = self:GetUseClickEffId()
    if clickEffId == nil then
        clickEffId = csharp.CryptoPrefs.GetInt("default_clickeffid", 27001)
    end
    return clickEffId
end

--当前正在应用的主页数据
---@return HallDiyDesignData
function M:GetCurHallDiyDesignData()
    ---@type HallDiyDesignData
    local hallDiyDesignData
    for i,v in pairs(self.hallDiyDesignDatas or {}) do
        if v.id == self.useHomePageId then
            hallDiyDesignData = v
            break
        end
    end

--[[    hallDiyDesignData.skinID = 1002206
    hallDiyDesignData.roleID = 10022
    hallDiyDesignData.model = 0
    hallDiyDesignData.is2D = false
    hallDiyDesignData.skinX = 0
    hallDiyDesignData.skinY = 0
    hallDiyDesignData.skinSize = 0
    --副雀士数据
    hallDiyDesignData.isVice = false
    hallDiyDesignData.viceIs2D = false
    hallDiyDesignData.viceSkinSize2D = 0
    hallDiyDesignData.viceSkinSize = 0
    hallDiyDesignData.viceSkinX2D = 0
    hallDiyDesignData.viceSkinY2D = 0
    hallDiyDesignData.viceSkinX = 0
    hallDiyDesignData.viceSkinY = 0
    hallDiyDesignData.viceRoleID = 10001
    hallDiyDesignData.viceSkinID = 0
    hallDiyDesignData.viceModel = 0]]

    return hallDiyDesignData or {}
end

--获取装饰品方案数据
---@return HallDiyDesignData
function M:GetHallDiyDesignData(desinId)
    for i,data in pairs(self.hallDiyDesignDatas or {}) do
        if data.id == desinId then
            return data
        end
    end
end

function M:GetShowAnimatorItemId()
    return self.showAnimatorItemId
end

function M:ClearShowAnimatorItemId()
    self.showAnimatorItemId = nil
end

function M:GetIsEnterRand()
    return self.isEnterRand
end

function M:SetIsEnterRand(isEnterRand)
    self.isEnterRand = isEnterRand
end

function M:GetIsSynchronous()
    return self.isSyncInGame
end

function M:SetIsSynchronous(isSyncInGame)
    self.isSyncInGame = isSyncInGame
end

function M:IsCurUseHallDiyDesignById(hallDiyDesignId)
    return self.useHomePageId == hallDiyDesignId
end

function M:IsHaveOnlyOneHallDiyDesign()
    return self.hallDiyDesignDatas and #self.hallDiyDesignDatas <= 1
end

function M:GetUseHomePageId()
    return self.useHomePageId
end

function M:IsSpecialModelRole(roleId,skinId)
    if roleId == 10012 and (skinId == 0 or skinId == 1001201) then
        return true
    elseif roleId == 10057 and skinId ~= 1001202 then
        return true
    end
    return false
end

function M:GetAudioPlayModelImg(model)
    -- 0.单曲循环 1.顺序播放 2.随机播放
    if model == 0 then
        return "mark_single_cycle"
    elseif model == 1 then
        return "mark_list_loop"
    elseif model == 2 then
        return "mark_random_list"
    end
end

function M:GetAudioPlayModelImgNotNum(model)
    -- 0.单曲循环 1.顺序播放 2.随机播放
    if model == 0 then
        return "mark_single_cycle"
    elseif model == 1 then
        return "mark_list_loop_0"
    elseif model == 2 then
        return "mark_random_list_0"
    end
end

function M:GetAudioPlayModelBtnImg(model)
    -- 0.单曲循环 1.顺序播放 2.随机播放
    if model == 0 then
        return "btn_single_cycle"
    elseif model == 1 then
        return "btn_list_loop"
    elseif model == 2 then
        return "btn_random_list"
    end
end

function M:GetTongBuBtnState(isAvatar)
    if self.gamePageData == nil then
        return
    end
    if isAvatar then
        return self.gamePageData.isSyncProfileFrame
    else
        return self.gamePageData.isSyncTitle
    end
end

function M:SetTongBuBtnState(tongBuBtnState,isAvatar)
    if self.gamePageData == nil then
        return
    end
    if isAvatar then
        self.gamePageData.isSyncProfileFrame = tongBuBtnState
    else
        self.gamePageData.isSyncTitle = tongBuBtnState
    end
end

----------------------当前方案缓存-------------------------
function M:ClearCurEditorDesignData()
    self.cureditorDesignData = nil
end

---@return HallDiyDesignData
function M:SetCurEditorDesignData(editorDesignData)
    self.cureditorDesignData = editorDesignData
end

function M:ChangeEditorDesignRoleInfo(roleID,skinID,model,isVice)
    if self.cureditorDesignData then
        if roleID then
            if isVice then
                self.cureditorDesignData.viceRoleID = roleID
            else
                self.cureditorDesignData.roleID = roleID
            end
        end
        if skinID then
            if isVice then
                self.cureditorDesignData.viceSkinID = skinID
            else
                self.cureditorDesignData.skinID = skinID
            end
        end
        if model then
            if isVice then
                self.cureditorDesignData.viceModel = model
            else
                self.cureditorDesignData.model = model
            end
        end

        for i,v in pairs(self.cureditorDesignData.items) do
            local condition
            if isVice then
                condition = v.Category == EnumDefine.Category.Skin and v.IsVice == true
            else
                condition = v.Category == EnumDefine.Category.Skin
            end
            if condition then
                if roleID then
                    v.ItemType = roleID
                end
                if skinID then
                    v.ItemID = skinID
                end
                if model then
                    v.Model = model
                end
                v.IsVice = isVice
                break
            end
        end
    end
end

---@return HallDiyDesignData
function M:GetCurEditorDesignData()
    return self.cureditorDesignData
end

function M:GetCurEitorItemInfo(ItemType)
    if ItemType == nil then
        return
    end
    if self.cureditorDesignData and self.cureditorDesignData.items then
        for i,v in pairs(self.cureditorDesignData.items) do
            if v.ItemType == ItemType then
                return v
            end
        end
    end
end

function M:GetCurEitorHallBg()
    if self.cureditorDesignData and self.cureditorDesignData.items then
        for i,v in pairs(self.cureditorDesignData.items) do
            if v.ItemType == EnumDefine.ItemType.HallBg then
                return v
            end
        end
    end
end

function M:GetCurEitorHallBGM()
    if self.cureditorDesignData and self.cureditorDesignData.items then
        for i,v in pairs(self.cureditorDesignData.items) do
            if v.ItemType == EnumDefine.ItemType.HallBGM then
                return v
            end
        end
    end
end

function M:GetCurEitorHallEff()
    if self.cureditorDesignData and self.cureditorDesignData.items then
        for i,v in pairs(self.cureditorDesignData.items) do
            if v.ItemType == EnumDefine.ItemType.SceneEffect then
                return v
            end
        end
    end
end

function M:GetCurEitorRoleID(isVice)
    if self.cureditorDesignData then
        return isVice and self.cureditorDesignData.viceRoleID or self.cureditorDesignData.roleID
    end
end

function M:GetEitorUseSkinID(isVice)
    if self.cureditorDesignData then
        return isVice and self.cureditorDesignData.viceSkinID or self.cureditorDesignData.skinID
    end
end

function M:GetEitorUseModel(isVice)
    if self.cureditorDesignData then
        return isVice and self.cureditorDesignData.viceModel or self.cureditorDesignData.model
    end
end

function M:GetCurUseAudioDesignModel(itemType,itemId)
    if itemType == EnumDefine.ItemType.HallBGM then
        local curUseDesignData = self:GetCurHallDiyDesignData()
        for i,v in pairs(curUseDesignData.items) do
            if itemType == v.ItemType then
                for _,bgmItemId in pairs(v.RandItemIDs) do
                    if bgmItemId == itemId then
                        return v.Model
                    end
                end
            end
        end
    elseif itemType == EnumDefine.ItemType.RankBGM then
        local gamePageData = self.gamePageData or {}
        for i,bgmItemId in pairs(gamePageData.rankBgmItemList or {}) do
            if bgmItemId == itemId then
                return gamePageData.rankBgmModel
            end
        end
    end
    return -1
end

function M:GetRankBgmDesignModel()
    local gamePageData = self.gamePageData or {}
    return gamePageData.rankBgmModel
end

function M:IsUseDesign(itemType,itemId)
    local curUseDesignData = self:GetCurHallDiyDesignData()
    if curUseDesignData then
        for i,v in pairs(curUseDesignData.items) do
            if v.ItemType == itemType and v.ItemID == itemId then
                return true
            end
        end
    end
    return false
end

function M:GetSortRoleList()
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type RoleSortModel
    local roleSortModel = GameModules.ModelMgr:GetModel(EModelType.RoleSortModel)
    local roleList = playerModel:GetRoleListData()
    local curRoleListData = TableUtil.DeepCopy(roleList)
    --table.sort(self.curRoleListData,RoleSortFun)
    curRoleListData = roleSortModel:GetNormalSortRoles(curRoleListData)
    return curRoleListData
end

function M:GetDoubleDesignRoleList()
    local roles = {}
    for _, role in ipairs(self:GetSortRoleList() or {}) do
        if not self._doubleDesignExcludedRoleIds[role.roleID] then
            table.insert(roles, role)
        end
    end
    return roles
end

function M:IsCanNewDoubleDesign()
    local secondRole = self:GetDoubleDesignRoleList()[2]
    return secondRole ~= nil and secondRole.isOwn == true
end

function M:GetCurEditorTimeSetImg()
    local value = self:GetCurEditorTimeSetValue()
    local imgStr = "double"
    if value then
        if value == 0 then
            imgStr = "double"
        elseif value == 1 then
            imgStr = "light"
        elseif value == 2 then
            imgStr = "night"
        end
    end
    return imgStr
end

function M:GetCurEditorTimeSetValue()
    if self.cureditorDesignData then
        return self.cureditorDesignData.backgroundState
    end
end

function M:SetCurEditorTimeSetValue(value)
    if self.cureditorDesignData and value then
        self.cureditorDesignData.backgroundState = value
    end
end

function M:GetTimeSetValue(homeData)
    if homeData and homeData.backgroundState then
        return homeData.backgroundState
    end
    for i,v in pairs(self.hallDiyDesignDatas or {}) do
        if v.id == self.useHomePageId then
            return v.backgroundState or 0
        end
    end
    if self.backgroundState then
        return self.backgroundState or 0
    end
    return 0
end

function M:SetLive2DBgCache()
    self.curLive2dBgState_25010 = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25010, 0)
    self.curLive2dBgState_25017 = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25017_season, 0)
end

function M:Reset2DBgCache()
    if self.curLive2dBgState_25010 then
        csharp.PlayerPrefs.SetInt(PrefsKey.hall_bg_state_25010, self.curLive2dBgState_25010)
    end
    if self.curLive2dBgState_25017 then
        csharp.PlayerPrefs.SetInt(PrefsKey.hall_bg_state_25017_season, self.curLive2dBgState_25017)
    end
    self.curLive2dBgState_25010 = nil
    self.curLive2dBgState_25017 = nil
end
--------------------------------------------------------------------

function M:InitNewDesignData(isVice)
    local roleList = isVice and self:GetDoubleDesignRoleList() or self:GetSortRoleList()
    local roleId = 10001
    if roleList and roleList[1] then
        roleId = roleList[1].roleID
    end
    ---@type HallDiyDesignData
    local HallDiyDesignData = {}
    HallDiyDesignData.id = ""
    HallDiyDesignData.items = {}
    ---@type DecoratItemData
    local data1 = {}
    data1.Category = EnumDefine.Category.Skin
    data1.ItemID = 0
    data1.ItemType = roleId
    data1.Model = 0
    table.insert(HallDiyDesignData.items,data1)
    ---@type DecoratItemData
    local data2 = {}
    data2.Category = EnumDefine.Category.Item
    data2.ItemType = EnumDefine.ItemType.HallBg
    data2.ItemID = 25013
    data2.Model = 0
    table.insert(HallDiyDesignData.items,data2)
    ---@type DecoratItemData
    local data3 = {}
    data3.Category = EnumDefine.Category.Item
    data3.ItemType = EnumDefine.ItemType.HallBGM
    data3.ItemID = 18001
    data3.Model = 0
    table.insert(HallDiyDesignData.items,data3)
    ---@type DecoratItemData
    local data4 = {}
    data4.Category = EnumDefine.Category.Item
    data4.ItemType = EnumDefine.ItemType.SceneEffect
    data4.ItemID = 24001
    data4.Model = 0
    table.insert(HallDiyDesignData.items,data4)
    ---@type DecoratItemData
    local data5 = {}
    data5.Category = EnumDefine.Category.Item
    data5.ItemType = EnumDefine.ItemType.ClickEff
    data5.ItemID = 27001
    data5.Model = 0
    table.insert(HallDiyDesignData.items,data5)
    if isVice then
        ---@type DecoratItemData
        local data6 = {}
        data6.Category = EnumDefine.Category.Skin
        data6.ItemID = 0
        data6.ItemType = 0
        data6.Model = 0
        data6.IsVice = true
        table.insert(HallDiyDesignData.items,2,data6)
    end

    HallDiyDesignData.is2D = false
    HallDiyDesignData.skinSize2D = 0
    HallDiyDesignData.skinSize = 0
    HallDiyDesignData.skinX2D = 0
    HallDiyDesignData.skinY2D = 0
    HallDiyDesignData.skinX = 0
    HallDiyDesignData.skinY = 0
    HallDiyDesignData.roleID = roleId
    HallDiyDesignData.skinID = 0
    HallDiyDesignData.model = 0
    HallDiyDesignData.backgroundState = 0
    if isVice then
        --副雀士数据
        HallDiyDesignData.isVice = true
        HallDiyDesignData.viceIs2D = false
        HallDiyDesignData.viceSkinSize2D = 0
        HallDiyDesignData.viceSkinSize = 0
        HallDiyDesignData.viceSkinX2D = 0
        HallDiyDesignData.viceSkinY2D = 0
        HallDiyDesignData.viceSkinX = 0
        HallDiyDesignData.viceSkinY = 0
        HallDiyDesignData.viceRoleID = 0
        HallDiyDesignData.viceSkinID = 0
        HallDiyDesignData.viceModel = 0
    end
    self:SetCurEditorDesignData(HallDiyDesignData)
    return HallDiyDesignData
end

function M:ReSetEditorPlayHallBGM()
    local hallBgmInfo = self:GetCurEitorHallBGM()
    self:ReSetPlayHallBGM(hallBgmInfo)
    self:PlayDefaultBGM()
end

--重置大厅bgm播放列表缓存
function M:ReSetPlayHallBGM(curHallBgmInfo)

    -- SoundManager.StopAudioByType(SoundType.back)
    local hallDiyDesignData = self:GetCurHallDiyDesignData()
    if hallDiyDesignData.id then
        ---@type DecoratItemData
        local hallBgmInfo
        if curHallBgmInfo then
            hallBgmInfo = TableUtil.DeepCopy(curHallBgmInfo)
        else
            for i,v in pairs(hallDiyDesignData.items) do
                if v.ItemType == EnumDefine.ItemType.HallBGM then
                    hallBgmInfo = v
                    break
                end
            end
        end
        local randItemIDs = TableUtil.DeepCopy(hallBgmInfo.RandItemIDs)
        if hallBgmInfo.Model == 0 then
            self.hallBgmWaitPlayList = {[1] = hallBgmInfo.ItemID}
            self.readyPlayHallBgmList = {[1] = hallBgmInfo.ItemID}
            self.curPlayHallBgmId = hallBgmInfo.ItemID
        elseif hallBgmInfo.Model == 1 then
            self.hallBgmWaitPlayList = hallBgmInfo.RandItemIDs
            self.curPlayHallBgmId = hallBgmInfo.RandItemIDs[1]
            table.remove(randItemIDs,1)
            self.readyPlayHallBgmList = randItemIDs
        elseif hallBgmInfo.Model == 2 then
            self.hallBgmWaitPlayList = hallBgmInfo.RandItemIDs
            local randomIndex = math.random(1, #randItemIDs) -- or short math.random(#array)
            local randomId = randItemIDs[randomIndex]
            table.remove(randItemIDs,randomIndex)
            self.curPlayHallBgmId = randomId
            self.readyPlayHallBgmList = randItemIDs
        end
        self.curPlayHallBgmModel = hallBgmInfo.Model
    else
        --当前没有数据，不应该调用此方法
        self.hallBgmWaitPlayList = {[1] = 18001}
        self.readyPlayHallBgmList = {[1] = 18001}
        self.curPlayHallBgmId = 18001
        self.curPlayHallBgmModel = 0
    end
end

--播放大厅正常bgm
function M:PlayDefaultBGM(isReset)
    --self.hallBgmWaitPlayList = {}
    if self.hallBgmWaitPlayList == nil or #self.hallBgmWaitPlayList <= 0 or isReset then
        self:ReSetPlayHallBGM()
    end
    local bg_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.HallBGM,self.curPlayHallBgmId)
    if not SoundManager.IsPlayBgMusic(bg_name) then
        local bgmLength = SoundManager.PlayBgMusic(bg_name)
        -- bgmLength = 8
        self:StopHallBGM()
        self.cache_bgm_info = {length = bgmLength,playtime = Time.realtimeSinceStartup}
        if self.curPlayHallBgmModel ~= 0 then
            self.hallBgmTimer = self.timerTable:Append(function()
                self:PlayNextHallBgm()
            end,bgmLength,1)
        end
    else
        local audioClip  = SoundManager.GetSound(bg_name)
        if audioClip then
            local cur_time = 0
            local as = SoundManager.getAudioSourceByAudioName(bg_name)
            if as then
                cur_time = as.time
            end
            local bgmLength = audioClip.length - cur_time
            self.cache_bgm_info = {length = bgmLength,playtime = Time.realtimeSinceStartup}
            if self.curPlayHallBgmModel ~= 0 then
                self:StopHallBGM()
                self.hallBgmTimer = self.timerTable:Append(function()
                    self:PlayNextHallBgm()
                end,bgmLength,1)
            end
        end 
    end
end

function M:StopHallBGM()
    self.timerTable:Clear()
    if self.hallBgmTimer then
        self.hallBgmTimer:Stop()
        self.hallBgmTimer = nil
        return true
    end
end

function M:PlayNextHallBgm()
    if self.curPlayHallBgmModel == 0 then
        self.curPlayHallBgmId = self.readyPlayHallBgmList[1]
    elseif self.curPlayHallBgmModel == 1 then
        if #self.readyPlayHallBgmList <= 0 then
            self.readyPlayHallBgmList = TableUtil.DeepCopy(self.hallBgmWaitPlayList)
        end
        self.curPlayHallBgmId = self.readyPlayHallBgmList[1]
        table.remove(self.readyPlayHallBgmList,1)
    elseif self.curPlayHallBgmModel == 2 then
        if #self.readyPlayHallBgmList <= 0 then
            self.readyPlayHallBgmList = TableUtil.DeepCopy(self.hallBgmWaitPlayList)
        end
        local randomIndex = math.random(1, #self.readyPlayHallBgmList) -- or short math.random(#array)
        local randomId = self.readyPlayHallBgmList[randomIndex]
        table.remove(self.readyPlayHallBgmList,randomIndex)
        self.curPlayHallBgmId = randomId
    end
    local bg_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.HallBGM,self.curPlayHallBgmId)
    if not SoundManager.IsAudioExists(bg_name,true,function(state)
        if state then
            self:RealPlayBgBgm(bg_name)
        end
    end) then
        return;
    end
    self:RealPlayBgBgm(bg_name)
end

function M:RealPlayBgBgm(bg_name)
    local bgmLength = SoundManager.PlayBgMusic(bg_name)
    -- bgmLength = 8
    self:StopHallBGM()
    self.cache_bgm_info = {length = bgmLength,playtime = Time.realtimeSinceStartup}
    self.hallBgmTimer = self.timerTable:Append(function()
        self:PlayNextHallBgm()
    end,bgmLength,1)
end

function M:PauseHallBgm()
    SoundManager.PauseBg()
    self:StopHallBGM()
    --卡池界面不用关大厅的bgm，否则恢复的时候重播会去播放大厅Bgm去了
    if UIHelper.IsViewShow(UIViewDef.Draw) or UIHelper.IsViewShow(UIViewDef.Shop) then
        return
    end
    if self.cache_bgm_info then
        local left_time = self.cache_bgm_info.length - (Time.realtimeSinceStartup - self.cache_bgm_info.playtime)
        self.cache_bgm_info.length = left_time
    end
end

function M:ContinueHallBgm()
    SoundManager.ContinueBg()
    if self.cache_bgm_info then
        self:StopHallBGM()
        self.cache_bgm_info.playtime = Time.realtimeSinceStartup
        self.hallBgmTimer = self.timerTable:Append(function()
            self:PlayNextHallBgm()
        end,self.cache_bgm_info.length,1)
    end
end


-----------对局BGM---------------------

--重置对局bgm播放列表缓存
function M:ReSetPlayRankBGM(game_music_id,rand_game_music_model,rand_game_music_ids)
    --SoundManager.StopAudioByType(SoundType.BackZhanDou)
    self:StopHallBGM()
    self:StopRankBGMTimer()
    local curRankBgmInfo = {}
    curRankBgmInfo.ItemID = game_music_id
    curRankBgmInfo.RandItemIDs = rand_game_music_ids or {game_music_id}
    curRankBgmInfo.Model = rand_game_music_model or 0
    ---@type DecoratItemData
    local rankBgmInfo = TableUtil.DeepCopy(curRankBgmInfo)
    local randItemIDs = TableUtil.DeepCopy(rankBgmInfo.RandItemIDs)
    if rankBgmInfo.Model == 0 then
        self.rankBgmWaitPlayList = {[1] = rankBgmInfo.ItemID}
        self.readyPlayRankBgmList = {[1] = rankBgmInfo.ItemID}
        self.curPlayRankBgmId = rankBgmInfo.ItemID
    elseif rankBgmInfo.Model == 1 then
        self.rankBgmWaitPlayList = rankBgmInfo.RandItemIDs
        self.curPlayRankBgmId = rankBgmInfo.RandItemIDs[1]
        table.remove(randItemIDs,1)
        self.readyPlayRankBgmList = randItemIDs
    elseif rankBgmInfo.Model == 2 then
        self.rankBgmWaitPlayList = rankBgmInfo.RandItemIDs
        local randomIndex = math.random(1, #randItemIDs) -- or short math.random(#array)
        local randomId = randItemIDs[randomIndex]
        table.remove(randItemIDs,randomIndex)
        self.curPlayRankBgmId = randomId
        self.readyPlayRankBgmList = randItemIDs
    end
    self.curPlayRankBgmModel = rankBgmInfo.Model
end

function M:ClearRankBGM()
    SoundManager.StopAudioByType(SoundType.BackZhanDou)
    self:StopRankBGMTimer()
    self.rankBgmWaitPlayList = nil
    self.curPlayRankBgmId = nil
    self.readyPlayRankBgmList = nil
    self.curPlayRankBgmModel = nil
end

--播放对局bgm 一般情况是对局开始的时候缓存对局bgm播放列表，若是找不到则拿对局外的顶替
function M:PlayDefaultRankBGM()

    if self.rankBgmWaitPlayList == nil or #self.rankBgmWaitPlayList <= 0 then
        --统一播放RankBGM
        local use_game_music_id = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetEquipID(EnumDefine.ItemType.RankBGM)
        local sound_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.RankBGM, use_game_music_id)
        if not SoundManager.IsPlayBgMusic(sound_name) then
            SoundManager.PlayBgMusic(sound_name)
        end
        return
    end

    local bg_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.RankBGM,self.curPlayRankBgmId)
    if not SoundManager.IsPlayBgMusic(bg_name) then
        local bgmLength = SoundManager.PlayBgMusic(bg_name)
        -- bgmLength = 8
        self:StopRankBGMTimer()
        if self.curPlayRankBgmModel ~= 0 then
            self.rankBgmTimer = self.rankTimerTable:Append(function()
                self:DelayChangeRankBgm()
            end,bgmLength - 2,1)
        end
    end
end

function M:GetCurRankBgmVolume()
    local volume = SoundManager.GetVolume(SoundCtrlType.OperAudio)
    return volume
end

function M:DelayChangeRankBgm()
    local volume = self:GetCurRankBgmVolume()
    self.orignRankBgmVolume = volume

    self.rankBgmVolumeChange = 0
    self.delayChangeRankBgmTimer = self.delayRankTimerTable:Append(function()
        self.rankBgmVolumeChange = self.rankBgmVolumeChange + 0.1
        local curRankBgmVolume = self:GetCurRankBgmVolume()
        if self.rankBgmVolumeChange <= 2 then
            local newVolume = (1 - self.rankBgmVolumeChange / 2) * curRankBgmVolume

            csharp.soundMgr:SetSoundVolume(SoundType.BackZhanDou, newVolume)
        elseif self.rankBgmVolumeChange <= 3.01 then
            if self.rankBgmVolumeChange >= 3 then
                self:PlayNextRankBgm()
            end
        elseif self.rankBgmVolumeChange <= 5.01 then
            local newVolume = ((self.rankBgmVolumeChange - 3) / 2) * curRankBgmVolume
            csharp.soundMgr:SetSoundVolume(SoundType.BackZhanDou, newVolume)
        end
        if self.rankBgmVolumeChange >= 5.01 then
            csharp.soundMgr:SetSoundVolume(SoundType.BackZhanDou, curRankBgmVolume)
            if self.delayChangeRankBgmTimer then
                self.delayChangeRankBgmTimer:Stop()
                self.delayChangeRankBgmTimer = nil
            end
        end
    end,0.1,-1)

end

function M:StopRankBGMTimer()
    self.rankTimerTable:Clear()
    if self.rankBgmTimer then
        self.rankBgmTimer:Stop()
        self.rankBgmTimer = nil
    end
    if self.nextBgmNotClear then
        self.nextBgmNotClear = false
    else
        self.delayRankTimerTable:Clear()
        if self.delayChangeRankBgmTimer then
            local curRankBgmVolume = self:GetCurRankBgmVolume()
            csharp.soundMgr:SetSoundVolume(SoundType.BackZhanDou, curRankBgmVolume)
            self.delayChangeRankBgmTimer:Stop()
            self.delayChangeRankBgmTimer = nil
        end
    end
end

function M:StopDelayChangeRankBgmTimer()
    if self.delayChangeRankBgmTimer then
        local curRankBgmVolume = self:GetCurRankBgmVolume()
        csharp.soundMgr:SetSoundVolume(SoundType.BackZhanDou, curRankBgmVolume)
        self.delayChangeRankBgmTimer:Stop()
        self.delayChangeRankBgmTimer = nil
    end
end

function M:PlayNextRankBgm()
    if self.curPlayRankBgmModel == 0 then
        self.curPlayRankBgmId = self.readyPlayRankBgmList[1]
    elseif self.curPlayRankBgmModel == 1 then
        if #self.readyPlayRankBgmList <= 0 then
            self.readyPlayRankBgmList = TableUtil.DeepCopy(self.rankBgmWaitPlayList)
        end
        self.curPlayRankBgmId = self.readyPlayRankBgmList[1]
        table.remove(self.readyPlayRankBgmList,1)
    elseif self.curPlayRankBgmModel == 2 then
        if #self.readyPlayRankBgmList <= 0 then
            self.readyPlayRankBgmList = TableUtil.DeepCopy(self.rankBgmWaitPlayList)
        end
        local randomIndex = math.random(1, #self.readyPlayRankBgmList) -- or short math.random(#array)
        local randomId = self.readyPlayRankBgmList[randomIndex]
        table.remove(self.readyPlayRankBgmList,randomIndex)
        self.curPlayRankBgmId = randomId
    end
    local bg_name = CommonHelper.GetBgmRes(EnumDefine.ItemType.RankBGM,self.curPlayRankBgmId)

    if not SoundManager.IsAudioExists(bg_name,true,function(state)
        if state then
            self:RealPlayRankBgm(bg_name);
        end
    end) then
        return;
    end
    self:RealPlayRankBgm(bg_name);
end

function M:RealPlayRankBgm(bg_name)
    self.nextBgmNotClear = true
    local bgmLength = SoundManager.PlayBgMusic(bg_name)
    self.rankBgmTimer = self.rankTimerTable:Append(function()
        self:DelayChangeRankBgm()
    end,bgmLength - 2,1)
end

function M:OnChangeDesignInfo(isLeft)
    local hallDiyDesignList = self:GetAllHallDiyDesignDatas()
    local curIndex = 1
    for i,hallDiyDesignData in pairs(hallDiyDesignList) do
        if hallDiyDesignData.id == self.useHomePageId then
            curIndex = i
        end
    end
    local nextData
    if isLeft then
        nextData = hallDiyDesignList[curIndex - 1]
        if nextData == nil then
            nextData = hallDiyDesignList[#hallDiyDesignList]
        end
    else
        nextData = hallDiyDesignList[curIndex + 1]
        if nextData == nil then
            nextData = hallDiyDesignList[1]
        end
    end
    if nextData then
        local isSyncInGame = self:GetIsSynchronous()
        self:useHomePage(nextData.id,nil,nil,isSyncInGame)
    end
end

function M:GetMatchRoleIsRandom()
    if self.gamePageData then
        return self.gamePageData.isRoleRandom
    end
    return false
end

--获取对局内角色信息
function M:GetMatchModel()
    if self.gamePageData then
        local rolesData = self.gamePageData.roles[1]
        return rolesData.model
    else
        return 0
    end
end

function M:GetMatchSkinID()
    if self.gamePageData then
        local rolesData = self.gamePageData.roles[1]
        return rolesData.skinID
    else
        return 0
    end
end

function M:GetCurMatchRoleID()
    if self.gamePageData then
        local rolesData = self.gamePageData.roles[1]
        return rolesData.roleID
    else
        return 10001
    end
end

function M:IsMatchRoleRandoming(roleId,skinId)
    if self.gamePageData then
        for i,v in pairs(self.gamePageData.roles) do
            if v.roleID == roleId and v.skinID == skinId then
                return true
            end
        end
    end
    return false
end

function M:ChangePageGmaeData(data)
    if self.gamePageData then
        if data.category == EnumDefine.Category.Title then
            self.gamePageData.isTitleRandom = false
            self.gamePageData.titleIDs = { data.titleId}
        else
            self.gamePageData.isProfileFramesRandom = false
            self.gamePageData.profileFrames = {data.profileFrameId}
        end
    end
end

--对局内使用情况返回
function M:GetEquipAvatarFrameInfo()
    local equipAvatarFrameInfo = {}
    local profileFramesId = self.gamePageData.profileFrames[1]
    equipAvatarFrameInfo.isRand = self.gamePageData.isProfileFramesRandom
    equipAvatarFrameInfo.itemId = profileFramesId
    equipAvatarFrameInfo.randItemIDs = self.gamePageData.profileFrames
    return equipAvatarFrameInfo
end

function M:GetEquipTitleInfo()
    local equipTitleInfo = {}
    local titleId = self.gamePageData.titleIDs[1]
    equipTitleInfo.isRand = self.gamePageData.isTitleRandom
    equipTitleInfo.itemID = titleId
    equipTitleInfo.randItemIDs = self.gamePageData.titleIDs
    return equipTitleInfo
end

function M:GetEquipRoleInfo()
    local equipRolesInfo = {}
    local rolesData = self.gamePageData.roles[1]
    equipRolesInfo.isRand = self.gamePageData.isRoleRandom
    equipRolesInfo.roleID = rolesData.roleID
    equipRolesInfo.skinID = rolesData.skinID
    equipRolesInfo.model = rolesData.model
    equipRolesInfo.randRoleDatas = self.gamePageData.roles
    return equipRolesInfo
end

--返回值 1：非指定角色，非随机角色  2：指定角色  3;随机角色
function M:GetEquipRoleRandomInfo(roleId)
    if self.gamePageData.isRoleRandom then
        for i,data in pairs(self.gamePageData.roles) do
            if data.roleID == roleId then
                return 3
            end
        end
        return 1
    else
        if self.gamePageData.roles[1].roleID == roleId then
            return 2
        else
            return 1
        end
    end
end

function M:IsEquipRoleRandom()
    if self.gamePageData and self.gamePageData.isRoleRandom then
        return true
    end
    return false
end

function M:ChangeMatchRoleInfo(roleID,skinID,model)
    if self.gamePageData and self.gamePageData.roles and roleID then
        if self.gamePageData.isRoleRandom then
            for i,v in pairs(self.gamePageData.roles) do
                if v.roleID == roleID then
                    self.gamePageData.roles[i].roleID = roleID
                    self.gamePageData.roles[i].skinID = skinID
                    self.gamePageData.roles[i].model = model
                    break
                end
            end
        else
            local newRoleInfo = {}
            newRoleInfo.roleID = roleID
            newRoleInfo.skinID = skinID
            newRoleInfo.model = model
            self.gamePageData.roles = {newRoleInfo}
        end
    end
end


function M:ChangeMatchRandomRankBgm(rankBgmId)
    if self.gamePageData and self.gamePageData.rankBgmModel <= 0 then
        self.gamePageData.rankBgmItemList[1] = rankBgmId
    end
end

function M:SetPlayDefBgmOnReturn(isNotPlayDefBgmOnReturn)
    self.isNotPlayDefBgmOnReturn = isNotPlayDefBgmOnReturn
end

function M:GetPlayDefBgmOnReturn()
    return self.isNotPlayDefBgmOnReturn
end

function M:GetIsNeedGuide()
    return self.isNeedGuide
end

function M:SetIsNeedGuide(isNeedGuide)
    self.isNeedGuide = isNeedGuide
end

function M:GetSuitLimit()
    return self.gamePageData and self.gamePageData.suitLimit or 15
end
--region-----------------------------------------REQ----------------------------
--玩家主页列表
function M:homePageList()
    local data = {}
    HttpUtil.MjGamePost("users/homePageList", data, RSP.homePageList, data)
end

--使用装扮方案
---@param homePageId string
function M:useHomePage(homePageId,tipsI18,isHideView,isSyncInGame,roleID)
    local data = {homePageId = homePageId}
    local reqData = {homePageId = homePageId,tipsI18 = tipsI18,isHideView = isHideView,isSyncInGame = isSyncInGame,roleID=roleID}
    HttpUtil.MjGamePost("users/useHomePage", data, RSP.useHomePage, reqData)
end

--移除装扮方案
function M:removeHomePage(homePageId)
    local data = {homePageId = homePageId}
    HttpUtil.MjGamePost("users/removeHomePage", data, RSP.removeHomePage, data)
end

--新增装扮方案
---@param hallDiyDesignData HallDiyDesignData
function M:addHomePage(hallDiyDesignData,isSaveAndUse)
    ---@type HallDiyDesignData
    local data = {homePage = hallDiyDesignData}
    local req_data = {isSaveAndUse = isSaveAndUse}
    HttpUtil.MjGamePost("users/addHomePage", data, RSP.addHomePage, req_data)
end

--编辑装扮方案
---@param hallDiyDesignData HallDiyDesignData
function M:editHomePage(hallDiyDesignData,isSaveAndUse,isOnlyChangeData)
    for i,v in pairs(hallDiyDesignData.items or {}) do
        if v.RandItemIDs and #v.RandItemIDs <= 0 then
            v.RandItemIDs = nil
        end
    end
    ---@type HallDiyDesignData
    local data = {homePage = hallDiyDesignData}
    local req_data = {homePage = hallDiyDesignData,isSaveAndUse = isSaveAndUse,isOnlyChangeData = isOnlyChangeData}
    HttpUtil.MjGamePost("users/editHomePage", data, RSP.editHomePage, req_data)
end

--修改用户主页
---@param enterRand boolean
---@param homePageIds string[] 自定义主页id
function M:editUserHomePage(homePageIds,enterRand,isSyncInGame)
    local data = {homePageIds = homePageIds,enterRand = enterRand,syncInGame = isSyncInGame}
    HttpUtil.MjGamePost("users/editUserHomePage", data, RSP.editUserHomePage, data)
end

--用户主页信息
function M:userHomePage(isLogin,refresh,isSyncInGame,isOnlyRefershData)
    local data = {isLogin = isLogin,refresh = refresh}
    local req_data = {isLogin = isLogin,refresh = refresh,isSyncInGame = isSyncInGame,isOnlyRefershData = isOnlyRefershData}
    HttpUtil.MjGamePost("users/userHomePage", data, RSP.userHomePage, req_data)
end

--修改同步信息
function M:editUserSyncSwitch(syncProfileFrame,syncTitle)
    local data = {syncProfileFrame = syncProfileFrame,syncTitle = syncTitle}
    HttpUtil.MjGamePost("users/editUserSyncSwitch", data, RSP.editUserSyncSwitch, data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.homePageList(ret_data, req_data)
    ---@type HallDiyDesignModel
    local self = _instance
    ---@type HallDiyUserPageData
    local data = ret_data.data
    self.hallDiyDesignDatas = data.list
    self.isEnterRand = data.enterRand
    self.useHomePageId = data.useHomePageId
    self.isSyncInGame = data.syncInGame
    Event.Brocast(NetEvt.homePageList, ret_data.data, req_data)
end

function RSP.removeHomePage(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    ---@type HallDiyDesignModel
    local self = _instance
    local removeId
    for i,v in pairs(self.hallDiyDesignDatas) do
        if v.id == req_data.homePageId then
            removeId = i
            break
        end
    end
    table.remove(self.hallDiyDesignDatas, removeId)
    CommonHelper.ShowTips(i18NStr.DECORATION_PLAN_DELETE_SUCCESS)
    --CommonHelper.GameFlowLog("decoration_plan_delete_success")
    Event.Brocast(NetEvt.updateHomePage, true)
    Event.Brocast(NetEvt.removeHomePage)
end

function RSP.addHomePage(ret_data, req_data)
    ---@type HallDiyDesignModel
    local self = _instance
    local data = ret_data.data
    if self.hallDiyDesignDatas == nil then
        self.hallDiyDesignDatas = {}
    end
    local lastData = self.hallDiyDesignDatas[#self.hallDiyDesignDatas]
    if lastData and lastData.isVice then
        table.insert(self.hallDiyDesignDatas,#self.hallDiyDesignDatas, data)
    else
        table.insert(self.hallDiyDesignDatas, data)
    end
    self.showAnimatorItemId = data.id
    local isSyncInGame = self:GetIsSynchronous()
    local isSaveAndUse = req_data.isSaveAndUse
    if isSaveAndUse then
        self:useHomePage(data.id,nil,true,isSyncInGame)
        --UIHelper.HideView(UIViewDef.HallDiyDesign)
    else
        CommonHelper.ShowTips(i18NStr.CUSTOM_MATCH_PLAN_SAVEAS_TIPS)
        UIHelper.HideView(UIViewDef.HallDiyDesign)
        UIHelper.HideView(UIViewDef.HallDiyDoubleDesign)
        UIHelper.ShowView(UIViewDef.HallDiyDesignMain)
    end
    --Event.Brocast(NetEvt.addHomePage, ret_data.data, req_data)
end

function RSP.editHomePage(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    
    Event.Brocast(InternalEvt.OnDisableInterAccordingLevel)
    ---@type HallDiyDesignModel
    local self = _instance
    local data = req_data.homePage
    for i,v in pairs(self.hallDiyDesignDatas) do
        if v.id == data.id then
            self.hallDiyDesignDatas[i] = data
            break
        end
    end
    if req_data.isOnlyChangeData then
        return
    end

    local isSyncInGame = self:GetIsSynchronous()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    if req_data.isSaveAndUse then
        self:useHomePage(data.id,nil,true,isSyncInGame,req_data.homePage.roleID)
        --UIHelper.HideView(UIViewDef.HallDiyDesign)
    else
        if data.id == self.useHomePageId then
            GameHelper.PlayDefaultBGM(true)
        end
        CommonHelper.ShowTips(i18NStr.DECORATION_PLAN_EDIT_SAVE_SUCCESS)
        UIHelper.ShowView(UIViewDef.HallDiyDesignMain)
        UIHelper.HideView(UIViewDef.HallDiyDesign)
        UIHelper.HideView(UIViewDef.HallDiyDoubleDesign)
        Event.Brocast(NetEvt.editHomePage, data, data)
        local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
        bagpackModel:userEquip()
        playerModel:homeUserData()
        if isSyncInGame then
            --强制刷新下对局雀士信息
            self:userHomePage(nil,nil,isSyncInGame,req_data.homePage.roleID)
        end
        playerModel:getRoleInfo(req_data.homePage.roleID);
    end

end

function RSP.useHomePage(ret_data, req_data)
    ---@type HallDiyDesignModel
    local self = _instance
    local homePageId = req_data.homePageId
    self.useHomePageId = homePageId
    if req_data.tipsI18 then
        local tipsDesc = i18NStr[req_data.tipsI18]
        CommonHelper.ShowTips(tipsDesc)
    end
    if req_data.isHideView then
        UIHelper.HideView(UIViewDef.HallDiyDesign)
        UIHelper.HideView(UIViewDef.HallDiyDoubleDesign)
    end
    for i,v in pairs(self.hallDiyDesignDatas or {}) do
        if v.id == homePageId then
            self.backgroundState = v.backgroundState
            for k,n in pairs(v.items) do
                if n.ItemType == EnumDefine.ItemType.ClickEff then
                    csharp.CryptoPrefs.SetInt("default_clickeffid", n.ItemID)
                end
            end
            break
        end
    end
    Event.Brocast(InternalEvt.OnDisableInterAccordingLevel)
    --CommonHelper.GameFlowLog("decoration_plan_sort_use")
    Event.Brocast(InternalEvt.UseCurHallInfo,nil,nil,true)
    Event.Brocast(NetEvt.updateHomePage, true)
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    bagpackModel:userEquip()
    GameHelper.PlayDefaultBGM(true)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:homeUserData()
    if req_data.isSyncInGame then
        --强制刷新下对局雀士信息
        self:userHomePage()
    end
    if req_data.roleID then
        playerModel:getRoleInfo(req_data.roleID)
    end
end

function RSP.editUserHomePage(ret_data, req_data)
    ---@type HallDiyDesignModel
    local self = _instance
    local homePageIds = req_data.homePageIds
    local enterRand = req_data.enterRand
    local syncInGame = req_data.syncInGame
    local newHallDiyDesignDatas = {}
    local hallDiyDesignDataMap = {}
    for i,data in pairs(self.hallDiyDesignDatas) do
        hallDiyDesignDataMap[data.id] = data
    end
    for i,homePageId in pairs(homePageIds) do
        table.insert(newHallDiyDesignDatas,hallDiyDesignDataMap[homePageId])
    end
    self.isEnterRand = enterRand
    self.isSyncInGame = syncInGame
    self.hallDiyDesignDatas = newHallDiyDesignDatas

    --CommonHelper.GameFlowLog("decoration_plan_sort_change_success")
    Event.Brocast(NetEvt.updateHomePage, true)

    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:homeUserData()

end

function RSP.editUserSyncSwitch(ret_data, req_data)
    ---@type HallDiyDesignModel
    local self = _instance
end

function RSP.userHomePage(ret_data, req_data)
    ---@type HallDiyDesignModel
    local self = _instance
    local homePageData = ret_data.data

    ---@type HallDiyDesignData
    local hallDiyDesignData = homePageData.homePage
    self.gamePageData = homePageData.gamePage
    self.useHomePageId = hallDiyDesignData.id
    self.backgroundState = hallDiyDesignData.backgroundState
    self.isNeedGuide = homePageData.isNeedGuide
    if self.hallDiyDesignDatas == nil then
        self.hallDiyDesignDatas = {}
        table.insert(self.hallDiyDesignDatas,hallDiyDesignData)
    else
        local findIndex
        for i,v in pairs(self.hallDiyDesignDatas) do
            if v.id == hallDiyDesignData.id then
                findIndex = i
                break
            end
        end
        if findIndex then
            self.hallDiyDesignDatas[findIndex] = hallDiyDesignData
        end
    end

    for k,n in pairs(hallDiyDesignData.items) do
        if n.ItemType == EnumDefine.ItemType.ClickEff then
            csharp.CryptoPrefs.SetInt("default_clickeffid", n.ItemID)
            break
        end
    end

    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    if req_data.isLogin then
        self:homePageList()
        playerModel:homeUserData()
        --Event.Brocast(InternalEvt.OnChangeHallInfo)
    else
        if playerModel:GetGuideState() == 0 then
            return
        end
    end
    if req_data.isOnlyRefershData then  --有些情况不需要广播userHomePage
        return
    end
    Event.Brocast(NetEvt.userHomePage,req_data.isSyncInGame)
end

--endregion--------------------------------------RSP----------------------------
return M
