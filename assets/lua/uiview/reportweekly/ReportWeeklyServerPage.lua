--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 全服高光
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local M                    = class(ReportWeeklyPageBase)
local Metric_Resources = {
    [1] = {
        panel = "center_item2_panel",title = "center_item2_plate_title",
        plate = "center_item2_plate_good",tag = "center_item2_image_good",
        outline = Color.New(207/255,138/255,18/255,1),
    },
    [2] = {
        panel = "center_item1_panel",title = "center_item1_plate_title",
        plate = "center_item1_plate_watch",tag = "center_item1_image_watch",
        outline = Color.New(225/255,96/255,136/255,1),
    },
    [3] = {
        panel = "center_item3_panel",title = "center_item3_plate_title",
        plate = "center_item3_plate_coin",tag = "center_item3_image_coin",
        outline = Color.New(52/255,134/255,176/255,1),
    },
    [4] = {
        panel = "center_item4_panel",title = "center_item4_plate_title",
        plate = "center_item4_plate_coin",tag = "center_item4_image_coin",
        outline = Color.New(142/255,100/255,181/255,1),
    },
}

function M:Init()
    self.player_count = 4
    self.player_filter_changed = false
    self.item_eles = {}
    self.rankWeekYimanModel = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel)
    self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    for idx,go in ipairs(self.elemsBinder.items) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.empty_panel_sprite = ele.panelBg.sprite
        ele.video = CommonHelper.GetUIElemBinder(ele.videoItem)
        ele.video.yimanNameImg.gameObject:SetActive(false)
        ele.video.animNode.gameObject:SetActive(false)
        UITools.GrayGraphics(ele.video.videoDianZanGo)
        ele.video.videoDianZanGo:GetComponent("Button").interactable = false
        ele.video.videoDianZanImg.gameObject:GetComponent("Button").interactable = false
        self.item_eles[idx] = ele
    end
    self:UpdateLanguage()
end

function M:OnInitEvent()
    local ele = self.elemsBinder
    UITools.AddSelfClickHandle(self,ele.switch3Btn,self.OnClickSwitch,3)
    UITools.AddSelfClickHandle(self,ele.switch4Btn,self.OnClickSwitch,4)
    for idx,row in ipairs(self.item_eles) do
        UITools.AddSelfClickHandle(self,row.video.videoItemGo,self.OnClickVideo,idx)
        UITools.AddSelfClickHandle(self,row.video.headClickGo,self.OnClickHead,idx)
    end
    Event.AddSelfListener(self,NetEvt.getRoomData,self.OnGetRoomData)
    Event.AddSelfListener(self,InternalEvt.check_room_state,self.OnCheckRoomState)
end

function M:RefreshData()
    if self.is_destroyed then
        return
    end
    local data = self.reportWeeklyModel:GetServerHighlightData()
    if not self.player_filter_changed then
        self.player_count = 4
        if data and #data.four == 0 and #data.three > 0 then
            self.player_count = 3
        end
    end
    self.entries = data and (self.player_count == 3 and data.three or data.four) or {}
    self.elemsBinder.switch3Btn:SetActive(self.player_count == 4)
    self.elemsBinder.switch4Btn:SetActive(self.player_count == 3)
    for idx,ele in ipairs(self.item_eles) do
        local entry = self.entries[idx]
        ele.titleBg:SetActive(entry ~= nil)
        ele.videoItem:SetActive(entry ~= nil)
        ele.contentBg.gameObject:SetActive(false)
        ele.emptyTxt.gameObject:SetActive(entry == nil)
        ele.emptyTxt.text = i18NStr.weekly_report_active_no_data
        if entry then
            self:RefreshVideoItem(ele,entry,idx)
        else
            ele.panelBg.sprite = ele.empty_panel_sprite
            ele.tag.gameObject:SetActive(false)
            ele.title.text,ele.slog.text = "",""
        end
    end
end

function M:RefreshVideoItem(ele,data,idx)
    local video,loader = ele.video,self.uiResLoaderCmptCache
    local fan_type = self.rankWeekYimanModel:GetFanTypeByFanList(data.fangList)
    local fan = self.rankWeekYimanModel:GetFanTypeToImgStr(fan_type)
    video.videoFengmianImg.sprite = loader:LoadAtlasSpr("LeaderBoardWeekRank",fan.coverImgStr)
    video.yimanImg.sprite = LocalizationUtil.GetLanSprite(fan.nameImagStr,"LeaderBoardWeekRank",loader)
    video.yimanImg:SetNativeSize()
    video.flagBg.sprite = loader:LoadAtlasSpr("LeaderBoardWeekRank",self.rankWeekYimanModel:GetFanTypeBgImg(idx))
    video.videoRankText.text = tostring(idx)
    video.headImg.sprite = UIHelper.LoadCustomHead(data.headId,data.roleId,data.skinId,data.model,loader)
    if ele.frame_id ~= data.profileFrameId then
        -- ele.frame = CommonHelper.SetAvatarFrame(data.profileFrameId,video.frameRoot,nil,Vector3.New(0.6,0.6,0.6))
        ele.frame_id = data.profileFrameId
    end
    local player_data = self.reportWeeklyModel:CreateServerVideoData(data)
    local name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,player_data)
    UIHelper.SetCommNameTagShow(video.commNameShow,loader,name,data.userTag,EnumDefine.NameTagLayoutType.Left)
    video.videoPlayNum.text = self.rankWeekYimanModel:GetVideoRealNum(data.playCnt)
    video.videoDianZanNum.text = self.rankWeekYimanModel:GetVideoRealNum(data.likeCnt)
    video.videoHotNum.text = self.rankWeekYimanModel:GetViedoHotConent(data) or i18NStr.RANK_YAKUMAN_COIN_LIKE_TITLE_1
    video.videoDianZanImg.sprite = loader:LoadAtlasSpr("LeaderBoardWeekRank","rankings_yiman_icon_dianzan4")
    ele.title.text = data.yiManTimes == 1 and i18NStr.PERSONAL_RENEWAL_HANDS_5 or i18NStr["PERSONAL_RENEWAL_HANDS_" .. (data.yiManTimes + 8)]
    ele.slog.text = string.format(i18NStr["weekly_report_all_highlight_des_" .. data.metric],string.format("%d",data.metricValue))
    local resource = Metric_Resources[data.metric]
    --整套样式跟随协议指标，三栏及三麻/四麻切换时同步更新。
    ele.contentBg.enabled = resource ~= nil
    ele.tag.gameObject:SetActive(false)
    if resource then
        ele.panelBg.sprite = loader:LoadAtlasSpr("ReportWeeklyServer",resource.panel)
        ele.titleBgImage.sprite = loader:LoadAtlasSpr("ReportWeeklyServer",resource.title)
        ele.contentBg.sprite = loader:LoadAtlasSpr("ReportWeeklyServer",resource.plate)
        ele.tag.sprite = loader:LoadAtlasSpr("ReportWeeklyServer",resource.tag)
        FunctionUtil.SetOutLineColor(ele.slogOutline,resource.outline)
    end
end

function M:SetPlayerCount(player_count)
    self.player_count = player_count
    self.player_filter_changed = true
    self.pending_replay = nil
    self:RefreshData()
end

function M:CanInteract()
    return not self.is_destroyed and self.is_selected and self.parent.is_show
end

function M:OnClickSwitch(go,player_count)
    if not self:CanInteract() then
        return
    end
    self:SetPlayerCount(player_count)
end

function M:OnClickHead(go,idx)
    if not self:CanInteract() then
        return
    end
    local entry = self.entries[idx]
    if entry then
        UIHelper.ShowView(UIViewDef.PersonalPopup,entry.userId,nil,nil)
    end
end

function M:OnClickVideo(go,idx)
    if not self:CanInteract() or self.pending_replay then
        return
    end
    local entry = self.entries[idx]
    if not entry then
        return
    end
    self.pending_replay = {id = string.match(entry.paiPuNotId,"^[^@]+"),hand_id = entry.handId,entry = entry}
    self.replayModel:getRoomData(false,entry.paiPuNotId,entry.handId)
end

function M:IsPendingReplay(req)
    local pending = self.pending_replay
    return pending and req and not req.isObserve and req.keyValue == pending.id and req.handID == pending.hand_id
end

function M:OnGetRoomData(data,req)
    if not self:CanInteract() or not self:IsPendingReplay(req) then
        return
    end
    local entry = self.pending_replay.entry
    self.pending_replay = nil
    self.rankWeekYimanModel:SetWeeklyReportVideoData(self.reportWeeklyModel:CreateServerVideoData(entry))
    local options = self.replayModel:GetCurRoomData().options
    options.isTinyWatch = true
    options.viewDef = UIViewDef.ReportWeeklyMain
    options.viewParams = {tab_idx = self.parent.cur_select_tab,page_idx = self.parent.cur_page_idx,page_id = self.page_id,
        page_groups = TableUtil.CloneTable(self.parent.page_groups),server_player_count = self.player_count}
    self.replayModel:SetIsWatching(false)
    GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom,false,options)
end

function M:OnCheckRoomState(ret,req)
    if self:IsPendingReplay(req) then
        self.pending_replay = nil
    end
end

function M:OnShow()
    self:RefreshData()
end

function M:OnHide()
    self.pending_replay = nil
end

function M:OnClose()
    self.player_count = 4
    self.player_filter_changed = false
    self.pending_replay = nil
end

function M:OnDestroy()
    for _,ele in ipairs(self.item_eles) do
        FunctionUtil.destroy(ele.frame)
    end
    self.item_eles,self.entries,self.pending_replay = nil,nil,nil
    self.rankWeekYimanModel,self.replayModel = nil,nil
end

function M:UpdateLanguage()
    self.elemsBinder.switch3Txt.text = i18NStr.RANK_4Players2
    self.elemsBinder.switch4Txt.text = i18NStr.RANK_3Players2
    self:RefreshData()
end

return M
