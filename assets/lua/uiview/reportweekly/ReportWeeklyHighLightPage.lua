--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 上周高光
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local HighlightConfig = require "UIView/ReportWeekly/ReportWeeklyHighLightConfig"
local HandUtil = require "UIView/ReportWeekly/ReportWeeklyHandUtil"
local M = class(ReportWeeklyPageBase)
local Score_Names = {"manguan","tiaoman","beiman","sanbeiman","yiman","leijiyiman",
    "erbeiyiman","sanbeiyiman","sibeiyiman","wubeiyiman","liubeiyiman"}

local game_name = {
    [1] = "weekly_report_active_data_time_1",
    [2] = "weekly_report_active_data_time_2",
    [3] = "weekly_report_active_data_time_3",
    [4] = "weekly_report_active_data_time_5",
    [5] = "weekly_report_zhique_title_3"
}    

function M:Init()
    self.jump_game_idx = nil
    self.tag_eles = {}
    self.card_eles = {}
    self.elemsBinder.tagItem:SetActive(false)
    self.elemsBinder.cardTmp:SetActive(false)
    self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self:RefreshData()
end

function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.elemsBinder.layout2.gameObject,self.OnClickHand)
    UITools.AddSelfClickHandle(self,self.elemsBinder.logBtn,self.OnClickRoom)
    Event.AddSelfListener(self,NetEvt.getRoomData,self.OnGetRoomData)
    Event.AddSelfListener(self,InternalEvt.check_room_state,self.OnCheckRoomState)
end

function M:RefreshData()
    if self.is_destroyed then
        return
    end
    local ele = self.elemsBinder
    local data = self.reportWeeklyModel:GetHighlightReportData()
    self.has_data = self.reportWeeklyModel:HasHighlightReportData()
    self.highlight_data = self.has_data and data or nil
    ele.contentRoot:SetActive(self.has_data)
    if not self.has_data then
        self.pending_replay = nil
        for _,tag in ipairs(self.tag_eles) do
            tag.go:SetActive(false)
        end
        for _,card in ipairs(self.card_eles) do
            card.go:SetActive(false)
        end
        return
    end
    local stats = data.stats

    log("the stats is %s",TableUtil.ToString(stats))
    local title = i18NStr[HighlightConfig.Hand[stats.word1]]
    if stats.word1 == 48 and stats.handMode == 16 then
        title = i18NStr.weekly_report_highlight_danju_title_48_16tile
    elseif stats.word1 == 49 and stats.handMode == 16 then
        title = i18NStr.weekly_report_highlight_danju_title_49_16tile
    elseif stats.word1 == 68 and stats.handMode == 16 then
        title = i18NStr.weekly_report_highlight_danju_title_70_16tile
    end
    ele.tItle1.text = title or ""
    self:RefreshTags(stats)
    ele.scoreTxt.text = string.format(i18NStr.Fury_Waves_Result_Log_Text_3,stats.handWinPoints)
    self:RefreshFan(stats)
    self:RefreshCards(data)
    local game_name = i18NStr[game_name[stats.handPlayType or 0]]
    ele.handTip.text = string.format(i18NStr.weekly_report_highlight_des_2,game_name or "")
    ele.handTip.gameObject:SetActive(stats.handPaiPuId ~= "")
    ele.logTxt.text = i18NStr.weekly_report_highlight_des_1
    ele.dataLoading.text = i18NStr.weekly_report_highlight_des_3
    ele.weekEmptyTxt.text = i18NStr.weekly_report_highlight_des_3

    local room = HighlightConfig.Room[stats.roomRuleId]
    ele.roomTitleRoot:SetActive(room ~= nil)
    ele.content2.gameObject:SetActive(room ~= nil)
    ele.nodeLoadIcon:SetActive(room == nil)
    ele.logBtn:SetActive(room ~= nil and stats.roomPaiPuId ~= "")
    ele.title2.text = room and string.format(i18NStr[room.titleKey],stats.roomValue) or ""
    ele.content2.text = room and string.format(i18NStr[room.contentKey],stats.roomValue) or ""

    local week = HighlightConfig.Week[stats.weekRuleId]
    ele.weekTitleRoot:SetActive(week ~= nil)
    ele.weekIcon:SetActive(week ~= nil)
    ele.content3.gameObject:SetActive(week ~= nil)
    ele.weekEmptyNode:SetActive(week == nil)
    ele.title3.text = week and i18NStr[week.titleKey] or ""
    if week and stats.weekRuleId == 4 then
        local modes = {[3] = i18NStr.weekly_report_rank_tab_3,[4] = i18NStr.weekly_report_rank_tab_2,[16] = i18NStr.weekly_report_rank_bnt_1}
        ele.content3.text = HighlightConfig.FormatPromotion(modes[stats.weekPromoteMode] or "",stats.weekPromoteLevel)
    else
        ele.content3.text = week and string.format(i18NStr[week.contentKey],stats.weekValue) or ""
    end
end

function M:RefreshTags(stats)
    local count = 0
    log("the subWords is %s",TableUtil.ToString(stats.subWords))
    for idx,word in ipairs(stats.subWords) do
        if idx > 3 then
            break
        end
        local text = i18NStr[HighlightConfig.Hand[word]]
        if text then
            count = count + 1
            local tag = self.tag_eles[count]
            if not tag then
                local go = FunctionUtil.newObject(self.elemsBinder.tagItem,self.elemsBinder.layout)
                tag = CommonHelper.GetUIElemBinder(go)
                self.tag_eles[count] = tag
            end
            tag.go:SetActive(true)

            if word == 48 and stats.handMode == 16 then
                text = i18NStr.weekly_report_highlight_danju_title_48_16tile
            elseif word == 49 and stats.handMode == 16 then
                text = i18NStr.weekly_report_highlight_danju_title_49_16tile
            elseif word == 68 and stats.handMode == 16 then
                text = i18NStr.weekly_report_highlight_danju_title_70_16tile
            end
            tag.tagName.text = text
        end
    end
    for idx = count + 1,#self.tag_eles do
        self.tag_eles[idx].go:SetActive(false)
    end
    csharp.Util.ForceRebuildLayoutImmediate(self.elemsBinder.layout)
end

function M:RefreshFan(stats)
    local ele = self.elemsBinder
    local sprite_name
    if stats.handMode ~= 16 then
        --特殊得分类型由服务端给出；0显示数字番，16张始终显示数字台。
        local name = Score_Names[stats.handScoreType]
        if name then
            sprite_name = "settlement_text_" .. name
        end
    end
    ele.resultImg.gameObject:SetActive(sprite_name ~= nil)
    ele.fanRoot:SetActive(sprite_name == nil)
    if sprite_name then
        ele.resultImg.sprite = LocalizationUtil.GetLanSprite(sprite_name,"RoomResultSingleNew",self.uiResLoaderCmptCache)
        ele.resultImg:SetNativeSize()
        local size = ele.resultImg.rectTransform.sizeDelta
        local scale = math.min(1,288 / size.x,82 / size.y)
        ele.resultImg.rectTransform.sizeDelta = Vector2.New(size.x * scale,size.y * scale)
    else
        ele.fanNumTxt.text = tostring(stats.handHuFang)
        local unit = stats.handMode == 16 and "settlement_text_tai" or "settlement_text_fan"
        ele.fanUnit.sprite = LocalizationUtil.GetLanSprite(unit,"RoomResultSingleNew",self.uiResLoaderCmptCache)
        ele.fanUnit:SetNativeSize()
    end
end

--只对副本补齐、排序副露，避免再次刷新时重复添牌或改动协议原始手牌。
function M:BuildCards(data)
    return HandUtil.BuildCards(data)
end

function M:RefreshCards(data)
    local root = self.elemsBinder.layout2
    local cards = self:BuildCards(data)
    local width = 0
    for _,card in ipairs(cards) do
        width = width + (card.is_win and 110 or 100) + (card.gap or 0)
    end
    local scale = math.min(0.85,root.rect.width / math.max(1,width),root.rect.height / 165)
    local x = -root.rect.width / 2
    for idx,card in ipairs(cards) do
        local item = self.card_eles[idx]
        if not item then
            local go = FunctionUtil.newObject(self.elemsBinder.cardTmp,root)
            item = {go = go,rtf = go:GetComponent("RectTransform")}
            self.card_eles[idx] = item
        end
        item.go:SetActive(true)
        UIHelper.ShowCardFlag(item.go,card.flag,self.uiResLoaderCmptCache)
        if card.covered then
            UIHelper.ShowCardBack(item.go,self.uiResLoaderCmptCache)
        end
        local card_scale = card.is_win and scale * 1.1 or scale
        x = x + (card.gap or 0) * scale
        item.rtf.anchorMin = Vector2.New(0.5,0.5)
        item.rtf.anchorMax = Vector2.New(0.5,0.5)
        item.rtf.pivot = Vector2.New(0.5,0.5)
        item.rtf.sizeDelta = Vector2.New(100,150)
        item.rtf.localScale = Vector3.New(card_scale,card_scale,1)
        item.rtf.anchoredPosition = Vector2.New(x + 50 * card_scale,0)
        x = x + 100 * card_scale
    end
    for idx = #cards + 1,#self.card_eles do
        self.card_eles[idx].go:SetActive(false)
    end
end

function M:CanOpenReplay()
    return not self.is_destroyed and self.is_selected and self.parent.is_show and self.has_data and not self.pending_replay
end

function M:OnClickHand()
    if not self:CanOpenReplay() then
        return
    end
    local stats = self.highlight_data.stats
    self.jump_game_idx = nil
    if stats.handId then
        local strs = string.split(stats.handId,"_")
        if #strs > 0 then
            self.jump_game_idx = tonumber(strs[2])
        end
    end
    self:OpenReplay(stats.handPaiPuId)
end

function M:OnClickRoom()
    if not self:CanOpenReplay() then
        return
    end
    local stats = self.highlight_data.stats
    if stats.roomRuleId == 0 then
        return
    end
    self.jump_game_idx = nil
    self:OpenReplay(stats.roomPaiPuId)
end

function M:OpenReplay(id,hand_id)
    if id == "" then
        return
    end
    --getRoomData会去掉@座位后缀，匹配其回包参数，同时保留原ID传入以恢复主视角。
    self.pending_replay = {id = string.match(id,"^[^@]+"),hand_id = hand_id}
    self.replayModel:getRoomData(false,id,hand_id)
end

function M:IsPendingReplay(req)
    local pending = self.pending_replay
    return pending and req and not req.isObserve and req.keyValue == pending.id and req.handID == pending.hand_id
end

function M:OnGetRoomData(data,req)
    if self.is_destroyed or not self.is_selected or not self.parent.is_show or not self:IsPendingReplay(req) then
        return
    end
    self.pending_replay = nil
    local options = self.replayModel:GetCurRoomData().options
    options.viewDef = UIViewDef.ReportWeeklyMain
    options.jump_game_idx = self.jump_game_idx
    options.viewParams = {tab_idx = self.parent.cur_select_tab,page_idx = self.parent.cur_page_idx,
        page_id = self.page_id,page_groups = TableUtil.CloneTable(self.parent.page_groups)}
    self.replayModel:SetIsWatching(false)
    GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom,false,options)
end

function M:OnCheckRoomState(ret,req)
    if self:IsPendingReplay(req) then
        self.pending_replay = nil
    end
end

function M:OnHide()
    self.pending_replay = nil
end

function M:OnClose()
    self.pending_replay = nil
end

function M:OnDestroy()
    self.pending_replay = nil
    for _,tag in ipairs(self.tag_eles) do
        FunctionUtil.destroy(tag.go)
    end
    for _,card in ipairs(self.card_eles) do
        FunctionUtil.destroy(card.go)
    end
    self.tag_eles = nil
    self.card_eles = nil
    self.highlight_data = nil
    self.replayModel = nil
end

function M:UpdateLanguage()
    self:RefreshData()
end

return M
