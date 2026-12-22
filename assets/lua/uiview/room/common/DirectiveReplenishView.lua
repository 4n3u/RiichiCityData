--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/3/12 14:47:37
    Comment     : 补牌
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local DirectiveCardReplenish = require "UIView/Room/Common/DirectiveCardReplenish"
local TimerTable = require "Common/TimerTable"
local cache_vec3 = Vector3.New(0, 0, 0)
local DOTween = csharp.DOTween
local Ease = csharp.Ease
local M = class(UIViewBase)

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader = PrefabLoader.new()
    self.directiveMiddleModel = GameModules.ModelMgr:GetModel(EModelType.DirectiveMiddleModel)
    self.replenish_data = nil
    self.enter_room_data = nil
    self.game_start_data = nil
    self.timerTable = nil
    self.look_chair_id = nil
    self.card_ins = {}
    self.play_aim = true
end

function M:OnShow(enter_room_data,game_start_data,look_chair_id,replenish_data)
    self.enter_room_data = enter_room_data
    self.game_start_data = game_start_data
    self.replenish_data = replenish_data
    self.look_chair_id = look_chair_id
    self.timerTable = TimerTable.new()
    self:RefreshBaseInfo()
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickMask)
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
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    Event.Brocast(InternalEvt.on_driective_replenish_animation_done)
end

--界面销毁
function M:OnDestroy()
    for k, card in pairs(self.card_ins or {}) do
        card:Destroy()
    end
end

function M:RefreshBaseInfo()
    if self.replenish_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    local count = #self.replenish_data
    for idx,trans in ipairs(uiElemsBinder.card_nodes or {}) do
        if idx > count then
            trans.gameObject:SetActive(false)
        end
    end
    csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.cardLayout)
    local card_group_info = self.directiveMiddleModel:GetCardSpawnInfo()
    for idx = 1,count,1 do
        local card_pf = self.prefabLoader:Load(EResType.Room,GameParam.DirectiveCardName)
        local card_go = FunctionUtil.newObject(card_pf,uiElemsBinder.center.transform)
        local trans = uiElemsBinder.card_nodes[idx]
        local ins = DirectiveCardReplenish.new(card_go,self.uiResLoaderCmptCache,self)
        ins:SetActive(false)
        self.card_ins[idx] = ins
        ins:SetLocalScale(cache_vec3:Set(0.75,0.75,0.75))
        ins:SetPosition(trans.transform.position)
        ins:SetReplenishDisplay()
        ins:SetActive(true)
        ins:PlayAnim(EnumDefine.DirCardAnimType.CardStart,(idx - 1)* 0.1)
        ins:PlayAudioEff("card_start")
    end
    self.timerTable:Append(function()
        self:LicensingCard()
    end,1,1)
end

--把牌发出去
function M:LicensingCard()
    for idx, card in ipairs(self.card_ins or {}) do
        local card_data = self.replenish_data[idx]
        if card_data then
            local user_id = card_data.user_id
            local world_pos,chair_id,seat_idx = self:GetPlayerWorldPosByUserId(user_id)
            if world_pos then
                local pos = card.go.transform.position
                local middle_pos = self:GetMiddlePos(pos,world_pos)
                card:DoFlyCardCurve(middle_pos,world_pos,cache_vec3:Set(0,0,0),0.7,function ()
                    Event.Brocast(InternalEvt.fly_replenish_to_player_done,chair_id,card_data)
                    if idx == #self.card_ins then
                        self:Close()
                    end
                end)
            end
        end
    end
end


function M:GetMiddlePos(orgin_pos,aim_pos)
    local yizi_x = 1
    if orgin_pos.x > aim_pos.x then
        yizi_x = -1
    end
    local yizi_y = 1
    if orgin_pos.y < aim_pos.y then
        yizi_y = -1
    end
    local add_x = 0.2 * yizi_x
    local add_y = 0.2 * yizi_y
    local middle = Vector3((aim_pos.x - orgin_pos.x) / 2 + add_x,(aim_pos.y - orgin_pos.y) / 2 + add_y,0)
    return middle
end

--返回头像的世界坐标
function M:GetPlayerWorldPosByUserId(user_id)
    local chair_id = 0
    local idx = nil
    for _, player_data in ipairs(self.enter_room_data.players) do
        if player_data.user.user_id == user_id then
            chair_id = player_data.position_at + 1
            idx = GameHelper.ChairIDToPosIdx(self.look_chair_id,chair_id , self.enter_room_data.options.player_count)
            break
        end
    end
    if idx then
        local room_head_info =  self.directiveMiddleModel:GetRoomHeadInfo()
        if room_head_info then
            local aim_info = room_head_info[idx]
            if aim_info then
                local head_go = aim_info.elemsBinder.headGo
                if head_go then
                    return head_go.transform.position,chair_id,idx
                end
            end
        end
    end
end

function M:OnClickMask()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
