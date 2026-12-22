--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/3/12 14:47:37
    Comment     : 指令记录界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local DirectiveCardReplace = require "UIView/Room/Common/DirectiveCardReplace"
local TimerTable = require "Common/TimerTable"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)

local Type2Name = {
    [1] = "command_card_text_replace_1",
    [2] = "command_card_text_replace_2",
    [3] = "command_card_text_replace_3",
    [4] = "command_card_text_replace_4"
}

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader = PrefabLoader.new()
    self.directiveMiddleModel = GameModules.ModelMgr:GetModel(EModelType.DirectiveMiddleModel)
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame) 
    self.look_chair_id = nil
    self.game_start_data = nil
    self.enter_room_data = nil
    self.timerTable = nil
    self.card_ins = {}
    self.replace_idx = {}
    self.head_card_datas = {}
    self.count_time = 10
    self.cd_timer = nil
    self.call_back = nil
    self.playing_anim = false
    self.click_time = 0
    self.send_req = false
    self.is_auto_replace = false
end

function M:OnShow(enter_room_data,game_start_data,look_chair_id)
    
    local command_game_info = GameHelper.GetCommandGameInfo(game_start_data)
    if command_game_info then
        self.head_card_datas = command_game_info.hand_cards
    end
    self.look_chair_id = look_chair_id
    self.game_start_data = game_start_data
    self.enter_room_data = enter_room_data
    self.timerTable = TimerTable.new()
    self:RefreshBaseInfo()
    self:CountDown(self.count_time)
    self.cd_timer = self.timerTable:Append(function ()
        self.count_time = self.count_time - 1
        self:CountDown(self.count_time)
        if self.count_time <= 0 then
            if self.send_req == false then
                self.is_auto_replace = true
                self:OnClickOk()
            else
                --已经换好了，等待飞牌
                if not self.playing_anim then
                    self:FlyCardToGroup()
                end
            end
        end
    end,1,10)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    Event.AddSelfListener(self, NetEvt.rsp_command_game_change_cards, self.OnRspCommandGameChangeCards)
    Event.AddSelfListener(self, NetEvt.cmd_command_game_change_cards_done, self.OnCmdCommandGameChangeCardsDone)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

--界面销毁
function M:OnDestroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil 
    end
    self:StopCDTimer()
    for k,card in pairs(self.card_ins or {}) do
        card:Destroy()
    end
end

function M:StopCDTimer()
    if self.cd_timer then
        self.cd_timer:Stop()
        self.cd_timer = nil
    end
end

function M:CountDown(time)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.cdTxt.text = time
end

function M:OnClickOk()
    if os.time() - self.click_time < 1 and self.is_auto_replace == false then
        return
    end
    local idxs = {}
    for k,v in pairs(self.replace_idx or {}) do
        if v then
            table.insert(idxs,v - 1)
        end
    end
    for k, card in pairs(self.card_ins or {}) do
        card:SetCanEditor(false) 
    end
    self.click_time = os.time()
    
    if #idxs > 0 then
        self.normalGameModel:ReqCommandGameChangeCards(idxs)
    else
        self.normalGameModel:ReqCommandGameChangeCards()
    end
end

function M:StartWait()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.cdTxt.gameObject:SetActive(false)
    uiElemsBinder.waitTxt.gameObject:SetActive(true)
    uiElemsBinder.okBtn:SetActive(false)
    uiElemsBinder.title.transform.parent.gameObject:SetActive(false)
    for k,card in pairs(self.card_ins or {}) do
        card:OnClickCardPass(nil,false)
        card:SetCanEditor(false)
    end
end

function M:RefreshBaseInfo()
    if self.look_chair_id == nil or self.enter_room_data == nil  or self.game_start_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    local playerType = GameHelper.ChairIDToPlayerType(GameParam.FirstBanker, self.look_chair_id, self.enter_room_data.options.player_count)
    local name = Type2Name[playerType] or ""
    uiElemsBinder.title.text = i18NStr[name]
    --更新布局
    for k,tran in ipairs(uiElemsBinder.card_nodes or {}) do
        if k >#self.head_card_datas then
            tran.gameObject:SetActive(false)
        end
    end
    csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.layout)
    --创建卡
    for idx,trans in ipairs(uiElemsBinder.card_nodes or {}) do
        local card_data = self.head_card_datas[idx]
        if card_data then
            local card_pf = self.prefabLoader:Load(EResType.Room,GameParam.DirectiveCardName)
            local card_go = FunctionUtil.newObject(card_pf,uiElemsBinder.center.transform)
            card_go.transform.localScale = cache_vec3:Set(0.75,0.75,0.75)
            card_go.transform.position = trans.position
            local ins = DirectiveCardReplace.new(card_go,self.uiResLoaderCmptCache,self)
            ins:PlayAnim(EnumDefine.DirCardAnimType.CardStart,(idx - 1) * 0.1)
            ins:PlayAudioEff("card_start")
            ins:SetIdx(idx)
            ins:SetCardDisplay(card_data)
            ins:SetGreenHighLight(true)
            ins:BindPassEvent(self.PassEvent,self)
            self.card_ins[idx] = ins
        end
    end
end

function M:PassEvent(is_select,card_id,idx)
    --收集要换的牌
    if is_select then
        self.replace_idx[idx] = idx
    else
        self.replace_idx[idx] = nil
    end
end

function M:GetDirectiveGroupPos()
    local group_info = self.directiveMiddleModel:GetDirectiveGroupInfo()
    if group_info == nil then
        return cache_vec3:Set(0,0,0) 
    end
    return group_info.go.transform.position
end

function M:OnRspCommandGameChangeCards(ok,datas)
    if not ok then
        -- log("指令牌尚未同步！！！")
    end
    if datas == nil then
        return 
    end
    --变更卡牌信息
    for idx, card_data in pairs(datas.NewCards or {}) do
        local card = self.card_ins[tonumber(idx) + 1]
        if card then
            card:PlayAudioEff("card_replace")
            card:PlayAnim(EnumDefine.DirCardAnimType.CardReplace)
            card:SetCardDisplay(card_data)
            card:ReSetSelect()
        end
    end
    self.send_req = true
    --等待飞牌了
    self:StartWait()
    --清空
    self.replace_idx = {}
    if self.is_auto_replace then
        if not self.playing_anim then
            self:FlyCardToGroup()
        end
    end
end

function M:FlyCardToGroup()

    self.timerTable:Append(function ()
        self.playing_anim = true
        local to_pos = self:GetDirectiveGroupPos()
        for idx,card in ipairs(self.card_ins or {}) do
            card:SetCanEditor(false)
            card:SetGreenHighLight(true)
            card:PlayAudioEff("cardgroup_close")
            card:PlayAnim(EnumDefine.DirCardAnimType.CardBackGroup,0.1*(idx - 1))
            if idx == #self.card_ins then
                card:DoFlyCardAni(to_pos,cache_vec3:Set(0,0,0),0.25,0.1 * (idx - 1),function()
                    self:AnimationDone()
                end)
            else
                card:DoFlyCardAni(to_pos,cache_vec3:Set(0,0,0),0.25,0.1 * (idx - 1))
            end
        end
    end,1,1)
end

function M:OnCmdCommandGameChangeCardsDone(data)
    if not self.playing_anim then
        self:FlyCardToGroup()
    end
end

function M:AnimationDone()
    Event.Brocast(InternalEvt.on_directive_start_card_animation_done)
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.waitTxt.text = i18NStr.command_card_text_confirm
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_QUEREN
end

return M
