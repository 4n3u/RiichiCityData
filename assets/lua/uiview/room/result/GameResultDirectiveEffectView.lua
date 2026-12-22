--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/3/12 14:47:37
    Comment     : 指令表演
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local DirectiveCardBase = require "UIView/Room/Common/DirectiveCardBase"
local cache_vec3 = Vector3.New(0, 0, 0)
local M = class(UIViewBase)

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader = PrefabLoader.new()
    self.directiveMiddleModel = GameModules.ModelMgr:GetModel(EModelType.DirectiveMiddleModel)
    self.normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.timerTable = nil
    self.count_timer = nil
    self.effect_type = nil
    self.play_dir_cor = nil
    self.look_chair_id = nil
    self.enter_room_data = nil
    self.game_end_data = nil
    self.be_show_card = nil
    self.gameTable = nil
    self.directive_cards = {}
    for _,go in ipairs(uiElemsBinder.actionDirectiveRoots or {}) do
        local card_pf = self.prefabLoader:Load(EResType.Room,GameParam.DirectiveCardName)
        local card_go = FunctionUtil.newObject(card_pf,go.transform)
        local aim_ins = DirectiveCardBase.new(card_go,self.uiResLoaderCmptCache,self)
        aim_ins:SetActive(false)
        aim_ins:SetLocalScale(cache_vec3:Set(0.8,0.8,0.8))
        self.directive_cards[_] = aim_ins 
    end
    --创建场地卡表现
    local center_card_pf = self.prefabLoader:Load(EResType.Room,GameParam.DirectiveCardName)
    local center_card_go = FunctionUtil.newObject(center_card_pf,uiElemsBinder.center.transform)
    self.space_dir_card = DirectiveCardBase.new(center_card_go,self.uiResLoaderCmptCache,self)
    self.space_dir_card:SetLocalScale(cache_vec3:Set(0.8,0.8,0.8))
    self.space_dir_card:SetActive(false)

end

function M:OnShow(effect_type,game_end_data,enter_room_data,look_chair_id,datas)
    self.timerTable = TimerTable.new()
    self.effect_type = effect_type
    self.game_end_data = game_end_data
    self.enter_room_data = enter_room_data
    self.look_chair_id = look_chair_id
    self.datas = datas
    self:StopOutDirCardCor()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game then
        self.gameTable = game:GetGameTable()
    end
    if not DeviceManager.IsSupperSavePhone() then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.photoBtn:SetActive(false)
    end
    self.play_dir_cor = coroutine.start(self.PlayOutDirCardCor,self, datas)
    Event.Brocast(InternalEvt.on_result_view_open)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.photoBtn, self.OnClickPhoto)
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
    self:StopOutDirCardCor()
    Event.Brocast(InternalEvt.on_game_result_directive_effect_close,self.effect_type)
end

--界面销毁
function M:OnDestroy()
    self:StopCountTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:StopCountTimer()
    if self.count_timer then
        self.count_timer:Stop()
        self.count_timer = nil
    end
end

function M:OnClickOk()
    self:Close()
end

function M:OnClickPhoto()
    CommonHelper.CaptureScreenshot()
    local eventStr = UIHelper.CreateEventKey("single_settlement_screenshot");
    CommonHelper.GameFlowLog(eventStr);
end

function M:StopOutDirCardCor()
    if self.play_dir_cor then
        coroutine.stop(self.play_dir_cor)
        self.play_dir_cor = nil
    end
end

function M:PlayOutDirCardCor(datas)
    --找到目标玩家
    for k,card_data in pairs(datas or {}) do
        local user_id = card_data.user_id
        if self.be_show_card then
            self.be_show_card:ReSetAnimDone()
            self.be_show_card:SetActive(false)
        end
        if user_id == 0 then
            self.space_dir_card:SetActive(true)
            self.space_dir_card:SetCardDisplay(card_data)
            self.be_show_card = self.space_dir_card
            coroutine.wait(0.5)
        else
            local idx,chair_id = self:GetPlayerIdxAndChairIDByUserId(user_id)
            if idx then
                local ins = self.directive_cards[idx]
                self.be_show_card = ins
                if self.gameTable then
                    self.gameTable:TriggerDirective(chair_id,card_data)
                end
                --先消除标识
                --防止动画闪烁
                coroutine.wait(0.8)
                self.timerTable:Append(function ()
                    ins:SetActive(false)
                    ins:SetActive(true)
                    ins:PlayOutCardAnim(idx)
                    ins:SetCardDisplay(card_data)
                    ins:PlayAudioEff("card_out")
                    local cfg = ins:GetConfig()
                    if cfg.out_show_type == 2 then
                        ins:SetCardDisplay(card_data,true)
                    end
                end,0,1)
                coroutine.wait(1.5)
            end
        end
    end
    
    if self.be_show_card then
        self.be_show_card:SetActive(false)
    end
    self:Close()
end

function M:StartCountDown()
    self:CountDown(self.count_num)
    self:StopCountTimer()
    self.count_timer = self.timerTable:Append(function()
        self.count_num = self.count_num - 1
        self:CountDown(self.count_num)
    end,4,1)
end

function M:CountDown(time)
    local uiElemsBinder = self.uiElemsBinder
    if time == nil then
        uiElemsBinder.countDownTxt.text = i18NStr.COMMON_NAME_QUEREN
    else
        uiElemsBinder.countDownTxt.text = i18NStr.COMMON_NAME_QUEREN..string.format(" (%ss)",time)
    end
end

--获取座位上的信息
function M:GetPlayerIdxAndChairIDByUserId(user_id)
    local idx = nil
    local chair_id = nil
    for _, player_data in ipairs(self.enter_room_data.players) do
        if player_data.user.user_id == user_id then
            idx = GameHelper.ChairIDToPosIdx(self.look_chair_id, player_data.position_at + 1, self.enter_room_data.options.player_count)
            chair_id = player_data.position_at + 1
            break
        end
    end
    return idx,chair_id
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
