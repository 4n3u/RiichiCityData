--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/10/7 16:50:30
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)


local log_item_name_select_color = Color.New(1, 1, 1, 1)
local log_item_name_unselect_color = Color.New(179 / 255, 190 / 255, 1, 1)
local log_item_score_select_color = Color.New(66 / 255, 159 / 255, 1, 1)
local log_item_score_unselect_color = Color.New(67 / 255, 97 / 255, 194 / 255, 1)
local log_item_yiman_txt_color = Color.New(1, 249 / 255, 77 / 255, 1)

local rank_to_icon = {
    "log_mingci_1",
    "log_mingci_2",
    "log_mingci_3",
    "log_mingci_4"
}

function M:ctor()
    self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.log_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitLogItem, self.OnUpdateLogItem, self)
    self.log_list_view:SetItemSizeFun(self.OnSetItemSize)
    self.log_list_view:AddDragLoad(self.OnDragLoad, nil, self.OnDragToEnd)
    self.tabs = MultiToggleComp.new(uiElemsBinder.tabList, 1, nil, self.OnTabChange, self)
    self.curSelectTab = 1
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = nil
    ---@type ReplayModel
    self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self:OnRefershView()
end

function M:OnRefresh()
    self.log_list_view:UpdateListData({},true)
    self:OnRefershView()
end

function M:OnRefershView()
    self.isSelf = true
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
    self:UpdateTabName()
    if self.curTeamMatchPageData.stage == 0 then
        --预赛不需要Tab
        --self.uiElemsBinder.tabNode:SetActive(false)
        self.tabs:SetSelect(1)
        self.uiElemsBinder.tabList[2]:SetActive(false)

        local params = {
             startTime = 0,
             endTime = 0,
             gamePlay = EnumDefine.GamePlayType.Match,
             classifyID = self.curTeamMatchPageData.classifyId,
             skip = 0,
             limit = 20,
             isSelf = false,
             classType = EnumDefine.GamePlayType.Match,
        }
        self.replayModel:readPaiPuList(params)
    elseif self.curTeamMatchPageData.stage == 1 then
        --决赛需要Tab
        --self.uiElemsBinder.tabNode:SetActive(true)
        self.uiElemsBinder.tabList[2]:SetActive(true)
        self:OnTabChange(1)
        self.tabs:SetSelect(self.curSelectTab)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --UITools.AddSelfClickHandle(self, uiElemsBinder.refreshBtn.gameObject, self.OnClickRefreshBtn)

    Event.AddSelfListener(self, NetEvt.readPaiPuList, self.OnReadPaiPuList)
    Event.AddSelfListener(self, NetEvt.collectPaiPu, self.OnCollectPaiPu)
    Event.AddSelfListener(self, NetEvt.updateCollectInfo, self.OnUpdateCollectInfo)
    Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnTabChange(idx, pre_select_idx)
    local uiElemsBinder = self.uiElemsBinder
    if idx == 1 then
        self.isSelf = true
    elseif idx == 2 then
        self.isSelf = false
    end
    self.curSelectTab = idx
    self.log_list_view:ScrollTo(1)

    local params = {
        startTime  = 0,
        endTime    = 0,
        gamePlay   = EnumDefine.GamePlayType.Match,
        classifyID = self.curTeamMatchPageData.classifyId,
        skip       = 0,
        limit      = 20,
        isSelf     = self.isSelf,
    }
    self.replayModel:readPaiPuList(params)
end

function M:OnDragLoad()
    --判断是否还有消息未请求完成
    local gamePlay = EnumDefine.GamePlayType.Match
    if not self.replayModel:IsLoadPaiPuOver(gamePlay) then
        local paipu_list_data = self.replayModel:GetPaiPuListData(gamePlay) or {}
        local curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
        local params = {
            startTime  = 0,
            endTime    = 0,
            gamePlay   = gamePlay,
            classifyID = curTeamMatchPageData.classifyId,
            skip       = #paipu_list_data,
            limit      = 20,
            classType  = gamePlay,
            isSelf     = self.isSelf
        }
        self.replayModel:readPaiPuList(params)
    end
    self.uiElemsBinder.dropRefresh:SetActive(false)
end

function M:OnDragToEnd()
    local gamePlay = EnumDefine.GamePlayType.Match
    if not self.replayModel:IsLoadPaiPuOver(gamePlay) then
        self.uiElemsBinder.dropRefresh:SetActive(true)
    end
end


function M:OnReadPaiPuList(data, req_data)
    local paipu_list_data = self.replayModel:GetPaiPuListData(EnumDefine.GamePlayType.Match)
    self.paipu_list_data = paipu_list_data
    if paipu_list_data == nil or #paipu_list_data <= 0 then
        self.uiElemsBinder.emptyNode:SetActive(true)
        self.uiElemsBinder.slider:SetActive(false)
    else
        self.uiElemsBinder.emptyNode:SetActive(false)
        self.uiElemsBinder.slider:SetActive(true)
        self:RefershListAnimatorStart()
    end
    local isReset = req_data.skip <= 0
    self.log_list_view:UpdateListData(paipu_list_data,isReset)
end

function M:OnCollectPaiPu(refresh_data)
    self:OnUpdateCollectInfo(refresh_data)
end

function M:OnUpdateCollectInfo(refresh_data)
    local paipu_list_data = self.paipu_list_data
    self.log_list_view:UpdateListData(self.paipu_list_data)
end


function M:OnInitLogItem(itemGo)
    local item_info = {}
    item_info.itemGo = itemGo
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    elemsBinder.player_binders = {}
    for _, nodeGo in ipairs(elemsBinder.nodes) do
        elemsBinder.player_binders[_] = CommonHelper.GetUIElemBinder(nodeGo)
    end
    UITools.AddSelfClickHandleSafe(self, elemsBinder.collect_btn, self.OnClickCollectBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.collect_select, self.OnClickUnCollectBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.share_btn, self.OnClickShareBtn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.check_btn, self.OnClickCheckBtn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.write_btn, self.OnClickWriteBtn, item_info)
    return item_info
end

function M:OnUpdateLogItem(item_info, data, data_idx)
    item_info.data = data
    item_info.data_idx = data_idx
    local elemsBinder = item_info.elemsBinder
    elemsBinder.time_txt.text = DateUtil.FormatServerTime(data.endTime)

    if self.is_bink_idx and self.is_bink_idx == data_idx then
        elemsBinder.bG_Mask:SetActive(true)
        self.is_bink_idx = nil
    else
        elemsBinder.bG_Mask:SetActive(false)
    end
    local stage = data.matchStage and data.matchStage or 0
    local stageName
    if stage == 0 then
        stageName = i18NStr.FLKZ_DUEL_MATCH_FIRST
    else
        stageName = i18NStr.FLKZ_DUEL_MATCH_FINAL
    end
    local playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount]
    elemsBinder.stage_txt.text = string.format("%s-%s-%s",playerCountName,i18NStr.FLKZ_RULE_TITLE_6, stageName)

    local is_hide_name = FunctionUtil.IsLuaNil(data.paiPuId)
    local has_yi_man = false
    for _, player_data in ipairs(data.players) do
        elemsBinder.nodes[_]:SetActive(true)
        local binder = elemsBinder.player_binders[_]
        local is_my = player_data.userId == self.my_user_id
        binder.myNode:SetActive(is_my)
        binder.ohterNode:SetActive(not is_my)
        binder.rank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LogNew", rank_to_icon[_])
        binder.rank:SetNativeSize()
        local name_str
        if is_hide_name then
            if is_my then
                name_str = i18NStr.GUIDE_STYLE_TITLE_2
            else
                name_str = string.format("%s%s", i18NStr.REPLAY_VIEW_HIDE_NAME, _)
            end
        else
            name_str = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Log,player_data)
        end

        for index, name_txt in ipairs(binder.namesGo) do
            --防止超出
            local title_str = csharp.Util.GetLimitText(binder.names[index], name_str, 205, "...")
            UIHelper.SetCommNameTagShow(name_txt,self.uiResLoaderCmptCache,title_str,player_data.userTag,EnumDefine.NameTagLayoutType.Left)
            --name_txt.text = title_str
        end
        --役满
        local cur_is_yi_man = player_data.isExistYiMan
        if has_yi_man == false then
            has_yi_man = cur_is_yi_man
        end
        for __, score_txt in ipairs(binder.scores) do
            local normal_color = is_my and "<color=#ffffff>%s</color>" or "<color=#385e89>%s</color>"
            local point_color = cur_is_yi_man and "<color=#f65a98>%s</color>" or normal_color
            if cur_is_yi_man then
                point_color = is_my and "<color=#ff9cc4>%s</color>" or point_color
            end
            score_txt.text = string.format(point_color,player_data.points)
        end
    end
    --是否存在役满
    elemsBinder.yiMan:SetActive(has_yi_man)
    elemsBinder.yiManTxt.text = i18NStr.PERSONAL_RENEWAL_HANDS_5

    for i = #data.players + 1, 4 do
        elemsBinder.nodes[i]:SetActive(false)
    end

    if data.isCollect then
        elemsBinder.remark_bg:SetActive(true)
        elemsBinder.remark_txt.text = data.remark
        elemsBinder.collect_btn:SetActive(false)
        elemsBinder.collect_select:SetActive(true)
    else
        elemsBinder.remark_bg:SetActive(false)
        elemsBinder.collect_btn:SetActive(true)
        elemsBinder.collect_select:SetActive(false)
    end
    elemsBinder.check_txt.text = i18NStr.LOG_CHECK_BTN

    if self.isReadyPlayAnimator and self.animatorPlayNum and self.animatorPlayNum <= 4 then
        elemsBinder.itemRootRect.gameObject:SetActive(false)
        self.timerTable:Append(function()
            if nil == elemsBinder.animator then
                return
            end
            elemsBinder.animator.enabled = true
            elemsBinder.itemRootRect.gameObject:SetActive(true)
            elemsBinder.animator:Play("RankItem",0,0)
        end,self.animatorDelayTime,1)
        self.animatorDelayTime = self.animatorDelayTime + 0.02
        self.animatorPlayNum = self.animatorPlayNum + 1
    else
        elemsBinder.itemRootRect.gameObject:SetActive(true)
    end
end

function M:RefershListAnimatorStart()
    self.isReadyPlayAnimator = true
    self.animatorDelayTime = 0.01
    self.animatorPlayNum = 1
    if self.timerTable then
        self.timerTable:Clear()
    end
    self.timerTable:Append(function()
        self.isReadyPlayAnimator = false
    end,1,1)
end

function M:OnSetItemSize(item_data, data, data_idx)
    if data.isCollect then
        item_data.cachedItemSize = 315
    else
        item_data.cachedItemSize = 244
    end
end

function M:OnClickCollectBtn(go, item_info)
    UIHelper.ShowView(UIViewDef.CollectLog, item_info.data.paiPuId,nil,true)
    --self.replayModel:collectPaiPu(item_info.data.paiPuId, true)
end

function M:OnClickUnCollectBtn(go, item_info)
    --self.replayModel:collectPaiPu(item_info.data.paiPuId, true)
    UIHelper.ShowView(UIViewDef.CancleCollectLog, item_info.data.paiPuId,true)
end

function M:OnClickShareBtn(go, item_info)
    UIHelper.ShowView(UIViewDef.ShareLog, item_info.data.paiPuId, item_info.data.paiPuNotId,true)
end

function M:OnClickCheckBtn(go, item_info)
    self.replayModel:getRoomData(false, item_info.data.paiPuId)
    self.replayModel:SetViewPaiPuData(item_info.data)
end

function M:OnClickWriteBtn(go, item_info)
    --修改牌谱备注
    local id = item_info.data.paiPuId
    if id == nil or id == "" then
        id = item_info.data.paiPuNotId
    end
    UIHelper.ShowView(UIViewDef.CollectLog, id,true, true)
end


function M:OnGetRoomData(data, req_data)
    local replayModel = self.replayModel
    if req_data.isObserve then
        --观战
        --logError("OnGetRoomData req_data = %s", TableUtil.ToString(req_data))
    else
        --牌谱
        replayModel:SetIsWatching(false)
        local cur_room_data = replayModel:GetCurRoomData()
        cur_room_data.options.viewDef = UIViewDef.StarActivity
        cur_room_data.options.viewParams = 1
        --cur_room_data.options.isTinyWatch = true
        GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options)
    end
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

function M:UpdateTabName()
    if self.curTeamMatchPageData then
        if self.curTeamMatchPageData.stage == 0 then
            self.tabs:UpdateName({i18NStr.FLKZ_DUEL_RANK_BUTTON_3,""})
        else
            self.tabs:UpdateName({i18NStr.FLKZ_DUEL_RANK_BUTTON_2,i18NStr.FLKZ_DUEL_RANK_BUTTON_3})
        end
    else
        self.tabs:UpdateName({i18NStr.FLKZ_DUEL_RANK_BUTTON_2,i18NStr.FLKZ_DUEL_RANK_BUTTON_3})
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.emptyTxt.text = i18NStr.LOG_VIEW_CONTENT_EMPTY_TIPS
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self:UpdateTabName()
end

return M
