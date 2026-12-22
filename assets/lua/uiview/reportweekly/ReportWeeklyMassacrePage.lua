--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 上周惨案
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local MisfortuneConfig = require "UIView/ReportWeekly/ReportWeeklyMassacreConfig"
local M                    = class(ReportWeeklyPageBase)
local MaxHeartCount = 6

function M:Init()
    self.item_eles = {}
    self.heart_eles = {}
    self.heart_cursor = 0
    self.jump_game_idx = nil
    self.elemsBinder.addEffect:SetActive(false)
    self.elemsBinder.addEffect:GetComponent("Image").raycastTarget = false
    self.empty_icon = self.elemsBinder.iconEmpty:GetComponent("Image")
    self.normal_sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ReportWeeklyMassacre","center_nodata_image_frank_2")
    self.reward_sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ReportWeeklyMassacre","center_nodata_image_frank_1")
    self:ResetRewardFrame()
    for _,go in ipairs(self.elemsBinder.items) do
        self.item_eles[#self.item_eles + 1] = CommonHelper.GetUIElemBinder(go)
    end
    self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self:RefreshData()
end

function M:OnInitEvent()
    for idx,ele in ipairs(self.item_eles) do
        UITools.AddSelfClickHandle(self,ele.jumpBtn,self.OnClickJump,idx)
        UITools.AddSelfClickHandle(self,ele.logBtn,self.OnClickReplay,idx)
    end
    Event.AddSelfListener(self,NetEvt.getRoomData,self.OnGetRoomData)
    Event.AddSelfListener(self,InternalEvt.check_room_state,self.OnCheckRoomState)
    UITools.AddSelfClickHandle(self,self.elemsBinder.iconEmpty,self.OnClickReward)
end

function M:RefreshData()
    if self.is_destroyed then
        return
    end
    local data = self.reportWeeklyModel:GetMisfortuneReportData()
    if self.misfortune_data ~= data then
        self.pending_replay = nil
        self:StopRewardEffects()
    end
    self.has_data = data ~= nil and self.reportWeeklyModel:HasHighlightReportData()
    self.misfortune_data = self.has_data and data or nil
    local count = self.has_data and #data.items or 0
    if not self.has_data or count > 0 then
        self:StopRewardEffects()
    end
    self.elemsBinder.layout:SetActive(self.has_data and count > 0)
    self.elemsBinder.emptyNode:SetActive(self.has_data and count == 0)
    for idx,ele in ipairs(self.item_eles) do
        local item = self.has_data and data.items[idx] or nil
        local rule = item and MisfortuneConfig[item.misfortuneId]
        ele.titleBg:SetActive(rule ~= nil)
        ele.title.gameObject:SetActive(rule ~= nil)
        ele.content.gameObject:SetActive(rule ~= nil)
        ele.loading.gameObject:SetActive(rule == nil)
        ele.title.text = rule and i18NStr[rule.titleKey] or ""
        ele.content.text = rule and string.format(i18NStr[rule.contentKey],item.value) or ""
        ele.loading.text = i18NStr.weekly_report_canan_des_1
        ele.logTxt.text = i18NStr.weekly_report_highlight_des_1
        ele.logBtn:SetActive(rule ~= nil and item.paiPuId ~= "")
        ele.bonkImage.sprite = LocalizationUtil.GetLanSprite("center_item1_bonkbutton_image_bonk","ReportWeeklyMassacre",self.uiResLoaderCmptCache)
    end
    self.elemsBinder.emptyTxt.text = i18NStr.weekly_report_canan_game_14
end

function M:OnClickReward()
    if not self:CanInteract() or not self.elemsBinder.emptyNode.activeSelf then
        return
    end
    self.empty_icon.sprite = self.reward_sprite
    self.empty_icon:SetNativeSize()
    self.heart_cursor = self.heart_cursor % MaxHeartCount + 1
    local item = self.heart_eles[self.heart_cursor]
    if not item then
        local go = FunctionUtil.newObject(self.elemsBinder.addEffect,self.elemsBinder.emptyNode.transform)
        item = {go = go,rtf = go:GetComponent("RectTransform"),image = go:GetComponent("Image"),version = 0}
        item.image.raycastTarget = false
        self.heart_eles[self.heart_cursor] = item
    end
    if item.tween then
        item.tween:Kill()
    end
    item.version = item.version + 1
    local version = item.version
    local icon_rtf = self.elemsBinder.iconEmpty:GetComponent("RectTransform")
    local pos,rect = icon_rtf.anchoredPosition,icon_rtf.rect
    local angle = math.rad((self.heart_cursor - 1) * 360 / MaxHeartCount + math.random(-20,20))
    local dx,dy = math.cos(angle),math.sin(angle)
    local x,y = pos.x + dx * rect.width * 0.5,pos.y + dy * rect.height * 0.5
    item.go:SetActive(true)
    item.rtf.localScale = Vector3.New(1,1,1)
    item.rtf.anchoredPosition = Vector2.New(x,y)
    item.image.color = Color.New(1,1,1,1)
    item.tween = csharp.Util.DOTweenFloatTo(function(progress)
        if self.is_destroyed or not self.is_selected or not self.parent.is_show or item.version ~= version then
            return
        end
        item.rtf.anchoredPosition = Vector2.New(x + dx * 80 * progress,y + dy * 80 * progress)
        local scale = 1 - 0.35 * progress
        item.rtf.localScale = Vector3.New(scale,scale,1)
        item.image.color = Color.New(1,1,1,1 - progress)
    end,0,1,0.65)
    item.tween:SetEase(csharp.Ease.Linear)
    item.tween:SetUpdate(true)
    item.tween:OnComplete(function()
        if self.is_destroyed or item.version ~= version then
            return
        end
        item.go:SetActive(false)
    end)
end

function M:ResetRewardFrame()
    self.empty_icon.sprite = self.normal_sprite
    self.empty_icon:SetNativeSize()
end

function M:StopRewardEffects()
    for _,item in ipairs(self.heart_eles) do
        if item.tween then
            item.tween:Kill()
            item.tween = nil
        end
        item.version = item.version + 1
        item.go:SetActive(false)
    end
end

function M:CanInteract()
    return not self.is_destroyed and self.is_selected and self.parent.is_show and self.has_data
end

function M:OnClickJump(go,idx)
    if not self:CanInteract() or not self.elemsBinder.layout.activeSelf or not self.item_eles[idx] then
        return
    end
    self.pending_replay = nil
    --三个条目依次对应JK、女仆、教师。
    UIHelper.ShowView(UIViewDef.ReportWeeklyMsEnter,idx)
end

function M:OnClickReplay(go,idx)
    if not self:CanInteract() or self.pending_replay then
        return
    end
    local item = self.misfortune_data.items[idx]
    if not item or item.paiPuId == "" then
        return
    end
    local hand_id = item.handId ~= "" and item.handId or nil
    self.jump_game_idx = nil
    if hand_id then
        local strs = string.split(hand_id,"_")
        if #strs > 0 then
            self.jump_game_idx = tonumber(strs[2])
        end
    end

    self.pending_replay = {id = string.match(item.paiPuId,"^[^@]+"),hand_id = hand_id}
    self.replayModel:getRoomData(false,item.paiPuId)
end

function M:IsPendingReplay(req)
    local pending = self.pending_replay
    return pending and req and not req.isObserve and req.keyValue == pending.id 
end

function M:OnGetRoomData(data,req)
    if not self:CanInteract() or not self:IsPendingReplay(req) then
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

function M:OnUnInitEvent()
    self.pending_replay = nil
    self:StopRewardEffects()
    self:ResetRewardFrame()
    self.super.OnUnInitEvent(self)
end

function M:OnShow()
    self:ResetRewardFrame()
    self:RefreshData()
end

function M:OnHide()
    self.pending_replay = nil
    self:StopRewardEffects()
    self:ResetRewardFrame()
end

function M:OnClose()
    self.pending_replay = nil
    self:StopRewardEffects()
    self:ResetRewardFrame()
end

function M:OnDestroy()
    self:StopRewardEffects()
    for _,item in ipairs(self.heart_eles) do
        FunctionUtil.destroy(item.go)
    end
    self.heart_eles = nil
    self.pending_replay = nil
    self.misfortune_data = nil
    self.item_eles = nil
    self.replayModel = nil
    self.empty_icon = nil
    self.normal_sprite = nil
    self.reward_sprite = nil
end

function M:UpdateLanguage()
    self:RefreshData()
end

return M
