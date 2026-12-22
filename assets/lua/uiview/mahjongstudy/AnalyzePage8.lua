local AnalyzePageBase = require "UIView/MahjongStudy/AnalyzePageBase"
local M = class(AnalyzePageBase)
local CalculateFuType = EnumDefine.CalculateFuType

local Fu2Name = {

    [CalculateFuType.DiFu] = {
        name = "ai_study_mahjong_learning_explanation_fu_basefu",
        val = 20,
    },
    [CalculateFuType.ZiMo] = {
        name = "ai_study_mahjong_learning_explanation_fu_tsumo",
        val = 2,
    },
    [CalculateFuType.MenQingZong] = {
        name = "ai_study_mahjong_learning_explanation_fu_closedhandron",
        val = 10,
    },
    [CalculateFuType.ShunZi] = {
        name = "ai_study_mahjong_learning_mahjong_sequence",
        val = 0,
    },
    [CalculateFuType.YaoJiuMingKe] = {
        name = "ai_study_mahjong_learning_explanation_fu_terminhonortitles_meldtriplet",
        val = 4,
    },
    [CalculateFuType.YaoJiuAnKe] = {
        name = "ai_study_mahjong_learning_explanation_fu_terminhonortitles_concealedtriplet",
        val = 8,
    },
    [CalculateFuType.YaoJiuMingGang] = {
        name = "ai_study_mahjong_learning_explanation_fu_terminhonortitles_meldedquad",
        val = 16
    },
    [CalculateFuType.YaoJiuAnGang] = {
        name = "ai_study_mahjong_learning_explanation_fu_terminhonortitles_concealedquad",
        val = 32,
    },
    [CalculateFuType.ZhongZhangMingKe] = {
        name = "ai_study_mahjong_learning_explanation_fu_simpletitles_meldtriplet",
        val = 2,
    },
    [CalculateFuType.ZhongZhangAnKe] = {
        name = "ai_study_mahjong_learning_explanation_fu_simpletitles_concealedtriplet",
        val = 4,
    },
    [CalculateFuType.ZhongZhangMingGang] = {
        name = "ai_study_mahjong_learning_explanation_fu_simpletitles_meldedquad",
        val = 8,
    },
    [CalculateFuType.ZhongZhangAnGang] = {
        name = "ai_study_mahjong_learning_explanation_fu_simpletitles_concealedquad",
        val = 16,
    },
    [CalculateFuType.ChangFengQueTou] = {
        name = "ai_study_mahjong_learning_explanation_fu_eyes_prvailingwind",
        val = 2,
    },
    [CalculateFuType.ZiFengQueTou] = {
        name = "ai_study_mahjong_learning_explanation_fu_eyes_seatwind",
        val = 2,
    },
    [CalculateFuType.LianFengQueTou] = {
        name = "ai_study_mahjong_learning_explanation_fu_eyes_doublewind",
        val = 4,
    },
    [CalculateFuType.SanYuanPaiQueTou] = {
        name = "ai_study_mahjong_learning_explanation_fu_eyes_dragon",
        val = 2,
    },
    [CalculateFuType.Danqi] = {
        name = "ai_study_mahjong_learning_explanation_fu_tenpai_tanki",
        val = 2,
    },
    [CalculateFuType.kanZhang] = {
        name = "ai_study_mahjong_learning_explanation_fu_tenpai_kanchan",
        val = 2,
    },
    [CalculateFuType.BianZhang] = {
        name = "ai_study_mahjong_learning_explanation_fu_tenpai_penchan",
        val = 2,
    },
    [CalculateFuType.LiangMian] = {
        name = "两面待牌",
        val = 0,
    },
    [CalculateFuType.ShuangPeng] = {
        name = "双碰待牌",
        val = 0,
    },
}

local HuSize2Name = {
    [EnumDefine.HuSizeType.ManGuan] = "PERSONAL_RENEWAL_HANDS_OR_1",
    [EnumDefine.HuSizeType.TiaoMan] = "PERSONAL_RENEWAL_HANDS_OR_2",
    [EnumDefine.HuSizeType.BeiMan] = "PERSONAL_RENEWAL_HANDS_OR_3",
    [EnumDefine.HuSizeType.ThreeBeiMan] = "PERSONAL_RENEWAL_HANDS_OR_4",
}


function M:Init()
    local elemsBinder = self.elemsBinder
    self.cardGo = elemsBinder.card
    self.spaceGo  = elemsBinder.space
    self.mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.card_list = {}
    self.space_list = {}
    self.be_select_ele = nil
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.handTipBtn, self.OnClickHandTip)
end


function M:SetData(idx,data)

    local elemsBinder = self.elemsBinder
    elemsBinder.liZhiState:SetActive(false)
    elemsBinder.doraNode:SetActive(false)
    elemsBinder.yiZhongNode:SetActive(true)
    elemsBinder.headerName.text = i18NStr.ai_study_mahjong_learning_explanation_yaku_list

    local sm1 = GameHelper.GetCardFlagSimple(data.menFeng)
    local key1 = "ai_study_mahjong_learning_mahjong_"..sm1
    local self_name = i18NStr[key1]
    local sm2 = GameHelper.GetCardFlagSimple(data.changFeng)
    local key2 = "ai_study_mahjong_learning_mahjong_"..sm2
    local chang_name = i18NStr[key2]
    elemsBinder.changeVal.text = chang_name
    elemsBinder.selfVal.text = self_name

    local pinghe_type  = 1 --1 门清型，2附露型
    local is_pinghe = false
    local is_zimo = false
    local is_qiduizi = false

    
    if type(data.fangList) == "userdata" then
        data.fangList = {}
    end
    
    for k,v in pairs(data.fangList or {}) do
        local fan_type = tonumber(k)
        if fan_type == EMjFangType.fangTypeQiDuiZi then
            is_qiduizi = true
        end
        if fan_type == EMjFangType.fangTypePingHe then
            is_pinghe = true
        end
        if fan_type == EMjFangType.fangTypeZiMo then
            is_zimo = true
        end
    end    

    is_zimo = is_zimo or data.userEndType == 2

    for k,v in pairs(data.fuList or {}) do
        if tonumber(k) == CalculateFuType.NotQingPingRong then
            pinghe_type = 2
            break
        end
    end

    if idx == 8 then
        local result_str = ""
        local cal_fu = 0
        for k,v in pairs(data.fuList or {}) do
            for _,flag in pairs(v or {}) do
                if tonumber(k) ~= CalculateFuType.NotQingPingRong then
                    local val = Fu2Name[tonumber(k)].val
                    cal_fu = cal_fu + val 
                end
            end
        end
        local fm_str = i18NStr.ai_study_mahjong_learning_mahjong_fu.."%s "
        if is_qiduizi then
            result_str = string.format(fm_str,25,i18NStr.ai_study_mahjong_learning_explanation_fu_chiitoi)

        elseif is_pinghe and is_zimo then
            result_str = string.format(fm_str,20,i18NStr.ai_study_mahjong_learning_explanation_fu_pinhutsumo)
        elseif pinghe_type == 2 then
            result_str = string.format(fm_str,30,i18NStr.ai_study_mahjong_learning_explanation_fu_fuurupinfu)
        else
            if cal_fu == data.fuNum then
                result_str = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fu,cal_fu)
            else
                local qie_shang = string.format(i18NStr.ai_study_mahjong_learning_explanation_fu_roundup,cal_fu)
                result_str = string.format(fm_str,data.fuNum,qie_shang)
            end
        end

        elemsBinder.result.text = result_str
        self:SetLiZhiState(false)
        self:SetDora(false)

        if is_pinghe and is_zimo then
            self:SetFu(false)
            self:SetFanInfo(true,EMjFangType.fangTypePingHe)
            self:SetSlitCard(false)
        elseif pinghe_type == 2 then
            self:SetFu(false)
            self:SetSlitCard(true,data)
            self:SetFanInfo(true,EMjFangType.fangTypePingHe,pinghe_type)
        elseif is_qiduizi then
            self:SetFu(false)
            self:SetFanInfo(true,EMjFangType.fangTypeQiDuiZi)
            self:SetSlitCard(false)
        else
            self:SetFanInfo(false)
            self:SetFu(true,data,result_str)
            self:SetSlitCard(true,data)
        end
        self:SetYi(false)
        self:SetPoint1(false)
        self:SetPoint2(false)
    elseif idx == 9 then

        local result_str = self:SetHeader(data)
        self:SetLiZhiState(true,data)
        self:SetDora(true,data)
        self:SetYi(true,data)
        
        if is_pinghe and is_zimo then
            self:SetFu(false)
            self:SetFanInfo(true,EMjFangType.fangTypePingHe)
            self:SetSlitCard(false)
        elseif is_qiduizi then
            self:SetFu(false)
            self:SetSlitCard(false)
            self:SetFanInfo(true,EMjFangType.fangTypeQiDuiZi)
        elseif pinghe_type == 2 then
            self:SetFu(false)
            self:SetSlitCard(true,data)
            self:SetFanInfo(true,EMjFangType.fangTypePingHe,pinghe_type)
        else
            self:SetSlitCard(true,data)
            self:SetFanInfo(false)
            self:SetFu(true,data)
        end     
        self:SetPoint2(false)
        self:SetPoint1(true,data,result_str)
    elseif idx == 10 then
        local result_str = self:SetHeader(data)
        self:SetLiZhiState(true,data)
        self:SetDora(true,data)
        self:SetYi(true,data)
        if is_qiduizi then
            self:SetFu(false)
            self:SetSlitCard(false)
            self:SetFanInfo(true,EMjFangType.fangTypeQiDuiZi)
            self:SetPoint2(true,data,result_str)
        elseif is_pinghe and is_zimo then
            self:SetFu(false)
            self:SetFanInfo(true,EMjFangType.fangTypePingHe)
            self:SetSlitCard(false)
            self:SetPoint2(true,data,result_str)
        elseif pinghe_type == 2 then
            self:SetFu(false)
            self:SetFanInfo(true,EMjFangType.fangTypePingHe,pinghe_type)
            self:SetSlitCard(true,data)
            self:SetPoint2(true,data,result_str)
        else
            self:SetSlitCard(true,data)
            self:SetFu(true,data)
            self:SetPoint1(false)
            self:SetPoint2(true,data,result_str)
        end
    end
end

function M:OnClickHandTip(go)
    local msg = i18NStr.ai_study_mahjong_learning_explanation_fu_divide_tips_1
    UIHelper.ShowView(UIViewDef.LeftDirectTips, msg, go.transform.position,false,function (funName,paramStr)
        UIHelper.ShowView(UIViewDef.MahjongGlossary,91)

    end)
end


function M:SetHeader(data)

   local elemsBinder = self.elemsBinder
   local hu_str = ""
   if HuSize2Name[data.huSizeType] then
      hu_str = i18NStr[HuSize2Name[data.huSizeType]]
   end

   local end_str = i18NStr.ai_study_overview_title1_table_ron
   if data.userEndType == 2 then
       end_str = i18NStr.ai_study_overview_title1_table_Tsumo
   end

   local resTxt = ""
   local is_qingjia = GameHelper.GetCardFlagSimple(data.menFeng) == "1z"
   if is_qingjia then
        --親家
        if data.userEndType == 1 then
            --榮和
            local fm = i18NStr.ai_study_mahjong_learning_explanation_scoring_sum_1_ron
            resTxt = string.format(fm,data.fangNum,data.fuNum,data.point,data.otherPoint[1],data.otherPoint[1])
        else
            --自摸
            local fm = i18NStr.ai_study_mahjong_learning_explanation_scoring_sum_1_tsumo_parent
            resTxt = string.format(fm,data.fangNum,data.fuNum,data.point,data.otherPoint[1],data.otherPoint[1])
        end
   else
       --子家
       if data.userEndType == 1 then
            --榮和
            local fm = i18NStr.ai_study_mahjong_learning_explanation_scoring_sum_1_ron
            resTxt = string.format(fm,data.fangNum,data.fuNum,data.point,data.otherPoint[1],data.otherPoint[1])
       else
            --自摸
            local fm = i18NStr.ai_study_mahjong_learning_explanation_scoring_sum_1_tsumo_child
            resTxt = string.format(fm,data.fangNum,data.fuNum,data.point,data.otherPoint[2],data.otherPoint[1])
       end
   end

   resTxt = resTxt.." "..hu_str.." "..end_str
   elemsBinder.result.text = resTxt
   return resTxt
end

function M:SetLiZhiState(show,data)
    local elemsBinder = self.elemsBinder
    if not show then
        elemsBinder.liZhiState:SetActive(false)
        return
    end
    if data.isLiZhi then
        elemsBinder.liZhiState:SetActive(true)
        elemsBinder.lizhiFlagTxt.text = i18NStr.ai_study_mahjong_learning_option_yes
    else
        elemsBinder.liZhiState:SetActive(false)
    end
end

function M:SetDora(show,data)
    local elemsBinder = self.elemsBinder
    if not show then
        elemsBinder.doraNode:SetActive(false)
        return
    end
    elemsBinder.doraNode:SetActive(true)
    for idx,go in ipairs(elemsBinder.doras or {}) do
        local flag = data.baoCards[idx]
        if flag then
            self:SetCardFlag(go,flag)
        else
            self:SetCardBack(go)
        end
    end

    if data.isLiZhi then
        elemsBinder.liDora:SetActive(true)
        for idx,go in ipairs(elemsBinder.lidoras or {}) do
            local flag = data.liBaoCards[idx]
            if flag then
                self:SetCardFlag(go,flag)
            else
                self:SetCardBack(go)
            end
        end
    else
        elemsBinder.liDora:SetActive(false)
    end
end


function M:SetCardBack(go)
    local cardBinder = CommonHelper.GetUIElemBinder(go)
    local card_bg_res = "back_" .. 14001
    local path = EnumDefine.AtlasName.CardsBg
    local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(path, card_bg_res)
    cardBinder.cardBg.sprite = cardBg
    cardBinder.cardFlag.gameObject:SetActive(false)
    cardBinder.cardWG.gameObject:SetActive(false)
end


function M:SetSlitCard(show,data)
    local elemsBinder = self.elemsBinder
    if not show then
        elemsBinder.splitNode:SetActive(false)
        return
    end

    elemsBinder.splitNode:SetActive(true)
    local splitCards = self:GetSpliteCards(data.splitCards,data)
    local sp_temp = elemsBinder.classItem
    local sp_container = elemsBinder.splitLayout
    for k,list in pairs(splitCards or {}) do
        if #list.list > 0 then
            local go = FunctionUtil.newObject(sp_temp,sp_container)
            local ele = CommonHelper.GetUIElemBinder(go)
            ele.name.text = i18NStr[list.name]
            for _,flags in pairs(list.list or {}) do      
                for x,flag in pairs(flags or {}) do
                    local go = self:GetOrCreateCard(ele.layout,flag.show_card_type == EnumDefine.CardShowType.Horizontal)
                    local cardBinder = CommonHelper.GetUIElemBinder(go)
                    local is_cover = flag.is_cover
                    if is_cover then
                         local cardBinder = CommonHelper.GetUIElemBinder(go)
                         local card_bg_res = "back_" .. 14001
                         local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CardsBg, card_bg_res)
                         cardBinder.cardBg.sprite = cardBg
                         cardBinder.cardFlag.gameObject:SetActive(false)
                         cardBinder.cardWG.gameObject:SetActive(false)
                    else
                         if GameHelper.IsBaiBan(flag.flag) then
                             cardBinder.cardFlag.gameObject:SetActive(false)
                         else
                             cardBinder.cardFlag.gameObject:SetActive(true)
                             local path = EnumDefine.AtlasName.Cards.."/card_26001"
                             local tex  = GameHelper.GetTexNameByFlag(flag.flag)
                             cardBinder.cardFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path,tex)
                         end
    
                        if GameParam.ShowMjTileWG then
                            local sprite_name = GameHelper.GetTexWGNameByFlag(flag.flag)
                            if sprite_name then
                                cardBinder.cardWG.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CardsWG",sprite_name)
                                cardBinder.cardWG.gameObject:SetActive(true)
                            end
                        else
                            cardBinder.cardWG.gameObject:SetActive(false)
                        end
                    end
                end
                local space = self:GetOrCreateCardSpace(ele.layout)
             end
        end
    end
end

function M:GetSpliteCards(sdata,root_data)
    local res = {
        [1] = {
            name = "ai_study_mahjong_learning_mahjong_pair",
            list = {

            }
        },
        [2] = {

            name = "ai_study_mahjong_learning_mahjong_triplet",
            list = {

            }
        },
        [3] = {
            name = "ai_study_mahjong_learning_mahjong_sequence",
            list = {

            }
        } 
    }

    local mian_zi = {}
    local ke_zi = {}
    local sun_zi = {}
    local data = TableUtil.CloneTable(sdata)
    table.insert(mian_zi,{{flag = data[1],is_cover = false},{flag = data[2],is_cover = false}})

    --去掉雀头1
    if #data >= 1 then
        table.remove(data,1)
    end
    --去掉雀头2
    if #data >= 1 then
        table.remove(data,1)
    end

    local i = 1
    while i <= #data do
        if i + 3 <= #data and data[i] == data[i+1] and data[i] == data[i+2] and data[i] == data[i+3] then
            table.insert(ke_zi, {{flag = data[i],is_cover = false}, {flag = data[i+1],is_cover = false}, {flag = data[i+2],is_cover = false},{flag = data[i+3],is_cover = false}})
            i = i + 4  
        elseif i+2 <= #data and data[i] == data[i+1] and data[i] == data[i+2] then
            table.insert(ke_zi, {{flag = data[i],is_cover = false}, {flag = data[i+1],is_cover = false}, {flag = data[i+2],is_cover = false}})
            i = i + 3  
        elseif i+1 <= #data and data[i] == data[i+1] then
            table.insert(mian_zi, {{flag = data[i],is_cover = false}, {flag = data[i+1],is_cover = false}})
            i = i + 2  
        elseif i+2 <= #data and 
            data[i+1] - data[i] == 1 and 
            data[i+2] - data[i+1] == 1 then
            table.insert(sun_zi, {{flag = data[i],is_cover = false}, {flag = data[i+1],is_cover = false}, {flag = data[i+2],is_cover = false}})
            i = i + 3 
        else
            i = i + 1 
        end
    end

    for k,db in pairs(root_data.fuLouList or {}) do
        if db.actionType ==EMjActionType.ActionZuoChi then 
            table.insert(sun_zi, {{flag = db.card,is_cover = false,show_card_type = EnumDefine.CardShowType.Horizontal}, {flag = db.groupCards[1],is_cover = false}, {flag = db.groupCards[2],is_cover = false}})
        elseif db.actionType ==EMjActionType.ActionZhongChi then
            table.insert(sun_zi, { {flag = db.card,is_cover = false,show_card_type = EnumDefine.CardShowType.Horizontal},{flag = db.groupCards[1],is_cover = false},{flag = db.groupCards[2],is_cover = false}})
        elseif db.actionType ==EMjActionType.ActionYouChi then
            table.insert(sun_zi, {{flag = db.card,is_cover = false,show_card_type = EnumDefine.CardShowType.Horizontal},{flag = db.groupCards[1],is_cover = false}, {flag = db.groupCards[2],is_cover = false}})
        elseif db.actionType == EMjActionType.ActionPeng then
            table.insert(ke_zi, {{flag = db.groupCards[1],is_cover = false},{flag = db.card,is_cover = false,show_card_type = EnumDefine.CardShowType.Horizontal},  {flag = db.groupCards[2],is_cover = false}})
        elseif db.actionType == EMjActionType.ActionBuGang then
            table.insert(ke_zi, {{flag = db.groupCards[1],is_cover = false},{flag = db.card,is_cover = false,show_card_type = EnumDefine.CardShowType.Horizontal}, {flag = db.groupCards[2],is_cover = false},{flag = db.buGangPengCard,is_cover = false}})
        elseif db.actionType == EMjActionType.ActionMingGang then
            table.insert(ke_zi, {{flag = db.groupCards[1],is_cover = false},{flag = db.card,is_cover = false}, {flag = db.groupCards[2],is_cover = false,show_card_type = EnumDefine.CardShowType.Horizontal},{flag = db.groupCards[3],is_cover = false}})
        elseif db.actionType == EMjActionType.ActionAnGang then
            table.insert(ke_zi, {{flag = db.card, is_cover = true}, {flag = db.groupCards[1],is_cover = false}, {flag = db.groupCards[2],is_cover = false},{flag = db.groupCards[3],is_cover = true}})
        end
    end

    res[1].list = mian_zi
    res[2].list = ke_zi
    res[3].list = sun_zi

    return res
end


function M:SetFu(show,data,result_str)
    local elemsBinder = self.elemsBinder
    if not show then
        elemsBinder.fuNode:SetActive(false)
        return
    end

    local cardNormal = self.elemsBinder.cardNormal
    local cardBack = self.elemsBinder.cardBack
    local cardHor = self.elemsBinder.cardHorGo
    elemsBinder.fuNode:SetActive(true)
    elemsBinder.contentGo:SetActive(false)
    elemsBinder.specialFu.gameObject:SetActive(false)
    local temp = elemsBinder.fuItem
    local container = elemsBinder.fuLayout
    local hu_flag = 1
    if data.questionContent[1] then
        local len = #data.questionContent[1]
        hu_flag = data.questionContent[1][len]
    end

    local copyData_1 = TableUtil.CloneTable(data.fuList) or {}
    local copyData = {}
    for k,v in pairs(copyData_1 or {}) do
      local list = {}
       for _,flag in pairs(v or {}) do
           table.insert(list, flag)
       end
       local item = {}
       item.sort_key = tonumber(k)
       item.list = list
       table.insert(copyData,item)
    end
    --排序
    table.sort(copyData,function (a,b)
        return a.sort_key < b.sort_key
    end)

    for k,v in pairs(copyData or {}) do
        for _,flag in pairs(v.list or {}) do
            local go = FunctionUtil.newObject(temp,container)
            go:SetActive(true)
            local ele = CommonHelper.GetUIElemBinder(go)
            local fu_type = v.sort_key
            local cfg = Fu2Name[fu_type]
            ele.name.text = string.format("%s",i18NStr[cfg.name])
            local flags = self.mahjongStudyModel:GetFuFlagsSingle(fu_type,flag,hu_flag)
            for _,card in pairs(flags or {}) do
                if card.card_show_type == EnumDefine.CardShowType.Normal then
                    local card_go =  FunctionUtil.newObject(cardNormal,ele.layout2)
                    self:SetCardFlag(card_go,card.flag)
                elseif card.card_show_type == EnumDefine.CardShowType.Horizontal then
                    local card_go =  FunctionUtil.newObject(cardHor,ele.layout2)
                    self:SetCardFlag(card_go,card.flag)
                else
                    local card_go =  FunctionUtil.newObject(cardBack,ele.layout2)
                end
            end
        end
    end

    if result_str then
        elemsBinder.fuResult.text =  result_str
    else
        local cal_fu = 0
        for k,v in pairs(data.fuList or {}) do
            for _,flag in pairs(v or {}) do
                if tonumber(k) ~= CalculateFuType.NotQingPingRong then
                    local val = Fu2Name[tonumber(k)].val
                    cal_fu = cal_fu + val 
                end
            end
        end

        if cal_fu == data.fuNum then
            elemsBinder.fuResult.text =  string.format(i18NStr.ai_study_mahjong_learning_explanation_fu_sum_2,data.fuNum)
        else
            local fm_str = i18NStr.ai_study_mahjong_learning_mahjong_fu.."%s "
            local qie_shang = string.format(i18NStr.ai_study_mahjong_learning_explanation_fu_roundup,cal_fu)
            result_str = string.format(fm_str,data.fuNum,qie_shang)
            elemsBinder.fuResult.text =  string.format(i18NStr.ai_study_mahjong_learning_explanation_sum,result_str) 
        end
    end
end



function M:SetCardFlag(go,flag)
    local cardBinder = CommonHelper.GetUIElemBinder(go)
    if GameHelper.IsBaiBan(flag) then
        cardBinder.cardFlag.gameObject:SetActive(false)
    else
        cardBinder.cardFlag.gameObject:SetActive(true)
        local path = EnumDefine.AtlasName.Cards.."/card_26001"
        local tex  = GameHelper.GetTexNameByFlag(flag)
        cardBinder.cardFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path,tex)
    end

    if GameParam.ShowMjTileWG then
        local sprite_name = GameHelper.GetTexWGNameByFlag(flag)
        if sprite_name then
            cardBinder.cardWG.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CardsWG",sprite_name)
            cardBinder.cardWG.gameObject:SetActive(true)
        end
    else
        cardBinder.cardWG.gameObject:SetActive(false)
    end
end


function M:SetYi(show,data)
    local elemsBinder = self.elemsBinder
    if not show then
        elemsBinder.yiZhongNode:SetActive(false)
        return
    end
    elemsBinder.yiZhongNode:SetActive(true)
    local yi_container = elemsBinder.yiZhongLayout
    for k,v in pairs(data.fangList or {}) do
        local cfg = Configuration.mahjong_study_fan_config[tonumber(k)]
        local go = self:GetFanItem(yi_container)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.fanName.text = i18NStr["ai_study_mahjong_learning_yaku_name_"..cfg.id]
        ele.fanNum.text  = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fan,v)
        UITools.AddSelfClickHandle(self, go, self.OnClickFanInfo,cfg)
    end
    elemsBinder.allFanNum.text = string.format(i18NStr.ai_study_mahjong_learning_explanation_yaku_sum_2,data.fangNum)

end

function M:SetPoint1(show,data,res_str)
    local elemsBinder = self.elemsBinder
    if not show then
        elemsBinder.pointNode:SetActive(false)
        return
    end
    elemsBinder.pointNode:SetActive(true)
    elemsBinder.pointLayout1:SetActive(true)
    elemsBinder.pointLayout2:SetActive(false)
    elemsBinder.pointRes.text = res_str
end

function M:SetPoint2(show,data,res_str)
    local elemsBinder = self.elemsBinder
    if not show then
        elemsBinder.pointNode:SetActive(false)
        return
    end
    elemsBinder.pointNode:SetActive(true)
    elemsBinder.pointLayout1:SetActive(false)
    elemsBinder.pointLayout2:SetActive(true) 
    elemsBinder.pointRes.text = res_str
end


function M:SetFanInfo(show,fan_type,pinghe_type)

    local elemsBinder = self.elemsBinder
    if not show then
        elemsBinder.fuNode:SetActive(false)
        return
    end

    if pinghe_type == 2 then
        elemsBinder.fuNode:SetActive(true)
        elemsBinder.specialFu.gameObject:SetActive(true)
        elemsBinder.contentGo:SetActive(false)
        local fu = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fu,30)
        elemsBinder.specialFu.text =  i18NStr.ai_study_mahjong_learning_explanation_fu_fuurupinfu_1

        local fu = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fu,30)
        elemsBinder.fuResult.text = string.format("%s %s",fu,i18NStr.ai_study_mahjong_learning_explanation_fu_fuurupinfu)
    else
        elemsBinder.fuNode:SetActive(true)
        elemsBinder.contentGo:SetActive(true)
        elemsBinder.specialFu.gameObject:SetActive(false)
        local cfg = Configuration.mahjong_study_fan_config[fan_type]
        local contentGo = elemsBinder.contentGo
        local pageBinder = CommonHelper.GetUIElemBinder(contentGo)
        pageBinder.headerName.text = i18NStr["ai_study_mahjong_learning_yaku_name_"..cfg.id]
        pageBinder.desc.text = i18NStr[cfg.desc]
        pageBinder.tags[1]:SetActive(true)

        local tag_name = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fan,cfg.fan_num)
        if cfg.fan_num >= 26 then
            tag_name = i18NStr.ai_study_mahjong_learning_explanation_fan_26
        elseif cfg.fan_num >= 13 then
            tag_name = i18NStr.ai_study_mahjong_learning_explanation_fan_13
        end
        pageBinder.tagName1.text = tag_name
    
        local tag2 = pageBinder.tags[2]
        if cfg.men_qing == 1 then
            tag2:SetActive(true)
            pageBinder.tagName2.text = i18NStr.ai_study_mahjong_learning_explanation_fan_closedonly
        else
            tag2:SetActive(false)
        end
    
        local tag3 = pageBinder.tags[3]
        if cfg.shi_xia == 1 then
            tag3:SetActive(true)
            pageBinder.tagName3.text = i18NStr.ai_study_mahjong_learning_explanation_fan_shixia
        else
            tag3:SetActive(false)
        end
    
        if cfg.cards == "" then
            pageBinder.poster.gameObject:SetActive(true)
        else
            self:SetCardsShow(pageBinder.cardsLayout,cfg.cards)
            pageBinder.poster.gameObject:SetActive(false)
        end    
    
        if fan_type == EMjFangType.fangTypePingHe then
            local fu = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fu,20)
            elemsBinder.fuResult.text = string.format("%s %s",fu,i18NStr.ai_study_mahjong_learning_explanation_fu_pinhutsumo)
        elseif fan_type == EMjFangType.fangTypeQiDuiZi then
            local fu = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fu,25)
            elemsBinder.fuResult.text = string.format("%s %s",fu,i18NStr.ai_study_mahjong_learning_explanation_fu_chiitoi)
        end
    end

end

function M:GetFanItem(container)
    local elemsBinder = self.elemsBinder
    local temp = elemsBinder.fanItem
    local go = FunctionUtil.newObject(temp,container)
    go:SetActive(true)
    return go
end


function M:SetCardsShow(container,cards_str)
    
    local length = #cards_str
    for i = 1, length, 2 do
       local str = string.sub(cards_str, i, i+1)
       if str == "[]" then
           --显示空格
           self:GetOrCreateCardSpace(container)
       elseif str == "??" then
           --显示牌背
           local go = self:GetOrCreateCard(container)
           go.transform.localScale = Vector3.New(0.75,0.75,0.75)
           local cardBinder = CommonHelper.GetUIElemBinder(go)
           local card_bg_res = "back_" .. 14001
           local cardBg = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CardsBg, card_bg_res)
           cardBinder.cardBg.sprite = cardBg
           cardBinder.cardFlag.gameObject:SetActive(false)
       else
           --显示牌
           local go = self:GetOrCreateCard(container)
           go.transform.localScale = Vector3.New(0.75,0.75,0.75)
           local cardBinder = CommonHelper.GetUIElemBinder(go)
           local flag = GameHelper.ConvertSimpleNameToFlag(str)
           if GameHelper.IsBaiBan(flag) then
               cardBinder.cardFlag.gameObject:SetActive(false)
           else
               cardBinder.cardFlag.gameObject:SetActive(true)
               local path = EnumDefine.AtlasName.Cards.."/card_26001"
               local tex  = GameHelper.GetTexNameByFlag(flag)
               cardBinder.cardFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path,tex)
           end

           if GameParam.ShowMjTileWG then
                local sprite_name = GameHelper.GetTexWGNameByFlag(flag)
                if sprite_name then
                    cardBinder.cardWG.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CardsWG",sprite_name)
                    cardBinder.cardWG.gameObject:SetActive(true)
                end
            else
                cardBinder.cardWG.gameObject:SetActive(false)
            end

       end
    end
end


function M:GetOrCreateCard(container,is_hor)
    local createGo = self.cardGo
    if is_hor then
        createGo = self.elemsBinder.cardHorGo
    end
    local aim_go = FunctionUtil.newObject(createGo, container)
    table.insert(self.card_list,aim_go)
   return aim_go
end

function M:GetOrCreateCardSpace(container)
   local aim_go = FunctionUtil.newObject(self.spaceGo, container)
   table.insert(self.space_list,aim_go)
   return aim_go
end

function M:OnClickFanInfo(go,cfg)

    if self.be_select_ele then
        self.be_select_ele.select:SetActive(false)
    end
    local ele = CommonHelper.GetUIElemBinder(go)
    ele.select:SetActive(true)
    self.be_select_ele = ele
    UIHelper.ShowView(UIViewDef.MahjongStudyTip,cfg)
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    elemsBinder.changTxt.text = i18NStr.ai_study_mahjong_learning_mahjong_prvailingwind
    elemsBinder.selfTxt.text = i18NStr.ai_study_mahjong_learning_mahjong_seatwind
    elemsBinder.lizhiTxt.text = i18NStr.ai_study_mahjong_learning_mahjong_riichi

    elemsBinder.doraTxt.text = i18NStr.ai_study_mahjong_learning_mahjong_dora
    elemsBinder.doraTxt2.text = i18NStr.ai_study_mahjong_learning_mahjong_uradora

    --符列表
    elemsBinder.fuTitle.text = i18NStr.ai_study_mahjong_learning_explanation_fu_list
    --手牌分解
    elemsBinder.splitTitle.text = i18NStr.ai_study_mahjong_learning_explanation_fu_divide
    elemsBinder.pointTitle.text = i18NStr.ai_study_mahjong_learning_explanation_scoring_table
end

return M