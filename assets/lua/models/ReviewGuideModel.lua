---@class ReviewGuideModel
local M = class()

local newSkinReviewWindow = 24 * 3600
local newbieRankGuideStage = 2070
local taiWanFinalRankLevel = 21

local function GetUserID()
    return GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
end

local function IsRankGame(gamePlay)
    return gamePlay == EnumDefine.GamePlayType.Rank or gamePlay == EnumDefine.GamePlayType.TaiWanRank
end

local function GetLeisureReviewType(options)
    local gamePlay = options.game_play
    local review = EnumDefine.GreatEvaluateType
    if gamePlay == EnumDefine.GamePlayType.BleedMahjong then
        return review.BleedMahjongYiman
    end
    if gamePlay ~= EnumDefine.GamePlayType.Friend and options.game_mode == EnumDefine.GameModeType.Seventeen then
        return review.SeventeenYiman
    end
end

function M:Init()
    Event.AddSelfListener(self, InternalEvt.on_view_close, self.OnPracticeViewClose)
    Event.AddSelfListener(self, InternalEvt.on_guide_trigger_end, self.OnNewbieRankGuideEnd)
end

function M:Release()
    Event.RemoveSelfListener(self)
end

function M:CheckTaiWanStageGuide(data)
    local userID = GetUserID()
    if not userID or not data.oldLevel or not data.newLevel then
        return
    end

    local key = userID..PrefsKey.review_taiwan_highest_stage
    local savedHighest = csharp.CryptoPrefs.GetInt(key, 0)
    local previousHighest = math.min(math.max(savedHighest, data.oldLevel), taiWanFinalRankLevel)
    local newLevel = math.min(data.newLevel, taiWanFinalRankLevel)
    local highest = math.max(previousHighest, newLevel)
    if highest > savedHighest then
        csharp.CryptoPrefs.SetInt(key, highest)
    end
    if newLevel < 11 or newLevel <= previousHighest
        or GameModules.ProceMgr:GetCurrProceType() ~= EProceStateType.NormalRoom then
        return
    end

    local game = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    local room = game:GetEnterRoomData()
    if room and room.options and room.options.game_play == EnumDefine.GamePlayType.TaiWanRank then
        self.taiWanPromotionRoomID = game:GetRoomID()
    end
end

function M:CheckLeisureYimanGuide(roomID, room, result)
    if not roomID or not result or not room or not room.options
        or (self.leisureYiman and self.leisureYiman.roomID == roomID) then
        return
    end
    local reviewType = GetLeisureReviewType(room.options)
    if not reviewType then
        return
    end

    local isBleed = reviewType == EnumDefine.GreatEvaluateType.BleedMahjongYiman
    local wins = result.win_info
    if isBleed then
        wins = result.bleeding_win_info_list
    end
    if type(wins) ~= "table" then
        return
    end

    local userID = GetUserID()
    for _, win in ipairs(wins) do
        if type(win) == "table" and win.user_id == userID then
            local hu = win
            if isBleed then
                hu = win.max_hu_info
            end
            if type(hu) == "table" and not hu.is_liujumanguan and (tonumber(hu.all_fang_num) or 0) >= GameParam.YiManNum then
                self.leisureYiman = { roomID = roomID, reviewType = reviewType }
                return
            end
        end
    end
end

local function LoadSkinRecords(userID)
    local key = userID..PrefsKey.review_new_skin_rank
    local raw = csharp.CryptoPrefs.GetString(key, "")
    if raw ~= "" then
        local ok, records = pcall(Json.decode, raw)
        if ok and type(records) == "table" then
            return key, records
        end
    end
    return key, {}
end

function M:CheckNewSkinGuide(data)
    local userID = GetUserID()
    if not userID or not data or type(data.ids) ~= "table"
        or (data.uid ~= nil and data.uid ~= "" and tostring(data.uid) ~= tostring(userID)) then
        return
    end

    local key, records = LoadSkinRecords(userID)
    local now = CommonHelper.GetCurrSrvTimePrecise()
    local changed = false
    for _, skinID in pairs(data.ids) do
        local id = tonumber(skinID)
        if id and id > 0 and not records[tostring(id)] then
            records[tostring(id)] = { acquiredAt = now }
            changed = true
        end
    end
    if changed then
        csharp.CryptoPrefs.SetString(key, Json.encode(records))
    end
end

function M:TakeNewSkinRankGuide(result)
    local userID = GetUserID()
    local first = result and result.user_data and result.user_data[1]
    if not userID or not first then
        return false
    end

    local key, records = LoadSkinRecords(userID)
    if next(records) == nil then
        return false
    end

    local skinWin = false
    if first.user_id == userID then
        local _, skinID = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetCurPlayerInfo(userID)
        skinID = tonumber(skinID)
        local record = skinID and skinID > 0 and records[tostring(skinID)]
        -- 旧版已经消费的记录仅清理。
        if type(record) == "table" and not record.firstMatchStarted and type(record.acquiredAt) == "number" then
            local elapsed = CommonHelper.GetCurrSrvTimePrecise() - record.acquiredAt
            skinWin = elapsed >= 0 and elapsed < newSkinReviewWindow
        end
    end

    csharp.CryptoPrefs.DeleteKey(key)
    return skinWin
end

function M:TakeRoomReturnGuide(roomID, options, result)
    if not roomID then
        return
    end

    local leisureYiman = self.leisureYiman
    if leisureYiman and leisureYiman.roomID == roomID then
        self.leisureYiman = nil
        return leisureYiman.reviewType
    end
    if not IsRankGame(options.game_play) then
        return
    end

    local skinWin = self:TakeNewSkinRankGuide(result)
    local review = EnumDefine.GreatEvaluateType
    if options.game_play == EnumDefine.GamePlayType.TaiWanRank and self.taiWanPromotionRoomID == roomID then
        self.taiWanPromotionRoomID = nil
        return review.UpLevel
    end
    if skinWin then
        return review.NewSkinRankWin
    end
end

function M:CheckRoomReturnGuidePop(reviewType)
    if not reviewType then
        return false
    end

    CommonHelper.OpenReview(reviewType)
    return true
end

function M:CheckGrandPrixFirstGuide(result)
    self.grandPrixFirstResult = result.matchJoinNum == 256 and result.rank == 1 and result or nil
    return self.grandPrixFirstResult ~= nil
end

function M:CheckGrandPrixFirstGuidePop(result)
    if not result or self.grandPrixFirstResult ~= result then
        return false
    end

    self.grandPrixFirstResult = nil
    CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.BigFirst)
    return true
end

function M:CheckPracticeGuidePop(result, isPaixiao)
    if not result or isPaixiao then
        return
    end

    local page = UIHelper.FindView(UIViewDef.MahjongStudyMain)
    if not page or not page:IsShowed() or page.select_tab_idx ~= 1 then
        return
    end

    local home = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel):GetMainPageData()
    local modules = home and home.user and home.user.moduleProgressList
    local module = modules and modules[result.moduleID or 1]
    local maxPoints = module and module.maxPoints
    if maxPoints and maxPoints > 0 and result.beforePoint and result.afterPoint
        and result.beforePoint < maxPoints and result.afterPoint >= maxPoints then
        self.practiceReviewPending = true
    end
end

function M:OnPracticeViewClose(viewName)
    if not self.practiceReviewPending then
        return
    end

    local views = UIViewDef
    if viewName == views.MahjongStudyMain.viewName then
        self.practiceReviewPending = nil
        return
    end
    local evaluate = views.MahjongStudyEvaluate
    local unlocked = views.MahjongStudyUnLocked
    local signed = views.MahjongStudySigned
    local reward = views.Reward
    if viewName ~= evaluate.viewName and viewName ~= unlocked.viewName
        and viewName ~= signed.viewName and viewName ~= reward.viewName then
        return
    end
    if UIHelper.IsViewShow(evaluate) or UIHelper.IsViewShow(unlocked)
        or UIHelper.IsViewShow(signed) or UIHelper.IsViewShow(reward) then
        return
    end

    self.practiceReviewPending = nil
    local page = UIHelper.FindView(views.MahjongStudyMain)
    if page and page:IsShowed() and page.select_tab_idx == 1 then
        CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.StudyFullProficiency)
    end
end

local function HasReceivedAllPromoteRewards(modules)
    if not modules or next(modules) == nil then
        return false
    end

    local received = EnumDefine.TaskStatus.Received
    for _, module in pairs(modules) do
        if module.awards and next(module.awards) ~= nil and module.status ~= received then
            return false
        end
        for _, task in pairs(module.tasks or {}) do
            if task.status ~= received then
                return false
            end
        end
    end
    return true
end

function M:CheckNewbiePromoteGuidePop(modules, activityID)
    local userID = GetUserID()
    if not userID or not activityID then
        return
    end

    local key = userID..PrefsKey.review_newbie_promote..activityID
    if csharp.CryptoPrefs.GetInt(key, 0) ~= 0 or not HasReceivedAllPromoteRewards(modules) then
        return
    end

    csharp.CryptoPrefs.SetInt(key, 1)
    return function(waitForRankGuide)
        if waitForRankGuide == true then
            self.newbieReviewPending = true
        else
            CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.NewbiePromote)
        end
    end
end

function M:OnNewbieRankGuideEnd(stage)
    if stage == newbieRankGuideStage and self.newbieReviewPending then
        self.newbieReviewPending = nil
        CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.NewbiePromote)
    end
end

return M
