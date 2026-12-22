--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/17 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable = require "Common/TimerTable"
local AttrStatusToolbar = require "UIView/MiniGame/Simulated/AttrStatusToolbar"
local M = class(UIViewBase)
local EventType = {}
local GameStage = {}
local act_bgm_music = "mini_game_main"
local act_bgm_music2 = "magic_realm_bgm"
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.magicRealmModel = GameModules.ModelMgr:GetModel(EModelType.MagicRealmModel)
    self.simulatedModel = GameModules.ModelMgr:GetModel(EModelType.SimulatedModel)
    self.story_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.storyItem, self.OnInitStoryItem, self.OnUpdateStoryItem, self)
    self.attrStatusToolbar = AttrStatusToolbar.new(uiElemsBinder.attrBar,self)
    self.is_printing_text = false
    self.print_text_cor = nil
    self.story_list_data = {}
    self.cur_stage = nil
    self.last_eleBinder = nil
    self.timerTable = nil
    self.showerTable = nil
    self.delay_timer = nil
    EventType = self.simulatedModel:GetEventType()
    GameStage = self.simulatedModel:GetGameStage()

    self.push_go_next = false
end

function M:OnShow(stage)
    self.cur_stage = stage
    self.timerTable = TimerTable.new()
    self.showerTable = TimerTable.new()
    self.attrStatusToolbar:Reset()
    self:OnGameSimsUserInfo()
    self.simulatedModel:gameSimsUserInfo()

    if stage == GameStage.DreamStart then
        self.simulatedModel:gameSimsTeenageInfo()
    end
    if stage == GameStage.QueShiTravel then
        self.simulatedModel:gameSimsMatchInfo()
    end
    self:PlayActBGM()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.maskNext, self.OnCallNext)
    --一些界面关闭的事件
    Event.AddSelfListener(self, InternalEvt.simulated_win_close, self.OnSimulatedWinClose)
    Event.AddSelfListener(self, InternalEvt.simulated_settlement_close, self.OnSimulatedSettlementClose)
    Event.AddSelfListener(self, InternalEvt.simulated_choose_call, self.OnSimulatedChooseCall)
    Event.AddSelfListener(self, InternalEvt.simulated_choose_close, self.OnSimulatedChooseClose)
    --网络事件
    Event.AddSelfListener(self, InternalEvt.gameSimsUserInfo, self.OnGameSimsUserInfo)
    Event.AddSelfListener(self, InternalEvt.gameSimsStartCareer, self.OnGameSimsStartCareer)
    Event.AddSelfListener(self, InternalEvt.gameSimsTeenageInfo, self.OnGameSimsTeenageInfo)
    Event.AddSelfListener(self, InternalEvt.gameSimsMatchInfo, self.OnGameSimsMatchInfo)
    Event.AddSelfListener(self, InternalEvt.gameSimsTeenageSelect, self.OnGameSimsTeenageSelect)
    Event.AddSelfListener(self, InternalEvt.gameSimsMatchSelect, self.OnGameSimsMatchSelect)
    Event.AddSelfListener(self, NetEvt.cmd_activity_game_sims_attr_change, self.OnAttrValChange)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
    self:StopPrintTextCor()
    self:StopDelayTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.showerTable  then
        self.showerTable:Clear()
        self.showerTable = nil
    end
end

function M:OnClickClose()
    self:PlayDefaultBGM()
    self:Close()
end

function M:StopDelayTimer()
    if self.delay_timer then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
    
end

function M:PlayDefaultBGM()
    --播放正常bgm
    local bg_name = act_bgm_music2
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_minigame, bg_name, SoundType.back, true)
    end     
end

function M:PlayActBGM()
    local bg_name = act_bgm_music
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_minigame, bg_name, SoundType.back, true)
    end     
end

----------------------------------------------------------------------

function M:GetAttrTypeConfig()
    local cfg = self.simulatedModel:GetAttrTypeConfig()
    return cfg
end

function M:GetAttrType()
    local cfg = self.simulatedModel:GetAttrType()
    return cfg
end

function M:OnInitStoryItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickStoryItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.goBtn, self.OnClickGo, item_info)
end

function M:OnUpdateStoryItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local event_data = data.eventInfo
    if data.tonext then 
        elemsBinder.bg:SetActive(false)
        elemsBinder.yearNode:SetActive(false)
        elemsBinder.storyContent.gameObject:SetActive(false)
        elemsBinder.goBtn:SetActive(true)
        elemsBinder.goTxt.text = i18NStr.act_xmas2023_game_btn_003
        elemsBinder.arrow:SetActive(false)
        elemsBinder.goTxt.transform.localPosition = Vector3.New(0,9.5,0)
        return
    else
        elemsBinder.bg:SetActive(true)
        elemsBinder.yearNode:SetActive(true)
        elemsBinder.storyContent.gameObject:SetActive(true)
        elemsBinder.goBtn:SetActive(false)
    end
    if data.showtag == nil or data.showtag == true then
        elemsBinder.yearNode:SetActive(true)
    else
        elemsBinder.yearNode:SetActive(false)
    end
    if self.cur_stage == GameStage.DreamStart then
        elemsBinder.years.text = string.format(i18NStr.act_xmas2023_game_tip_012,data.age)
    else
        elemsBinder.years.text = string.format(i18NStr.act_xmas2023_game_Invest_nian,data.year)
    end
    local content_key = "act_xmas2023_game_"..event_data.eventId
    local content_str = i18NStr[content_key] or ""
    local add_attr_str = self.simulatedModel:GetAttrDescStr(event_data.attrChanges)
    content_str = content_str.." "..add_attr_str
    elemsBinder.arrow:SetActive(true)
    elemsBinder.storyContent.text = content_str..add_attr_str
    --同一时刻只有一个打字效果
    if data.print_done == false and self.is_printing_text == false then       
        self:StopPrintTextCor()
        elemsBinder.storyContenPrint.text = ""
        self.print_text_cor = coroutine.start(self.PrintStoryContent,self,elemsBinder.storyContenPrint,data_idx,content_str)
    else
        elemsBinder.storyContenPrint.text = content_str
    end
end

function M:GetBefIsSelect(idx)
    return true
end

function M:StopPrintTextCor()
    if self.print_text_cor then
        coroutine.stop(self.print_text_cor)
        self.print_text_cor = nil
    end
end

function M:PrintStoryContent(text_cmp,idx,content)
    if content == nil  then
        return
    end
    local tb = {}
    for char in string.gmatch(content,"[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb,char)
    end
    local str = ""
    self.is_printing_text = true
    for _,v in pairs(tb) do
        str = str..v
        text_cmp.text = str
        coroutine.wait(0)
    end
    self.is_printing_text = false
    self:PrintCall(idx)
end

function M:PrintCall(idx)
    local data = self.story_list_data[idx]
    data.print_done = true
end

function M:OnCallNext()

    local cur_len = #self.story_list_data
    local last_data = self.story_list_data[cur_len]

    if last_data and last_data.tonext then
        return
    end
    if last_data then
        --判断是否做出了选择
        local event_info = last_data.eventInfo
        if event_info.eventType == EventType.Select then
            --选择事件
            if event_info.selectedList and #event_info.selectedList <= 0 then
                --还没做选择
                UIHelper.ShowView(UIViewDef.MiniGameSimulatedChoose,self.cur_stage,event_info)
                return 
            end
        else
            --请求下一条数据
            if self.cur_stage == GameStage.DreamStart then
                local age = last_data.age
                local eventId = last_data.eventInfo.eventId
                self.simulatedModel:gameSimsTeenageSelect(age,eventId)
            elseif self.cur_stage == GameStage.QueShiTravel then
                local eventId = last_data.eventInfo.eventId
                self.simulatedModel:gameSimsMatchSelect(eventId)
            end
        end
    end

    if self.last_eleBinder then
        self.last_eleBinder.arrow:SetActive(true)
    end
end

function M:ScrollToBottom()
    self:StopDelayTimer()
    local uiElemsBinder = self.uiElemsBinder
    --滚动到底部
    self.delay_timer = self.timerTable:Append(function ()
        local cur_val = uiElemsBinder.storyScroll.verticalNormalizedPosition
        cur_val = math.max(0,cur_val)
        csharp.Util.DOTweenFloatTo(function(y) 
            uiElemsBinder.storyScroll.verticalNormalizedPosition = y
        end,cur_val,0,0.2)
    end,0.2,1)
end

function M:OnSimulatedChooseClose(event_id)
    -- if event_id then
    --     self.simulatedModel:SetStoryDone(self.cur_stage,event_id)
    -- end
end

function M:OnSimulatedChooseCall(stage,event_data,event_id)
    if stage == GameStage.DreamStart then
        --少年时期
        self.simulatedModel:gameSimsTeenageSelect(event_data.age,event_id)
    elseif self.cur_stage == GameStage.QueShiTravel then
        --雀士之路
        self.simulatedModel:gameSimsMatchSelect(event_id)
    end
end

function M:OnSimulatedWinClose()
    UIHelper.ShowView(UIViewDef.MiniGameSimulatedSettlement)
end

function M:OnSimulatedSettlementClose()
    self:Close()
end

function M:OnGameSimsUserInfo(data,req_data)
    local user_info_data = self.simulatedModel:GetUserInfoDate()
    if user_info_data == nil then
        return
    end
    --刷新所有属性值
    self.attrStatusToolbar:Refresh(user_info_data.attrs)
end

function M:OnGameSimsStartCareer(data,req_data)
    if req_data.stage == GameStage.TianHeTravel then
        if self.uiElemsBinder.animGo then
            self.uiElemsBinder.animGo:SetActive(true)
        end
        self.showerTable:Append(function ()
            self.simulatedModel:SetNeedPass(true)
            UIHelper.ShowView(UIViewDef.MiniGameSimulatedBusiness)
            UIHelper.HideView(UIViewDef.MiniGameSimulatedStart)
            self:Close()
        end,0,1)
    end
    if req_data.stage == GameStage.Settlement then
        UIHelper.ShowView(UIViewDef.MiniGameSimulatedSettlement)
        self:Close()
    end
   
end

function M:OnGameSimsTeenageInfo(data,req_data)
    local child_age_data = self.simulatedModel:GetChildAgeData()
    if child_age_data == nil then 
        return
    end
    self.showerTable:Append(function()
        self.story_list_data = child_age_data
        self.story_list_view:UpdateListData(child_age_data)
        self:ScrollToBottom()
    end,0,1)
end

function M:OnGameSimsTeenageSelect(data,req_data,new_push_data)

    UIHelper.HideView(UIViewDef.MiniGameSimulatedChoose)
    UIHelper.HideView(UIViewDef.MiniGameSimulatedResult)

    if new_push_data and #new_push_data > 0 then
        --最加新的故事
        self.showerTable:Append(function()
            self.story_list_view:AppendListData(new_push_data)
        end,0,1)
    end
    --结束了(插入一个开始)
    if new_push_data and #new_push_data <= 0 and self.push_go_next == false then
        if self.cur_stage == GameStage.DreamStart then
            local item = {
                print_done = true,
                eventInfo = {},
                tonext = true,
                age = 17,
            }
            self.push_go_next = true
            self.showerTable:Append(function()
                self.story_list_view:AppendListData({item})
            end,0,1)
        end
    end
    --往下滚动
    self:ScrollToBottom()
end

function M:OnGameSimsMatchInfo(data,req_data)
    local yuang_age_data = self.simulatedModel:GetYuangAgeData()
    if yuang_age_data == nil then
        return
    end
    self.showerTable:Append(function()
        self.story_list_data = yuang_age_data
        self.story_list_view:UpdateListData(yuang_age_data)
        self:ScrollToBottom()
    end,0,1)
end

function M:OnGameSimsMatchSelect(data,req_data,new_push_data)

    UIHelper.HideView(UIViewDef.MiniGameSimulatedChoose)
    UIHelper.HideView(UIViewDef.MiniGameSimulatedResult)

    if new_push_data and #new_push_data > 0 then
        --最加新的故事
        self.showerTable:Append(function()
            self.story_list_view:AppendListData(new_push_data)
        end,0,1)
        local event_data = new_push_data[1]
        local event_info = event_data.eventInfo
        if event_info.eventType == EventType.WinMatch or event_info.eventType == EventType.LoseMatch then
             UIHelper.ShowView(UIViewDef.MiniGameSimulatedResult,self.cur_stage,event_info,nil,event_data.fightResult)
        end
    else
        self.simulatedModel:gameSimsStartCareer(GameStage.Settlement)
    end
     --往下滚动
    self:ScrollToBottom() 
end

function M:OnAttrValChange(attrs)
    --刷新所有属性
    local user_info_data = self.simulatedModel:GetUserInfoDate()
    if user_info_data == nil then
        return
    end
    --刷新所有属性值
    self.attrStatusToolbar:Refresh(user_info_data.attrs)
end

function M:OnClickStoryItem(go,item_info)

    self:OnCallNext()
end

function M:OnClickGo(go,item_info)
    self.simulatedModel:gameSimsStartCareer(GameStage.TianHeTravel)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
