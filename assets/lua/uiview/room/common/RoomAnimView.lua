--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/6/16 20:45:56
    Comment: 游戏房间内动画效果展示
]]
local TimerTable = require "Common/TimerTable"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local DirectiveCardBase = require "UIView/Room/Common/DirectiveCardBase"


local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

local action_to_sprite_name = {
    [EMjActionType.ActionZuoChi]        = "gameroom_text_chi",
    [EMjActionType.ActionZhongChi]      = "gameroom_text_chi",
    [EMjActionType.ActionYouChi]        = "gameroom_text_chi",
    [EMjActionType.ActionPeng]          = "gameroom_text_peng",
    [EMjActionType.ActionMingGang]      = "gameroom_text_gang",
    [EMjActionType.ActionBuGang]        = "gameroom_text_gang",
    [EMjActionType.ActionAnGang]        = "gameroom_text_gang",
    [EMjActionType.ActionChiHu]         = "gameroom_text_he",
    [EMjActionType.ActionZiMo]          = "gameroom_text_zimo",
    [EMjActionType.ActionLiZhi]         = "gameroom_text_lizhi",
    [EMjActionType.ActionPullNorth]     = "gameroom_text_babei",
    [EMjActionType.ActionBuHua]         = "Inning_text_puhua",
    [EMjActionType.ActionQiangHuaHu]    = "Inning_text_hu",
    [EMjActionType.ActionXuanGaoTing]   = "Inning_pic_vocalize_tingpai",
    [EMjActionType.ActionAKXuanGaoTing] = "Inning_pic_vocalize_tingpai",
    [EMjActionType.ActionPullYou]       = "gameroom_text_yumi",
    [EMjActionType.ActionYouYouXuanGaoTing]   = "Inning_pic_vocalize_tingpai",
}

local action_to_bg_sprite_name = {
    [EMjActionType.ActionZuoChi]        = "Inning_pic_vocalize_chi",
    [EMjActionType.ActionZhongChi]      = "Inning_pic_vocalize_chi",
    [EMjActionType.ActionYouChi]        = "Inning_pic_vocalize_chi",
    [EMjActionType.ActionPeng]          = "Inning_pic_vocalize_peng",
    [EMjActionType.ActionMingGang]      = "Inning_pic_vocalize_gang",
    [EMjActionType.ActionBuGang]        = "Inning_pic_vocalize_gang",
    [EMjActionType.ActionAnGang]        = "Inning_pic_vocalize_gang",
    [EMjActionType.ActionLiZhi]         = "Inning_pic_vocalize_lizhi",
    [EMjActionType.ActionPullNorth]     = "Inning_pic_vocalize_babei",
    [EMjActionType.ActionPullYou]       = "Inning_pic_vocalize_babei",
    [EMjActionType.ActionXuanGaoTing]   = "Inning_pic_vocalize_lizhi",
    [EMjActionType.ActionAKXuanGaoTing] = "Inning_pic_vocalize_lizhi",
    [EMjActionType.ActionBuHua]         = "Inning_pic_vocalize_babei",
    [EMjActionType.ActionQiangHuaHu]    = "Inning_pic_vocalize_chi",
    [EMjActionType.ActionYouYouXuanGaoTing]   = "Inning_pic_vocalize_lizhi",
}

local action_to_voice_name = {
    [EMjActionType.ActionZuoChi]        = "act_pon",
    [EMjActionType.ActionZhongChi]      = "act_pon",
    [EMjActionType.ActionYouChi]        = "act_pon",
    [EMjActionType.ActionPeng]          = "act_pon",
    [EMjActionType.ActionMingGang]      = "act_pon",
    [EMjActionType.ActionBuGang]        = "act_pon",
    [EMjActionType.ActionAnGang]        = "act_pon",
    [EMjActionType.ActionChiHu]         = "act_ron",
    [EMjActionType.ActionZiMo]          = "act_tumo",
    [EMjActionType.ActionLiZhi]         = "act_drich",
    [EMjActionType.ActionBuHua]         = "2008",
    [EMjActionType.ActionPullNorth]     = "2008",
    [EMjActionType.ActionPullYou]       = "2008",
    [EMjActionType.ActionXuanGaoTing]   = "1114",
    [EMjActionType.ActionAKXuanGaoTing] = "1114",
    [EMjActionType.ActionYouYouXuanGaoTing]   = "1114",
}

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader = PrefabLoader.new()
    local actionBinders = {}
    for _, go in ipairs(self.uiElemsBinder.actionRoots) do
        actionBinders[_] = CommonHelper.GetUIElemBinder(go)
    end
    self.actionBinders = actionBinders

    local actionHuBinders = {}
    for _, go in ipairs(self.uiElemsBinder.actionHuRoots) do
        actionHuBinders[_] = CommonHelper.GetUIElemBinder(go)
    end
    self.actionHuBinders = actionHuBinders

    local actionZiMoBinders = {}
    for _, go in ipairs(self.uiElemsBinder.actionZiMoRoots) do
        actionZiMoBinders[_] = CommonHelper.GetUIElemBinder(go)
    end
    self.actionZiMoBinders = actionZiMoBinders

    local actionBaBeiBinders = {}
    for _, go in ipairs(self.uiElemsBinder.actionBaBeiRoots) do
        actionBaBeiBinders[_] = CommonHelper.GetUIElemBinder(go)
    end
    self.actionBaBeiBinders = actionBaBeiBinders

    --指令卡牌
    self.directive_cards = {}

    self.timerTable = TimerTable.new()
    if CommonHelper.IsWatchingWindow() then
        self:SetUILayer(UILAYER.MIDLE)
    else
        self:SetUILayer(UIViewDef.RoomAnim.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
    self.cur_game_play = nil
    self.cur_game_mode = nil
end

function M:OnShow(enter_room_data)
    self.enter_room_data = enter_room_data
    for _, go in ipairs(self.uiElemsBinder.actionRoots) do
        go:SetActive(false)
    end

    local options = self.enter_room_data.options
    if options and options.game_mode == EnumDefine.GameModeType.DirectiveWar then
        --指令战，加入表现卡
        for _,go in ipairs(self.uiElemsBinder.actionDirectiveRoots) do
            local card_pf = self.prefabLoader:Load(EResType.Room,GameParam.DirectiveCardName)
            local card_go = FunctionUtil.newObject(card_pf,go.transform)
            local aim_ins = DirectiveCardBase.new(card_go,self.uiResLoaderCmptCache,self)
            aim_ins:SetActive(false)
            aim_ins:SetLocalScale(cache_vec3:Set(0.8,0.8,0.8))
            self.directive_cards[_] = aim_ins
        end
    end
    self.cur_game_play = options.game_play
    self.cur_game_mode = options.game_mode
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.show_room_anim, self.OnShowRoomAnim)
    Event.AddSelfListener(self, InternalEvt.show_big_hu_anim, self.OnShowBigHuAnim)
    Event.AddSelfListener(self, InternalEvt.show_action_directive_out_card, self.OnShowRoomDirective)
    Event.AddSelfListener(self, InternalEvt.replay_analyze_overwrite, self.OnReplayAnalyzeOverWrite)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    UIHelper.HideAllSkillView()
end

--界面销毁
function M:OnDestroy()
    for k,card in pairs(self.directive_cards or {}) do
        card:Destroy()
    end
end

local action_anim_names = {
    [1] = "RoomAnimBottom_vfx_Anima",
    [2] = "RoomAnimRight_vfx_Anima",
    [3] = "RoomAnimTOP_vfx_Anima",
    [4] = "RoomAnimLeft_vfx_Anima",
}

local idx_to_role_pos = {
    [1] = EnumDefine.ShowRolePanel.RoomAnimBottom,
    [2] = EnumDefine.ShowRolePanel.RoomAnimRight,
    [3] = EnumDefine.ShowRolePanel.RoomAnimTop,
    [4] = EnumDefine.ShowRolePanel.RoomAnimLeft,
}

function M:OnShowRoomAnim(action, chair_id, look_chair_id, player_data, is_show_chi_hu,data)
    
    local spritename = action_to_sprite_name[action]
    if action == nil then
        log("OnShowRoomAnim not process action :%s", action)
        return
    end
    local actionRoot
    local seat = GameHelper.ChairIDToPosIdx(look_chair_id, chair_id, self.enter_room_data.options.player_count)
    local animator
    local anim_name
    local anim_duration = 1.1
    if action == EMjActionType.ActionChiHu or is_show_chi_hu then
        actionRoot = self.uiElemsBinder.actionHuRoots[seat]
        animator = self.actionHuBinders[seat].animator
        anim_name = "ActionHu02_vfx_Anima"
        local spr_name = "gameroom_text_he"
        if self.cur_game_mode == EnumDefine.GameModeType.TaiWan then
            spr_name = "Inning_text_hu"
        end
        local sprite = LocalizationUtil.GetLanSprite(spr_name, EnumDefine.AtlasName.RoomAnim, self.uiResLoaderCmptCache) --self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.EAtlasName.RoomAnim, spritename)
        self.actionHuBinders[seat].huTypeImg.sprite = sprite
        self.actionHuBinders[seat].huTypeImg:SetNativeSize()
        anim_duration = 1.2
    elseif action == EMjActionType.ActionZiMo then
        
        actionRoot = self.uiElemsBinder.actionZiMoRoots[seat]
        animator = self.actionZiMoBinders[seat].animator
        anim_name = "ActionHu01_vfx_Anima"
        local sprite = nil
        if self.cur_game_mode == EnumDefine.GameModeType.TaiWan and LocalizationUtil.GetLanguage() == LanguageType.English then
            sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.RoomAnim, "Inning_text_SelfDraw_en") 
        else
            sprite = LocalizationUtil.GetLanSprite("gameroom_text_zimo", EnumDefine.AtlasName.RoomAnim, self.uiResLoaderCmptCache)
        end
        self.actionZiMoBinders[seat].huTypeImg.sprite = sprite
        self.actionZiMoBinders[seat].huTypeImg:SetNativeSize()
        anim_duration = 1.2
    else

        --宣告听牌，台麻，要改
        local sprite = nil
        if self.cur_game_mode == EnumDefine.GameModeType.TaiWan then
            sprite = LocalizationUtil.GetLanSprite(spritename, EnumDefine.AtlasName.RoomAnim, self.uiResLoaderCmptCache)
            local lan_type = LocalizationUtil.GetLanguage()
            --宣告听牌
            if action == EMjActionType.ActionXuanGaoTing then 
                if lan_type == LanguageType.English then
                    sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.RoomAnim, "Inning_pic_vocalize_tingpai_en_tw") 
                elseif lan_type == LanguageType.Korean then
                    sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.RoomAnim, "Inning_pic_vocalize_tingpai_ko_tw") 
                end
            elseif action == EMjActionType.ActionPeng and lan_type == LanguageType.English then
                sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.RoomAnim, "Inning_pic_vocalize_pung_en") 

            elseif GameHelper.IsActionGang(action) and lan_type == LanguageType.English then
                sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.RoomAnim, "Inning_pic_vocalize_kong_en") 
            elseif GameHelper.IsActionChi(action) and lan_type == LanguageType.English then
                sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.RoomAnim, "Inning_pic_vocalize_chow_en") 
            end
        else
            sprite = LocalizationUtil.GetLanSprite(spritename, EnumDefine.AtlasName.RoomAnim, self.uiResLoaderCmptCache) --self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.RoomAnim, spritename)
        end

        actionRoot = self.uiElemsBinder.actionRoots[seat]
        self.actionBinders[seat].actionImg.sprite = sprite
        self.actionBinders[seat].actionImg:SetNativeSize()
        animator = self.actionBinders[seat].animator
        anim_name = action_anim_names[seat]
        local bgRes = action_to_bg_sprite_name[action];
        if seat == 2 or seat == 4 then
            bgRes = bgRes.."1";
        end
        self.actionBinders[seat].bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomAnim", bgRes);
        self.actionBinders[seat].bg:SetNativeSize();
        UIHelper.LoadRoleImg(player_data.user.role_id, player_data.user.skin_id,player_data.user.model, self.uiResLoaderCmptCache, self.actionBinders[seat].roleImg, idx_to_role_pos[seat],player_data.user.voice_model)
    end
    actionRoot:SetActive(true)
    if animator ~= nil then
        animator:Play(anim_name,0,0)
        animator:Update(0)
    end
    self.timerTable:Append(function()
        actionRoot:SetActive(false)
    end, anim_duration + 0.1, 1)
end

function M:OnShowRoomDirective(look_chair_id,chair_id,action,action_data)
    local seat = GameHelper.ChairIDToPosIdx(look_chair_id, chair_id, self.enter_room_data.options.player_count)
    local anim_duration = 2
    if action == EMjActionType.ActionDirective then
        local aim_ins = self.directive_cards[seat]
        if aim_ins then
            --对于其他玩家看不到
            if look_chair_id == chair_id then
                aim_ins:SetCardDisplay(action_data.card_info)
            else
                if action_data.category == EnumDefine.Card2CardEffectType.ToEffectUnknow then
                    aim_ins:SetTrapDisplay()
                else
                    aim_ins:SetCardDisplay(action_data.card_info)
                end
            end
           --更新指令牌
            aim_ins:SetActive(true)
            aim_ins:PlayOutCardAnim(seat)
            aim_ins:PlayAudioEff("card_out")
            self.timerTable:Append(function()
                aim_ins:SetActive(false)
            end, anim_duration, 1)
        end
    end
end

function M:OnReplayAnalyzeOverWrite(isShow,is_cout_out)
    if isShow then
        local uiElemsBinder = self.uiElemsBinder
        local animRoot = uiElemsBinder.actionRoots[2]
        local parent = animRoot.transform.parent
        if parent then
            local offset_x = is_cout_out and (-300 - 80) or -300
            parent:GetComponent("RectTransform").anchoredPosition = Vector3.New(offset_x,0,0)
        end

        --top
        local topRoot = uiElemsBinder.actionRoots[3]
        local to_parent = topRoot.transform.parent
        if to_parent then
            local offset_x = is_cout_out and (-100 - 80) or -100
            to_parent:GetComponent("RectTransform").anchoredPosition = Vector3.New(offset_x,0,0)
        end

        --bottom
        local bottomRoot = uiElemsBinder.actionRoots[1]
        local bottom_parent = bottomRoot.transform.parent
        if bottom_parent then
            local offset_x = is_cout_out and (-100 - 80) or -100
            bottom_parent:GetComponent("RectTransform").anchoredPosition = Vector3.New(offset_x,0,0)
        end
    end
end

function M:OnShowBigHuAnim(user_id,win_info)
    local show_player_data
    for _, player_data in ipairs(self.enter_room_data.players) do
        if user_id == player_data.user.user_id then
            show_player_data = player_data
            break
        end
    end
    if show_player_data ~= nil then
        UIHelper.HideAllSkillView()
        self.timerTable:Append(function()
            local isMenQing = self:IsWinerMenQing(win_info)
            UIHelper.ShowSkillView(show_player_data.user.role_id,show_player_data.user.skin_id,show_player_data.user.model,nil,isMenQing)
        end,0,1)
    else
        logError("OnShowBigHuAnim not find player_data user_id：%s, %s", user_id, TableUtil.ToString(self.enter_room_data))
    end
end

function M:IsWinerMenQing(win_info) --show_big_hu_anim
    if win_info == nil or win_info.fu_lou_list == nil then
        return 0
    end
    --附露信息
    for _,info in ipairs(win_info.fu_lou_list or {}) do
        --暗杠处理
        if info.action_type ~= EMjActionType.ActionAnGang then
            return 1
        end
    end
    return 0
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    for k,card in pairs(self.directive_cards or {}) do
        card:UpdateLanguage()
    end
end

return M
