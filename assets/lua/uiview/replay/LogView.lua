--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/8/18 20:42:45
    Comment: 牌谱界面
]]
local UIListView = require "UIView/Common/UIListView"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local DOTween = csharp.DOTween
local M = class(UIViewBase)

local FilterType = {
    RenShu    = 1,
    ChangeChi = 2,
    WanFa     = 3,
    MoShi     = 4,
    JuShu     = 5,
    ShunWei   = 6,
    DaPai     = 7,
    Play      = 8,--台麻补充的
}


local rank_to_icon = {
    "log_mingci_1",
    "log_mingci_2",
    "log_mingci_3",
    "log_mingci_4"
}


local menus_config = {
    [1] = {
        name = "LOG_VIEW_TAB_NAME_1",
        gametype = EnumDefine.GamePlayType.All,
        class_type = 0,
        has_filter = true,
    },
    [2] = {
        name = "LOG_VIEW_TAB_NAME_2",
        gametype = EnumDefine.GamePlayType.Rank,
        class_type = 1,
        has_filter = true,
        gamePlayList = { EnumDefine.GamePlayType.Rank,EnumDefine.GamePlayType.TaiWanRank},
        gameModeList = nil,
        matchTypeList = nil
    }, 
    [3] = {
        name = "LOG_VIEW_TAB_NAME_6", --休闲场
        gametype = EnumDefine.GamePlayType.OneRoundFightLobby,
        class_type = 2,
        has_filter = true,
        gamePlayList = {
             EnumDefine.GamePlayType.Match,
             EnumDefine.GamePlayType.Seventeen,
             EnumDefine.GamePlayType.LeisureDirectiveWar,
             EnumDefine.GamePlayType.OneRoundFightLobby,
             EnumDefine.GamePlayType.DirectiveWar,
             EnumDefine.GamePlayType.LeisureQingYiSeTrial,
             EnumDefine.GamePlayType.BleedMahjong,
             EnumDefine.GamePlayType.LeisureTaiWan,
        },
        matchTypeList = {
            EnumDefine.GameOfficeType.OfficePerson,
            EnumDefine.GameOfficeType.OfficeTiming,
        }
    },
    [4] = {
        name = "LOG_VIEW_TAB_NAME_4",
        class_type = 3,
        has_filter = true,
        gamePlayList = {
            EnumDefine.GamePlayType.Friend,
        },
        gameModeList = nil,
        matchTypeList = nil
    },
    [5] = {
        name = "LOG_VIEW_TAB_NAME_8", --自建赛
        class_type = 4,
        has_filter = true,
        gamePlayList = {
            EnumDefine.GamePlayType.Match,
        },
        gameModeList = nil,
        matchTypeList = {EnumDefine.GameOfficeType.OfficeSelf},
    },

    [6] = {
        name = "LOG_VIEW_TAB_NAME_5",
        class_type = 5,
        has_filter = false
    },
    [7] = {
        name = "ai_study_review_tab",
        class_type = 6,
        has_filter = false,
    },
}

local CollectTypeIndex = 6
local AILogTypeIndex = 7

local get_class_type_by_idx = function(idx)
    return menus_config[idx].class_type,menus_config[idx].gamePlayList,menus_config[idx].gameModeList,menus_config[idx].matchTypeList
end

local get_menu_cofig_by_idx = function(idx)
    return menus_config[idx]
end

local get_time_desc = function(timestamp)
    return os.date("%Y/%m/%d",timestamp)
end

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    ---@type ReplayModel
    self.replayModel  = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.muenu_list_view =  SimpleListView.new(uiElemsBinder.menuContent, uiElemsBinder.menuItem, self.OnInitMenuItem, self.OnUpdateMenuItem, self)

    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.log_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitLogItem, self.OnUpdateLogItem, self)
    self.log_list_view:SetItemSizeFun(self.OnSetItemSize)
    self.log_list_view:AddDragLoad(self.OnDragLoad, nil, self.OnDragToEnd)

    self.orgin_filter_time = {} --时间筛选
    self.orgin_filter_data = {} --其他筛选

    self.filter_list_data = {}
    self.filter_list_view = SimpleListView.new(uiElemsBinder.filtercontent,uiElemsBinder.filterItem,self.OnInitFilterItem,self.OnUpdateFilterItem,self)
    self.select_tab_idx = 1
    self.show_aim = true
    self.is_bink_idx = nil
    self.cache_log_info = self.replayModel:GetCacheLogInfo()
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.expand_list = {} --展开的列表集合
    --初始化时间配置
    for k,v in pairs(menus_config or {}) do
        self.orgin_filter_time[k] = {}
    end
    self.uiElemsBinder.collectionNum.text = string.format("%s: %s/%s",i18NStr.LOG_VIEW_COLLECT_NAME,"-","-")
end

function M:OnShow(jumpIndex)
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.ViewLog)
    self.timerCDTable = TimerTable.new()
    if jumpIndex and type(jumpIndex) == "number" then
        self.select_tab_idx = jumpIndex
    end
    self.isNotCanClickWatchItem = false
    self.replayModel.readCollectBriefInfo() --牌谱收藏数量信息
    self.muenu_list_view:UpdateListData(menus_config)
    local bef_menu_info = self.replayModel:GetBefSelectMenuInfo()
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    if bef_menu_info then
        local time_cfg = self.orgin_filter_time[bef_menu_info.menu_idx]
        local jump_item_idx = bef_menu_info.item_idx or 1
        self.select_tab_idx = bef_menu_info.menu_idx
        time_cfg.select_start_time = bef_menu_info.startTime
        time_cfg.select_end_time = bef_menu_info.endTime
        self.is_filter = bef_menu_info.filter
        self.orgin_filter_data[bef_menu_info.menu_idx] = bef_menu_info.filter_cfg
        self.filter_list_data[bef_menu_info.menu_idx] = bef_menu_info.show_filter_cfg
        self.is_bink_idx = jump_item_idx
        self:InitBaseUIInfo()
        self:DoSelectMenuItem(true)
        --跳转
        self.filter_list_view:UpdateListData(bef_menu_info.show_filter_cfg or {})

        local arg_list = bef_menu_info.show_filter_cfg or {}
        if #arg_list > 0 then
            self.uiElemsBinder.filterLayout:SetActive(true)
        else
           self.uiElemsBinder.filterLayout:SetActive(false)
        end
        self.log_list_view:SetScrollOffset(bef_menu_info.offset)
    else
        self.replayModel:ResetPaiPuData()
        self:InitBaseUIInfo()
        self:DoSelectMenuItem()
    end
    self:OnCenterNumChange()
    self:RollText()
    CommonHelper.GameFlowLog("aciton_log_display")
 

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.search_bg, self.OnClickSearchBg)
    UITools.AddSelfClickHandle(self, uiElemsBinder.other_btn, self.OnClickOhterBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.centerClick, self.OnClickAiCoin)
    UITools.AddSelfClickHandle(self, uiElemsBinder.centerAddBtn, self.OnClickAiCoinAddBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.filterBtn, self.OnClickFilter)
    
    Event.AddSelfListener(self, NetEvt.readCollectBriefInfo, self.OnReadCollectBriefInfo)
    Event.AddSelfListener(self, NetEvt.readPaiPuList, self.OnReadPaiPuList)
    Event.AddSelfListener(self, NetEvt.readCollectRoom, self.OnReadCollectRoom)
    Event.AddSelfListener(self, NetEvt.readAILogData, self.OnReadAILogData)
    Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)
    Event.AddSelfListener(self, NetEvt.collectPaiPu, self.OnCollectPaiPu)
    Event.AddSelfListener(self, NetEvt.updateCollectInfo, self.OnUpdateCollectInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCenterNumChange)
    Event.AddSelfListener(self, NetEvt.specialBag, self.OnCenterNumChange)
    Event.AddSelfListener(self, NetEvt.cmd_ai_paipu_analysis_result, self.OnAIPaiPuAnalysisOverview)
    Event.AddSelfListener(self, NetEvt.paiPuShow,self.OnPaiPuShow)
    Event.AddSelfListener(self, InternalEvt.replay_analyze_enter, self.OnReplayAnalyzeEnter)
    Event.AddSelfListener(self, InternalEvt.refersh_paipu_list, self.OnRefershList)


end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.select_tab_idx = nil
    self.replayModel = nil
    self.orgin_filter_time = {}
    self.paipu_list_data = nil
    self.is_filter = false
    if self.timerCDTable ~= nil then
        self.timerCDTable:Clear()
        self.timerCDTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnAIPaiPuAnalysisOverview(data)

    if data and data.roomID then
        for i,v in pairs(self.paipu_list_data) do
            if v.roomID == data.roomID then
                v.isAiAnalysis = true
                for k,item in pairs(v.players  or {}) do
                    if data.starMap then
                        local star = data.starMap[tostring(item.userId)]
                        if star then
                            item.aiAnalysisStar = star
                        end
                    end
                end
                break
            end
        end
    end
    self.log_list_view:UpdateListData(self.paipu_list_data)
end

function M:OnPaiPuShow(data,req_data)
    --刷新数据
    local key = string.format("%s_%s",req_data.roomID,req_data.paiPuId)
    self.expand_list[key] = true
    self.log_list_view:UpdateListData(self.paipu_list_data)
end

function M:OnCenterNumChange()
    local aiLogCoinNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AiLogCoin)
    local AILogModel = GameModules.ModelMgr:GetModel(EModelType.AILogModel)
    self.uiElemsBinder.centerText.text = FormatUtil.FormatAmout7(aiLogCoinNum)
end

function M:OnReplayAnalyzeEnter(analyzeUserId)
    --进入牌桌
    if self.cache_log_info and analyzeUserId then
        self:OnClickCheckBtn(nil,self.cache_log_info,analyzeUserId)
    end
end

function M:OnClickAiCoin(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.AiLogCoin], pos)
end

function M:OnClickAiCoinAddBtn(go)
    UIHelper.ShowView(UIViewDef.AILogPop)
end

function M:OnClickFilter()
    --更新筛选数据
    local class_type = menus_config[self.select_tab_idx].class_type
    UIHelper.ShowView(UIViewDef.LogFilterData,class_type,self.orgin_filter_data[self.select_tab_idx],function (origin_list,show_list)
        self.orgin_filter_data[self.select_tab_idx] = origin_list
        self.filter_list_data[self.select_tab_idx] = show_list
        self.filter_list_view:UpdateListData(self.filter_list_data[self.select_tab_idx])
        if #show_list > 0 then
            self.uiElemsBinder.filterLayout:SetActive(true)
        else
            self.uiElemsBinder.filterLayout:SetActive(false)
        end
        --刷新数据
        self:DoSendFilterToNet(origin_list,class_type)
    end)
end

function M:DoSendFilterToNet(list,class_type,skip)

    self.is_filter = true
    local send_to_net = {
        playerCountList = nil,
        stageTypeList   = nil,
        roundList       = nil,
        rankList        = nil,
        gamePlayList    = nil,
        gameModeList    = nil,
        huSizeType      = nil
    }
    local has_dahuizhan = false
    for k,v in pairs(list or {}) do
         --人数
         if v.filter_type == FilterType.RenShu then
            if send_to_net.playerCountList == nil then
                send_to_net.playerCountList = {}
            end
            table.insert(send_to_net.playerCountList,v.val)
        end
        
        --场次
        if v.filter_type == FilterType.ChangeChi then
            if send_to_net.stageTypeList == nil then
                send_to_net.stageTypeList = {}
            end
            table.insert(send_to_net.stageTypeList,v.val)                
        end

        --局数
        if v.filter_type == FilterType.JuShu then
            if send_to_net.roundList == nil then
                send_to_net.roundList = {}
            end
            table.insert(send_to_net.roundList,v.val)
        end

        --顺位
        if v.filter_type == FilterType.ShunWei then
            if send_to_net.rankList == nil then
                send_to_net.rankList = {}
            end
            table.insert(send_to_net.rankList,v.val)
        end

        --玩法
        if v.filter_type == FilterType.WanFa then
            if send_to_net.gamePlayList == nil then
                send_to_net.gamePlayList = {}
            end
            if v.val == EnumDefine.GamePlayType.Match then
                has_dahuizhan = true
            end
            table.insert(send_to_net.gamePlayList,v.val)
        end
        --游戏模式
        if v.filter_type == FilterType.MoShi then
            if send_to_net.gameModeList == nil then
                send_to_net.gameModeList = {}
            end
            table.insert(send_to_net.gameModeList,v.val)
        end
        --大牌
        if v.filter_type == FilterType.DaPai then
            send_to_net.huSizeType = v.val
        end

        --台麻的玩法
        if v.filter_type == FilterType.Play and class_type == 1 then--PC
            if send_to_net.gamePlayList == nil then
                send_to_net.gamePlayList = {}
            end
            table.insert(send_to_net.gamePlayList,v.val)
        end
    end

    local _,gamePlayList,_,mlist = get_class_type_by_idx(self.select_tab_idx)
    local matchTypeList = mlist


    if class_type == 2 and send_to_net.gamePlayList == nil then
        --休闲场
        has_dahuizhan = true
        send_to_net.gamePlayList = gamePlayList
    end

    if class_type == 1 and send_to_net.gamePlayList == nil then
        --段位战
        send_to_net.gamePlayList = gamePlayList    
    end

    if class_type == 2 and (not has_dahuizhan) then
        matchTypeList = nil
    end

    if send_to_net.gamePlayList == nil then
        send_to_net.gamePlayList = menus_config[self.select_tab_idx].gamePlayList
    end

    local time_cfg = self.orgin_filter_time[self.select_tab_idx]
    --段位战筛选
    local params = {
        startTime       = time_cfg.select_start_time,
        endTime         = time_cfg.select_end_time,
        skip            = skip or 0,
        limit           = 20,
        matchType       = nil,
        stageTypeList   = send_to_net.stageTypeList,
        playerCountList = send_to_net.playerCountList,
        rankList        = send_to_net.rankList,
        roundList       = send_to_net.roundList,
        huSizeType      = send_to_net.huSizeType,
        gamePlayList    = send_to_net.gamePlayList,
        gameModeList    = send_to_net.gameModeList,
        matchTypeList   = matchTypeList,
        classType       = class_type,
        filter          = true
    }
    self.replayModel:readPaiPuList(params)
end


function M:OnClickClose()
    self.replayModel:SetBefSelectMenuInfo(nil)
    self:Close()
end

function M:OnInitFilterItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.removeBtn, self.OnClickFilterRemove, item_info)
end

function M:OnUpdateFilterItem(item_info, data)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.filterName.text = data.name
end

function M:OnClickFilterRemove(go,item_info)
    local idx = item_info.data_idx
    local remove_item = self.filter_list_data[self.select_tab_idx][idx]
    table.remove(self.filter_list_data[self.select_tab_idx],idx)
    self.filter_list_view:UpdateListData(self.filter_list_data[self.select_tab_idx])
    for idx,v in ipairs(self.orgin_filter_data[self.select_tab_idx] or {}) do
        if remove_item.filter_type == v.filter_type and remove_item.val == v.val then
            table.remove(self.orgin_filter_data[self.select_tab_idx],idx)
            break
        end
    end
    --请求刷新
    local class_type = get_class_type_by_idx(self.select_tab_idx)
    self:DoSendFilterToNet(self.orgin_filter_data[self.select_tab_idx],class_type,0)
    local uiElemsBinder = self.uiElemsBinder
    if #self.filter_list_data[self.select_tab_idx] > 0 then
        uiElemsBinder.filterLayout:SetActive(true)
    else
        uiElemsBinder.filterLayout:SetActive(false)
    end
end

function M:OnInitMenuItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.header)
    UITools.AddSelfClickHandle(self, elemsBinder.header, self.OnClickMenuItem, item_info)
end

function M:OnUpdateMenuItem(item_info, data)
    local data_idx = item_info.data_idx
    local elemsBinder = item_info.elemsBinder
    local is_select = data_idx == self.select_tab_idx
    local color_format = is_select and "<color=#274c75>%s</color>" or "<color=#ffffff>%s</color>"
    elemsBinder.name_txt.text = string.format(color_format,i18NStr[data.name])  
    elemsBinder.select:SetActive(is_select)
    --是否进行了偏移
    if self.is_cut_out then
        elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_1")
    else
        elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_0")
    end
    elemsBinder.select_img:SetNativeSize()
end

function M:OnClickMenuItem(go,item_info)

    local data_idx = item_info.data_idx
    if self.select_tab_idx == data_idx  then
        return 
    end
    --清空展开列表
    self.expand_list = {}
    self.select_tab_idx = data_idx 
    self.muenu_list_view:ReloadDatas()
    self.is_filter = false
    self:DoSelectMenuItem()
end

function M:DoSelectMenuItem(use_cache)
    local uiElemsBinder = self.uiElemsBinder
    local menus_cfg = menus_config[self.select_tab_idx]
    if menus_cfg.has_filter then
        uiElemsBinder.filterBtn:SetActive(true)
        --刷新筛选
        if self.filter_list_data[self.select_tab_idx] == nil then
            self.filter_list_data[self.select_tab_idx] = {}
        end

        if self.orgin_filter_data[self.select_tab_idx] == nil then
            self.orgin_filter_data[self.select_tab_idx] = {}
        end

        if #self.filter_list_data[self.select_tab_idx] <= 0 then
            uiElemsBinder.filterLayout:SetActive(false)
        else
            uiElemsBinder.filterLayout:SetActive(true)
        end
        self.filter_list_view:UpdateListData(self.filter_list_data[self.select_tab_idx])
    else
        uiElemsBinder.filterBtn:SetActive(false)
    end

    local time_cfg = self.orgin_filter_time[self.select_tab_idx]
    if time_cfg.select_start_time then
        self.is_filter = true
        uiElemsBinder.start_time_txt.text = get_time_desc(time_cfg.select_start_time)
        uiElemsBinder.end_time_txt.text = get_time_desc(time_cfg.select_end_time)
    else
        self:RestoreSelectTime()
    end

    if self.select_tab_idx == CollectTypeIndex then
        if use_cache then
            self:OnReadCollectRoom()
        else
            self.replayModel:readCollectRoom()
        end
    elseif self.select_tab_idx == AILogTypeIndex then
        if use_cache then
            self:OnReadAILogData()
        else
            self.replayModel:readAILogData(nil,nil,0,20)
        end
    else
         local class_type,gamePlayList,gameModeList,matchTypeList = get_class_type_by_idx(self.select_tab_idx)
         local filter_class = self.filter_list_data[self.select_tab_idx]
         if filter_class and #filter_class > 0 then
            --过滤的内容
            local paipu_list_data = self.replayModel:GetFilterPaiPuListData(class_type)
            if paipu_list_data ~= nil then
                self.is_filter = true
                self:UpdateSelectTabData(true)
            else
                --执行过滤操作
                local list = self.orgin_filter_data[self.select_tab_idx]
                self:DoSendFilterToNet(list,class_type)
            end
         else

            local paipu_list_data = self.replayModel:GetPaiPuListData(class_type)
            if paipu_list_data ~= nil then
                self:UpdateSelectTabData(true)
            else
                local params   = {
                    startTime     = 0,
                    endTime       = 0,
                    skip          = 0,
                    limit         = 20,
                    gamePlayList  = gamePlayList,
                    gameModeList  = gameModeList,
                    matchTypeList = matchTypeList,
                    classType     = class_type,
                }
                self.replayModel:readPaiPuList(params)
            end
         end
    end
end


function M:RollText()
    -- -跑马灯
    self:RefreshRollText();
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.trumpetRtf)
    local text_len = self.uiElemsBinder.trumpetRtf.rect.width
    local ac1 = self.uiElemsBinder.trumpetRtf.transform:DOLocalMoveX(-text_len - (292 / 2),2*10)
    ac1:SetEase(csharp.Ease.Linear)
    local ac2 = self.uiElemsBinder.trumpetRtf.transform:DOLocalMoveX(292,0)
    local seq = DOTween.Sequence()
    seq:SetId("roll_shop_text")
    seq:SetAutoKill(true)
    seq:Append(ac1)
    seq:Append(ac2)
    seq:SetLoops(-1)
end

function M:RefreshRollText( ... )
    self.uiElemsBinder.trumpetTxt.text = i18NStr.ai_study_review_broadcast
end


function M:InitBaseUIInfo()
    self.muenu_list_view:ReloadDatas()
    local uiElemsBinder = self.uiElemsBinder 

    local time_cfg = self.orgin_filter_time[self.select_tab_idx] or {}
    if time_cfg.select_start_time == nil or time_cfg.select_end_time == nil then
        self:RestoreSelectTime()
    else
        --开始时间结束时间
        uiElemsBinder.start_time_txt.text = get_time_desc(time_cfg.select_start_time)
        uiElemsBinder.end_time_txt.text = get_time_desc(time_cfg.select_end_time)
    end
end

function M:UpdateSelectTabData(resetScrollOffset)

    local class_type = get_class_type_by_idx(self.select_tab_idx)
    local paipu_list_data
    if self.is_filter then
        paipu_list_data = self.replayModel:GetFilterPaiPuListData(class_type)
    else
        paipu_list_data = self.replayModel:GetPaiPuListData(class_type)
    end

    self.paipu_list_data = paipu_list_data
    self.log_list_view:UpdateListData(paipu_list_data, resetScrollOffset)

    if self.paipu_list_data == nil then
        self.uiElemsBinder.empty_node:SetActive(true)
    else
        self.uiElemsBinder.empty_node:SetActive(#self.paipu_list_data <= 0)
    end
end

function M:UpdateAIPaipuSelectTabData(resetScrollOffset)
    local paipu_list_data
    if self.is_filter then
        paipu_list_data = self.replayModel:GetAILogFilterPaipuData()
    else
        paipu_list_data = self.replayModel:GetAILogPaipuData()
    end

    self.paipu_list_data = paipu_list_data
    self.log_list_view:UpdateListData(paipu_list_data, resetScrollOffset)

    if self.paipu_list_data == nil then
        self.uiElemsBinder.empty_node:SetActive(true)
    else
        self.uiElemsBinder.empty_node:SetActive(#self.paipu_list_data <= 0)
    end
end

function M:OnSetItemSize(item_data, data, data_idx)

    local key = string.format("%s_%s",data.roomID,data.paiPuId)
    if self.expand_list[key] then
        --展开
        if data.isCollect then
            item_data.cachedItemSize = 315 + 260 - ((4 -data.playerCount ) * 60)
        else
            item_data.cachedItemSize = 244 + 260 - ((4 -data.playerCount ) * 60)
        end
    else
        --未展开
        if data.isCollect then
            item_data.cachedItemSize = 315
        else
            item_data.cachedItemSize = 244
        end
    end

end

function M:OnDragLoad()
    --判断是否还有消息未请求完成
    local time_cfg = self.orgin_filter_time[self.select_tab_idx]
    local class_type,gamePlayList,gameModeList,matchTypeList = get_class_type_by_idx(self.select_tab_idx)
    if not self.replayModel:IsLoadPaiPuOver(class_type) and self.select_tab_idx ~= CollectTypeIndex and self.select_tab_idx ~= AILogTypeIndex then
        if not self.is_filter then
            local paipu_list_data = self.replayModel:GetPaiPuListData(class_type)
            local params = {
                startTime     = 0,
                endTime       = 0,
                skip          = #paipu_list_data,
                limit         = 20,
                classType     = class_type,
                gamePlayList  = gamePlayList,
                gameModeList  = gameModeList,
                matchTypeList = matchTypeList,
            }
            self.replayModel:readPaiPuList(params)
        else
            local paipu_list_data = self.replayModel:GetFilterPaiPuListData(class_type)
            local args = self.orgin_filter_data[self.select_tab_idx]
            self:DoSendFilterToNet(args,class_type,#paipu_list_data)
        end
    elseif self.select_tab_idx == AILogTypeIndex and not self.replayModel:GetAIPaiPuOver() then
        if not self.is_filter then
            local paipu_list_data = self.replayModel:GetAILogPaipuData()
            local params = {
                startTime    = 0,
                endTime      = 0,
                skip         = #paipu_list_data,
                limit        = 20,
                isAiAnalysis = true,
                classType = class_type,
            }
            self.replayModel:readPaiPuList(params)
        else
            local paipu_list_data = self.replayModel:GetAILogFilterPaipuData()
            local params = {
                startTime    = time_cfg.select_start_time,
                endTime      = time_cfg.select_end_time,
                skip         = #paipu_list_data,
                limit        = 20,
                isSelf       = false,
                isAiAnalysis = true,
                classType    = class_type,
            }
            self.replayModel:readPaiPuList(params)
        end
    end
    self.uiElemsBinder.dropRefresh:SetActive(false)
end

function M:OnDragToEnd()
    local class_type = get_class_type_by_idx(self.select_tab_idx)
    if not self.replayModel:IsLoadPaiPuOver(class_type) and not self.is_filter and self.select_tab_idx ~= CollectTypeIndex and self.select_tab_idx ~= AILogTypeIndex then
        self.uiElemsBinder.dropRefresh:SetActive(true)
    elseif self.select_tab_idx == AILogTypeIndex and not self.replayModel:GetAIPaiPuOver() then
        self.uiElemsBinder.dropRefresh:SetActive(true)
    end
end

function M:GetListOffset()
    local offset = self.log_list_view:GetScrollOffset()
    return offset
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
    UITools.AddSelfClickHandleSafe(self, elemsBinder.ai_btn, self.OnClickAIBtn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.check_btn, self.OnClickCheckBtn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.write_btn, self.OnClickWriteBtn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.expandBtn, self.OnClickInfoExpand, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickInfoClose, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.baseBtn, self.OnClickInfoExpand, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.infoBtn, self.OnClickInfoClose, item_info)
    return item_info
end

function M:OnUpdateLogItem(item_info, data, data_idx)

    item_info.data = data
    item_info.data_idx = data_idx
    local elemsBinder = item_info.elemsBinder
    elemsBinder.time_txt.text = DateUtil.FormatServerTime(data.endTime)

    if data_idx <= 5 and self.show_aim then
        elemsBinder.itemAnim.enabled = true
        elemsBinder.itemAnim.gameObject:SetActive(true)
       
        elemsBinder.itemAnim:Update(-0.01 * data_idx)
        if data_idx >= 5 or data_idx >= #self.paipu_list_data then
           self.show_aim = false
        end
   else
        elemsBinder.itemAnim.enabled = false
        elemsBinder.itemAnim.gameObject:SetActive(true)
        elemsBinder.itemAnim:Update(1)
   end

   if self.is_bink_idx and self.is_bink_idx == data_idx then
      elemsBinder.bG_Mask:SetActive(true)
      self.is_bink_idx = nil
   else
      elemsBinder.bG_Mask:SetActive(false)
   end

    local isShowAIBtn = self:IsShowAIBtn(data)
    elemsBinder.ai_btn:SetActive(isShowAIBtn)
    local game_name = self:GetLogGameName(data)
    elemsBinder.stage_txt.text = game_name
    local info_list = {} 
    local is_hide_name = (self.select_tab_idx == CollectTypeIndex) and FunctionUtil.IsLuaNil(data.paiPuId)
    local has_yi_man = false
    for _, player_data in ipairs(data.players) do
        elemsBinder.nodes[_]:SetActive(true)
        local binder = elemsBinder.player_binders[_]
        local is_my = player_data.userId == self.my_user_id
        binder.myNode:SetActive(is_my)
        binder.ohterNode:SetActive(not is_my)
        local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("LogNew", rank_to_icon[_])
        binder.rank.sprite = spr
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

        --星星
        if player_data.aiAnalysisStar > -1 then
            if is_my then
                binder.recNodes[1]:SetActive(true)
                binder.recNodes[2]:SetActive(false)
                binder.recTxts[1].text = player_data.aiAnalysisStar / 2
            else
                binder.recNodes[1]:SetActive(false)
                binder.recNodes[2]:SetActive(true)
                binder.recTxts[2].text = player_data.aiAnalysisStar / 2
            end
        else
            binder.recNodes[1]:SetActive(false)
            binder.recNodes[2]:SetActive(false)
        end

        for __, nameGo in ipairs(binder.namesGo) do
            local binder = CommonHelper.GetUIElemBinder(nameGo)
            --防止超出
            local title_str = csharp.Util.GetLimitText(binder.nameTxt, name_str, 150, "...")
            name_str = title_str
            UIHelper.SetCommNameTagShow(nameGo,self.uiResLoaderCmptCache,title_str,player_data.userTag,EnumDefine.NameTagLayoutType.Left)
        end
        --役满
        local cur_is_yi_man = player_data.isExistYiMan
        if has_yi_man == false then
            has_yi_man = cur_is_yi_man
        end

        local point = ""
        local point_ex = ""
        for __, score_txt in ipairs(binder.scores) do
            local normal_color = is_my and "<color=#ffffff>%s</color>" or "<color=#385e89>%s</color>"
            local point_color = cur_is_yi_man and "<color=#f65a98>%s</color>" or normal_color
            local point_color2 = cur_is_yi_man and "<color=#ef5c97>%s</color>" or normal_color
            if cur_is_yi_man then
                point_color = is_my and "<color=#ff9cc4>%s</color>" or point_color
            end
            point =  string.format(point_color,player_data.points)
            point_ex =string.format(point_color2,player_data.points)
            score_txt.text = point
        end
        
        local info_item = {aiAnalysisStar = player_data.aiAnalysisStar,userId = player_data.userId, gamePlay = data.gamePlay, name = name_str, is_my = is_my,spr = spr,point = point_ex,newStageLevel = player_data.newStageLevel,changeStagePt = player_data.changeStagePt}
        table.insert(info_list,info_item)
    end
    --是否存在役满
    elemsBinder.yiMan:SetActive(has_yi_man)
    elemsBinder.yiManTxt.text = i18NStr.PERSONAL_RENEWAL_HANDS_5

    --是否是AI牌谱
    elemsBinder.aILogFlag:SetActive(data.isAiAnalysis)
    elemsBinder.aILogTxt.text = i18NStr.ai_study_review_tab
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
    --展开
    local key = string.format("%s_%s",data.roomID,data.paiPuId)
    local is_expand = self.expand_list[key] 
    local info_data = self.replayModel:GetGameInfo(data.roomID,data.paiPuId)
    self:DoExpand(elemsBinder,info_data,info_list,is_expand,data.playerCount)

    if data.gameMode == EnumDefine.GameModeType.TaiWan then
        elemsBinder.closeBtn:SetActive(false)
        elemsBinder.infoBtn:SetActive(false)
        elemsBinder.expandBtn:SetActive(false)
        elemsBinder.baseBtn:SetActive(false)
    end
end


function M:GetLogGameName(data)
    --contest_type ：比赛类型 ,0 其他，1 休闲场 2友人战 3,，自设赛
    local gamePlay    = data.gamePlay
    local playerCount = data.playerCount
    local round       = data.round
    local gameModel   = data.gameMode
    local gameName    = ""
    local stageType   = data.stageType
    local matchType   = data.matchType
    local isEnglish   = LocalizationUtil.GetLanguage() == LanguageType.English
    local fixSpace    = isEnglish and " " or ""
    local countName   = FormatUtil.Trim(i18NStr["MATCHING_VIEW_PLYAER_" .. playerCount] or "")
    local roundName   = FormatUtil.Trim(i18NStr["MATCHING_VIEW_ROUND_" .. round] or "")
    local stageName   = FormatUtil.Trim(i18NStr["MATCHING_VIEW_STATE_TYPE_" .. data.stageType] or "")


    local fm_style1 = "%s-%s-%s"
    local fm_style2 = "%s-%s (%s)"
    local fm_style3 = "%s-%s"
    local fm_style4 = "%s-%s%s-%s"
    local fm_style5 =  "%s-%s-%s (%s)"

    if isEnglish then
        fm_style1 = "%s - %s - %s"
        fm_style2 = "%s - %s (%s)"
        fm_style3 = "%s - %s"
        fm_style4 = "%s - %s %s - %s"
        fm_style5 = "%s - %s - %s (%s)"
    end
    --------------------------------------隐牌战------------------------------------------
    if gamePlay == EnumDefine.GamePlayType.HiddenWar then
        gameName = string.format(fm_style1,i18NStr.RANK_3Players2,i18NStr.Tiles_12_name,i18NStr.TOURNAMENT_CREATE_ROUND_2)     
        return gameName
    end
    
    --------------------------------------16张段位战------------------------------------------
    if gamePlay == EnumDefine.GamePlayType.TaiWanRank then
        gameName = string.format(fm_style2,countName, i18NStr.TAI_MAHJONG_NAME, i18NStr.LOG_VIEW_TAB_NAME_2)     
        return gameName
    end

    --------------------------------------段位战------------------------------------------
    if gamePlay == EnumDefine.GamePlayType.Rank then
        gameName = string.format(fm_style1,countName, stageName, roundName)     
        return gameName
    end

    --------------------------------------友人房------------------------------------------
    if gamePlay == EnumDefine.GamePlayType.Friend then
        if gameModel == EnumDefine.GameModeType.DirectiveWar then
            gameName = string.format(fm_style2,countName,i18NStr.Casual_Game_Command_Top_Left_Title,i18NStr.TOURNAMENT_NAME_6)
        elseif gameModel == EnumDefine.GameModeType.QingYiSeTrial then
            gameName = string.format(fm_style2,countName,i18NStr.PLAY_NAME_5,i18NStr.TOURNAMENT_NAME_6)
        elseif gameModel == EnumDefine.GameModeType.Seventeen then
            gameName = string.format(fm_style2,countName,i18NStr.Casual_Game_Seventeen_Steps,i18NStr.TOURNAMENT_NAME_6)
        
        elseif gameModel == EnumDefine.GameModeType.TaiWan then
            gameName = string.format(fm_style2,countName,i18NStr.PLAY_NAME_7,i18NStr.TOURNAMENT_NAME_6)
        else
            gameName = string.format(fm_style2,countName,roundName,i18NStr.TOURNAMENT_NAME_6)
        end
        return gameName
    end

    --------------------------------------自设赛------------------------------------------
    if matchType == EnumDefine.MatchType.SelfBuild then
        if gameModel == EnumDefine.GameModeType.QingYiSeTrial then
            gameName = string.format(fm_style2,countName,i18NStr.PLAY_NAME_5,i18NStr.TOURNAMENT_NAME_1)
        else
            gameName = string.format(fm_style2,countName,roundName,i18NStr.TOURNAMENT_NAME_1)
        end
        return gameName
    end
    --------------------------------------休闲场------------------------------------------
    --休闲场 大奖赛
    if gamePlay == EnumDefine.GamePlayType.Match then

        if matchType == EnumDefine.MatchType.Full then
            gameName= string.format(fm_style2,countName, roundName,i18NStr.TOURNAMENT_NAME_2)
            return gameName
        end

        if matchType == EnumDefine.MatchType.GrandPrix then
            if data.matchStage == data.stageNum then--决赛
                gameName = i18NStr.GRAND_PRIX_SCHEDULE_STATE_3
            elseif data.matchStage == data.stageNum - 1 then--半决赛
                gameName = i18NStr.GRAND_PRIX_SCHEDULE_STATE_2
            else
                gameName = string.format(i18NStr.GRAND_PRIX_SCHEDULE_STATE_1,data.matchStage)
            end
        else
            gameName= string.format(fm_style3,countName, roundName)
        end
        return gameName
    end

    --休闲场 一局战
    if gamePlay == EnumDefine.GamePlayType.OneRoundFight or data.gamePlay == EnumDefine.GamePlayType.OneRoundFightLobby then
        local title_name = string.format(fm_style3,countName,roundName)
        if data.signItemID ~= nil and data.signItemID ~= 0 then
            if data.signItemID == EnumDefine.ItemID.OwlCoin then
                gameName= title_name..fixSpace.."("..i18NStr.ONE_ROUND_COIN_ENTRANCE..")"
            elseif data.signItemID == EnumDefine.ItemID.FangCoupon then
                gameName = title_name..fixSpace.."("..i18NStr.ONE_ROUND_VOUCHER_ENTRANCE..")"
            end
            return gameName
        end    

        gameName = string.format(fm_style2,countName,i18NStr.ONE_ROUND_ENTRANCE,i18NStr.LOG_VIEW_TAB_NAME_6)
        return gameName
    end

    --休闲场 指令战
    if gamePlay == EnumDefine.GamePlayType.LeisureDirectiveWar or gamePlay == EnumDefine.GamePlayType.DirectiveWar then
        gameName = string.format(fm_style2,countName,i18NStr.PLAY_NAME_6,i18NStr.LOG_VIEW_TAB_NAME_6)
        return gameName
    end

    --休闲场 清一色试炼
    if gamePlay == EnumDefine.GamePlayType.LeisureQingYiSeTrial then
        gameName = string.format(fm_style2,countName,i18NStr.PLAY_NAME_5,i18NStr.LOG_VIEW_TAB_NAME_6)    
        return gameName
    end

    --休闲场 16张
    if gamePlay == EnumDefine.GamePlayType.LeisureTaiWan then
        gameName = string.format(fm_style2,countName,i18NStr.TAI_MAHJONG_NAME,i18NStr.LOG_VIEW_TAB_NAME_6)
        return gameName
    end

    -- 休闲场 17步
    if gamePlay == EnumDefine.GamePlayType.Seventeen then
        gameName = string.format(fm_style2,countName,i18NStr.Casual_Game_Seventeen_Steps,i18NStr.LOG_VIEW_TAB_NAME_6)
        return gameName
    end

    --------------------------------------练习场------------------------------------------
    if gamePlay == EnumDefine.GamePlayType.MahjongStudy then
        local count = i18NStr["MATCHING_VIEW_PLYAER_"..data.playerCount]
        local diff_level = {
            [1] = i18NStr.ai_study_academy_training_easy,
            [2] = i18NStr.ai_study_academy_training_normal,
            [3] = i18NStr.ai_study_academy_training_hard
        }

        local diff = diff_level[data.practiceLevel]
        local game_name = i18NStr.ai_study_academy_training
        local round_name = i18NStr["RULE_ROUND_" .. data.round]
        gameName = string.format(fm_style4,count,round_name,game_name,diff)
        return gameName
    end

    --------------------------------------悠悠麻将------------------------------------------
    if data.gamePlay == EnumDefine.GamePlayType.YouYou then
        local playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount]
        local game_name = i18NStr.CHILL_MAHJONG_PLAY_MODE or ""
        local round_name = i18NStr["RULE_ROUND_" .. data.round]
        gameName = string.format(fm_style1,playerCountName,round_name,game_name) 
        return gameName
    end
    
    ----血流玩法
    if gamePlay == EnumDefine.GamePlayType.BleedMahjong then
        local playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount]
        local roundset = {
            [1] = i18NStr.TOURNAMENT_CREATE_ROUND_2,
            [2] = i18NStr.TOURNAMENT_CREATE_ROUND_1,
            [3] = i18NStr.TOURNAMENT_CREATE_ROUND_3,
        }
        local roundName  = roundset[data.round]
        gameName = string.format(fm_style5,playerCountName,i18NStr.Casual_Game_Fury_Waves,roundName,i18NStr.LOG_VIEW_TAB_NAME_6) 
        return gameName
    end

    ----------------------------------------其他--------------------------------------------
    --AI训练场
    if gamePlay == EnumDefine.GamePlayType.AIChallenge then
        gameName = i18NStr["ai_study_challenge"]
        return gameName
    end

    return "??"
end


function M:IsShowAIBtn(data)
    local isShowAILogBtn = false
    if data.isCanAiAnalysis then
        isShowAILogBtn = true
    end
    return isShowAILogBtn
end

function M:GetPaiPuID(data)
    if data.paiPuId == nil or data.paiPuId == "" then
        return data.paiPuNotId
    end
    return data.paiPuId
end

function M:OnClickCollectBtn(go, item_info)
    local data = item_info.data
    log("the back data is %s",TableUtil.ToString(data))
    
    UIHelper.ShowView(UIViewDef.CollectLog, self:GetPaiPuID(item_info.data))
end

function M:OnClickUnCollectBtn(go, item_info)
    UIHelper.ShowView(UIViewDef.CancleCollectLog, self:GetPaiPuID(item_info.data))
end

function M:OnClickAIBtn(go, item_info)
    local data = item_info.data
    if data and data.gamePlay == EnumDefine.GamePlayType.AIChallenge then
        CommonHelper.GameFlowLog("activity_aichallenge_log_click")
    end
    self.aichange_log_info = TableUtil.CloneTable(item_info.data)
    self.cache_log_info = TableUtil.CloneTable(item_info)
    self.replayModel:SetCacheLogInfo(self.cache_log_info)
    UIHelper.ShowView(UIViewDef.AILogCheck, item_info.data.roomID)
end

function M:OnClickShareBtn(go, item_info)
    --携带座次信息
    local add_suffix = ""
    for k,v in pairs(item_info.data.players) do
        if v.userId == self.my_user_id and v.initWindSite then
            add_suffix = string.format("@%s",tostring(v.initWindSite))
            break
        end
    end
    local url_1 = item_info.data.paiPuId
    if url_1 ~= nil and url_1 ~= "" then
        url_1 = url_1..add_suffix
    end
    local url_2 = item_info.data.paiPuNotId
    if url_2 ~= nil and url_2 ~= "" then
        url_2 = url_2..add_suffix
    end
    UIHelper.ShowView(UIViewDef.ShareLog,url_1,url_2)
end

function M:OnClickCheckBtn(go, item_info,analyze_user_id)

    local data = item_info.data
    if self.isNotCanClickWatchItem then
        return
    end
    self.isNotCanClickWatchItem = true
    self.timerCDTable:Append(function()
        self.isNotCanClickWatchItem = false
    end,1,1)


    local params = {
        game_play    = data.gamePlay,
        round_type   = data.round,
        player_count = #data.players,
        stage_type   = data.stageType,
    }
    CommonHelper.GameLogEvent(EnumDefine.LogEventID.ViewGameLogEVD,params)
    self.replayModel:getRoomData(false, self:GetPaiPuID(item_info.data),nil,analyze_user_id)
    self.replayModel:SetViewPaiPuData(item_info.data)

    local time_cfg = self.orgin_filter_time[self.select_tab_idx]
    --得缓存一份数据，下次回到界面重置一次
    local offset = self:GetListOffset()
    local bef_data = {
        menu_idx = self.select_tab_idx,
        item_idx = item_info.data_idx,
        startTime = time_cfg.select_start_time,
        endTime = time_cfg.select_end_time,
        filter  = self.is_filter,
        filter_cfg = self.orgin_filter_data[self.select_tab_idx],
        show_filter_cfg = self.filter_list_data[self.select_tab_idx],
        offset = offset
    }
    self.replayModel:SetBefSelectMenuInfo(bef_data)
    CommonHelper.GameFlowLog("aciton_log_click")
end

function M:OnClickWriteBtn(go, item_info)
    --修改牌谱备注
    local id = item_info.data.paiPuId
    if id == nil or id == "" then
        id = item_info.data.paiPuNotId
    end
    UIHelper.ShowView(UIViewDef.CollectLog, id, true,nil,item_info.data.remark)
end

function M:OnClickInfoExpand(go,item_info)
    local data = item_info.data
    local elemsBinder = item_info.elemsBinder
    local key = string.format("%s_%s",data.roomID,data.paiPuId)
    local info_data = self.replayModel:GetGameInfo(data.roomID,data.paiPuId)
    if info_data then
        self.expand_list[key] = true
        self.log_list_view:UpdateListData(self.paipu_list_data)
    else
        self.replayModel:paiPuShow(data.roomID,data.paiPuId)
    end
end

function M:OnClickInfoClose(go,item_info)
    local data = item_info.data
    local elemsBinder = item_info.elemsBinder
    local key = string.format("%s_%s",data.roomID,data.paiPuId)
    self.expand_list[key] = false
    self.log_list_view:UpdateListData(self.paipu_list_data)
end

function M:DoExpand(elemsBinder,info_data,info_list,flag,player_count)
    if flag == nil then
        flag = false
    end

    elemsBinder.expandBtn:SetActive(not flag)
    elemsBinder.closeBtn:SetActive(flag)
    elemsBinder.infoNode:SetActive(flag)
    elemsBinder.baseNode:SetActive(not flag)
    local btnPos = Vector3.New(0,-30,0)
    local arrowPos = Vector3.New(-755,-74,0)
    local remarkPos = Vector3.New(0,-270,0)
    local layoutPos = Vector3.New(573,50,0)
    local layoutScale = Vector3.New(0.8,0.8,0.8)


    if flag then
        --展开
        local offset = (4 - player_count) * 60 + 1
        btnPos = Vector3.New(0,-284 + offset,0)
        arrowPos = Vector3.New(-755,-334 + offset + 2,0)
        remarkPos = Vector3.New(0,-530 + offset,0)
        elemsBinder.infoBg.sizeDelta = Vector3.New(1470,481 -offset,0 )
        elemsBinder.btBgNode.anchoredPosition = Vector3.New(-505,-203 + offset,0)
        layoutPos = Vector3.New(312,-26,0)
        layoutScale = Vector3.New(1,1,1)
    end

    if flag then
        --展开
        local _infos = info_data.usersInfo
        local has_change = true
        local player_info_datas = {}
        local first_id = info_list[1].userId 

        for k,v in pairs(_infos or {}) do
            player_info_datas[v.userId] = v
        end
        if info_list[1] and info_list[1].changeStagePt <= 0 then
            has_change = false
        end
        

        --PT显示修改(复杂**)
        for idx,go in pairs(elemsBinder.infos or {}) do
            if player_count >= idx then
                go:SetActive(true)
                local base_data = info_list[idx]
                local user_data = player_info_datas[base_data.userId]
                local ele = CommonHelper.GetUIElemBinder(go)
                ele.emptyState:SetActive(false)
                ele.commRankIconStar:SetActive(false)

                if base_data.gamePlay == EnumDefine.GamePlayType.Rank then
                    if has_change == false then
                        ele.ptVal.gameObject:SetActive(false)
                        elemsBinder.pTName.text = i18NStr.LOG_MAIN_DETAIL_TITLE_3
                    else
                        elemsBinder.pTName.text = i18NStr.LOG_MAIN_DETAIL_TITLE_1
                        if base_data.changeStagePt >= 0 then
                            ele.ptVal.text ="+"..base_data.changeStagePt
                        else
                            ele.ptVal.text = base_data.changeStagePt
                        end
                        ele.ptVal.gameObject:SetActive(true)
                    end

                    if base_data.newStageLevel then
                        ele.commRankIconStar:SetActive(true)
                        UIHelper.LoadMiniRankedIcon(ele.commRankIconStar,base_data.newStageLevel, player_count,self.uiResLoaderCmptCache)
                    else
                        ele.emptyState:SetActive(true)
                    end
                else
                    if player_count == 2 then
                        ele.ptVal.gameObject:SetActive(false)
                        ele.emptyState:SetActive(true)
                        elemsBinder.pTName.text = i18NStr.LOG_MAIN_DETAIL_TITLE_3
                    else
                        if base_data.newStageLevel then
                            ele.commRankIconStar:SetActive(true)
                            UIHelper.LoadMiniRankedIcon(ele.commRankIconStar,base_data.newStageLevel, player_count,self.uiResLoaderCmptCache)
                        else
                            ele.emptyState:SetActive(true)
                        end
                        ele.ptVal.gameObject:SetActive(false)
                        elemsBinder.pTName.text = i18NStr.LOG_MAIN_DETAIL_TITLE_3
                    end    
                end

                ele.nameVal.text = base_data.name
                ele.pointVal.text = base_data.point
                ele.lizhiVal.text = user_data.liZhiCount
                ele.tingVal.text = user_data.tingCount
                ele.rongHeVal.text = user_data.ChiHuCount
                ele.ziMoVal.text = user_data.ZiMoCount
                ele.chongVal.text = user_data.chongCount
                --这样子ok
                if base_data.aiAnalysisStar and base_data.aiAnalysisStar > -1 then 
                    ele.recNode:SetActive(true)
                    ele.recVal.text =  base_data.aiAnalysisStar / 2
                else
                    ele.recNode:SetActive(false)
                end
                ele.bg:SetActive(base_data.is_my)
            else
                go:SetActive(false)
            end
        end
        elemsBinder.totalName.text = string.format(i18NStr.LOG_MAIN_DETAIL_TITLE_6,info_data.gameCount)
        elemsBinder.liuJuName.text = string.format(i18NStr.LOG_MAIN_DETAIL_TITLE_7,info_data.liuJuCount)
    end

    elemsBinder.btnNode.anchoredPosition = btnPos
    elemsBinder.arrowNode.anchoredPosition = arrowPos
    elemsBinder.remarkNode.anchoredPosition = remarkPos
    elemsBinder.btnLayoutRtf.localPosition = layoutPos
    elemsBinder.btnLayoutRtf.localScale = layoutScale
end

function M:OnClickSearchBg()
    --当前时间前后2年, 最小时间2021/7/1
    local cur_date = os.date("*t", os.time())
    local start_date = {year = 2021, month = 1}
    local end_date = {year = cur_date.year, month = cur_date.month}

    local time_cfg  = self.orgin_filter_time[self.select_tab_idx]
    UIHelper.ShowView(UIViewDef.SelectDate, function(select_start_date, select_end_date)

        if select_start_date and select_end_date then
            local uiElemsBinder = self.uiElemsBinder
            uiElemsBinder.start_time_txt.text = DateUtil.FormatDate(select_start_date)
            uiElemsBinder.end_time_txt.text = DateUtil.FormatDate(select_end_date)
            select_start_date.hour = 0
            select_start_date.min = 0
            select_start_date.sec = 0

            select_end_date.hour = 23
            select_end_date.min = 59
            select_end_date.sec = 59

            --请求服务器
            time_cfg.select_start_time = os.time(select_start_date)
            time_cfg.select_end_time = os.time(select_end_date)
            self:DoSearch()
        else
            time_cfg.select_start_time = nil
            time_cfg.select_end_time = nil
            self:RestoreSelectTime()
            self:DoSearch()
        end


    end, start_date, cur_date,time_cfg.select_start_time,time_cfg.select_end_time)
end

function M:DoSearch()
    local class_type,gamePlayList,gameModeList,matchTypeList= get_class_type_by_idx(self.select_tab_idx)
    local time_cfg = self.orgin_filter_time[self.select_tab_idx]

    --根据日期筛选
    if self.select_tab_idx == CollectTypeIndex then
        --直接本地篩選
        local filter_list_data = {}
        for _, paipu_data in ipairs(self.paipu_list_data) do
            if paipu_data.endTime >= time_cfg.select_start_time and paipu_data.endTime <= time_cfg.select_end_time then
                table.insert(filter_list_data, paipu_data)
            end
        end
        self.paipu_list_data = filter_list_data
        self.log_list_view:UpdateListData(filter_list_data, true)
        self.uiElemsBinder.empty_node:SetActive(#filter_list_data <= 0)
    elseif self.select_tab_idx == AILogTypeIndex then

        local params = {
            startTime    = time_cfg.select_start_time,
            endTime      = time_cfg.select_end_time,
            skip         = 0,
            limit        = 20,
            isSelf       = false,
            isAiAnalysis = true,
            filter       = true,
            classType    = class_type,
        }
        self.replayModel:readPaiPuList(params)
    else
        self:DoSendFilterToNet(self.orgin_filter_data[self.select_tab_idx],class_type,0)
    end
end

function M:OnClickOhterBtn()
    UIHelper.ShowView(UIViewDef.InputLog)
end

function M:OnReadCollectBriefInfo(data,req_data)
    local base_log_data = self.replayModel:GetLogCollectionInfo()
    if base_log_data then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.collectionNum.text = string.format("%s: %s/%s",i18NStr.LOG_VIEW_COLLECT_NAME,base_log_data.curNum,base_log_data.maxNum)
    end
end

function M:OnReadPaiPuList(data, req_data)

    if req_data and req_data.skip == 0 then
        self.expand_list = {}
    end
    self.is_filter = req_data.filter 
    if req_data.filter and req_data.skip == 0 then
        self:UpdateSelectTabData(true)
    elseif req_data.skip == 0 then
        self:UpdateSelectTabData(true)
    else
        self:UpdateSelectTabData(false)
    end
end

function M:OnReadCollectRoom()
    local paipu_list_data = self.replayModel:GetCollectListData()
    self.paipu_list_data = paipu_list_data
    self.log_list_view:UpdateListData(paipu_list_data,true)
    self.uiElemsBinder.empty_node:SetActive(#paipu_list_data <= 0)
end

function M:OnReadAILogData(data, req_data)
    if req_data == nil then
        self:UpdateAIPaipuSelectTabData(false)
        return
    end
    if req_data.startTime ~= nil and  req_data.startTime ~= 0 then
        self.is_filter = true
        self:UpdateAIPaipuSelectTabData(false)
    elseif req_data.skip == 0 then
        self.is_filter = false
        self:UpdateAIPaipuSelectTabData(true)
    else
        self.is_filter = false
        self:UpdateAIPaipuSelectTabData(false)
    end
end

function M:OnGetRoomData(data, req_data)
    local replayModel = self.replayModel
    if req_data.isObserve then
        --观战
        logError("OnGetRoomData req_data = %s", TableUtil.ToString(req_data))
    else
        --牌谱
        replayModel:SetIsWatching(false)
        local cur_room_data = replayModel:GetCurRoomData()
        cur_room_data.options.viewDef = UIViewDef.Log
        --如果有分析对象，以分析对象为主视角
        local analyze_user_id = req_data.analyze_user_id
        GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options,analyze_user_id)
    end
end

function M:OnCollectPaiPu(refresh_data)
    if refresh_data.isCancel then
        --取消收藏
        if self.select_tab_idx == CollectTypeIndex then
            self.log_list_view:UpdateListData(self.paipu_list_data)
            self.uiElemsBinder.empty_node:SetActive(#self.paipu_list_data <= 0)
        else
            self:OnUpdateCollectInfo(refresh_data)
        end
        self.log_list_view:ScrollTo(1)
    else
        self:OnUpdateCollectInfo(refresh_data)
    end
    self:OnReadCollectBriefInfo()
end

function M:OnUpdateCollectInfo(refresh_data)
    self.log_list_view:UpdateListData(self.paipu_list_data)
end

function M:OnRefershList(refresh_data)

end

function M:RestoreSelectTime()
    local uiElemsBinder = self.uiElemsBinder
    local time_cfg = self.orgin_filter_time[self.select_tab_idx]
    if time_cfg.select_start_time == nil then
        uiElemsBinder.start_time_txt.text = i18NStr.LOG_VIEW_START_TIME
        uiElemsBinder.end_time_txt.text = i18NStr.LOG_VIEW_END_TIME
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    self:RestoreSelectTime()
    uiElemsBinder.other_log_txt.text = i18NStr.LOG_VIEW_OTHER_LOG_NAME
    uiElemsBinder.empty_txt.text = i18NStr.LOG_VIEW_CONTENT_EMPTY_TIPS
    uiElemsBinder.title.text = i18NStr.TOURNAMENT_BUILD_TAB_3

    --刷新信息
    local logItemEle = CommonHelper.GetUIElemBinder(uiElemsBinder.item)
    logItemEle.playerName.text = i18NStr.REPLAY_VIEW_HIDE_NAME
    logItemEle.pointName.text  = i18NStr.LOG_MAIN_DETAIL_TITLE_2
    logItemEle.lizhiName.text  = i18NStr.ai_study_overview_title1_table_riichi
    logItemEle.tingName.text   = i18NStr.ai_study_overview_title1_table_tenpai
    logItemEle.rongHeName.text = i18NStr.GAME_COMMON_HU_NAME_2
    logItemEle.ziMoName.text   = i18NStr.GAME_COMMON_HU_NAME_1
    logItemEle.chongName.text  = i18NStr.LOG_MAIN_DETAIL_TITLE_5
end

return M
