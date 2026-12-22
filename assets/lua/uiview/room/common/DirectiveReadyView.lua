--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/3/12 14:47:37
    Comment     : 指令记录界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local DirectiveCardBase = require "UIView/Room/Common/DirectiveCardBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

local cache_vec3 = Vector3.New(0, 0, 0)

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.space_dir_card = DirectiveCardBase.new(uiElemsBinder.directiveCardGo,self.uiResLoaderCmptCache,self)
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.directiveMiddleModel = GameModules.ModelMgr:GetModel(EModelType.DirectiveMiddleModel)

    self.game_start_data = nil
    self.timerTable = nil
    self.count_time = 5
    self.cd_timer = nil
    self.review = false
end

function M:OnShow(game_start_data,review)
    self.game_start_data = game_start_data
    self.review = review
    --生成卡牌
    local pre_cards = GameHelper.GetCommandGameInfoPreCard(game_start_data)
    if pre_cards and pre_cards[1] then
        self.space_dir_card:SetCardDisplay(pre_cards[1])
        --origin卡牌的扩展信息
        local ex_origin_list = self.space_dir_card:GetExInfoCfg()
        if ex_origin_list and #ex_origin_list > 0 then
            self.uiElemsBinder.exNodeOrgin:SetActive(true)
            self:RefreshExInfo(self.uiElemsBinder.ext_list,ex_origin_list)
        else
            self.uiElemsBinder.exNodeOrgin:SetActive(false)
        end
        
        if self.review then
            self.space_dir_card:PlayAnim(EnumDefine.DirCardAnimType.PreCardEnter)
            self.space_dir_card:PlayAudioEff("card_start")
        else
            local info = self.directiveMiddleModel:GetSpaceCardInfo()
            if info then
                local origin_pos = info.transform.position
                self.space_dir_card:SetPosition(origin_pos)
                self.space_dir_card:SetLocalScale(cache_vec3:Set(0,0,0))
                local aim_pos = self.uiElemsBinder.cardNode.transform.position
                local aim_scale = cache_vec3:Set(0.9,0.9,0.9)
                self.space_dir_card:DoFlyCardAni(aim_pos,aim_scale,0.5)
                self.space_dir_card:PlayAudioEff("card_start")
            end
        end
    end

    
    self:RefreshBaseInfo()
    if self.review then
        self:CountDown()
    else
        self:CountDown(self.count_time)
        self.timerTable = TimerTable.new()
        self.cd_timer = self.timerTable:Append(function()
            self.count_time = self.count_time - 1
            self:CountDown(self.count_time)
            if self.count_time <= 0 then
                self:StartWait(0)
                self:StopCDTimer()
            end
        end,1,5)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.cmd_command_game_confirm_done, self.OnCmdCommandGameConfirmDone)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
    if self.space_dir_card then
       self.space_dir_card:Destroy()
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCDTimer()
end

function M:StopCDTimer()
    if self.cd_timer then
        self.cd_timer:Stop()
        self.cd_timer = nil
    end
end

function M:RefreshBaseInfo()
    if self.game_start_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    local start_data = self.game_start_data
    local roundIdx = GameHelper.GetRoundIdx(start_data.quan_feng, start_data.chang_ci)
    local name_1 = i18NStr["REPLAY_VIEW_GAME_IDX_"..roundIdx]
    local name_2 = string.format("%s %s", start_data.ben_chang_num, i18NStr.GAME_COMMON_BENCHANG)
    uiElemsBinder.title.text = string.format(i18NStr.command_card_text_field_display,name_1,name_2)
end

function M:RefreshExInfo(go_list,ex_list)
    for idx,go in ipairs(go_list or {}) do
        local data = ex_list[idx]
        if data then
            go:SetActive(true)
            local elemsbinder = CommonHelper.GetUIElemBinder(go)
            elemsbinder.title.text = i18NStr[data.title]
            elemsbinder.content.text = i18NStr[data.content]
        else
            go:SetActive(false)
        end
    end
end

function M:CountDown(time)
    local uiElemsBinder = self.uiElemsBinder
    if time == nil then
        uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_QUEREN
    else
        uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_QUEREN..string.format(" (%ss)",time)
    end
end

function M:StartWait(left_count)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.okBtn:SetActive(false)
    uiElemsBinder.waitTxt.gameObject:SetActive(true)
    if left_count <= 0 then
        Event.Brocast(NetEvt.cmd_command_game_confirm_done)
    else
        self.normalGameModel:ReqCommandGameConfirm()
    end
end

function M:OnClickOk()
    if self.review then
        self:Close() 
    else
        self:StartWait(self.count_time)
    end
end

function M:OnClickClose()
    if self.review then
        self:Close()
    end
end

function M:OnCmdCommandGameConfirmDone()

    self:Close()    
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.waitTxt.text =  i18NStr.command_card_text_confirm
end

return M
