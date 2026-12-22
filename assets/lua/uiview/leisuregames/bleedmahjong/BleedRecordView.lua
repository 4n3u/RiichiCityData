--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/5/29 14:47:37
    Comment     : 流血麻将玩法
]]
local UIViewBase     = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M              = class(UIViewBase)
local ZiMoColor      = Color.New(74 / 255, 223 / 255, 148 / 255, 1)
local ChongColor     = Color.New(181 / 255, 101 / 255, 239 / 255, 1)
local RongColor      = Color.New(233 / 255, 90 / 255, 156 / 255, 1)
local LiuJuColor     = Color.New(132 / 255, 146 / 255, 222 / 255, 1)

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.hu_data              = nil
    self.chong_data           = nil
    self.show_idx             = 1    
    self.page_idx             = 1
    self.hu_items             = {}
    self.cardBacks            = {}
    self.cardNormals          = {}
    self.maxPage              = 1
    self.chong_items          = {}
    self.round                = 0
end

function M:OnShow(info_data,max,round)
    self.hu_datas    = info_data.hu_datas
    self.chong_datas = info_data.chong_datas
    self.maxPage     = max or self.maxPage
    self.round       = round

    if self.round == 3 then
        self.uiElemsBinder.huHeader:SetActive(false)
        self.uiElemsBinder.chongHeader:SetActive(false)
    else
        self.uiElemsBinder.huHeader:SetActive(true)
        self.uiElemsBinder.chongHeader:SetActive(true)
    end

    self:MakeHuInfo()
    self:MakeChongInfo()
    self:UpdateArrow()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.switchBtn, self.OnClickSwitch)
    UITools.AddSelfClickHandle(self, uiElemsBinder.huLeftBtn, self.OnClickLeft,1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.huRightBtn, self.OnClickRight,1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.chongLeftBtn, self.OnClickLeft,2)
    UITools.AddSelfClickHandle(self, uiElemsBinder.chongRightBtn, self.OnClickRight,2)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.animator then
        uiElemsBinder.animator:Play("close_common")
        self:DelayClose(GameParam.NormalPopDelayTime)
    else
        self:Close()
    end
end

function M:OnClickSwitch()
    local uiElemsBinder = self.uiElemsBinder
    self.show_idx = self.show_idx == 1 and 2 or 1
    uiElemsBinder.chongNode:SetActive(self.show_idx == 2)
    uiElemsBinder.huNode:SetActive(self.show_idx == 1)
    uiElemsBinder.title.text = self.show_idx == 1 and i18NStr.Fury_Waves_Match_Log_Title or i18NStr.Fury_Waves_Match_Log_Title_1
end

function M:OnClickLeft(go,idx)
    if self.page_idx <= 1 then
        return
    end
    self.page_idx  = self.page_idx - 1
    self:MakeHuInfo()
    self:MakeChongInfo()
    self:UpdateArrow()
end

function M:OnClickRight(go,idx)
    if self.page_idx >= self.maxPage then
        return
    end
    self.page_idx = self.page_idx + 1
    self:MakeHuInfo()
    self:MakeChongInfo()
    self:UpdateArrow()
end

function M:UpdateArrow()
    local uiElemsBinder = self.uiElemsBinder

    if self.page_idx <= 1 then
        uiElemsBinder.huLeftBtn:SetActive(false)
        uiElemsBinder.chongLeftBtn:SetActive(false)
    else
        uiElemsBinder.huLeftBtn:SetActive(true)
        uiElemsBinder.chongLeftBtn:SetActive(true)
    end
    if self.page_idx >= self.maxPage then
        uiElemsBinder.huRightBtn:SetActive(false)
        uiElemsBinder.chongRightBtn:SetActive(false)
    else
        uiElemsBinder.huRightBtn:SetActive(true)
        uiElemsBinder.chongRightBtn:SetActive(true)
    end

end

function M:OnInitInfoItem(item_info)
    local elemsBinder = item_info.elemsBinder
end

function M:OnUpdateInfoItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
end

function M:MakeHuInfo()
    for k,go in pairs(self.hu_items or {}) do
        go:SetActive(false)
    end

    local uiElemsBinder = self.uiElemsBinder
    local root_data = self.hu_datas[self.page_idx]
    if root_data == nil then
        uiElemsBinder.huEmptyNode:SetActive(true)
        uiElemsBinder.baseInfo:SetActive(false)
        return
    end
    local idx = GameHelper.GetRoundIdx(root_data.quan_feng, root_data.chang_ci)
    uiElemsBinder.huGameName.text = i18NStr["REPLAY_VIEW_GAME_IDX_" .. idx]
    local hu_data = root_data.data
    if  root_data == nil or hu_data == nil or #hu_data.hu_info_list <= 0 then
        uiElemsBinder.huEmptyNode:SetActive(true)
        uiElemsBinder.baseInfo:SetActive(false)
        return
    end

    uiElemsBinder.baseInfo:SetActive(true)
    uiElemsBinder.huContent2:SetActive(true)
    uiElemsBinder.huEmptyNode:SetActive(false)
    local hu_info_list = hu_data.hu_info_list
    local user_cards = hu_data.user_cards
    local cardGo = uiElemsBinder.cardGo
    local cardBack = uiElemsBinder.cardBackGo
    local huGo = uiElemsBinder.infoItem
    local container = uiElemsBinder.handCardsLayout
    local container2 = uiElemsBinder.content
    local all_point = 0
    for k,v in pairs(hu_info_list or {}) do
        all_point = all_point + v.all_point
    end

    uiElemsBinder.huTimes.text = string.format("%s <color=#FF994E>%s</color>%s",i18NStr.Fury_Waves_Result_Log_Tab_1,#hu_info_list,i18NStr.Fury_Waves_Win_End)
    uiElemsBinder.huPoints.text = string.format("%s <color=#FF994E>%s</color>",i18NStr.Fury_Waves_Result_Log_Tab_2,all_point)
    uiElemsBinder.gameResult.text = string.format("%s <color=#FF994E>%s</color>",i18NStr.Fury_Waves_Result_Log_Tab_3,hu_data.game_profit_point)
    local show_cards = {}
    
    --给手牌排序
    GameHelper.SortHands(user_cards)
    for k,v in pairs(user_cards or {}) do
        local item = {flag = v}
        table.insert(show_cards,item)
    end

    --附露信息
    for _,info in ipairs(hu_data.fu_lou_list or {}) do
        --暗杠处理
        if info.action_type == EMjActionType.ActionAnGang then
            local chibao = {}
            local temp_flags = {}
            for k,_flag in pairs(info.group_cards or {}) do
                if GameHelper.IsChiBaoPai(_flag) then
                    table.insert(chibao,_flag)
                else
                    table.insert(temp_flags,_flag)
                end
            end

            if GameHelper.IsChiBaoPai(info.card) then
                table.insert(chibao,info.card)
            else
                table.insert(temp_flags,info.card)
            end
            
            if #chibao == 1 then
                table.insert(show_cards, {flag = temp_flags[1], is_cover = true})
                table.insert(show_cards, {flag = chibao[1], is_cover = false})
                table.insert(show_cards, {flag = temp_flags[2], is_cover = false})
                table.insert(show_cards, {flag = temp_flags[3], is_cover = true})
            end

            if #chibao == 2 then
                table.insert(show_cards, {flag = temp_flags[1], is_cover = true})
                table.insert(show_cards, {flag = chibao[1], is_cover = false})
                table.insert(show_cards, {flag = chibao[2], is_cover = false})
                table.insert(show_cards, {flag = temp_flags[2], is_cover = true})
            end

            if #chibao == 0 then
                table.insert(show_cards, {flag = temp_flags[1], is_cover = true})
                table.insert(show_cards, {flag = temp_flags[2], is_cover = false})
                table.insert(show_cards, {flag = temp_flags[3], is_cover = false})
                table.insert(show_cards, {flag = temp_flags[4], is_cover = true})
            end
        else
            for k,flag in ipairs(info.group_cards or {}) do
                table.insert(show_cards, {flag = flag, is_cover = false})
            end
            if info.bu_gang_peng_card and info.bu_gang_peng_card ~= 0 then
                table.insert(show_cards, {flag = info.bu_gang_peng_card, is_cover = false})
            end
            table.insert(show_cards, {flag = info.card, is_cover = false})
        end       
    end

    for k,v in pairs(self.cardBacks or {}) do
        v:SetActive(false)
    end

    for k,v in pairs(self.cardNormals or {}) do
        v:SetActive(false)
    end
    
    --手牌信息
    local back_idx = 0
    local normal_idx = 0
    for k,v in ipairs(show_cards or {}) do
        if v.is_cover then
            back_idx = back_idx + 1
            local go = self.cardBacks[back_idx]
            if go == nil then
                go = FunctionUtil.newObject(cardBack,  container) 
                table.insert(self.cardBacks,go)
            else
                go.transform.parent = nil
                go.transform.parent = container
            end
            go:SetActive(true)
        else
            normal_idx = normal_idx + 1
            local go = self.cardNormals[normal_idx]
            if go == nil then
                go = FunctionUtil.newObject(cardGo,  container)
                table.insert(self.cardNormals,go)
            else
                go.transform.parent = nil
                go.transform.parent = container
            end
            go:SetActive(true)
            local ele = CommonHelper.GetUIElemBinder(go)
            local path = EnumDefine.AtlasName.Cards.."/card_26001"
            if GameHelper.IsBaiBan(v.flag) then
                ele.flag.gameObject:SetActive(false)
            else
                local tex  = GameHelper.GetTexNameByFlag(v.flag)
                ele.flag.gameObject:SetActive(true)
                ele.flag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path,tex) 
            end
            if GameParam.ShowMjTileWG then
                if GameHelper.IsUniCard(v.flag) then
                    ele.cardWG.gameObject:SetActive(false)
                else
                    ele.cardWG.gameObject:SetActive(true)
                    local sprite_name = GameHelper.GetTexWGNameByFlag(v.flag)
                    local wg = self.uiResLoaderCmptCache:LoadAtlasSpr("CardsWG",sprite_name)
                    ele.cardWG.sprite = wg
                end              
            else
                ele.cardWG.gameObject:SetActive(false)
            end
        end
    end

    --胡牌记录
    for k,v in ipairs(hu_info_list or {}) do
        local go = self.hu_items[k]
        if go == nil then
            go = FunctionUtil.newObject(huGo,  container2) 
            table.insert(self.hu_items,go)
        end
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        local times = string.format(i18NStr.Fury_Waves_Result_Log_Text_1,k)
        local xuns = string.format(i18NStr.Fury_Waves_Result_Log_Text_2,v.round)
        local fans = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fan,v.all_fang_num)
        local points = string.format(i18NStr.Fury_Waves_Result_Log_Text_3,v.all_point)
        ele.title.text = string.format("%s - %s - %s - %s",times,xuns,fans,points)
        local cnt = ele.fanLayout
        local fanTmp = ele.fanItem
        CommonHelper.SortFanList( v.fang_info)
        for _,fanInfo in pairs(v.fang_info or {}) do
            local fanGo = UIHelper.GetChildObj(cnt, fanTmp, _)
            local fanEle = CommonHelper.GetUIElemBinder(fanGo)
            fanEle.huName.text = i18NStr["GAME_FANG_NAME_"..fanInfo.fang_type]
            fanEle.fanNum.text = fanInfo.fang_num
        end

        --糊的牌
        if GameHelper.IsBaiBan(v.hu_card) then
            ele.flag.gameObject:SetActive(false)
        else
            ele.flag.gameObject:SetActive(true)
            local path = EnumDefine.AtlasName.Cards.."/card_26001"
            ele.flag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path, GameHelper.GetTexNameByFlag(v.hu_card))
        end


        if GameParam.ShowMjTileWG then

            if GameHelper.IsUniCard(v.hu_card) then
                ele.cardWG.gameObject:SetActive(false)
            else
                ele.cardWG.gameObject:SetActive(true)
                local sprite_name = GameHelper.GetTexWGNameByFlag(v.hu_card)
                local wg = self.uiResLoaderCmptCache:LoadAtlasSpr("CardsWG",sprite_name)
                ele.cardWG.sprite = wg
            end
        else
            ele.cardWG.gameObject:SetActive(false)
        end


        ele.huTime.text = ""
    end
end

function M:MakeChongInfo()

    for k,v in pairs(self.chong_items or {}) do
        v:SetActive(false)
    end

    local uiElemsBinder = self.uiElemsBinder
    local container = uiElemsBinder.chongContent
    local tmpGo  = uiElemsBinder.chongItem
    local root_data = self.chong_datas[self.page_idx]
    if root_data == nil then
        uiElemsBinder.chongEmptyNode:SetActive(true)
        uiElemsBinder.chongBaseInfo:SetActive(false)
        return
    end
    local idx = GameHelper.GetRoundIdx(root_data.quan_feng, root_data.chang_ci)
    uiElemsBinder.chongGameName.text = i18NStr["REPLAY_VIEW_GAME_IDX_" .. idx]
    local chong_data = root_data.data
    if chong_data == nil or #chong_data.chong_info_list <= 0 then
        uiElemsBinder.chongEmptyNode:SetActive(true)
        uiElemsBinder.chongBaseInfo:SetActive(false)
        return
    end

    uiElemsBinder.chongBaseInfo:SetActive(true)
    local hu_info_list = {}
    if self.hu_data then
        hu_info_list = self.hu_data.hu_info_list
    end
    uiElemsBinder.chongContent2:SetActive(true)
    uiElemsBinder.chongEmptyNode:SetActive(false)
    local all_point = 0
    local chong_list = chong_data.chong_info_list
    for k,v in pairs(chong_list or {}) do
        all_point = all_point + v.chong_point
    end

    uiElemsBinder.chongTimes.text = string.format("%s <color=#FF994E>%s</color>",i18NStr.Fury_Waves_Result_Log_Tab_5,#chong_list)
    uiElemsBinder.chongPoints.text = string.format("%s <color=#FF994E>%s</color>",i18NStr.Fury_Waves_Result_Log_Tab_6,all_point)
    uiElemsBinder.chongResult.text = string.format("%s <color=#FF994E>%s</color>",i18NStr.Fury_Waves_Result_Log_Tab_3,chong_data.game_profit_point)

    for k,v in ipairs(chong_list or {}) do
        local cGo = self.chong_items[k]
        if cGo == nil then
            cGo = FunctionUtil.newObject(tmpGo,  container) 
            table.insert(self.chong_items,cGo)
        end
        cGo:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(cGo)
        local times = string.format(i18NStr.Fury_Waves_Result_Log_Text_1,k)
        local xuns = string.format(i18NStr.Fury_Waves_Result_Log_Text_2,v.round)
        local points = string.format(i18NStr.Fury_Waves_Result_Log_Text_3,v.chong_point)
        ele.title.text = string.format("%s - %s - %s",times,xuns,points)
        --一炮多响的情况
        for k,go in pairs(ele.infos or {}) do
            go:SetActive(false)
        end
        --胡牌玩家
        for k, hu_user in pairs(v.hu_users or {}) do
            local item = ele.infos[k]
            item:SetActive(true)
            local huEle = CommonHelper.GetUIElemBinder(item)
            local nick_name1 = self:GetNickName(hu_user.hu_user_id)
            huEle.huName.text = nick_name1 
            if v.hu_type == 1 then
                huEle.rongName.text = i18NStr.GAME_END_TYPE_NAME_1
                huEle.rongName.color = ZiMoColor
            else
                huEle.rongName.text = i18NStr.GAME_END_TYPE_NAME_0
                huEle.rongName.color = RongColor
            end
            huEle.fanNum.text = string.format("+%s",hu_user.hu_point)
        end
        --铳
        local chongEle = CommonHelper.GetUIElemBinder(ele.chongItem)
        local nick_name2 = self:GetNickName(v.chong_user_id)
        chongEle.huName.text = nick_name2 
        if v.chong_point == 0 then
            chongEle.fanNum.text = "-0"
        else
            chongEle.fanNum.text = v.chong_point
        end
        chongEle.rongName.text = i18NStr.GAME_END_TYPE_NAME_CHONG
        chongEle.rongName.color = ChongColor

    end
end


function M:GetNickName(user_id)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local player_data = game:GetPlayerData(user_id)
    return player_data.user.nickname
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.Fury_Waves_Match_Log_Title
    uiElemsBinder.huEmptyTxt.text = i18NStr.Fury_Waves_Result_Log_Text_4
    uiElemsBinder.chongEmptyTxt.text = i18NStr.Fury_Waves_Result_Log_Text_5
    uiElemsBinder.tingTxt.text = i18NStr.Fury_Waves_Result_Log_Tab_4
end

return M
