--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 14:31:59
    Comment: 
]]
local UIViewBase   = require "Modules/UIView/UIViewBase"
local ProItem      = require "UIView/MiniGame/SkillMahjong/ProItem"
local HandCardCmp  = require "UIView/MiniGame/SkillMahjong/HandCardCmp"
local HandSkillCmp = require "UIView/MiniGame/SkillMahjong/HandSkillCmp"
local M            = class(UIViewBase)
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)      
    self.handCardCmp          = HandCardCmp.new(uiElemsBinder.handCardLayout,self.uiResLoaderCmptCache,self)
    self.handSkillCmp         = HandSkillCmp.new(uiElemsBinder.skillContentBg,self.uiResLoaderCmptCache,self)
    self.pro_items            = {}
    for k,go in pairs(uiElemsBinder.pros or {}) do
        local pro_item = ProItem.new(go,self)
        table.insert(self.pro_items,pro_item)
    end
    self.end_info   = nil
    self.handle_end = false
    self.endless    = nil
end

function M:OnShow(end_info,handle_end,endless)
    local uiElemsBinder = self.uiElemsBinder
    self.end_info = end_info
    self.handle_end = handle_end

    if self.handle_end then
        uiElemsBinder.keepBtn:SetActive(false)
    end

    self.endless = endless
    if endless then
        uiElemsBinder.keepBtn:SetActive(true)
        uiElemsBinder.exitBtn:SetActive(false)
    else
        uiElemsBinder.keepBtn:SetActive(false)
        uiElemsBinder.exitBtn:SetActive(true)
    end

    if self.end_info == nil then
        self:Close()
    end

    self.pro_items[1]:SetActive(true)
    self.pro_items[1]:SetName(i18NStr.act_4anniv_game_end_title_3)
    self.pro_items[1]:SetScore(end_info.maxRoomPoint)
    self.pro_items[1]:SetNewTag(end_info.isNewMaxRoomPoint)

    self.pro_items[2]:SetActive(true)
    self.pro_items[2]:SetName(i18NStr.act_4anniv_game_end_title_4)
    self.pro_items[2]:SetScore(end_info.maxHuPoint)
    self.pro_items[2]:SetNewTag(end_info.isNewMaxHuPoint)

    self.pro_items[3]:SetActive(true)
    self.pro_items[3]:SetName(i18NStr.act_4anniv_game_end_title_5)

    local tb = DateUtil.Sec2HMS( end_info.totalTimes) 
    local time_str = string.format("%02d:%02d",tb.hour,tb.min)
    self.pro_items[3]:SetScore(time_str)
    self.pro_items[3]:SetNewTag(end_info.isNewMaxTotalTimes)

    self.pro_items[4]:SetActive(true)
    self.pro_items[4]:SetName(i18NStr.act_4anniv_game_end_title_6)
    self.pro_items[4]:SetScore(end_info.totalCoins)
    self.pro_items[4]:SetNewTag(end_info.isNewMaxTotalCoins)

    local hand_flags = {}
    for k,v in pairs(end_info.maxHuHandCard or {}) do
        local item = {
            flag = v.card,
            indexOfSet = k,
            show_card_type = EnumDefine.CardShowType.Normal
        }
        table.insert(hand_flags,item)
    end

    local hand_flags2 = {}
    for k,db in pairs(end_info.maxHuFulou or {}) do
        if db.actionType == 4 then
            local temp_flags = {}        
            local chibao = {}
            --普通牌
            if GameHelper.IsChiBaoPai(db.card.card) then
                table.insert(chibao,db.card.card)
            else
                table.insert(temp_flags,db.card.card)
            end
            --赤宝牌
            for k,tb in pairs(db.groupCards or {}) do
                if GameHelper.IsChiBaoPai(tb.card) then
                    table.insert(chibao,tb.card)
                else
                    table.insert(temp_flags,tb.card)
                end
            end
            if #chibao == 0 then
                local item1 = {flag = temp_flags[1],show_card_type = EnumDefine.CardShowType.Back,space = true}
                local item2 = {flag = temp_flags[2],show_card_type = EnumDefine.CardShowType.Normal}
                local item3 = {flag = temp_flags[3],show_card_type = EnumDefine.CardShowType.Normal}
                local item4 = {flag = temp_flags[4],show_card_type = EnumDefine.CardShowType.Back}
                table.insert(hand_flags2,item1)
                table.insert(hand_flags2,item2)
                table.insert(hand_flags2,item3)
                table.insert(hand_flags2,item4)
            elseif #chibao == 1 then
                local item1 = {flag = temp_flags[1],show_card_type = EnumDefine.CardShowType.Back,space = true}
                local item2 = {flag = chibao[1],    show_card_type = EnumDefine.CardShowType.Normal}
                local item3 = {flag = temp_flags[2],show_card_type = EnumDefine.CardShowType.Normal}
                local item4 = {flag = temp_flags[3],show_card_type = EnumDefine.CardShowType.Back}
                table.insert(hand_flags2,item1)
                table.insert(hand_flags2,item2)
                table.insert(hand_flags2,item3)
                table.insert(hand_flags2,item4)
            elseif #chibao == 2 then
                local item1 = {flag = temp_flags[1],show_card_type = EnumDefine.CardShowType.Back,space = true}
                local item2 = {flag = chibao[1],    show_card_type = EnumDefine.CardShowType.Normal}
                local item3 = {flag = chibao[2],show_card_type = EnumDefine.CardShowType.Normal}
                local item4 = {flag = temp_flags[2],show_card_type = EnumDefine.CardShowType.Back}
                table.insert(hand_flags2,item1)
                table.insert(hand_flags2,item2)
                table.insert(hand_flags2,item3)
                table.insert(hand_flags2,item4)
            end
        end
    end

    for k, v in ipairs(hand_flags2 or {}) do
        table.insert(hand_flags,v)
    end

    if end_info.maxHuCard and end_info.maxHuCard.card ~= 0 then
        local item = {flag = end_info.maxHuCard.card,indexOfSet  = #hand_flags + 1,show_card_type = EnumDefine.CardShowType.Normal,space = true}
        table.insert(hand_flags,item)
    end
    local item_str = ""
    local skill_list = {}
    local max_count = self.skillMahjongModel:GetSkillLimit()
    for i = 1,max_count do
        local item = {empty = true,skill_id = 0,dValue = "",coins = 0,sellCoins = 0}
        local data = end_info.skillList[i]
        if data then
            item.skill_id = data.skillId
            item.empty = false
            item.dValue = data.dValue
            item.coins = data.coins
            item.sellCoins = data.sellCoins
            if item_str == "" then
                item_str = data.skillId 
            else
                item_str = item_str..","..data.skillId
            end
        end
        table.insert(skill_list,item)
    end
    
    self.handSkillCmp:SetHandSkill(skill_list)
    self.handCardCmp:SetHandCard(hand_flags)
    CommonHelper.GameFlowLog("activity_4rd_game_item",item_str)
    self.skillMahjongModel:PlayAudioEffect("sound_win_all")
    self.skillMahjongModel:SetIgnoreBuildTip(false,0)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitBtn, self.OnClickExit)
    UITools.AddSelfClickHandle(self, uiElemsBinder.keepBtn, self.OnClickKeep)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickKeep()
    --无尽模式
    self:Close()
end

function M:OnClickExit()
    --回到Enter界面
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall,nil, nil, nil,function()
        UIHelper.ShowView(UIViewDef.Anniversary4Main)
        UIHelper.ShowView(UIViewDef.SkillMahjongGameEnter)
    end)
end

function M:OnClose()
    Event.Brocast(InternalEvt.skill_mahjong_win_panel_close,self.endless)
end

--界面销毁
function M:OnDestroy()
    self.handCardCmp:Destroy()
    self.handSkillCmp:Destroy()
    for k,cmp in pairs(self.pro_items or {}) do
        cmp:Destroy()
    end
    self.pro_items = {}
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)  
    uiElemsBinder.exitTxt.text = i18NStr.act_4anniv_game_btn_019
    uiElemsBinder.keepTxt.text = i18NStr.act_4anniv_game_btn_018
end


return M